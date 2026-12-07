#!/bin/zsh
set -euo pipefail

# e 無職転生 ～異世界行ったら本気だす～ 공식 특설 사이트(e-mushokutensei.jp) 이미지 한국어 번역 스크립트.
# 원본(flow-source.jpg=gameflow_image_pc.webp, spec-source.jpg=spec_contents_pc.png)은 투명 영역을 어두운 배경에
# 합성하고 2배 확대해 보존한다. *-ko.png(폭 1200px)만 새로 만든다. 좌표·size는 1배 px(K=2).
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=2
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/mushoku-tensei"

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
BROWN="[0.3,0.12,0.0,1]"
PURPLE="[0.3,0.0,0.4,1]"

# ── 게임 플로우 ──
cap 42 4 276 48 28 "통상" "n" "$NAVY"
cap 56 82 142 36 11 "부에나 마을·\n성채도시 로아" "n1" "$BLACK"
cap 222 82 136 36 11 "마대륙·\n밀리시온" "n2" "$BLACK"
cap 404 84 114 26 13 "진창" "n3" "$BLACK"
cap 568 84 132 26 12 "라노아 마법대학" "n4" "$BLACK"
cap 100 224 512 34 21 "서로 다른 4개 스테이지에 4개의 이야기" "n5" "$NAVY"
cap 892 86 86 76 21 "마력\n챠지" "c" "$RED"
cap 886 214 268 34 19 "마력 해방이면 직행 RUSH!?" "c1" "$NAVY"
cap 42 316 276 46 26 "이세계 BONUS" "b" "$RED"
cap 336 422 154 34 19 "RUSH 돌입률" "b1" "$RED"
cap 542 458 140 34 13 "진심 저지\n연타 성공 시 RUSH" "b2" "$BROWN"
cap 700 522 150 40 17 "신체 챌린지" "b3" "$NAVY"
cap 148 634 282 42 24 "무직전생 RUSH" "r" "$BROWN"
cap 486 624 80 30 17 "ST" "r1" "$NAVY"
cap 624 624 90 30 17 "계속률" "r2" "$NAVY"
cap 44 702 214 46 18 "결전 마석다두룡\n(마나타이트 히드라)" "h" "$BROWN"
cap 106 1060 340 34 21 "배틀 특화 메인 모드" "h1" "$BROWN"
cap 942 1016 220 58 17 "4개 모드는\n언제든 변경 가능" "h2" "$NAVY"
cap 488 1098 220 46 24 "히로인 RUSH" "hr" "$BROWN"
cap 180 1236 100 24 13 "위화감 고지" "k1" "$NAVY"
cap 490 1236 96 24 13 "연타 고지" "k2" "$BROWN"
cap 808 1236 90 24 13 "일발 고지" "k3" "$RED"
cap 378 1348 410 34 21 "히로인 특화 스페셜 모드" "k4" "$PURPLE"
render flow-source.jpg flow-ko.png

# ── 스펙 ──
cap 90 72 182 28 18 "당첨 확률" "l1" "$NAVY"
cap 88 176 186 40 12 "※마력 챠지 포함\n대당첨 확률 약 1/348.6" "l1n" "$NAVY"
cap 430 72 182 28 18 "RUSH 돌입률" "l2" "$NAVY"
cap 782 72 188 28 16 "상구·카운트 수" "l3" "$NAVY"
cap 78 324 208 30 17 "RUSH 중 확률" "l4" "$NAVY"
cap 432 324 178 30 18 "RUSH 회전" "l5" "$NAVY"
cap 786 324 180 30 18 "RUSH 계속률" "l6" "$NAVY"
cap 96 578 170 30 18 "대당첨 출옥" "l7" "$NAVY"
cap 446 538 150 40 24 "특도1" "t1" "$BLACK"
cap 806 538 150 40 24 "특도2" "t2" "$BLACK"
cap 530 688 156 34 14 "+무직전생 RUSH" "p" "$BROWN"
render spec-source.jpg spec-ko.png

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
