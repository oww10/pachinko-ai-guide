#!/bin/zsh
set -euo pipefail

# デカスタeGODZILLA7 超震撼ver. ニューギン 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(flow-source.jpg=img/flow/pc/01.png, spec-source.jpg=img/spec/pc/01.png, rush-source.jpg=img/spec/pc/02.png)은
# 투명 영역을 어두운 배경에 합성하고 2배 확대해 보존한다. *-ko.png(폭 1200px)만 새로 만든다. 좌표·size는 1배 px(K=2).
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=2
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/godzilla7-dekasuta"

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

NAVY="[0.0,0.08,0.4,1]"
BLACK="[0.05,0.04,0.06,1]"
RED="[0.5,0.0,0.03,1]"
GREEN="[0.0,0.28,0.1,1]"
PURPLE="[0.3,0.0,0.4,1]"
GOLD="[0.28,0.16,0.0,1]"

# ── 게임 플로우 ──
cap 56 48 136 24 17 "통상" "n" "$NAVY"
cap 34 80 184 54 14 "진감 저지먼트 발생\n약 1/58.99" "n1" "$NAVY"
cap 62 214 130 20 12 "드럼 모드" "n2" "$BLACK"
cap 34 280 188 38 12 "고질라 출현 고지 모드" "n3" "$BLACK"
cap 62 376 130 20 12 "도안 모드" "n4" "$BLACK"
cap 260 44 132 24 14 "진감 저지먼트" "j" "$GREEN"
cap 222 44 36 24 8 "역물\n챌린지" "j0" "$GOLD"
cap 234 142 164 62 14 "챌린지 성공 후\n약 1/9.9로\nBONUS!?" "j1" "$RED"
cap 232 218 168 22 12 "저지먼트 후 변동" "j2" "$GREEN"
cap 240 342 152 20 11 "도안·드럼 모드" "j3" "$BLACK"
cap 232 456 168 20 11 "고질라 출현 고지 모드" "j4" "$BLACK"
cap 46 414 134 24 17 "G-CHARGE" "c" "$GOLD"
cap 270 522 262 52 15 "일부는 1,500개+USJ로!" "c1" "$RED"
cap 492 24 136 22 14 "통상시 BONUS" "b0" "$RED"
cap 630 16 78 40 9 "도안 당첨 후\n반드시\n우타!" "b00" "$RED"
cap 506 50 120 22 14 "7 당첨" "b1" "$PURPLE"
cap 478 146 178 26 15 "1,500개+USJ 획득!" "b2" "$GOLD"
cap 510 180 112 24 14 "당첨" "b3" "$PURPLE"
cap 474 288 188 50 11 "1,500개 or 1,500개+USJ\n1,500개만 획득하면\nST or 시단으로!" "b4" "$PURPLE"
cap 468 356 196 24 10 "얼티밋 슈퍼 저지먼트(USJ)" "u0" "$GOLD"
cap 478 464 178 44 11 "통상시 대당첨에서 발생하면\n초진감 저지먼트 획득!" "u1" "$BLACK"
cap 930 80 250 24 10 "3가지 모드 중 선택 가능" "r0" "$RED"
cap 948 134 52 16 10 "고질라" "r1" "$BLACK"
cap 1024 134 58 16 10 "3식 기룡" "r2" "$BLACK"
cap 1106 134 52 16 10 "모스라" "r3" "$BLACK"
cap 1056 162 116 38 13 "ST 계속률" "r4" "$RED"
cap 920 262 224 28 17 "초진감 저지먼트" "s" "$BLACK"
cap 920 296 224 46 11 "성공하면 얼티밋 챠지 돌입!\n실패해도 1,500개 획득!!" "s1" "$BLACK"
cap 756 364 406 36 18 "얼티밋 챠지 (출옥 가변 보너스)" "uc" "$RED"
cap 758 402 400 60 26 "기대치 4,500개의 초진감급 보너스!!" "uc1" "$GOLD"
cap 736 514 94 18 9 "G 열선 보너스" "m1" "$BLACK"
cap 842 514 100 18 9 "G 저지 보너스" "m2" "$BLACK"
cap 952 514 100 18 9 "G 고지 보너스" "m3" "$BLACK"
cap 1062 514 102 18 9 "G 크래시 보너스" "m4" "$BLACK"
cap 768 530 380 38 22 "1,500~7,500개 획득" "uc2" "$RED"
cap 0 574 1230 43 10 "※화면은 개발 중인 것일 수 있음  ※출옥은 지급 기준  ※대당첨은 V입상 시에 한함" "주" "$BLACK"
render flow-source.jpg flow-ko.png

