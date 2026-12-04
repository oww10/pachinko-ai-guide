#!/bin/zsh
set -euo pipefail

# P009 RE:CYBORG ACCELERATOR EDITION 99ver. ニューギン 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec-source.png=images/specn3-k/spec.png의 (0,0,1900,1890) 영역, 투명 영역은 어두운 배경 합성)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 px 기준(K=1). size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/009-recyborg-ae-99"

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

# ── 스펙 ──
cap 77 76 342 70 34 "형식명" "형식명 라벨" "[0.6,0.0,0.35,1]"
cap 427 76 1377 70 38 "P009 RE:CYBORG N3-K" "형식명 값" "[0.1,0.1,0.12,1]"
cap 77 152 342 69 34 "대당첨 확률" "대당첨 확률 라벨" "[0.6,0.0,0.35,1]"
cap 427 152 1377 69 38 "1/99.90" "대당첨 확률 값" "[0.1,0.1,0.12,1]"
cap 77 227 342 70 34 "고확률" "고확률 라벨" "[0.6,0.0,0.35,1]"
cap 427 227 1377 70 38 "1/47.45" "고확률 값" "[0.1,0.1,0.12,1]"
cap 77 303 342 69 34 "RUSH 돌입률" "RUSH 돌입률 라벨" "[0.6,0.0,0.35,1]"
cap 427 303 1377 69 38 "약 53% (시단 되찾기 포함)" "RUSH 돌입률 값" "[0.1,0.1,0.12,1]"
cap 77 378 342 70 34 "RUSH 계속률" "RUSH 계속률 라벨" "[0.6,0.0,0.35,1]"
cap 427 378 1377 70 38 "약 78% (ST70회)" "RUSH 계속률 값" "[0.1,0.1,0.12,1]"
cap 77 454 342 69 34 "라운드 / 카운트" "라운드 / 카운트 라벨" "[0.6,0.0,0.35,1]"
cap 427 454 1377 69 38 "10R~2R (9종) / 10C" "라운드 / 카운트 값" "[0.1,0.1,0.12,1]"
cap 77 529 342 145 34 "상구 수" "상구 수 라벨" "[0.6,0.0,0.35,1]"
cap 427 529 1377 145 34 "중시동구·우시동구·좌하중·좌하내·우중(보통도안 작동구) 1개\n좌하외 5개, 대입상구 10개" "상구 수 값" "[0.1,0.1,0.12,1]"
cap 77 680 342 69 34 "전지원 횟수" "전지원 횟수 라벨" "[0.6,0.0,0.35,1]"
cap 427 680 1377 69 38 "70회" "전지원 횟수 값" "[0.1,0.1,0.12,1]"
cap 77 755 342 144 34 "특상 출옥" "특상 출옥 라벨" "[0.6,0.0,0.35,1]"
cap 427 755 1377 144 36 "약 1,000 / 900 / 800 / 700 / 600\n/ 500 / 400 / 300 / 200개" "특상 출옥 값" "[0.1,0.1,0.12,1]"
cap 790 983 310 86 46 "대당첨 내역" "내역" "[0.7,0.3,0.0,1]"
cap 446 1139 138 54 38 "특도1" "특도1" "[0.08,0.08,0.1,1]"
cap 352 1203 161 117 34 "2R통상\n10%" "2R" "[0.0,0.35,0.15,1]"
cap 606 1203 155 117 34 "7R확변\n0.5%" "7R" "[0.08,0.08,0.1,1]"
cap 477 1544 197 123 42 "3R통상\n89.5%" "3R통상" "[0.0,0.35,0.6,1]"
cap 1139 1141 147 54 38 "특도2" "특도2" "[0.08,0.08,0.1,1]"
cap 1244 1323 175 121 32 "10R확변\n25%" "10R" "[0.55,0.02,0.04,1]"
cap 1457 1201 151 114 28 "9R확변\n3%" "9R" "[0.08,0.08,0.1,1]"
cap 1620 1201 151 114 28 "8R확변\n3%" "8R" "[0.08,0.08,0.1,1]"
cap 1626 1338 148 110 28 "7R확변\n5%" "7R2" "[0.08,0.08,0.1,1]"
cap 1623 1475 151 109 28 "6R확변\n4%" "6R" "[0.08,0.08,0.1,1]"
cap 1623 1606 151 109 28 "5R확변\n5%" "5R" "[0.08,0.08,0.1,1]"
cap 1457 1716 151 109 28 "4R확변\n5%" "4R" "[0.08,0.08,0.1,1]"
cap 1001 1442 152 118 34 "3R확변\n50%" "3R" "[0.6,0.05,0.3,1]"
render spec-source.png spec-ko.png

for translated in spec-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
