#!/bin/bash
# Получаем ширину основного экрана
WIDTH=$(xrandr | grep ' connected' | grep -oP '\d+x\d+' | head -1 | cut -d'x' -f1)

# Вычисляем половину (округляем)
HALF_WIDTH=$((WIDTH / 2))

# Выводим JSON для i3blocks
cat <<EOF
{
  full_text: "My Title",
  min_width: $HALF_WIDTH,
  align: "center",
  color: "#ff8844"
  command = "xtitle";
  separator = false;
}
EOF
