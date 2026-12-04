#!/bin/zsh
set -euo pipefail

# e魔女と野獣 藤商事 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec1~4-source.png=pd-03~06.webp, flow-source.png=pd-07.webp, 투명 영역은 어두운 배경 합성, 폭 1300px)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 1300px 폭 기준(K=1). size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/majo-yaju"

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
RED="[0.45,0.02,0.04,1]"; ORG="[0.45,0.2,0.02,1]"; BLUE="[0.04,0.13,0.3,1]"; DARK="[0.07,0.04,0.04,1]"; VIO="[0.25,0.02,0.35,1]"

# ── 스펙 ① 통상 시 ──
cap 66 42 245 44 26 "스펙 ①" "라벨" $RED
cap 405 16 505 84 48 "스펙 (통상 시)" "제목" $DARK
cap 165 272 470 46 30 "통상 시" "통상 헤더" $BLUE
cap 718 272 458 46 26 "특도1 (당첨·마녀 결전)" "특도1" $BLUE
cap 125 504 205 100 30 "당첨 확률" "확률 라벨" $BLUE
cap 338 504 330 100 56 "1/399 ※1" "1/399" $DARK
cap 515 596 160 20 13 "※ 대당첨 확률은 1/349" "부기" $DARK
cap 125 634 205 96 28 "RUSH 돌입률" "돌입 라벨" $BLUE
cap 338 634 330 96 56 "약 51%" "51" $DARK
cap 125 757 205 40 24 "상구" "상구" $BLUE
cap 125 823 205 40 24 "카운트" "카운트" $BLUE
cap 125 888 205 34 22 "복수 CHARGE" "챠지" $BLUE
cap 764 458 142 165 28 "400개\n+\n통상\n약 49%" "49" $BLUE
cap 952 374 136 150 26 "400개\n+\n운명 분기\n약 1%" "1" $RED
cap 962 542 168 155 28 "400개\n+\n복수 RUSH\n약 50%" "50" $ORG
cap 760 788 380 40 26 "컴플리트 기능 탑재기" "컴플리트" $BLUE
cap 725 832 440 82 17 "1일 지급 가능한 상한에 도달하면\n유기가 종료(정지)됩니다.\n이 경우 사전에 유기기에서 알려줍니다." "설명" $BLUE
cap 700 1010 535 30 17 "※1 통상 시 당첨 확률과 마녀 결전 BONUS 당첨 확률의 합산값" "각주" $DARK
render spec1-source.png spec1-ko.png

# ── 스펙 ② RUSH ──
cap 66 40 245 44 26 "스펙 ②" "라벨" $RED
cap 372 14 612 84 46 "스펙 (복수 RUSH)" "제목" $DARK
cap 220 272 350 46 30 "복수 RUSH" "RUSH" $ORG
cap 718 272 458 46 26 "특도2 (첫 RUSH)" "첫" $ORG
cap 125 355 205 92 30 "당첨 확률" "확률 라벨" $ORG
cap 338 355 330 92 54 "1/95 ※1" "1/95" $DARK
cap 125 486 205 92 30 "추첨 횟수" "횟수 라벨" $ORG
cap 338 486 330 92 54 "75회" "75" $DARK
cap 830 372 240 185 46 "운명 분기\n100%" "100" $RED
cap 718 612 458 48 26 "특도2 (RUSH 2회째 이후)" "2회" $ORG
cap 760 710 170 168 26 "1,500개 ※3\n+\n복수 RUSH\n약 48%" "48" $ORG
cap 955 735 205 135 36 "운명 분기\n약 52%" "52" $RED
cap 115 595 580 180 50 "운명 분기 돌입으로\n3,000개 보증!? ※2 ※4" "보증" $RED
cap 80 788 580 142 40 "게다가 BEAST ATTACK\n돌입 찬스!" "찬스" $DARK
cap 400 982 815 56 16 "※1 전동 튤립 롱 개방 확률  ※2 특도2 대당첨 2회분 합계, V 입상이 조건  ※3 V 입상이 조건\n※4 통상 시 대당첨 후 직접 운명 분기에 돌입한 경우는 제외" "각주" $DARK
render spec2-source.png spec2-ko.png

