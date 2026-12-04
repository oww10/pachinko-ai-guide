#!/bin/zsh
set -euo pipefail

# eリング 最恐領域 藤商事(ORANGE) 공식 페이지 이미지 한국어 번역 스크립트.
# 원본(spec1/2/3-source.png=02-pc.png를 y 0·1140·2325·3455에서 자른 3장, flow-source.png=03-pc.png, 폭 1473px)은
# 보존하고 *-ko.png(폭 1200px)만 새로 만든다. 좌표는 원본 1473px 폭 기준(K=1). size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/ring-saikyo"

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
RED="[0.35,0.0,0.05,1]"; VIO="[0.25,0.0,0.4,1]"; BLUE="[0.02,0.05,0.35,1]"; DARK="[0.08,0.05,0.12,1]"

# ── 스펙 ① 통상 시 ──
cap 58 84 255 56 30 "스펙" "스펙 라벨"
cap 520 74 440 80 52 "스펙" "제목"
cap 260 220 320 56 38 "통상 시" "통상 시 헤더" $BLUE
cap 955 220 300 56 38 "특도 1" "특도1 헤더" $BLUE
cap 68 308 255 128 32 "당첨 확률" "당첨 라벨" $BLUE
cap 332 308 418 128 54 "약 1/399" "1/399" $DARK
cap 570 416 185 24 15 "※ 합산 확률은 1/348" "합산 부기" $DARK
cap 68 457 255 128 32 "최공 영역\n돌입률" "돌입률 라벨" $BLUE
cap 332 457 418 128 64 "약 57%" "57%" $DARK
cap 68 607 255 128 34 "상구" "상구 라벨" $BLUE
cap 68 756 255 128 34 "카운트" "카운트 라벨" $BLUE
cap 68 903 255 55 25 "챠지 확률" "챠지 확률 라벨" $BLUE
cap 68 978 255 55 25 "챠지 출옥" "챠지 출옥 라벨" $BLUE
cap 332 903 418 55 36 "약 1/2723" "1/2723" $DARK
cap 332 978 418 55 36 "300개" "300개" $DARK
cap 845 418 155 105 32 "통상\n약 43%" "통상 43" $BLUE
cap 1200 522 212 160 38 "최공 영역\n약 57%" "영역 57" $VIO
cap 1012 490 192 130 32 "출옥\n1,500개" "출옥" "[0.45,0.2,0.0,1]"
cap 850 862 540 52 30 "컴플리트 기능 탑재기" "컴플리트 제목" $DARK
cap 830 918 580 96 19 "1일 지급 가능한 상한에 도달하면\n유기가 종료(정지)됩니다.\n이 경우 사전에 유기기에서 알려줍니다." "컴플리트 설명" $DARK
render spec1-source.png spec1-ko.png

# ── 스펙 ② ST 전반 ──
cap 58 84 255 56 30 "스펙" "스펙 라벨"
cap 455 80 540 72 46 "스펙 (ST 전반)" "제목" $VIO
cap 190 220 550 56 36 "사다코 각성 BURST" "전반 헤더" $RED
cap 955 220 300 56 38 "특도 2" "특도2 헤더" $RED
cap 70 308 252 128 32 "당첨 확률" "당첨 라벨" $RED
cap 332 308 418 128 62 "약 1/8 ※1" "1/8" $DARK
cap 70 457 252 128 32 "추첨 횟수" "횟수 라벨" $RED
cap 332 457 418 128 66 "5회" "5회" $DARK
cap 1080 292 340 202 50 "6,000개\n50% ※3" "6000" "[0.45,0.0,0.35,1]"
cap 775 455 258 170 40 "3,000개\n50% ※2" "3000" "[0.55,0.0,0.3,1]"
cap 1050 485 122 100 32 "최공\n영역" "영역" $VIO
cap 58 640 800 114 46 "성공 시 3,000개 이상 획득!? ※2" "성공 문구" $RED
cap 80 790 1310 235 82 "50%로 6,000개 획득!? ※3" "6000 배너" "[0.4,0.0,0.4,1]"
cap 700 1090 765 90 15 "※1 특도 2 대당첨과 특도 2 소당첨에서의 V 당첨 합산값\n※2 특도 2 대당첨 2회분 출옥의 합계값, V 입상이 조건\n※3 특도 2 대당첨 4회분 출옥의 합계값, V 입상이 조건" "각주" $DARK
render spec2-source.png spec2-ko.png

# ── 스펙 ③ ST 후반 ──
cap 58 40 255 56 30 "스펙" "스펙 라벨"
cap 455 34 540 70 46 "스펙 (ST 후반)" "제목" $VIO
cap 190 168 550 56 36 "저주의 연쇄" "후반 헤더" $VIO
cap 955 168 300 56 38 "특도 2" "특도2 헤더" $VIO
cap 70 258 252 124 32 "당첨 확률" "당첨 라벨" $VIO
cap 332 258 418 124 60 "약 1/129 ※1" "1/129" $DARK
cap 70 406 252 124 32 "추첨 횟수" "횟수 라벨" $VIO
cap 332 406 418 124 66 "70회" "70회" $DARK
cap 972 255 305 152 46 "1,500개 ※2\n100%" "1500" "[0.6,0.25,0.0,1]"
cap 1045 440 122 115 32 "최공\n영역" "영역" $VIO
cap 85 575 1040 415 72 "사다코의 공포를\n연쇄시켜라!" "배너" "[0.3,0.12,0.0,1]"
cap 960 1055 490 36 18 "※1 전동 튤립 롱 개방 확률  ※2 V 입상이 조건" "각주" $DARK
render spec3-source.png spec3-ko.png

# ── 게임 플로우 ──
cap 60 52 252 52 28 "게임 플로우" "상단 라벨"
cap 550 40 380 70 44 "게임 플로우" "제목" $VIO
cap 78 184 224 44 32 "통상 시" "통상 헤더" $BLUE
cap 88 256 204 34 22 "3·7 당첨" "37" $BLUE
cap 88 503 204 34 22 "챠지 도안" "챠지" $BLUE
cap 88 750 204 34 22 "그 외 당첨" "그 외" $BLUE
cap 298 522 90 208 17 "챠지\n정지 시\n손 낙하\n발생 시!?" "챠지 설명" $BLUE
cap 376 430 240 90 24 "사다코 각성\nBURST 챌린지" "챌린지" "[0.0,0.25,0.05,1]"
cap 384 890 224 90 28 "성공 시 최공\n영역 돌입!?" "챌린지 성공" "[0.0,0.25,0.05,1]"
cap 838 188 285 70 48 "최공 영역" "영역" $VIO
cap 1146 192 235 66 24 "TOTAL\n계속률 약 70%" "계속률" $RED
cap 712 298 312 86 32 "사다코 각성\nBURST" "BURST" $RED
cap 1064 306 312 66 34 "저주의 연쇄" "연쇄" $VIO
cap 755 638 225 56 24 "추첨 횟수 5회" "5회" $RED
cap 1110 638 225 56 24 "추첨 횟수 70회" "70회" $VIO
cap 708 890 320 76 22 "3,000 or 6,000개!? ※2 ※3" "3000 6000" $RED
cap 1256 835 138 62 22 "1,500개!?\n※4" "1500" $VIO
cap 345 1066 1110 52 15 "※1 ST 전반 성공 기대도와 ST 후반 당첨 기대도의 합산값  ※2 특도 2 대당첨 2회분 합계, V 입상이 조건\n※3 특도 2 대당첨 4회분 합계, V 입상이 조건  ※4 V 입상이 조건" "각주" $DARK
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
