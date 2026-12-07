#!/bin/zsh
set -euo pipefail

# デカスタ eベルセルク無双第2章 10連撃Ver. ニューギン 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec-source.jpg=section1/pc/part2의 spec.png·graph.png, flow-source.jpg=part3/flow.png)은 투명 영역을
# 어두운 배경에 합성하고 2배 확대해 보존한다. *-ko.png(폭 1200px)만 새로 만든다. 좌표·size는 1배 px(K=2).
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=2
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/berserk2-10rengeki"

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

NAVY="[0.0,0.1,0.45,1]"
BLACK="[0.05,0.04,0.05,1]"
RED="[0.45,0.0,0.02,1]"
PINK="[0.45,0.0,0.25,1]"
GREEN="[0.0,0.25,0.08,1]"
GOLD="[0.32,0.22,0.0,1]"

# ── 스펙 ──
cap 24 20 410 90 32 "대당첨 확률 (통상시)" "l1" "$RED"
cap 24 138 410 92 30 "대당첨 확률 (방마 RUSH 중)" "l2" "$RED"
cap 24 257 410 92 32 "방마 RUSH 돌입률" "l3" "$RED"
cap 22 376 412 68 32 "방마 RUSH 계속률" "l4" "$RED"
cap 22 466 412 66 32 "RUSH 횟수" "l5" "$RED"
cap 22 556 412 66 32 "라운드 / 카운트" "l6" "$RED"
cap 22 644 412 66 32 "상구수" "l7" "$RED"
cap 600 468 260 64 44 "100회" "v5" "$BLACK"
cap 28 764 280 36 22 "특도1 (통상시)" "h1" "$NAVY"
cap 356 764 280 36 22 "특도2 (방마 RUSH 중)" "h2" "$PINK"
cap 686 764 282 36 22 "OVER KILL 기대 출옥" "h3" "$GOLD"
cap 186 816 76 40 15 "1,500개\n+RUSH" "c0" "$BLACK"
cap 36 898 100 66 20 "300개\n통상" "c1" "$NAVY"
cap 184 898 112 66 20 "300개+\nRUSH" "c2" "$RED"
cap 372 898 118 70 20 "410개+\nRUSH" "c3" "$RED"
cap 500 896 150 78 18 "1,500개+\nRUSH or\nOVER KILL" "c4" "$GOLD"
cap 676 898 90 26 17 "8,460개" "c5" "$GREEN"
cap 708 998 104 28 20 "9,550개" "c6" "$RED"
cap 842 886 142 72 22 "9,550개\n초과" "c7" "$PINK"
cap 440 1140 568 26 12 "※출옥은 지급 기준  ※액정 표시를 따르지 않으면 본래 성능으로 즐길 수 없을 수 있음" "주" "$BLACK"
render spec-source.jpg spec-ko.png

# ── 게임 플로우 ──
cap 534 12 214 44 28 "통상시" "n" "$NAVY"
cap 540 308 100 30 19 "흑7 당첨" "k7" "$BLACK"
cap 874 304 100 32 19 "백7 당첨" "w7" "$BLACK"
cap 58 398 282 62 27 "인과율 BONUS" "b1" "$GREEN"
cap 386 398 278 62 27 "패왕강림 BONUS" "b2" "$PINK"
cap 714 398 270 62 27 "천계 BONUS" "b3" "$NAVY"
cap 100 698 214 132 30 "300개\n+RUSH\nor 통상" "p1" "$GREEN"
cap 420 698 198 100 30 "300개\n+RUSH" "p2" "$PINK"
cap 750 698 198 100 30 "1,500개\n+RUSH" "p3" "$GOLD"
cap 156 896 90 28 18 "연출 성공" "ok" "$RED"
cap 400 970 250 62 30 "방마 RUSH" "r" "$RED"
cap 472 1038 212 46 20 "진전생 BONUS" "s1" "$RED"
cap 734 1038 214 46 20 "철괴 BONUS" "s2" "$BLACK"
cap 512 1328 140 46 28 "1,500개" "q1" "$RED"
cap 786 1330 106 44 28 "410개" "q2" "$RED"
cap 456 1388 232 66 21 "당첨의 일부에서\nOVER KILL 발생!?" "q3" "$RED"
cap 150 1364 90 28 19 "계속률" "t1" "$RED"
cap 272 1362 122 28 18 "RUSH 횟수" "t2" "$PINK"
cap 372 1414 32 36 20 "회" "t3" "$PINK"
cap 162 1942 308 72 32 "×9개 획득 확정" "v9" "$GOLD"
cap 534 1870 272 54 21 "OVER KILL 기대 출옥" "ev" "$BLACK"
cap 440 2150 596 24 12 "※출옥은 지급 기준  ※액정 표시를 따르지 않으면 본래 성능으로 즐길 수 없을 수 있음" "주" "$BLACK"
render flow-source.jpg flow-ko.png

for translated in spec-ko.png flow-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
