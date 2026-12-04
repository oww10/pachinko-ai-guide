#!/bin/zsh
set -euo pipefail

# P009 RE:CYBORG ACCELERATOR EDITION ニューギン 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec-source.png=images/spec/spec.png의 (0,0,1900,1890) 영역, flow-source.png=images/flow/flow.png의 폭 1960px 영역, 투명 영역은 어두운 배경 합성)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 px 기준(K=1). size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/009-recyborg-ae"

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
cap 78 77 340 69 34 "형식명" "형식명 라벨" "[0.55,0.02,0.04,1]"
cap 426 77 1374 69 38 "P009 RE:CYBORG M4-K" "형식명 값" "[0.1,0.1,0.12,1]"
cap 78 152 340 69 34 "대당첨 확률" "대당첨 확률 라벨" "[0.55,0.02,0.04,1]"
cap 426 152 1374 69 38 "1/199.80" "대당첨 확률 값" "[0.1,0.1,0.12,1]"
cap 78 227 340 69 34 "고확률" "고확률 라벨" "[0.55,0.02,0.04,1]"
cap 426 227 1374 69 38 "1/43.74" "고확률 값" "[0.1,0.1,0.12,1]"
cap 78 302 340 69 34 "RUSH 돌입률" "RUSH 돌입률 라벨" "[0.55,0.02,0.04,1]"
cap 426 302 1374 69 38 "약 41% (시단 되찾기 포함)" "RUSH 돌입률 값" "[0.1,0.1,0.12,1]"
cap 78 377 340 69 34 "RUSH 계속률" "RUSH 계속률 라벨" "[0.55,0.02,0.04,1]"
cap 426 377 1374 69 38 "약 90% (ST100회)" "RUSH 계속률 값" "[0.1,0.1,0.12,1]"
cap 78 452 340 70 34 "라운드 / 카운트" "라운드 / 카운트 라벨" "[0.55,0.02,0.04,1]"
cap 426 452 1374 70 38 "10R~2R (9종) / 10C" "라운드 / 카운트 값" "[0.1,0.1,0.12,1]"
cap 78 528 340 220 34 "상구 수" "상구 수 라벨" "[0.55,0.02,0.04,1]"
cap 426 528 1374 220 34 "중시동구·우시동구·좌하중·좌하내·우중(보통도안 작동구) 1개\n좌하외 5개, 대입상구 14개" "상구 수 값" "[0.1,0.1,0.12,1]"
cap 78 754 340 143 34 "특상 출옥" "특상 출옥 라벨" "[0.55,0.02,0.04,1]"
cap 426 754 1374 143 36 "약 1,400 / 1,260 / 1,120 / 980 / 840\n/ 700 / 560 / 420 / 280개" "특상 출옥 값" "[0.1,0.1,0.12,1]"
cap 660 992 560 72 48 "대당첨 내역" "내역" "[0.7,0.3,0.0,1]"
cap 522 1130 155 68 38 "특도1" "특도1" "[0.0,0.0,0.0,1]"
cap 185 1192 175 150 36 "7R확변\n0.5%" "7R" "[0.0,0.0,0.0,1]"
cap 392 1325 180 130 40 "2R통상\n25%" "2R" "[0.0,0.35,0.15,1]"
cap 592 1500 200 135 44 "3R통상\n74.5%" "3R통상" "[0.0,0.35,0.6,1]"
cap 1215 1135 145 62 38 "특도2" "특도2" "[0.0,0.0,0.0,1]"
cap 1410 1122 150 132 34 "9R확변\n1%" "9R" "[0.0,0.0,0.0,1]"
cap 1615 1122 150 132 34 "8R확변\n1%" "8R" "[0.0,0.0,0.0,1]"
cap 1625 1268 155 132 34 "7R확변\n7%" "7R2" "[0.0,0.0,0.0,1]"
cap 1630 1395 155 132 34 "6R확변\n7%" "6R" "[0.0,0.0,0.0,1]"
cap 1244 1242 170 125 32 "10R확변\n9%" "10R" "[0.55,0.02,0.04,1]"
cap 1078 1440 170 128 36 "3R확변\n50%" "3R" "[0.6,0.05,0.3,1]"
cap 1292 1612 170 130 34 "4R확변\n15%" "4R" "[0.5,0.02,0.25,1]"
cap 1440 1508 165 128 34 "5R확변\n10%" "5R" "[0.35,0.2,0.45,1]"
render spec-source.png spec-ko.png

# ── 게임 플로우 ──
cap 648 226 360 62 38 "통상 모드" "통상" "[0.0,0.35,0.6,1]"
cap 200 325 320 50 34 "파티 모드" "m1" "[0.0,0.35,0.6,1]"
cap 662 325 330 50 34 "클래식 모드" "m2" "[0.0,0.35,0.6,1]"
cap 1090 325 410 50 34 "제로제로나인 모드" "m3" "[0.0,0.35,0.6,1]"
cap 148 805 68 330 32 "9\n도\n안\n당\n첨" "a1" "[0.55,0.02,0.04,1]"
cap 668 735 112 275 28 "9\n이외\n도안\n당첨" "a2" "[0.55,0.02,0.04,1]"
cap 1530 800 105 180 28 "특수\n연출\n대당첨" "a3" "[0.55,0.02,0.04,1]"
cap 612 1068 266 60 36 "찬스 존" "cz" "[0.35,0.2,0.45,1]"
cap 1368 1062 270 60 36 "찬스 타임" "ct" "[0.0,0.35,0.15,1]"
cap 1040 1048 150 100 30 "시단\n100회" "j1" "[0.35,0.2,0.45,1]"
cap 1682 1048 150 100 30 "시단\n100회" "j2" "[0.0,0.35,0.15,1]"
cap 350 1145 300 104 32 "미사일 격파\n찬스 ZONE" "z1" "[0.35,0.2,0.45,1]"
cap 840 1145 310 104 32 "003\n찬스 ZONE" "z2" "[0.35,0.2,0.45,1]"
cap 570 1555 350 56 34 "선택 가능한 2개 모드" "sel" "[0.35,0.2,0.45,1]"
cap 718 1740 64 130 28 "대\n당\n첨" "a4" "[0.55,0.02,0.04,1]"
cap 165 2078 665 150 92 "가속 RUSH" "rush" "[0.55,0.02,0.04,1]"
cap 878 2112 248 76 40 "ST100회" "st" "[0.55,0.02,0.04,1]"
cap 300 2326 250 60 32 "(1~89회)" "r1" "[0.6,0.02,0.05,1]"
cap 808 2330 240 56 32 "(90~100회)" "r2" "[0.6,0.02,0.05,1]"
cap 755 2808 380 106 30 "EXTRA ZONE 돌입으로\n큰 찬스!" "ex" "[0.6,0.05,0.3,1]"
render flow-source.png flow-ko.png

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
