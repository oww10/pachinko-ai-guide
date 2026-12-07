#!/bin/zsh
set -euo pipefail

# eタクトオーパス デスティニー ニューギン 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec-source.jpg=tact-spec.jpg를 폭 2000px로 축소, flow-source.jpg=tact-K1.jpg, rush-source.jpg=tact-K2-RUSH.jpg)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 px 기준, size는 px 그대로(72DPI).
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/taktop-destiny"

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
BLACK="[0.05,0.04,0.05,1]"
RED="[0.5,0.0,0.03,1]"
GREEN="[0.0,0.28,0.1,1]"
BROWN="[0.28,0.1,0.0,1]"
PURPLE="[0.3,0.0,0.4,1]"

# ── 스펙 ──
cap 800 66 410 74 44 "스펙 상세" "제목" "$RED"
cap 162 250 404 92 40 "당첨 확률" "l1" "$RED"
cap 162 384 404 90 38 "챠지 당첨 확률" "l2" "$RED"
cap 162 516 404 90 38 "RUSH 중 확률" "l3" "$RED"
cap 162 646 404 98 32 "LT 돌입률\n(당첨 시)" "l4" "$RED"
cap 162 780 404 92 38 "LT 계속률" "l5" "$RED"
cap 162 914 404 92 38 "ST 횟수" "l6" "$RED"
cap 580 312 400 30 20 "※합산 확률 약 1/348.59" "합산" "$BLACK"
cap 808 936 100 62 40 "회" "회" "$BLACK"
cap 1084 248 214 46 24 "통상시 (당첨 시)" "p1" "$BROWN"
cap 1130 352 176 66 24 "약 1,500개\n+" "p2" "$NAVY"
cap 1124 420 50 66 20 "통\n상" "p3" "$NAVY"
cap 1572 314 164 126 24 "약 1,500개\n+\n다음 DC\n+" "p4" "$RED"
cap 1084 660 214 48 24 "LT 중 / DC 중" "q0" "$BROWN"
cap 1582 664 166 32 20 "약 7,500개+LT" "q1" "$RED"
cap 1592 772 218 32 20 "약 6,300개+LT" "q2" "$RED"
cap 1650 884 164 32 20 "약 5,100개+LT" "q3" "$BROWN"
cap 1074 786 160 32 20 "약 1,500개+LT" "q4" "$GREEN"
cap 1104 920 160 32 20 "약 2,700개+LT" "q5" "$PURPLE"
cap 1484 920 160 32 20 "약 3,900개+LT" "q6" "$RED"
cap 44 1048 1090 68 14 "※1 1,500개+300개×4회 ※2 1,500개×2회+300개×3회 ※3 1,500개×3회+300개×2회 ※4 1,500개×4회+300개\n※7,500개는 1,500개×5회  ※합산 확률은 챠지와 당첨 확률의 합  ※LT 돌입률은 1,500개 당첨 기준\n※출옥은 지급 기준  ※대당첨은 V입상 시에 한함" "주" "$BLACK"
render spec-source.jpg spec-ko.png

# ── 게임 플로우 ──
cap 790 64 420 76 44 "게임 플로우" "제목" "$RED"
cap 86 498 84 280 44 "통\n상\n시" "n" "$BROWN"
cap 256 208 292 70 26 "환희의 노래 classic\nBONUS EXTRA" "b1" "$GREEN"
cap 296 278 214 26 18 "1,500개" "b1n" "$GREEN"
cap 536 206 78 260 18 "확정\nBONUS!\n\nRUSH\n+DC" "v1" "$RED"
cap 256 490 292 44 28 "개연 보너스" "b2" "$RED"
cap 312 536 218 26 18 "1,500개" "b2n" "$RED"
cap 536 496 78 260 18 "코제트\n운명\n출현으로\n\nRUSH\n+DC" "v2" "$RED"
cap 256 774 346 46 28 "챠지 당첨" "b3" "$NAVY"
cap 318 821 218 26 18 "300개" "b3n" "$NAVY"
cap 680 206 532 134 46 "DESTINY\nCHALLENGE (DC)" "dc" "$RED"
cap 906 778 134 72 42 "개의" "개" "$BROWN"
cap 700 858 486 72 34 "출옥을 획득하고 RUSH로!" "get" "$BROWN"
cap 1496 604 70 42 26 "회" "st" "$RED"
cap 1654 604 88 42 24 "계속률" "keep" "$RED"
cap 1326 672 180 34 21 "일격 고지" "a1" "$RED"
cap 1522 672 180 34 21 "보류 고지" "a2" "$NAVY"
cap 1320 854 188 34 21 "랭크업 고지" "a3" "$GREEN"
cap 1522 854 180 34 21 "2택 고지" "a4" "$PURPLE"
cap 1710 664 194 330 26 "대당첨 시\n저지먼트\n연출은\n4종류 중\n선택!" "sel" "$RED"
cap 62 1074 996 30 13 "※7,500개는 1,500개×5회  ※출옥은 지급 기준  ※대당첨은 V입상 시에 한함  ※액정 표시를 따르지 않으면 본래 성능이 아닐 수 있음" "주" "$BLACK"
render flow-source.jpg flow-ko.png

# ── RUSH 사양 ──
cap 790 64 420 76 44 "RUSH 사양" "제목" "$RED"
cap 124 212 1484 188 82 "운명을 바꾼다, 정한다." "표어" "$RED"
cap 200 432 340 50 28 "우타 대당첨 시" "h1" "$NAVY"
cap 716 444 504 54 30 "대당첨 후 특도2를 충전" "h2" "$NAVY"
cap 1262 402 664 140 40 "해당 변동 + 보류 4개로\n300개 or 1,500개 추첨!" "draw" "$RED"
cap 666 566 136 82 20 "반드시\n출옥 획득!" "must" "$RED"
cap 826 586 74 56 19 "해당\n보류" "c0" "$BLACK"
cap 922 590 64 28 17 "보류" "c1" "$BLACK"
cap 1016 590 64 28 17 "보류" "c2" "$BLACK"
cap 1110 590 64 28 17 "보류" "c3" "$BLACK"
cap 1204 590 64 28 17 "보류" "c4" "$BLACK"
cap 712 686 90 52 28 "예1" "e1" "$RED"
cap 712 778 90 52 28 "예2" "e2" "$RED"
cap 1302 682 108 78 22 "5,100개\n획득!" "g1" "$RED"
cap 1302 772 108 78 22 "7,500개\n획득!" "g2" "$RED"
cap 146 858 892 196 80 "최대 획득은" "max" "$RED"
cap 160 1060 734 42 13 "※7,500개는 1,500개×5회  ※출옥은 지급 기준\n※대당첨은 V입상 시에 한함" "주" "$BLACK"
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
