#!/bin/sh
# Kiểm tra cú pháp mọi script, in lỗi nếu có. Dùng: CongCu/kiem_tra.sh
cd "$(dirname "$0")/.." || exit 1
GD="${GODOT:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
"$GD" --headless --path . -- --bot=check 2>&1 | grep -E 'ERROR|LOI|at: GDScript' && exit 1
echo "Mọi script đều ổn."
