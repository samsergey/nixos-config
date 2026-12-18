#!/usr/bin/env bash
# Использование: ../preprint_all.sh [файл_с_ширинами]
# По умолчанию: widths.txt

set -u

WIDTHS_FILE="${1:-widths.txt}"
SCRIPT_DIR="/etc/profiles/per-user/sergey/bin/"
PREPRINT="$SCRIPT_DIR/preprint"

# LaTeX-расширения (в нижнем регистре; сравнение будет регистронезависимым)
EXTS=(jpg jpeg png svg)

if [[ ! -f "$WIDTHS_FILE" ]]; then
  echo "Файл с ширинами не найден: $WIDTHS_FILE" >&2
  exit 1
fi

if [[ ! -x "$PREPRINT" ]]; then
  echo "Скрипт не найден или не исполняем: $PREPRINT" >&2
  exit 1
fi

while IFS= read -r line || [[ -n "$line" ]]; do
  # Пропускаем пустые строки и комментарии
  [[ -z "${line//[[:space:]]/}" ]] && continue
  [[ "$line" =~ ^[[:space:]]*# ]] && continue

  # Первое поле — имя, второе — ширина
  name="$(awk '{print $1}' <<< "$line")"
  width="$(awk '{print $2}' <<< "$line")"

  if [[ -z "$name" || -z "$width" ]]; then
    echo "Пропуск строки (не хватает полей): $line" >&2
    continue
  fi

  # Убираем расширение из имени, если оно есть
  base="${name%.*}"

  found=""
  for ext in "${EXTS[@]}"; do
    # Регистронезависимый поиск: ищем файл с именем base.ext в текущей папке
    # Используем find с -iname (регистронезависимо)
    match="$(find . -maxdepth 1 -type f -iname "${base}.${ext}" -print -quit)"
    if [[ -n "$match" ]]; then
      found="${match#./}"   # убираем префикс ./
      break
    fi
  done

  if [[ -z "$found" ]]; then
    echo "Не найден файл для '$name' (искали ${base}.{${EXTS[*]}})" >&2
    continue
  fi

  echo "Обработка: $found  (ширина=$width)"
  "$PREPRINT" -w "$width" "$found"
done < "$WIDTHS_FILE"
