#!/bin/zsh
set -euo pipefail

# e ソードアート・オンライン オルタナティブ ガンゲイル・オンライン 大都技研 공식 이미지 5장 한국어 번역 스크립트.
# 원본(*-source.jpg, 2917px 폭, 72DPI)은 보존하고 basic-ko / gameflow-ko / judge-ko / rush-ko / bonus-ko.png만 새로 만든다.
# 좌표는 미리보기(기본 정보 2336px 폭, 나머지 2396px 폭) 기준으로 적고 K배(원본 2917px)로 환산한다. size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/sao-ggo"
K=1

if [[ ! -x "$PHOTOCRAFT_BIN" ]]; then
  echo "PhotoCraft CLI not found: $PHOTOCRAFT_BIN" >&2
  exit 1
fi

k() { printf '%.0f' $(( $1 * K )) }

# cap x y w h size text name [fill] → 반투명 패널 + 가운데 정렬 문구(\n이 있으면 여러 줄)
cap() {
  local x=$(k $1) y=$(k $2) w=$(k $3) h=$(k $4) size=$(k $5) text="$6" name="$7" fill="${8:-[0.02,0.12,0.28,1]}"
  cmds+=(--cmd shape.create --params "{\"kind\":\"roundedRect\",\"rect\":[$x,$y,$w,$h],\"radii\":8,\"fill\":$fill,\"stroke\":{\"width\":3,\"color\":\"#ffd84a\",\"opacity\":100,\"align\":\"inside\"},\"name\":\"$name 패널\"}")
  if [[ "$text" == *'\n'* ]]; then
    local pad=$(( size / 5 ))
    cmds+=(--cmd type.create --params "{\"box\":[$(( x + pad )),$(( y + pad )),$(( w - 2 * pad )),$(( h - 2 * pad ))],\"text\":\"$text\",\"font\":\"NanumGothic\",\"size\":$size,\"color\":\"#ffffff\",\"align\":\"center\",\"name\":\"$name\"}")
  else
    local cx=$(( x + w / 2 )) base=$(( y + h / 2 + size * 35 / 100 ))
    cmds+=(--cmd type.create --params "{\"x\":$cx,\"y\":$base,\"text\":\"$text\",\"font\":\"NanumGothic\",\"size\":$size,\"color\":\"#ffffff\",\"align\":\"center\",\"name\":\"$name\"}")
  fi
}

render() { # render 원본 결과이름
  "$PHOTOCRAFT_BIN" run "$ASSET_DIR/$1" "${cmds[@]}" --out "$ASSET_DIR/$2" --format png >/dev/null 2>&1
}

NOTE="※출옥은 지급 개수, V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음"

# ── 번역본 1: 기본 정보 ──
K=1.2487
cmds=()
cap 925 45 480 162 72 "기본 정보" "제목"
cap 78 243 449 104 40 "대당첨\n확률" "대당첨 확률 라벨"
cap 540 243 417 49 32 "통상 시" "통상 시 라벨"
cap 540 297 417 50 32 "우타 중" "우타 중 라벨"
cap 78 355 879 47 32 "초당첨 ST 돌입률" "ST 돌입률 라벨"
cap 540 412 417 49 32 "ST 횟수" "ST 횟수 라벨"
cap 540 468 417 46 32 "ST 돌파율" "ST 돌파율 라벨"
cap 540 524 417 47 32 "LT 횟수" "LT 횟수 라벨"
cap 540 580 417 46 32 "LT 계속률" "LT 계속률 라벨"
cap 78 635 879 47 32 "카운트 수" "카운트 라벨"
cap 78 691 879 47 32 "상품구 수" "상품구 라벨"
cap 598 782 290 42 30 "대당첨 배분" "배분 제목"
cap 248 870 145 36 22 "통상 시" "통상 시 탭"
cap 126 1112 212 178 30 "300개\n⇒ST 50회\n97%" "300개 97" "[0.0,0.2,0.55,1]"
cap 334 922 180 170 30 "4500개\n+LT\n3%" "4500개 3" "[0.0,0.2,0.55,1]"
cap 618 1012 238 226 34 "3600개\n+LT\n100%" "ST 3600 100" "[0.45,0.2,0.0,1]"
cap 1150 984 222 152 34 "3600개\n30%" "LT 3600" "[0.4,0.35,0.0,1]"
cap 1165 1184 156 110 24 "2100개\n20%" "LT 2100" "[0.45,0.05,0.05,1]"
cap 975 1186 162 110 24 "1500개\n25%" "LT 1500" "[0.5,0.15,0.0,1]"
cap 952 1066 112 82 22 "900개\n10%" "LT 900" "[0.4,0.4,0.0,1]"
cap 966 966 102 72 22 "600개\n10%" "LT 600" "[0.0,0.35,0.1,1]"
cap 1058 926 98 70 20 "300개\n5%" "LT 300" "[0.0,0.2,0.55,1]"
cap 188 1322 260 96 26 "초당첨 시에는\n반드시 ST 돌입!" "하단 설명 1"
cap 612 1322 250 96 26 "ST 중 당첨은\n3600개!?" "하단 설명 2"
cap 1006 1322 290 96 26 "LT 중 대당첨도\n3600개 기대!!" "하단 설명 3"
cap 108 1425 1275 22 12 "$NOTE  ※1 900개(300개×3)+3600개(300개×12)  ※2 300개×12  ※3 300개×7" "하단 각주"
render basic-source.jpg basic-ko.png