# ── 스펙 ③ 운명 분기 ──
cap 66 36 245 44 26 "스펙 ③" "라벨" $RED
cap 385 14 535 84 46 "스펙 (운명 분기)" "제목" $DARK
cap 225 277 340 46 30 "운명 분기 (특도2)" "분기" $RED
cap 122 355 225 94 26 "운명 분기\n성공률" "성공 라벨" $RED
cap 358 355 270 94 44 "약 50% ※1" "50" $DARK
cap 866 270 246 78 29 "9,000개 ※4※5" "9000" $VIO
cap 778 362 445 100 28 "+ 초 BEAST ATTACK\n약 21%" "21" $VIO
cap 695 440 168 172 21 "3,000개\n※2 ※5\n+\n복수 RUSH\n약 50%" "3000" $ORG
cap 862 485 355 170 30 "6,000개 ※3※5\n+\nBEAST ATTACK\n약 29%" "29" $ORG
cap 160 700 985 205 56 "성공 시 6,000개 또는 9,000개\n+ 상승 루프 획득!? ※3※4※5" "배너" $RED
cap 110 990 1125 56 16 "※1 운명 분기 돌입 시의 평균 성공률  ※2 특도2 대당첨 2회분 합계  ※3 특도2 대당첨 4회분 합계  ※4 특도2 대당첨 6회분 합계\n(※2~4는 V 입상이 조건)  ※5 통상 시 대당첨 후 직접 운명 분기에 돌입한 경우는 제외" "각주" $DARK
render spec3-source.png spec3-ko.png

# ── 스펙 ④ BEAST ATTACK ──
cap 66 42 245 44 26 "스펙 ④" "라벨" $RED
cap 372 14 810 90 46 "스펙 (BEAST ATTACK)" "제목" $DARK
cap 228 273 430 50 30 "BEAST ATTACK (특도2)" "BA" $ORG
cap 140 340 1030 160 70 "3,000개 ※1 × 약 65% 루프" "65" $RED
cap 228 530 945 58 34 "초 BEAST ATTACK (특도2)" "초BA" $VIO
cap 140 605 1050 245 72 "6,000개 ※2 × 약 30% 루프" "30" $VIO
cap 100 860 1100 100 50 "루프가 끝나도 복수 RUSH로 복귀!?" "복귀" $RED
cap 390 1005 850 36 18 "※1 특도2 대당첨 2회분 합계, V 입상이 조건  ※2 특도2 대당첨 4회분 합계, V 입상이 조건" "각주" $DARK
render spec4-source.png spec4-ko.png

# ── 게임 플로우 ──
cap 66 34 245 44 26 "게임 플로우" "라벨" $RED
cap 430 20 440 84 48 "게임 플로우" "제목" $DARK
cap 168 264 112 36 24 "통상 시" "통상" $BLUE
cap 122 315 66 86 15 "3 도안\n당첨" "3" $BLUE
cap 122 418 66 86 15 "그 외\n도안\n당첨" "그외" $BLUE
cap 122 520 66 86 15 "마녀\n결전" "마녀" $BLUE
cap 122 622 66 86 15 "7 도안\n당첨" "7" $BLUE
cap 134 735 180 44 17 "복수 CHARGE" "챠지" $DARK
cap 246 826 70 62 14 "일부에서\n승격!?" "승격" $DARK
cap 372 338 84 54 16 "RUSH\n직행!?" "직행" $DARK
cap 372 430 84 74 15 "성공 시\nRUSH\n돌입!?" "성공" $DARK
cap 368 530 92 74 14 "기도 승리\n시 RUSH\n돌입!?" "기도" $DARK
cap 366 646 96 54 14 "운명 분기\n직행!?" "분기" $DARK
cap 788 282 262 44 26 "복수 RUSH (ST75회)" "RUSH" $ORG
cap 682 324 112 22 13 "기도 모드" "m1" $ORG
cap 808 324 118 22 13 "파노라 모드" "m2" $VIO
cap 935 324 118 22 13 "안젤라 모드" "m3" "[0.0,0.25,0.25,1]"
cap 678 534 124 22 11 "초 BEAST 3000BONUS" "b1" $DARK
cap 860 534 122 22 12 "마녀 결전 BONUS" "b2" $DARK
cap 1040 534 122 22 12 "BIG 1500BONUS" "b3" $DARK
cap 795 592 56 54 13 "운명\n분기!?" "u1" $DARK
cap 968 584 70 66 12 "기도 승리\n시 운명\n분기!?" "u2" $DARK
cap 848 672 145 36 24 "운명 분기" "운명" $RED
cap 718 730 155 22 12 "BEAST ATTACK" "ba" $ORG
cap 968 730 155 22 12 "초 BEAST ATTACK" "sba" $VIO
cap 812 776 100 108 16 "3,000개 ※1\n×\n약 65%\n루프!?" "l1" $DARK
cap 1060 776 100 108 16 "6,000개 ※2\n×\n약 30%\n루프!?" "l2" $DARK
cap 400 1010 830 30 17 "※1 특도2 대당첨 2회분 합계, V 입상이 조건  ※2 특도2 대당첨 4회분 합계, V 입상이 조건" "각주" $DARK
render flow-source.png flow-ko.png

for translated in spec1-ko.png spec2-ko.png spec3-ko.png spec4-ko.png flow-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
