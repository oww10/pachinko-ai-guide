#!/bin/zsh
set -euo pipefail

# p-town 게임 플로우 이미지 한국어 번역 스크립트(링3 甘デジ, 슈타게 제로 마유시, 009 AE 99, 番長 漢の頂 99, 리제로2 249).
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

W="#ffffff" K="#000000" G="#646464" RED="#fe0000" GRN="#006600" ORG="#ff6501" BLU="#0166fe" MAG="#ff00fe" PUR="#be00fe" YEL="#fff611" VIO="#660099"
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

# ── 009 ACCELERATOR EDITION 99ver. ──
cap 60 56 1080 98 66 "통상시" $W $BLU
cap 40 260 334 62 38 "2R 통상" $RED $W
cap 46 330 326 90 38 "특수 연출 당첨" $W $RED
cap 434 260 334 62 38 "3R 통상" $RED $W
cap 436 330 330 90 40 "9 외 당첨" $W $RED
cap 826 260 334 62 38 "7R 확변" $RED $W
cap 830 330 326 90 40 "9 당첨" $W $RED
cap 400 552 400 50 36 "시단 70회전" $VIO $W
cap 220 624 720 94 58 "찬스 ZONE" $W $VIO
cap 240 736 720 66 36 "2가지 모드 중 선택 가능" $VIO $W
cap 202 1044 384 92 34 "미사일 격파 ZONE" $VIO $YEL
cap 610 1044 390 92 34 "003 찬스 ZONE" $VIO $YEL
cap 930 548 132 62 36 "우타" $YEL $RED
cap 202 1154 466 86 40 "연속률" $K $W
cap 110 1360 380 50 36 "시단 70회전" $GRN $W
cap 498 1350 122 58 34 "우타" $YEL $RED
cap 46 1430 510 98 52 "찬스 타임" $W $GRN
cap 44 1556 300 84 38 "연속률" $K $W
cap 40 1758 950 52 36 "3~10R 확변" $RED $W
cap 46 1822 940 88 48 "우타 중 대당첨" $W $RED
cap 440 2038 330 52 36 "ST 70회전" $ORG $W
cap 290 2116 700 90 56 "가속 RUSH" $W $ORG
cap 1062 2070 120 60 34 "우타" $YEL $RED
cap 30 2030 244 62 34 "연속률" $YEL $RED
cap 40 2118 64 70 38 "약" $YEL $RED
cap 200 2680 320 50 38 "1~59회전" $K $YEL
cap 752 2680 296 50 38 "60~70회전" $K $YEL
cap 40 2754 1120 116 38 "전반 60회전과 후반 10회전에서 연출 변화\nEXTRA ZONE 돌입은 대찬스!!" $ORG $W
render 009-accelerator-99

# ── 番長 漢の頂 99ver. ──
cap 60 58 1080 94 66 "통상시" $W $BLU
cap 380 290 440 58 44 "출옥 300개" $RED $W
cap 48 356 1104 90 60 "번장 보너스" $W $RED
cap 500 486 202 68 40 "연출 성공" $ORG $W
cap 400 630 400 56 44 "ST 144회전" $ORG $W
cap 180 710 840 94 64 "정점 RUSH" $W $ORG
cap 1030 664 148 70 40 "우타" $YEL $RED
cap 524 838 634 70 40 "기본 성능" $K $W
cap 524 916 354 70 34 "실질 대당첨 확률" $G $W
cap 524 996 354 72 38 "연속률" $G $W
cap 884 996 272 72 44 "약 77%" $W $K
cap 506 1086 668 124 42 "고속 소화 ST 타입\n모드마다 연출 특징이 변화!!" $ORG $YEL
cap 100 1320 430 58 44 "출옥 300개" $RED $W
cap 56 1388 524 88 56 "보너스" $W $RED
cap 670 1320 450 58 44 "출옥 2100개" $RED $W
cap 646 1388 516 88 46 "초번장 2100 보너스" $W $RED
cap 16 1512 1170 76 42 "출옥 2100개 보류 연속으로 절정 4200 BONUS 획득" $RED $YEL
render bancho-itadaki-99

# ── Re:ゼロ season2 249ver. ──
cap 60 58 1080 94 66 "통상시" $W $BLU
cap 400 278 400 58 44 "약 600개" $RED $W
cap 48 346 1104 86 58 "강욕 챌린지 BONUS" $W $RED
cap 504 474 198 64 40 "연출 성공" $ORG $W
cap 400 612 400 56 44 "ST 163회전" $ORG $W
cap 180 690 840 94 64 "강욕 RUSH" $W $ORG
cap 1030 644 148 70 40 "우타" $YEL $RED
cap 543 816 613 70 40 "기본 성능" $K $W
cap 543 894 335 72 34 "실질 대당첨 확률" $G $W
cap 543 974 335 74 38 "연속률" $G $W
cap 884 974 272 74 44 "약 81%" $W $K
cap 532 1060 644 122 42 "고속 소화 롱 ST 타입\nBONUS 출옥은 3종류" $ORG $YEL
cap 60 1290 300 58 42 "약 240개" $RED $W
cap 38 1354 338 140 44 "BONUS\n(아이콘만)" $W $RED
cap 450 1290 300 58 42 "약 1200개" $RED $W
cap 436 1354 328 140 46 "Re:제로\nBONUS" $W $RED
cap 832 1290 330 58 42 "약 2400개+α" $RED $W
cap 830 1354 332 140 46 "초강욕\nBONUS" $W $RED
cap 12 1544 1178 132 38 "초강욕 BONUS는 강욕 프리즈 발생 시 출옥 상승!!\n상승 발생률 & 루프율은 25%(출옥 1200개)" $RED $YEL
render rezero-s2-249

echo "Korean PhotoCraft images written to $MEDIA"
