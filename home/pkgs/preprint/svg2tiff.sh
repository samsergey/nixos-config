#!/usr/bin/env bash
set -euo pipefail

# Проверка аргументов
if [ $# -lt 2 ]; then
    echo "Использование: svg2tiff <ширина_в_см> <файл.svg>"
    echo "Пример: svg2tiff 15.5 maket.svg"
    exit 1
fi

WIDTH_CM="$1"
INPUT="$2"
DPI=300

# Проверка существования файла
if [ ! -f "$INPUT" ]; then
    echo "Ошибка: файл '$INPUT' не найден."
    exit 1
fi

# Проверка корректности ширины (положительное число)
if ! awk "BEGIN {exit !($WIDTH_CM > 0)}" 2>/dev/null; then
    echo "Ошибка: ширина должна быть положительным числом (например, 10 или 12.5)."
    exit 1
fi

# Переводим сантиметры в пиксели при 300 DPI
WIDTH_PX=$(awk "BEGIN {printf \"%.0f\", ($WIDTH_CM / 2.54) * $DPI}")

# Формируем имя выходного файла рядом с исходным
DIR=$(dirname "$INPUT")
BASENAME=$(basename "$INPUT")
FILENAME="${BASENAME%.*}"
OUTPUT="${DIR}/${FILENAME}.tif"

# Создаем безопасный временный файл для промежуточного PNG и гарантируем его удаление
TMP_PNG=$(mktemp --suffix=.png)
trap 'rm -f "$TMP_PNG"' EXIT

echo "Рендеринг '$INPUT' (${WIDTH_CM} см -> ${WIDTH_PX} px при ${DPI} DPI)..."

# 1. Экспорт из SVG в PNG через Inkscape с белым непрозрачным фоном
inkscape "$INPUT" \
    --export-type=png \
    --export-filename="$TMP_PNG" \
    --export-width="$WIDTH_PX" \
    --export-background=white \
    --export-background-opacity=1

# 2. Конвертация PNG в сжатый TIFF с прописыванием 300 DPI через ImageMagick
magick "$TMP_PNG" \
    -background white \
    -alpha remove \
    -alpha off \
    -units PixelsPerInch \
    -density "$DPI" \
    -compress LZW \
    "$OUTPUT"

echo "Готово: $OUTPUT"
