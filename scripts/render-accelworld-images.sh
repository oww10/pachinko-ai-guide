#!/bin/zsh
set -euo pipefail

# eアクセル・ワールド ニューギン 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec-source.jpg=AW_1.jpg, lt-source.jpg=AW_2.jpg, flow-source.jpg=AW_005.jpg, 2000×1126·72DPI)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 px 기준, size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/accelworld"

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

NAVY="[0.0,0.16,0.45,1]"
BLACK="[0.05,0.05,0.07,1]"
RED="[0.5,0.02,0.03,1]"
PURPLE="[0.35,0.0,0.45,1]"
GREEN="[0.0,0.28,0.12,1]"
BROWN="[0.28,0.12,0.0,1]"

# ── 스펙 (통상시~LT 챌린지) ──
cap 690 66 624 74 38 "스펙 상세 (통상시~LT 챌린지)" "제목" "$NAVY"
cap 90 334 465 88 36 "통상시 확률" "l1" "$NAVY"
cap 90 454 465 88 36 "우타 중 확률" "l2" "$NAVY"
cap 90 573 465 90 34 "BURST BATTLE 돌입률" "l3" "$NAVY"
cap 90 694 465 90 34 "BURST BATTLE 돌파율" "l4" "$NAVY"
cap 90 814 465 90 34 "BURST BATTLE 중 전락률" "l5" "$NAVY"
cap 568 338 360 84 52 "약 1/184.6" "v1" "$BLACK"
cap 568 456 360 84 52 "약 1/36.7" "v2" "$BLACK"
cap 568 697 360 84 52 "약 33% ※1" "v4" "$BLACK"
cap 568 817 360 84 52 "약 1/9.4" "v5" "$BLACK"
cap 1040 354 350 56 34 "통상시" "p1" "$NAVY"
cap 1520 354 372 58 32 "BURST BATTLE 중" "p2" "$RED"
cap 1258 444 202 84 24 "약 1,500개\n+LT" "c1" "$RED"
cap 990 510 178 78 26 "약 300개\n+통상" "c2" "$PURPLE"
cap 1186 734 218 78 26 "약 300개+\nLT 챌린지" "c3" "$GREEN"
cap 1594 680 232 88 30 "약 1,500개\n+LT" "c4" "$RED"
cap 78 922 1040 42 13 "※1 전락 후 잔여 보류+LAST ATTACK 되찾기 포함  ※300개=2R(280개), 1,500개=10R(1,400개)+기타 입상구 지급\n※출옥은 지급 기준  ※대당첨은 V입상 시에 한함" "주" "$BLACK"
render spec-source.jpg spec-ko.png

# ── 스펙 (LT) ──
cap 690 66 624 74 40 "스펙 상세 (LT)" "제목" "$NAVY"
cap 166 232 434 82 34 "우타 중 확률" "l1" "$PURPLE"
cap 986 232 438 82 34 "토털 LT 계속률" "l2" "$PURPLE"
cap 166 334 434 96 28 "LT 후반 파트 중\n전락 확률" "l3" "$PURPLE"
cap 986 344 220 86 34 "출옥" "l4" "$PURPLE"
cap 610 232 344 80 48 "약 1/36.7" "v1" "$BLACK"
cap 1432 232 344 80 48 "약 78% ※1" "v2" "$BLACK"
cap 610 346 344 80 48 "약 1/65.8" "v3" "$BLACK"
cap 1212 346 564 80 36 "약 1,500개 or 약 6,000개" "v4" "$BLACK"
cap 560 468 310 40 28 "LT 전반 파트" "h1" "$BLACK"
cap 1086 468 312 40 28 "LT 후반 파트" "h2" "$BLACK"
cap 1074 506 344 74 24 "Brain Burst 2039\nor 직결 모드" "h3" "$BROWN"
cap 594 770 228 76 24 "약 6,000개+\nOVER HEAVEN" "c1" "$RED"
cap 1280 620 226 72 22 "약 6,000개+\nOVER HEAVEN" "c2" "$RED"
cap 1130 808 234 76 24 "약 1,500개+\nOVER HEAVEN" "c3" "$RED"
cap 130 1006 950 44 12 "※1 전락 후 잔여 보류+LAST ATTACK 되찾기 포함  ※1,500개=10R(1,400개), 6,000개=10R(1,400개)×4회+기타 입상구 지급\n※출옥은 지급 기준  ※대당첨은 V입상 시에 한함" "주" "$BLACK"
render lt-source.jpg lt-ko.png

# ── 게임 플로우 ──
cap 700 54 640 88 52 "게임 플로우" "제목" "$NAVY"
cap 158 202 226 38 26 "통상시" "n0" "$NAVY"
cap 150 258 240 34 23 "7 당첨" "n1" "$NAVY"
cap 196 448 148 42 28 "약 1,500개" "b1" "$RED"
cap 190 510 192 34 21 "빨간 숫자 당첨" "n2" "$NAVY"
cap 100 520 88 74 15 "BURST\nBATTLE\n확정" "k1" "$RED"
cap 198 701 142 42 28 "약 300개" "b2" "$RED"
cap 168 760 214 34 21 "그 외 숫자 당첨" "n3" "$NAVY"
cap 84 794 122 70 15 "챌린지 성공 시\nBURST\nBATTLE" "k2" "$RED"
cap 200 954 142 42 28 "약 300개" "b3" "$RED"
cap 416 432 108 32 17 "우타 돌입률" "r70" "$BLACK"
cap 672 242 252 80 50 "LT 직행" "직행" "$BLACK"
cap 640 362 316 36 23 "전락식 BATTLE" "bt" "$RED"
cap 1036 362 86 32 19 "돌파율" "r33" "$BLACK"
cap 696 482 204 32 20 "승리 시 보상" "보상" "$RED"
cap 576 514 440 78 40 "약 1,500개 획득+LT 돌입" "획득" "$RED"
cap 604 846 390 90 30 "대전 상대를 격파하면\nOVER HEAVEN 돌입!" "격파" "$RED"
cap 1802 168 118 54 16 "토털\nLT 계속률" "r78" "$BLACK"
cap 1248 264 64 36 22 "전반" "전반" "$PURPLE"
cap 1290 338 226 74 19 "사양\n전동 서포트 횟수 변동" "s1" "$BLACK"
cap 1552 346 76 54 16 "우타 중\n확률" "s2" "$BLACK"
cap 1598 436 154 34 21 "대당첨 시" "h1" "$BLACK"
cap 1502 546 318 38 22 "OVER HEAVEN 지속" "keep" "$BROWN"
cap 1248 672 64 36 22 "후반" "후반" "$PURPLE"
cap 1662 668 176 46 27 "직결 모드" "직결" "$BROWN"
cap 1290 744 226 72 21 "사양\n전락식" "s3" "$BLACK"
cap 1552 752 76 54 16 "우타 중\n확률" "s4" "$BLACK"
cap 1594 840 160 34 21 "대당첨 시" "h2" "$BLACK"
cap 1482 946 382 44 26 "OVER HEAVEN으로 복귀!" "back" "$BROWN"
cap 108 1044 1112 44 13 "※1 전락 후 잔여 보류+LAST ATTACK 되찾기 포함  ※300개=2R(280개), 1,500개=10R(1,400개), 6,000개=10R×4회 (기타 입상구 지급 포함)\n※출옥은 지급 기준  ※대당첨은 V입상 시에 한함" "주" "$BLACK"
render flow-source.jpg flow-ko.png

for translated in spec-ko.png lt-ko.png flow-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
