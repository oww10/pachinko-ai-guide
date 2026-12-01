#!/bin/zsh
set -euo pipefail

# eぱちんこ 女神のカフェテラス 藤商事(JFJ) 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec-source.png=02-pc.png의 스펙①②(y 0-2360) 부분, flow-source.png=03-pc.png, bonus-source.png=05-pc.png, 폭 1473px)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 1473px 폭 기준(K=1). size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/megami-cafe"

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

# ── 스펙 이미지(스펙① 통상 시 / 스펙② 여신의 교향곡 TIME 시) ──
cap 65 82 255 56 30 "스펙 ①" "스펙1 라벨"
cap 535 66 380 86 40 "스펙 (통상 시)" "통상 시 제목"
cap 138 258 310 105 30 "시작 사양" "시작 사양 라벨"
cap 138 380 310 115 30 "도안 정렬\n확률" "도안 정렬 확률 라벨"
cap 138 512 300 40 14 "※ 대당첨 확률은 1/348\n※ TERRACE CHARGE에서의 돌입 포함" "대당첨 확률 부기"
cap 138 562 310 90 30 "LT 돌입률" "LT 돌입률 라벨"
cap 138 662 310 92 26 "TERRACE CHARGE\n확률" "TC 확률 라벨"
cap 138 766 310 92 26 "TERRACE CHARGE\n개수" "TC 개수 라벨"
cap 138 870 310 92 30 "상품구" "상품구 라벨"
cap 138 975 310 92 30 "카운트" "카운트 라벨"
cap 465 570 310 80 44 "약 40%" "약 40" 
cap 540 766 170 94 44 "300개" "300개"
cap 830 300 480 58 32 "도안 정렬 시" "도안 정렬 시 라벨"
cap 880 590 130 110 26 "통상\n약 60%" "통상 60"
cap 1004 578 112 84 18 "출옥\n300개" "출옥 300"
cap 1075 425 280 100 28 "여신의 교향곡\nTIME" "교향곡 라벨"
cap 1130 535 175 72 34 "약 40%" "교향곡 40"
cap 830 928 505 62 30 "컴플리트 기능 탑재기" "컴플리트 제목"
cap 835 998 495 62 18 "1일 지급 가능한 상한에 도달하면 유기가 종료(정지)됩니다.\n이 경우 사전에 유기기에서 알려줍니다." "컴플리트 설명"
cap 800 1135 640 36 16 "※ TERRACE CHARGE에서의 돌입 대당첨을 제외" "통상 각주"
cap 65 1258 255 56 30 "스펙 ②" "스펙2 라벨"
cap 365 1250 725 82 40 "스펙 (여신의 교향곡 TIME 시)" "TIME 제목"
cap 850 1452 440 44 30 "우타 시" "우타 시 라벨" "[0.45,0.0,0.0,1]"
cap 290 1598 450 70 34 "여신의 교향곡 TIME" "TIME 헤더"
cap 140 1702 315 115 30 "당첨 확률" "당첨 확률 라벨" "[0.55,0.3,0.0,1]"
cap 140 1834 315 115 30 "추첨 횟수" "추첨 횟수 라벨" "[0.55,0.3,0.0,1]"
cap 140 1966 315 115 30 "LT 계속률" "LT 계속률 라벨" "[0.55,0.3,0.0,1]"
cap 520 1848 250 100 56 "100회" "100회" "[0.55,0.3,0.0,1]"
cap 510 1970 260 122 54 "약 75%" "약 75" "[0.55,0.3,0.0,1]"
cap 840 1618 210 90 34 "1,500개 ※2" "1500" "[0.55,0.1,0.35,1]"
cap 880 1705 135 75 28 "약 25%" "1500 25" "[0.55,0.1,0.35,1]"
cap 1085 1548 275 170 34 "4,500개\n+α ※4※5" "4500" "[0.2,0.1,0.5,1]"
cap 1145 1725 165 70 28 "약 25%" "4500 25" "[0.45,0.0,0.3,1]"
cap 1030 1782 105 110 18 "여신의\n교향곡\nTIME" "중앙 라벨" "[0.45,0.1,0.0,1]"
cap 930 1905 285 135 40 "3,000개 ※3" "3000" "[0.7,0.5,0.0,1]"
cap 975 2035 175 70 30 "약 50%" "3000 50" "[0.7,0.5,0.0,1]"
cap 160 2128 575 92 38 "3,000개 이상 비율 약 75%" "3000 이상" "[0.7,0.4,0.0,1]"
cap 755 2128 575 92 38 "4,500개 이상 비율 약 25%" "4500 이상" "[0.35,0.1,0.5,1]"
cap 310 2285 1140 72 15 "※1 전동 튤립 롱 개방 확률  ※2 V 당첨은 V 입상이 조건  ※3 특도 2 대당첨 2회분 출옥의 합계값, V 입상이 조건\n※4 특도 2 대당첨 3회분 이상 출옥의 합계값, V 입상이 조건  ※5 LT 첫 회는 4,500개" "각주 2"
render spec-source.png spec-ko.png

