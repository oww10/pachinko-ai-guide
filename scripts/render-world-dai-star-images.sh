#!/bin/zsh
set -euo pipefail

# e ワールドダイスター 大都技研 공식 이미지 4장 한국어 번역 스크립트.
# 원본(*-source.jpg, 2917px 폭, 72DPI)은 보존하고 basic-ko / gameflow-ko / bonus-ko / rush-ko.png만 새로 만든다.
# 좌표는 미리보기(기본 정보 2336px 폭, 나머지 2396px 폭) 기준으로 적고 K배(원본 2917px)로 환산한다. size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/world-dai-star"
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

NOTE="※출옥은 지급 개수, 소당첨 경유 시 V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음"
NOTE2="※출옥은 지급 개수, V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음"

# ── 번역본 1: 기본 정보 ──
K=1.2487
cmds=()
cap 900 45 535 162 72 "기본 정보" "제목"
cap 78 245 449 135 40 "대당첨\n확률" "대당첨 확률 라벨"
cap 535 245 422 64 32 "통상 시" "통상 시 라벨"
cap 535 313 422 66 32 "RUSH 중" "RUSH 중 라벨"
cap 78 386 879 67 32 "RUSH 돌입률" "돌입률 라벨"
cap 85 535 435 56 26 "월드 다이스타 RUSH" "RUSH 이름"
cap 535 460 422 64 32 "RUSH 횟수" "RUSH 횟수 라벨"
cap 535 530 422 66 32 "RUSH 계속률" "계속률 라벨"
cap 78 601 879 67 32 "카운트 수" "카운트 라벨"
cap 78 676 879 67 32 "상품구 수" "상품구 라벨"
cap 570 762 360 76 30 "대당첨 배분" "배분 제목"
cap 362 860 168 48 24 "통상 시" "통상 시 탭"
cap 948 860 168 48 24 "RUSH 중" "RUSH 중 탭"
cap 506 898 200 245 32 "710개\n+RUSH\n25%" "710 RUSH 25" "[0.55,0.2,0.0,1]"
cap 314 1138 182 140 30 "710개\n75%" "710 75" "[0.0,0.25,0.6,1]"
cap 1052 962 305 175 40 "5050개\n10%" "5050 10" "[0.45,0.2,0.4,1]"
cap 918 1142 175 130 30 "300개\n90%" "300 90" "[0.0,0.45,0.15,1]"
cap 245 1348 435 74 32 "25%로 RUSH 돌입!" "하단 설명 1"
cap 1050 1348 210 74 28 "를 노려라!" "하단 설명 2"
cap 258 1424 975 26 12 "$NOTE  ※1 5050개(1500개+710개×5)" "하단 각주"
render basic-source.jpg basic-ko.png

# ── 번역본 2: 게임 플로우 ──
K=1.21745
cmds=()
cap 860 6 680 178 66 "게임 플로우" "제목"
cap 215 206 185 58 30 "통상 시" "통상 시"
cap 1300 206 590 60 34 "월드 다이스타 RUSH (LT)" "RUSH 이름"
cap 232 678 125 44 22 "연극 SP" "연극 SP"
cap 190 1033 275 58 20 "시리우스 온 스테이지 SP" "시리우스 SP"
cap 765 595 138 50 30 "710개" "710개"
cap 722 918 262 104 28 "연출 성공으로\nRUSH 돌입!" "연출 성공"
cap 692 1268 335 118 30 "고지 방법은\n4종류 중 선택!" "고지 방법"
cap 1902 306 268 112 52 "ST 7회" "ST 7회"
cap 1942 448 185 54 24 "RUSH 계속률" "계속률 라벨"
cap 1840 504 392 172 90 "약 91%" "약 91%"
cap 1290 694 305 62 26 "RUSH 중 대당첨" "RUSH 중 대당첨"
cap 1458 1042 156 58 34 "300개" "300개"
cap 1732 1015 335 125 68 "5050개" "5050개"
cap 1436 1170 332 142 34 "특수 연출이\n발생하면…!?" "특수 연출"
cap 1240 1382 960 28 12 "$NOTE  ※ 5050개(1500개+710개×5)" "하단 각주"
render gameflow-source.jpg gameflow-ko.png

# ── 번역본 3: BONUS ──
K=1.21745
cmds=()
cap 585 228 1215 292 74 "최고의 무대를 향해…\n붙잡아라, 월드 다이스타!!" "슬로건"
cap 800 565 790 95 54 "고지 방법은 총 4종류!" "고지 방법"
cap 1925 192 240 62 26 "지급 출옥" "지급 출옥"
cap 1858 255 420 175 110 "710개" "710개"
cap 1920 444 292 60 30 "RUSH 돌입률" "돌입률"
cap 188 700 292 90 34 "일격 챌린지" "일격 챌린지"
cap 770 700 285 90 34 "연타 챌린지" "연타 챌린지"
cap 1325 700 330 90 34 "주곤 챌린지" "주곤 챌린지"
cap 1915 700 295 90 34 "유성 챌린지" "유성 챌린지"
cap 85 1230 470 60 24 "마음을 담아 일격으로 결정!" "일격 설명"
cap 665 1230 490 60 24 "버튼 연타로 RUSH를 노려라!" "연타 설명"
cap 1245 1230 490 60 24 "금 주곤 출현 시 RUSH 돌입!?" "주곤 설명"
cap 1830 1230 500 60 24 "유성 출현 시 RUSH 돌입!?" "유성 설명"
cap 560 1376 1280 66 32 "챌린지 선택 화면에서 OK 버튼을 누르면 연출 경향이 변화!?" "하단 안내"
cap 1665 1468 700 30 12 "$NOTE2" "하단 각주"
render bonus-source.jpg bonus-ko.png

# ── 번역본 4: RUSH(LT) ──
K=1.21745
cmds=()
cap 410 33 1590 130 80 "월드 다이스타 RUSH (LT)" "제목"
cap 112 1148 305 300 150 "7회" "7회"
cap 685 1084 360 72 44 "RUSH 계속률" "계속률 라벨"
cap 528 1148 705 290 190 "약 91%" "약 91%"
cap 1205 1084 790 72 48 "RUSH 중 최대 출옥" "최대 출옥 라벨"
cap 1322 1148 975 295 210 "5050개" "5050개"
cap 1735 1466 650 32 12 "※출옥은 지급 개수, V 입상이 조건  5050개(1500개+710개×5)" "하단 각주"
render rush-source.jpg rush-ko.png

# 번역본 가로 1200px로 통일(원본 2917px 폭, 비율 유지)
for translated in basic-ko.png gameflow-ko.png bonus-ko.png rush-ko.png; do
  python3 - "$ASSET_DIR/$translated" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY
done

echo "Korean PhotoCraft images written to $ASSET_DIR"
