#!/bin/zsh
set -euo pipefail

# P Re:ゼロ season2 249ver. 大都技研 공식 기본 정보 이미지(249ver./129ver. 비교) 한국어 번역 스크립트.
# 원본(spec-source.jpg, 1920×1162, 72DPI)은 보존하고 249ver. 쪽(왼쪽 절반)만 잘라 spec-ko.png를 만든다.
# 좌표는 원본 픽셀 기준(K=1). size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/rezero-s2-249"

if [[ ! -x "$PHOTOCRAFT_BIN" ]]; then
  echo "PhotoCraft CLI not found: $PHOTOCRAFT_BIN" >&2
  exit 1
fi

# cap x y w h size text name [fill] → 반투명 패널 + 가운데 정렬 문구(\n이 있으면 여러 줄)
cap() {
  local x=$1 y=$2 w=$3 h=$4 size=$5 text="$6" name="$7" fill="${8:-[0.02,0.12,0.28,1]}"
  cmds+=(--cmd shape.create --params "{\"kind\":\"roundedRect\",\"rect\":[$x,$y,$w,$h],\"radii\":6,\"fill\":$fill,\"stroke\":{\"width\":2,\"color\":\"#ffd84a\",\"opacity\":100,\"align\":\"inside\"},\"name\":\"$name 패널\"}")
  if [[ "$text" == *'\n'* ]]; then
    local pad=$(( size / 4 ))
    cmds+=(--cmd type.create --params "{\"box\":[$(( x + pad )),$(( y + pad )),$(( w - 2 * pad )),$(( h - 2 * pad ))],\"text\":\"$text\",\"font\":\"NanumGothic\",\"size\":$size,\"color\":\"#ffffff\",\"align\":\"center\",\"name\":\"$name\"}")
  else
    local cx=$(( x + w / 2 )) base=$(( y + h / 2 + size * 35 / 100 ))
    cmds+=(--cmd type.create --params "{\"x\":$cx,\"y\":$base,\"text\":\"$text\",\"font\":\"NanumGothic\",\"size\":$size,\"color\":\"#ffffff\",\"align\":\"center\",\"name\":\"$name\"}")
  fi
}

cmds=()
# 스펙표 라벨
cap 186 198 226 86 30 "대당첨\n확률" "대당첨 확률 라벨"
cap 420 197 205 42 28 "통상 시" "통상 시 라벨"
cap 420 246 205 40 28 "RUSH 중" "RUSH 중 라벨"
cap 186 293 438 43 30 "RUSH 돌입률" "돌입률 라벨"
cap 186 342 438 43 30 "RUSH 계속률" "계속률 라벨"
cap 186 391 438 43 30 "ST 횟수" "ST 라벨"
cap 186 441 438 43 30 "카운트 수" "카운트 라벨"
cap 186 490 438 43 30 "상품구 수" "상품구 라벨"
# 대당첨 배분
cap 405 572 235 36 26 "대당첨 배분" "배분 제목"
cap 258 598 88 28 17 "통상 시" "통상 시 탭"
cap 696 598 110 30 17 "RUSH 중" "RUSH 탭"
cap 230 773 96 22 13 "600개→통상" "통상 600개"
cap 364 777 104 22 13 "600개+RUSH" "RUSH 600개"
cap 588 702 60 18 12 "(240개)" "240개"
cap 738 655 62 20 14 "초강욕" "초강욕"
cap 716 750 104 20 13 "(2400개+α)" "2400개"
cap 558 772 126 24 15 "Re:제로 BONUS" "Re:제로 BONUS"
cap 586 838 68 22 13 "(1200개)" "1200개"
# 강욕 프리즈
cap 445 897 146 30 21 "강욕 프리즈" "강욕 프리즈 제목"
cap 362 942 500 106 24 "초강욕 2400BONUS 중에는 약 25%로\n강욕 프리즈! 발생할 때마다\n1200개 상승!?" "프리즈 설명"
cap 380 1073 450 20 12 "※1: 2400개(1200개+600개×2)  ※2: 1200개(600개×2)" "하단 각주"

"$PHOTOCRAFT_BIN" run "$ASSET_DIR/spec-source.jpg" "${cmds[@]}" --out "$ASSET_DIR/spec-ko-full.png" --format png >/dev/null

# 249ver. 쪽(왼쪽 절반)만 잘라 사이트용 번역본으로 사용
python3 - "$ASSET_DIR/spec-ko-full.png" "$ASSET_DIR/spec-ko.png" <<'PY'
import sys
from PIL import Image
Image.open(sys.argv[1]).convert("RGB").crop((138, 28, 902, 1112)).save(sys.argv[2], optimize=True)
PY
rm -f "$ASSET_DIR/spec-ko-full.png"

echo "Korean PhotoCraft image written to $ASSET_DIR/spec-ko.png"