# ── 게임 플로우 이미지 ──
cap 65 55 255 55 30 "게임 플로우" "플로우 라벨"
cap 550 52 375 62 40 "전체 게임 플로우" "플로우 제목"
cap 140 222 605 48 28 "심플하고 알기 쉬운 LT 직행 플로우" "LT 직행 문구"
cap 188 320 125 36 20 "도안 정렬" "도안 정렬 헤더"
cap 185 376 135 38 22 "7도안 정렬" "7도안 정렬"
cap 165 568 165 44 16 "여신의 카페테라스\nBONUS" "카페테라스 BONUS 라벨"
cap 165 800 170 40 22 "차지" "차지 라벨"
cap 380 518 185 38 20 "하렘 챌린지" "하렘 챌린지 헤더"
cap 385 852 175 80 24 "성공 시\nLT 돌입!?" "성공 LT 돌입"
cap 372 982 190 28 17 "일부는 LT 승격!?" "LT 승격"
cap 805 282 400 68 36 "여신의 교향곡 TIME" "플로우 TIME 헤더"
cap 1225 255 130 95 26 "계속률\n약 75%" "플로우 계속률"
cap 915 350 175 34 22 "선택 4연출" "선택 4연출"
cap 872 935 150 60 20 "숨결\nCHANCE 성공 시" "숨결 성공"
cap 1215 935 135 82 20 "통째로\n폭발 상승\n발생!?" "폭발 상승"
cap 515 1105 920 34 15 "※1 LT 첫 회는 SeaSide RUSH로 시작   ※2 LT 첫 대당첨 시에는 숨결 CHANCE가 발생하지 않음" "플로우 각주"
render flow-source.png flow-ko.png

# ── RUSH 중 BONUS 이미지 ──
cap 80 102 240 52 26 "RUSH 중 BONUS" "BONUS 라벨"
cap 535 98 415 62 38 "RUSH 중 BONUS" "BONUS 제목"
cap 315 298 755 56 32 "4500 BONUS 획득 시 숨결 CHANCE 발생!?" "숨결 발생 문구"
cap 1230 262 100 28 18 "성공률" "성공률 라벨"
cap 1220 292 120 52 30 "약 25%" "성공률 25"
cap 135 635 425 62 30 "숨결 CHANCE 성공 시…" "성공 시 문구"
cap 280 1005 470 92 34 "통째로 폭발 상승 발생!?" "폭발 상승 문구"
cap 935 1010 380 85 34 "노려라 여신 강림!" "여신 강림 문구"
cap 865 650 225 76 20 "여신 강림 후에도\n계속된다!?" "강림 후 문구"
cap 960 1160 480 30 16 "※ LT 첫 대당첨 시에는 숨결 CHANCE가 발생하지 않음" "BONUS 각주"
render bonus-source.png bonus-ko.png

for translated in spec-ko.png flow-ko.png bonus-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
