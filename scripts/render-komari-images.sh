#!/bin/zsh
set -euo pipefail

# eひきこまり吸血姫の悶々 藤商事 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec1/2/3-source.png=pd-04/05/06.png, flow-source.png=pd-07.png, 폭 1300px)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 1300px 폭 기준(K=1). size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/komari"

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
RED="[0.5,0.02,0.05,1]"; VIO="[0.25,0.02,0.45,1]"; DARK="[0.2,0.03,0.05,1]"; BLUE="[0.02,0.06,0.45,1]"; WHITE="[0.45,0.05,0.3,1]"

# ── 스펙 ① CZ ──
cap 68 62 215 44 26 "스펙 ①" "라벨"
cap 440 40 410 82 48 "열핵해방 CZ" "제목" $DARK
cap 165 232 420 50 30 "열핵해방 CZ" "CZ 헤더" $VIO
cap 735 230 395 52 28 "CZ 성공 시 (특도1·특도2)" "성공 헤더" $VIO
cap 355 306 305 258 40 "통상 시\n1/129로\n당첨!? ※1" "1/129" $WHITE
cap 385 532 230 30 18 "※ 대당첨 확률은 1/348" "대당첨" $DARK
cap 115 570 250 96 30 "추첨 횟수" "횟수 라벨" $VIO
cap 380 570 252 96 50 "10회" "10회" $VIO
cap 115 692 250 96 30 "성공 기대도" "기대도 라벨" $VIO
cap 380 692 252 96 50 "약 33%" "33%" $VIO
cap 920 296 200 130 21 "1,800개 ※3\n약 7.3%\n초고홍 RUSH" "1800" $WHITE
cap 770 420 150 112 25 "1,500개 ※2\n약 49.0%\n통상" "1500 통상" $BLUE
cap 912 438 180 124 22 "1,500개 ※2\n약 43.7%\n초고홍 RUSH" "1500 RUSH" $RED
cap 745 676 390 40 26 "컴플리트 기능 탑재기" "컴플리트" $DARK
cap 690 736 500 54 16 "1일 지급 가능한 상한에 도달하면 유기가 종료(정지)됩니다.\n이 경우 사전에 유기기에서 알려줍니다." "컴플리트 설명" $DARK
cap 218 822 872 94 44 "LT를 건, 손에 땀을 쥐는 진검 추첨!" "배너" $RED
cap 450 948 770 70 17 "※1 c시단 당첨에서의 CZ 돌입률과 대당첨에서의 CZ 돌입률의 합산값  ※2 V 입상이 조건\n※3 특도1 대당첨 1회와 특도2 대당첨 1회의 합산값, V 입상이 조건" "각주" $DARK
render spec1-source.png spec1-ko.png

# ── 스펙 ② RUSH ──
cap 68 62 215 44 26 "스펙 ②" "라벨"
cap 345 36 615 92 46 "초고홍의 휼 RUSH" "제목" $DARK
cap 292 255 285 46 25 "초고홍의 휼 RUSH" "RUSH 헤더" $RED
cap 870 255 115 44 26 "특도2" "특도2" $DARK
cap 115 352 250 96 30 "당첨 확률" "확률 라벨" $RED
cap 383 352 248 96 46 "1/99 ※1" "1/99" $RED
cap 115 472 250 96 30 "ST 횟수" "ST 라벨" $RED
cap 383 472 248 96 50 "144회" "144" $RED
cap 115 592 250 96 30 "계속률" "계속 라벨" $RED
cap 383 592 248 96 50 "약 77%" "77" $RED
cap 115 712 250 100 24 "고홍의 휼 BONUS\n돌입률" "돌입 라벨" $RED
cap 383 712 248 100 50 "약 50%" "50" $RED
cap 672 462 190 215 28 "흡혈공주\nBONUS\n1,500개 ※2\n약 50%" "흡혈 50" "[0.4,0.25,0.0,1]"
cap 966 458 254 252 32 "고홍의 휼\nBONUS\n약 50%" "고홍 50" $VIO
cap 860 508 120 120 17 "초고홍의 휼\nRUSH" "중앙" "[0.02,0.02,0.02,1]"
cap 118 835 1075 112 44 "대당첨의 약 50%로 고홍의 휼 BONUS 돌입!?" "배너" $VIO
cap 785 962 430 40 19 "※1 전동 튤립 롱 개방 확률  ※2 V 입상이 조건" "각주" $DARK
render spec2-source.png spec2-ko.png