# ── 번역본 2: 게임 플로우 ──
K=1.21745
cmds=()
cap 850 6 670 150 66 "게임 플로우" "제목"
cap 190 212 140 44 28 "통상 시" "통상 시"
cap 830 205 170 58 38 "7 맞춤" "7 맞춤"
cap 1082 222 100 42 30 "직격" "직격"
cap 366 568 280 146 32 "약 1/319\n반드시 ST 돌입" "약 1/319"
cap 1078 812 172 136 38 "ST\n50회" "ST 50회"
cap 822 1108 300 232 36 "도안 맞춤으로\n3600개\n+LT 돌입" "3600 LT 돌입"
cap 2008 368 214 180 42 "LT\n160회" "LT 160회"
cap 1478 806 600 168 66 "계속률 약 80%" "계속률"
cap 1425 1180 690 170 78 "최대 3600개" "최대 3600개"
cap 1410 1383 780 24 12 "※출옥은 지급 개수, V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음  300개×12" "하단 각주"
render gameflow-source.jpg gameflow-ko.png

# ── 번역본 3: SJ JUDGE(ST) ──
K=1.21745
cmds=()
cap 745 190 600 195 90 "ST 50회" "ST 50회"
cap 1385 198 335 262 40 "LT 돌입률\n약 40%" "LT 돌입률"
cap 770 392 580 118 54 "도안 맞출 때는" "도안 맞출 때는"
cap 738 490 1110 232 140 "3600개 + LT" "3600 LT"
cap 200 722 400 52 28 "MODE (ST/LT 공통)" "MODE 제목"
cap 120 850 135 108 26 "렌\nMODE" "렌 모드"
cap 715 850 135 108 22 "후카지로\nMODE" "후카 모드"
cap 1305 850 135 108 26 "엠\nMODE" "엠 모드"
cap 1895 850 140 108 22 "피토후이\nMODE" "피토 모드"
cap 250 945 430 72 24 "다채로운 연출이 발생하는\n밸런스 중시 모드" "렌 설명"
cap 840 945 430 72 24 "버튼을 눌러 후카 고지가\n발생하면 대당첨!?" "후카 설명"
cap 1440 945 420 72 24 "선판독 연출이 발생하면\n대당첨!?" "엠 설명"
cap 1900 945 385 72 22 "변동 중 BGM이 바뀌고\n곡이 흐르면 대당첨!?" "피토 설명"
cap 200 1078 275 76 30 "리치 연출" "리치 연출 제목"
cap 140 1230 120 100 24 "어택\nSP" "어택 SP"
cap 855 1230 120 100 24 "태그\nSP" "태그 SP"
cap 1580 1230 130 100 24 "배틀\nSP" "배틀 SP"
cap 1950 1362 92 30 18 "찬스" "찬스"
cap 1610 1472 770 26 12 "※출옥은 지급 개수, V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음  300개×12" "하단 각주"
render judge-source.jpg judge-ko.png

# ── 번역본 4: SJ RUSH(LT) ──
K=1.21745
cmds=()
cap 740 240 690 190 100 "LT 160회" "LT 160회"
cap 745 478 290 125 54 "계속률" "계속률 라벨"
cap 1040 428 655 278 150 "약 80%" "약 80%"
cap 735 712 675 118 52 "RUSH 중 최대 출옥" "최대 출옥 라벨"
cap 850 818 735 235 150 "3600개" "3600개"
cap 250 812 215 62 28 "특수 상태" "특수 상태"
cap 488 912 265 46 24 "다음 대당첨 시" "다음 대당첨"
cap 655 1058 130 50 26 "농후!?" "농후"
cap 60 1228 970 195 90 "SJ RUSH 기대값" "기대값 라벨"
cap 1030 1262 130 150 60 "약" "약"
cap 2125 1205 220 178 90 "개" "개"
cap 1280 1470 1100 28 12 "※출옥은 지급 개수, V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음  ※1 300개×12  ※2 LT 돌입까지의 평균 출옥과 LT 기대값의 합계" "하단 각주"
render rush-source.jpg rush-ko.png

# ── 번역본 5: SJ BONUS BURST ──
K=1.21745
cmds=()
cap 610 232 1285 335 104 "900개 or 1500개\nor 2100개 or 3600개" "출옥 종류"
cap 1910 548 385 60 38 "획득을 노려라!" "획득을 노려라"
cap 605 608 1190 128 56 "고지 타입은 5종류+α 중에서 선택!!" "고지 타입 제목"
cap 185 742 220 66 28 "렌 타입" "렌 타입"
cap 955 742 315 66 28 "후카지로 타입" "후카 타입"
cap 1750 742 240 66 28 "엠 타입" "엠 타입"
cap 185 1100 345 100 28 "피토후이 타입" "피토 타입"
cap 955 1100 415 100 28 "아나운서 타입" "아나운서 타입"
cap 160 1010 520 36 22 "버튼 길게 눌러 획득 출옥을 승격!" "렌 설명"
cap 930 1010 540 36 22 "발사되는 총탄의 색에 주목!!" "후카 설명"
cap 1700 1010 560 36 22 "파괴한 표적의 출옥을 획득!" "엠 설명"
cap 160 1366 520 60 22 "고지 발생으로 획득 출옥 UP!?" "피토 설명"
cap 930 1366 540 60 22 "획득 출옥을 한 번에 고지!" "아나운서 설명"
cap 2000 1228 365 128 28 "평소와 다른\n고지 타입이\n추가되어 있다면!?" "추가 타입 설명"
cap 1255 1472 1125 28 12 "※출옥은 지급 개수, V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음  ※1 300개×7  ※2 300개×12" "하단 각주"
render bonus-source.jpg bonus-ko.png

# 번역본 가로 1200px로 통일(원본 2917px 폭, 비율 유지)
for translated in basic-ko.png gameflow-ko.png judge-ko.png rush-ko.png bonus-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
