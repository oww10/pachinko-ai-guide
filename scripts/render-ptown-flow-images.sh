#!/bin/zsh
set -euo pipefail

# p-town 게임 플로우 이미지 한국어 번역 스크립트(링3 甘デジ, 슈타인즈게이트 제로 마유시 ver.).
# 원본 flow-source.jpg는 보존하고 flow-ko.png만 새로 만든다. 좌표는 원본 px 기준.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
MEDIA="$PROJECT_ROOT/dist/assets/images/media"

if [[ ! -x "$PHOTOCRAFT_BIN" ]]; then
  echo "PhotoCraft CLI not found: $PHOTOCRAFT_BIN" >&2
  exit 1
fi

# cap x y w h size text fill color → 원본 배경색 패널 + 가운데 정렬 문구(\n이 있으면 여러 줄)
cap() {
  local x=$1 y=$2 w=$3 h=$4 size=$5 text="$6" fill="$7" color="$8"
  local face="\"font\":\"NanumGothic\",\"fauxBold\":true,\"size\":$size,\"color\":\"$color\",\"align\":\"center\""
  cmds+=(--cmd shape.create --params "{\"kind\":\"rect\",\"rect\":[$x,$y,$w,$h],\"fill\":\"$fill\"}")
  if [[ "$text" == *'\n'* ]]; then
    local lines=("${(@s:\\n:)text}") top=0
    top=$(( (h - ${#lines} * size * 12 / 10) / 2 ))
    (( top > 0 )) || top=0
    cmds+=(--cmd type.create --params "{\"box\":[$x,$(( y + top )),$w,$(( h - top ))],\"text\":\"$text\",$face}")
  else
    cmds+=(--cmd type.create --params "{\"x\":$(( x + w / 2 )),\"y\":$(( y + h / 2 + size * 35 / 100 )),\"text\":\"$text\",$face}")
  fi
}

render() {
  "$PHOTOCRAFT_BIN" run "$MEDIA/$1/flow-source.jpg" "${cmds[@]}" --out "$MEDIA/$1/flow-ko.png" --format png >/dev/null
  cmds=()
}

W="#ffffff" K="#000000" G="#646464" RED="#fe0000" GRN="#006600" ORG="#ff6501" BLU="#0166fe" MAG="#ff00fe" PUR="#be00fe" YEL="#fff611"
cmds=()

# ── 링3 甘デジ ──
cap 60 60 1080 90 66 "통상시" $W $BLU
cap 380 264 440 60 46 "약 200개" $RED $W
cap 60 340 1080 82 64 "초 링 BONUS" $W $RED
cap 380 576 440 54 44 "ST 40회전" $GRN $W
cap 180 656 840 90 64 "저주의 시작" $W $GRN
cap 1036 600 152 74 40 "우타" $YEL $RED
cap 524 782 634 70 40 "기본 성능" $K $W
cap 524 862 358 70 38 "당첨 확률" $G $W
cap 524 942 358 70 38 "성공률" $G $W
cap 890 942 266 70 44 "약 36%" $W $K
cap 508 1032 666 124 40 "연출 성공(대당첨)하면\n저주의 연쇄 돌입 농후!!" $GRN $YEL
cap 140 1270 330 54 42 "약 300개" $RED $W
cap 60 1340 492 80 54 "사다코 BONUS" $W $RED
cap 730 1270 330 54 42 "약 1000개" $RED $W
cap 650 1340 492 80 54 "초 사다코 BONUS" $W $RED
cap 380 1590 440 54 44 "ST 145회전" $ORG $W
cap 180 1670 840 90 64 "저주의 연쇄" $W $ORG
cap 1036 1614 152 74 40 "우타" $YEL $RED
cap 43 1796 634 72 40 "기본 성능" $K $W
cap 43 1876 360 72 38 "당첨 확률" $G $W
cap 43 1956 360 72 38 "계속률" $G $W
cap 410 1956 266 72 44 "약 78%" $W $K
cap 36 2040 664 126 40 "회전수와 모드로 연출 변화\n대당첨하면 ST 145회전 계속" $ORG $YEL
cap 0 2204 1201 257 29 "※ST 당첨 확률: 특도2 대당첨 1/100.0과 소당첨 1/65536.0의 합산\n※ST 40회전 성공률: 40회전 약 33.1% + 잔여 보류 4개 약 3.9%\n※ST 145회전 계속률: 145회전 약 76.7% + 잔여 보류 4개 약 3.9%\n※전동 튤립 경유 대당첨은 V 입상이 조건" $W $K
render ring3-amadeji

# ── 슈타인즈게이트 제로 마유시 ver. ──
cap 60 52 1080 106 70 "통상시" $W $BLU
cap 292 214 360 70 40 "7 외 당첨" $RED $W
cap 782 214 230 70 40 "7 당첨" $RED $W
cap 640 386 520 146 50 "운명석의 문\nBONUS" $W $RED
cap 204 576 204 70 38 "승격 성공" $ORG $W
cap 794 576 204 70 38 "ST 직행" $ORG $W
cap 290 724 630 58 40 "ST 50회전 + 잔여 보류 4개" $ORG $W
cap 1028 766 146 64 40 "우타" $YEL $RED
cap 44 928 1112 72 40 "기본 성능" $K $W
cap 44 1006 592 74 40 "실질 확률" $G $W
cap 44 1086 592 76 40 "연속률" $G $W
cap 645 1086 511 76 46 "약 60%" $W $K
cap 50 1178 1100 64 40 "LT 발동 계기는 타임 리프(출옥 없음)뿐!!" $ORG $YEL
cap 20 1316 180 76 36 "리셋" $ORG $W
cap 236 1272 152 120 34 "연출\n성공" $RED $W
cap 652 1274 106 118 38 "당첨" $RED $W
cap 1038 1274 106 118 38 "당첨" $RED $W
cap 100 1422 224 54 36 "출옥 없음" $RED $W
cap 44 1490 336 148 52 "타임 리프" $W $RED
cap 14 1678 712 80 36 "서브 액정 상승 & 블랙아웃(50%)" $MAG $W
cap 290 1844 620 58 40 "ST 150회전 + 잔여 보류 4개" $MAG $W
cap 1028 1886 146 64 40 "우타" $YEL $RED
cap 503 2050 652 76 40 "기본 성능" $K $W
cap 503 2132 374 74 38 "실질 확률" $G $W
cap 503 2212 374 72 38 "연속률" $G $W
cap 886 2212 270 72 44 "약 93%" $W $K
cap 496 2306 668 58 38 "당첨 시 출옥 획득 & ST 계속" $MAG $YEL
cap 128 2386 152 130 34 "연출\n성공" $RED $W
cap 652 2386 106 118 38 "당첨" $RED $W
cap 1038 2386 106 118 38 "당첨" $RED $W
cap 100 2552 224 54 36 "출옥 없음" $RED $W
cap 44 2616 336 148 52 "타임 리프" $W $RED
cap 420 2900 370 56 40 "ST 10000회전" $PUR $W
cap 1028 2940 146 64 40 "우타" $YEL $RED
cap 180 2982 840 94 62 "호오인 쿄마 ZONE" $W $PUR
cap 30 3094 1140 80 36 "LT 중 타임 리프는 사실상 연속 당첨 농후 구간 돌입" $PUR $YEL
cap 300 3196 896 41 26 "※잔여 보류에서의 대당첨은 모두 RUSH 0과 같은 배분" $W $K
render steinsgate0-mayushi

echo "Korean PhotoCraft images written to $MEDIA"