# ── 스펙 ③ BONUS 배분 ──
cap 68 62 215 44 26 "스펙 ③" "라벨"
cap 380 36 540 92 46 "고홍의 휼 BONUS" "제목" $DARK
cap 155 262 290 160 36 "1,500개 ※1\n약 12.5%" "1500" $BLUE
cap 458 262 300 228 36 "6,000개 ※4\n+1G 연!?\n약 12.5%" "6000" $VIO
cap 145 588 295 165 38 "3,000개 ※2\n약 37.5%" "3000" $RED
cap 462 588 295 165 38 "4,500개 ※3\n약 37.5%" "4500" "[0.5,0.3,0.0,1]"
cap 785 722 365 86 36 "평균 약 4,300개" "평균" $RED
cap 505 808 705 112 36 "약 12.5%로 6,000개 ※4 + 1G 연!?" "배너" $VIO
cap 280 945 940 66 18 "※1 V 입상이 조건  ※2 특도2 대당첨 2회분 합계, V 입상이 조건\n※3 특도2 대당첨 3회분 합계, V 입상이 조건  ※4 특도2 대당첨 4회분 합계, V 입상이 조건" "각주" $DARK
render spec3-source.png spec3-ko.png

# ── 게임 플로우 ──
cap 68 62 215 44 26 "게임 플로우" "라벨"
cap 430 40 440 82 48 "게임 플로우" "제목" $DARK
cap 170 300 360 32 24 "통상 시" "통상" $BLUE
cap 170 452 360 36 24 "열핵해방 CZ" "CZ" $VIO
cap 178 508 85 70 17 "디폴트\n모드" "디폴트" $VIO
cap 470 508 85 80 15 "각성\n완전 고지\nMODE" "각성" $VIO
cap 300 645 90 70 17 "바캉스\n모드" "바캉스" $VIO
cap 140 734 208 42 23 "추첨 횟수 10회" "10회" $VIO
cap 355 734 208 42 23 "성공률 약 33%" "33%" $VIO
cap 170 795 360 32 24 "BONUS" "보너스" $RED
cap 262 842 82 62 17 "RUSH\n유력!?" "유력" $RED
cap 478 842 82 62 15 "성공 시\nRUSH!?" "성공 시" $WHITE
cap 246 897 118 60 13 "칠홍천대장군\nBONUS" "칠홍천" $VIO
cap 462 897 120 60 13 "하극상 챌린지\nBONUS" "하극상" $VIO
cap 782 280 310 46 28 "초고홍의 휼 RUSH" "RUSH" $RED
cap 1100 272 85 76 20 "계속률\n약 77%" "계속률" $RED
cap 858 334 160 26 19 "선택 5모드" "5모드" $RED
cap 693 448 98 40 11 "퀸텟\nAttack MODE" "m1" $DARK
cap 791 448 98 40 11 "포상\n파라다이스 MODE" "m2" $DARK
cap 889 448 98 40 11 "코마린의\n번민 MODE" "m3" $DARK
cap 987 448 98 40 11 "알현실\n-히로인-MODE" "m4" $DARK
cap 1085 448 98 40 11 "극 알현실\n-히로인-MODE" "m5" $DARK
cap 692 912 245 34 20 "흡혈공주 BONUS 1500" "흡혈" "[0.4,0.25,0.0,1]"
cap 945 912 240 34 20 "고홍의 휼 BONUS" "고홍" $VIO
render flow-source.png flow-ko.png

for translated in spec1-ko.png spec2-ko.png spec3-ko.png flow-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
