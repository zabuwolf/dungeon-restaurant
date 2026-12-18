#!/bin/sh
# Bot chơi thử 3 ván và đo độ khó phó bản, mỗi phần một tiến trình. Dùng: CongCu/choi_thu.sh [thư mục log]
cd "$(dirname "$0")/.." || exit 1
GD="${GODOT:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
L="${1:-$(mktemp -d)}"; mkdir -p "$L"; P=""
for h in 0 1 2 can; do
  "$GD" --headless --path . -- --bot=sim --hat=$h > "$L/$h.log" 2>&1 & P="$P $!"
done
R=0; for p in $P; do wait "$p" || R=1; done
for h in 0 1 2 can; do
  echo "=== $h"; cat "$L/$h.log"
  grep -q 'BOT_XONG loi=0' "$L/$h.log" && ! grep -q 'SCRIPT ERROR' "$L/$h.log" || R=1
done
exit $R
