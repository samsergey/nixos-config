#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREPRINT_SCRIPT="${SCRIPT_DIR}/preprint.sh"

BASE_DIR="${2:-.}"
REF_PDF_DIR="${BASE_DIR%/}/pdf"
CONV_PDF_DIR="${BASE_DIR%/}/pdf-conv"

if [ $# -lt 1 ]; then
    echo "Использование: batch_preprint <путь_к_новому_профилю.icc> [папка_с_изображениями]"
    echo "Пример 1 (запуск из папки с оригиналами): batch_preprint .../icc/FOGRA47L_uncoated.icc"
    echo "Пример 2 (указание папки явно):           batch_preprint .../icc/FOGRA47L_uncoated.icc ./figures"
    exit 1
fi

NEW_ICC="$(realpath "$1")"

if [ ! -f "$NEW_ICC" ]; then
    echo "Ошибка: файл профиля '$NEW_ICC' не найден." >&2
    exit 1
fi

if [ ! -x "$PREPRINT_SCRIPT" ]; then
    echo "Ошибка: не найден исполняемый файл модуля '$PREPRINT_SCRIPT'." >&2
    exit 1
fi

if [ ! -d "$REF_PDF_DIR" ]; then
    echo "Ошибка: не найдена поддиректория с эталонными PDF '$REF_PDF_DIR'." >&2
    exit 1
fi

mkdir -p "$CONV_PDF_DIR"

echo "Новый профиль: $(basename "$NEW_ICC")"
echo "Оригиналы:     $(realpath "$BASE_DIR")"
echo "Эталоны PDF:   $REF_PDF_DIR"
echo "Результат:     $CONV_PDF_DIR"
echo "---------------------------------------------------"

# Передаем новый профиль и целевую папку ./pdf-conv через переменные окружения
export TARGET_CMYK_ICC="$NEW_ICC"
export OUT_PDF_DIR="$CONV_PDF_DIR"

COUNT=0
MONO_COUNT=0
SKIPPED=0

shopt -s nullglob
for SRC in "$BASE_DIR"/*; do
    [ -f "$SRC" ] || continue

    BASENAME=$(basename "$SRC")
    EXT="${BASENAME##*.}"

    case "${EXT,,}" in
        svg|tif|tiff|png|jpg|jpeg)
            ;;
        *)
            continue
            ;;
    esac

    FILENAME="${BASENAME%.*}"
    REF_PDF="${REF_PDF_DIR}/${FILENAME}.pdf"
    OUT_PDF="${CONV_PDF_DIR}/${FILENAME}.pdf"

    if [ ! -f "$REF_PDF" ]; then
        echo "[ПРОПУСК] Для '$BASENAME' не найден эталон '${FILENAME}.pdf' в $REF_PDF_DIR"
        ((SKIPPED++)) || true
        continue
    fi

    if [ -f "$OUT_PDF" ]; then
        echo "[ВНИМАНИЕ] Файл '$OUT_PDF' уже создан ранее (дубликат имени среди оригиналов)!" >&2
    fi

    if [[ "${FILENAME,,}" == *_100k ]]; then
        echo "[100% K] Копируем без пересчета профиля: ${FILENAME}.pdf"
        cp "$REF_PDF" "$OUT_PDF"
        ((MONO_COUNT++)) || true
        continue
    fi

    WIDTH_PX=$(pdfimages -list "$REF_PDF" 2>/dev/null | awk '$3 == "image" {print $4; exit}')

    if ! [[ "$WIDTH_PX" =~ ^[1-9][0-9]*$ ]]; then
        WIDTH_PX=$(pdfinfo "$REF_PDF" | awk '/Page size:/ {printf "%.0f", ($3 / 72) * 300}')
    fi

    echo "Обработка: $BASENAME -> точная ширина ${WIDTH_PX} px..."

    # preprint.sh сам положит готовый PDF напрямую в OUT_PDF_DIR (./pdf-conv)
    "$PREPRINT_SCRIPT" -p "$WIDTH_PX" "$SRC"
    ((COUNT++)) || true
done
shopt -u nullglob

echo "---------------------------------------------------"
echo "Готово!"
echo "  Пересчитано в новый профиль: $COUNT"
echo "  Скопировано монохромных (100% K): $MONO_COUNT"
echo "  Пропущено (нет в ./pdf): $SKIPPED"
