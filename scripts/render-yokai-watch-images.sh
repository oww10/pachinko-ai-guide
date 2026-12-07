#!/bin/zsh
set -euo pipefail

# eフィーバー妖怪ウォッチ 안내 이미지 한국어 번역 스크립트.
# 원본은 パチマガスロマガFREE 기사에 실린 이미지(flow-source.jpg는 2배 확대)를
# 보존하고 *-ko.png만 새로 만든다. 좌표·size는 K를 곱하기 전 px.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=2
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/media/yokai-watch"

if [[ ! -x "$PHOTOCRAFT_BIN" ]]; then
  echo "PhotoCraft CLI not found: $PHOTOCRAFT_BIN" >&2
  exit 1
fi

k() { printf '%.0f' $(( $1 * K )) }

# cap x y w h size text name [fill] → 패널 + 가운데 정렬 문구(\n이 있으면 여러 줄)
cap() {
  local x=$(k $1) y=$(k $2) w=$(k $3) h=$(k $4) size=$(k $5) text="$6" name="$7" fill="${8:-[0.02,0.12,0.28,1]}"
  cmds+=(--cmd shape.create --params "{\"kind\":\"roundedRect\",\"rect\":[$x,$y,$w,$h],\"radii\":6,\"fill\":$fill,\"stroke\":{\"width\":2,\"color\":\"#ffd84a\",\"opacity\":100,\"align\":\"inside\"},\"name\":\"$name 패널\"}")
  if [[ "$text" == *'\n'* ]]; then
    local pad=$(( size / 4 ))
    cmds+=(--cmd type.create --params "{\"box\":[$(( x + pad )),$(( y + pad )),$(( w - 2 * pad )),$(( h - 2 * pad ))],\"text\":\"$text\",\"font\":\"NanumGothic\",\"size\":$size,\"color\":\"#ffffff\",\"align\":\"center\",\"name\":\"$name\"}")
  else
    local cx=$(( x + w / 2 )) base=$(( y + h / 2 + size * 35 / 100 ))
    cmds+=(--cmd type.create --params "{\"x\":$cx,\"y\":$base,\"text\":\"$text\",\"font\":\"NanumGothic\",\"size\":$size,\"color\":\"#ffffff\",\"align\":\"center\",\"name\":\"$name\"}")
  fi
}

render() {
  "$PHOTOCRAFT_BIN" run "$ASSET_DIR/$1" "${cmds[@]}" --out "$ASSET_DIR/$2" --format png >/dev/null 2>&1
  cmds=()
}

cmds=()

BLUE="[0.0,0.12,0.5,1]"
RED="[0.6,0.0,0.04,1]"
PINK="[0.55,0.0,0.25,1]"
PURPLE="[0.3,0.0,0.45,1]"
BLACK="[0.05,0.04,0.06,1]"

# ── 게임 플로우 (640×820) ──
cap 222 30 380 78 38 "초간단 게임 플로우" "제목" "$BLACK"
cap 286 138 262 40 26 "통상시" "n0" "$BLUE"
cap 222 188 388 112 24 "· 시동구(위스퍼 아래)에\n구슬이 들어가면 추첨\n· 약 1/319 대당첨을 노려라!" "n1" "$BLUE"
cap 44 328 204 32 18 "대당첨 (RUSH 돌입)" "a1" "$RED"
cap 370 328 222 32 18 "대당첨 (RUSH 미돌입)" "a2" "$PURPLE"
cap 224 422 290 118 21 "· 출옥을 늘리는 모드!\n· 최종 결전에서\n스베테·우바우네에게\n질 때까지 계속!" "r1" "$PINK"
cap 126 570 116 28 18 "배틀 패배" "a3" "$BLUE"
cap 348 570 70 28 18 "대당첨" "a4" "$RED"
cap 286 616 262 40 26 "코마 챌린지" "k0" "$PURPLE"
cap 222 664 388 116 22 "· 100회전 안에 대당첨되면\nRUSH로!\n· 초당첨에서 RUSH에\n못 들어가도 돌입!" "k1" "$PURPLE"
render flow-source.jpg flow-ko.png


for translated in flow-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
