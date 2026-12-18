#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RGB2CMYK_SCRIPT="${SCRIPT_DIR}/rgb2cmyk.sh"

WIDTH_CM=""
WIDTH_PX=""
TEXT_WIDTH="12.7"
INSET_TEXT_WIDTH="11.44"
DPI=300
SIZE_FLAG=()

usage() {
    echo "Использование: $0 [-l | -i | -w <ширина_в_см> | -p <ширина_в_px>] <файл (SVG, TIFF, PNG или JPEG)>"
    echo "Опции:"
    echo "  -l              Зафиксировать ширину равной ${TEXT_WIDTH} см (ширина полосы)"
    echo "  -i              Зафиксировать ширину равной ${INSET_TEXT_WIDTH} см (ширина полосы врезки)"
    echo "  -w <ширина>     Задать произвольную ширину в сантиметрах"
    echo "  -p <пиксели>    Задать точную ширину в пикселях (целое число)"
    exit 1
}

check_exclusive() {
    if [ -n "$WIDTH_CM" ] || [ -n "$WIDTH_PX" ]; then
        echo "Ошибка: опции -l, -i, -w и -p нельзя использовать одновременно." >&2
        usage
    fi
}

while getopts ":ilw:p:h" opt; do
    case "$opt" in
        i)
            check_exclusive
            WIDTH_CM="$INSET_TEXT_WIDTH"
            SIZE_FLAG=(-i)
            ;;
        l)
            check_exclusive
            WIDTH_CM="$TEXT_WIDTH"
            SIZE_FLAG=(-l)
            ;;
        w)
            check_exclusive
            WIDTH_CM="$OPTARG"
            SIZE_FLAG=(-w "$WIDTH_CM")
            ;;
        p)
            check_exclusive
            WIDTH_PX="$OPTARG"
            SIZE_FLAG=(-p "$WIDTH_PX")
            ;;
        h)
            usage
            ;;
        \?)
            echo "Ошибка: неизвестная опция -$OPTARG" >&2
            usage
            ;;
        :)
            echo "Ошибка: опция -$OPTARG требует числового значения." >&2
            usage
            ;;
    esac
done

shift $((OPTIND - 1))

if [ $# -lt 1 ]; then
    usage
fi

INPUT="$1"

if [ ! -f "$INPUT" ]; then
    echo "Ошибка: файл '$INPUT' не найден." >&2
    exit 1
fi

if [ ! -x "$RGB2CMYK_SCRIPT" ]; then
    echo "Ошибка: не найден исполняемый файл модуля '$RGB2CMYK_SCRIPT'." >&2
    exit 1
fi

if [ -n "$WIDTH_CM" ]; then
    if ! awk "BEGIN {exit !($WIDTH_CM > 0)}" 2>/dev/null; then
        echo "Ошибка: ширина в см должна быть положительным числом." >&2
        exit 1
    fi
    WIDTH_PX=$(awk "BEGIN {print int(($WIDTH_CM / 2.54) * $DPI)}")
elif [ -n "$WIDTH_PX" ]; then
    if ! [[ "$WIDTH_PX" =~ ^[1-9][0-9]*$ ]]; then
        echo "Ошибка: ширина в пикселях (-p) должна быть целым положительным числом." >&2
        exit 1
    fi
fi

EXT="${INPUT##*.}"

case "${EXT,,}" in
    svg)
        DIR=$(dirname "$INPUT")
        BASENAME=$(basename "$INPUT")
        FILENAME="${BASENAME%.*}"
        TARGET_DIR="${OUT_PDF_DIR:-${DIR}/pdf}"

        TMP_DIR=$(mktemp -d)
        trap 'rm -rf "$TMP_DIR"' EXIT

        TMP_PNG="${TMP_DIR}/${FILENAME}.png"
        TMP_TIFF="${TMP_DIR}/${FILENAME}.tif"

        INKSCAPE_ARGS=(--export-type=png --export-filename="$TMP_PNG" --export-background=white --export-background-opacity=1)

        if [ -n "$WIDTH_PX" ]; then
            echo "SVG рендеринг: '$INPUT' (${WIDTH_PX} px при ${DPI} DPI)..."
            INKSCAPE_ARGS+=(--export-width="$WIDTH_PX")
        else
            echo "SVG рендеринг: '$INPUT' (исходный масштаб при ${DPI} DPI)..."
            INKSCAPE_ARGS+=(--export-dpi="$DPI")
        fi

        inkscape "$INPUT" "${INKSCAPE_ARGS[@]}"

        magick "$TMP_PNG" \
            -background white \
            -alpha remove \
            -alpha off \
            -units PixelsPerInch -density "$DPI" \
            -compress LZW \
            "$TMP_TIFF"

        # Передаем целевую директорию ./pdf (или переопределенную OUT_PDF_DIR) напрямую в rgb2cmyk.sh
        OUT_PDF_DIR="$TARGET_DIR" "$RGB2CMYK_SCRIPT" "$TMP_TIFF"
        ;;

    tif|tiff|png|jpg|jpeg)
        "$RGB2CMYK_SCRIPT" "${SIZE_FLAG[@]}" "$INPUT"
        ;;

    *)
        echo "Ошибка: неподдерживаемый формат '.$EXT'. Ожидаются SVG, TIFF, PNG или JPEG." >&2
        exit 1
        ;;
esac