# ── 스펙(통상) ──
cap 306 32 220 50 15 "진감 저지먼트 출현율\n(역물 챌린지)" "l1" "$NAVY"
cap 306 104 220 44 16 "저지먼트 성공률" "l2" "$NAVY"
cap 306 176 220 48 14 "저지먼트 성공 시\n당첨 확률" "l3" "$NAVY"
cap 306 258 220 44 15 "당첨 시 LT 돌입률" "l4" "$RED"
cap 306 342 220 44 16 "G-CHARGE 확률" "l5" "$GOLD"
cap 306 416 220 44 14 "G-CHARGE 획득 개수" "l6" "$GOLD"
cap 812 6 354 66 30 "라운드 배분" "t" "$PURPLE"
cap 874 88 212 46 20 "당첨 시" "t1" "$PURPLE"
cap 804 156 134 72 15 "1,500개+\n시단 120회" "p1" "$NAVY"
cap 1010 250 152 52 15 "3,000~9,000개\n+ST ※3" "p2" "$RED"
cap 816 336 118 62 15 "1,500개\n+ST" "p3" "$GOLD"
cap 0 506 1184 45 9 "※1 대당첨 확률 1/229.95(저지먼트 경유 대당첨과 G-CHARGE 합산)  ※2 약 76.5%+시단 되찾기 약 26% 합산\n※3 9,000개=초당첨 1,500개+UC 최대 7,500개  ※출옥은 지급 기준  ※대당첨은 V입상 시에 한함" "주" "$BLACK"
render spec-source.jpg spec-ko.png

# ── 스펙(RUSH) ──
cap 12 40 246 50 20 "UG-RUSH 횟수" "l1" "$RED"
cap 12 118 246 50 20 "ST 중 확률" "l2" "$RED"
cap 12 190 246 52 16 "UC 중 확률\n(얼티밋 챠지)" "l3" "$RED"
cap 12 266 246 50 20 "ST 계속률" "l4" "$RED"
cap 398 48 130 42 12 "(시단도 동일)" "n" "$BLACK"
cap 592 6 224 34 22 "UG-RUSH 중" "t1" "$RED"
cap 934 6 230 34 22 "UC 기대 출옥" "t2" "$RED"
cap 580 150 116 48 20 "1,500개+ST" "p1" "$RED"
cap 720 136 128 62 16 "얼티밋\n챠지 돌입" "p2" "$PURPLE"
cap 936 66 82 22 13 "1,500개" "q1" "$NAVY"
cap 1058 66 78 22 13 "7,500개" "q2" "$RED"
cap 910 144 94 22 13 "3,000개" "q3" "$PURPLE"
cap 1092 144 94 22 13 "6,000개" "q4" "$GOLD"
cap 994 228 94 22 13 "4,500개" "q5" "$GREEN"
cap 0 340 760 49 9 "※1 전동튤립 롱 개방 확률  ※2 시단 중 롱 개방 확률은 1/399.61, 시단 120회 되찾기 약 26%\n※7,500개는 1,500개×5회(6,000·4,500·3,000개도 1,500개 단위)  ※출옥은 지급 기준  ※대당첨은 V입상 시에 한함" "주" "$BLACK"
render rush-source.jpg rush-ko.png

for translated in spec-ko.png flow-ko.png rush-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
