#!/usr/bin/env bash
set -euo pipefail

WIDTH_CM=""
WIDTH_PX=""
TEXT_WIDTH="12.7"
INSET_TEXT_WIDTH="11.44"
DPI=300

usage() {
    echo "Использование: rgb2cmyk [-l | -i | -w <ширина_в_см> | -p <ширина_в_px>] <файл (TIFF, PNG или JPEG)>"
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
            ;;
        l)
            check_exclusive
            WIDTH_CM="$TEXT_WIDTH"
            ;;
        w)
            check_exclusive
            WIDTH_CM="$OPTARG"
            ;;
        p)
            check_exclusive
            WIDTH_PX="$OPTARG"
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

EXT="${INPUT##*.}"
case "${EXT,,}" in
    tif|tiff|png|jpg|jpeg)
        ;;
    *)
        echo "Ошибка: неподдерживаемый формат '.$EXT'. Ожидаются TIFF, PNG или JPEG." >&2
        exit 1
        ;;
esac

RESIZE_ARGS=()
if [ -n "$WIDTH_CM" ]; then
    if ! awk "BEGIN {exit !($WIDTH_CM > 0)}" 2>/dev/null; then
        echo "Ошибка: ширина в см должна быть положительным числом." >&2
        exit 1
    fi
    WIDTH_PX=$(awk "BEGIN {print int(($WIDTH_CM / 2.54) * $DPI)}")
    echo "Масштабирование: ${WIDTH_CM} см -> ${WIDTH_PX} px при ${DPI} DPI"
    RESIZE_ARGS=(-filter Lanczos -resize "${WIDTH_PX}x")
elif [ -n "$WIDTH_PX" ]; then
    if ! [[ "$WIDTH_PX" =~ ^[1-9][0-9]*$ ]]; then
        echo "Ошибка: ширина в пикселях (-p) должна быть целым положительным числом." >&2
        exit 1
    fi
    echo "Масштабирование: точная ширина ${WIDTH_PX} px при ${DPI} DPI"
    RESIZE_ARGS=(-filter Lanczos -resize "${WIDTH_PX}x")
fi

#ICC_DIR="/etc/nixos-config/home/modules/preprint/icc"

SRGB_ICC="${PREPRINT_ICC_DIR}/sRGB.icc"
CMYK_ICC="${TARGET_CMYK_ICC:-${PREPRINT_ICC_DIR}/FOGRA39L_coated.icc}"

# Целевая папка для PDF: из переменной OUT_PDF_DIR или подпапка ./pdf рядом с исходником
DIR=$(dirname "$INPUT")
TARGET_DIR="${OUT_PDF_DIR:-${DIR}/pdf}"
mkdir -p "$TARGET_DIR"

BASENAME=$(basename "$INPUT")
FILENAME="${BASENAME%.*}"
OUTPUT="${TARGET_DIR}/${FILENAME}.pdf"

# Проверяем, является ли файл монохромным (суффикс _100k в имени)
IS_MONO=false
if [[ "${FILENAME,,}" == *_100k ]]; then
    IS_MONO=true
    echo "Файл: '$INPUT' -> Режим монохромной печати (100% K / DeviceGray)"
else
    COLORSPACE=$(magick identify -format "%[colorspace]" "${INPUT[0]}" 2>/dev/null || true)
    HAS_PROFILE=$(magick identify -format "%[profile:icc]" "${INPUT[0]}" 2>/dev/null || true)
    echo "Файл: '$INPUT' (Пространство: ${COLORSPACE:-неизвестно}, Профиль: ${HAS_PROFILE:-нет})"

    if [ "$COLORSPACE" = "CMYK" ]; then
        if [ -n "$HAS_PROFILE" ]; then
            PROFILE_ARGS=(-profile "$CMYK_ICC")
        else
            PROFILE_ARGS=(-set profile "$CMYK_ICC")
        fi
    else
        if [ -n "$HAS_PROFILE" ]; then
            PROFILE_ARGS=(-profile "$CMYK_ICC")
        else
            PROFILE_ARGS=(-profile "$SRGB_ICC" -profile "$CMYK_ICC")
        fi
    fi
fi

TMP_TIFF=$(mktemp --suffix=.tif)
TMP_PDF=$(mktemp --suffix=.pdf)
trap 'rm -f "$TMP_TIFF" "$TMP_PDF"' EXIT

if [ "$IS_MONO" = true ]; then
    magick "${INPUT[0]}" \
        -background white \
        -alpha remove \
        -alpha off \
        "${RESIZE_ARGS[@]}" \
        -colorspace Gray \
        -units PixelsPerInch -density "$DPI" \
        -compress LZW \
        "$TMP_TIFF"
else
    magick "${INPUT[0]}" \
        -background white \
        -alpha remove \
        -alpha off \
        "${RESIZE_ARGS[@]}" \
        -intent Relative -black-point-compensation \
        "${PROFILE_ARGS[@]}" \
        -units PixelsPerInch -density "$DPI" \
        -compress LZW \
        "$TMP_TIFF"
fi

img2pdf "$TMP_TIFF" -o "$TMP_PDF"

gs -sDEVICE=pdfwrite \
   -dCompatibilityLevel=1.7 \
   -dColorConversionStrategy=/LeaveColorUnchanged \
   -dAutoFilterColorImages=false \
   -dColorImageFilter=/FlateEncode \
   -dNOPAUSE -dQUIET -dBATCH \
   -sOutputFile="$OUTPUT" \
   "$TMP_PDF"

if command -v pdfinfo >/dev/null 2>&1; then
    PDF_VER=$(pdfinfo "$OUTPUT" | awk '/PDF version:/ {print $3}')
    PAGE_CM=$(pdfinfo "$OUTPUT" | awk '/Page size:/ {printf "%.5f x %.5f см", $3*2.54/72, $5*2.54/72}')
    echo "Готово: $OUTPUT (PDF ${PDF_VER}, размер: ${PAGE_CM})"
else
    echo "Готово: $OUTPUT"
fi
