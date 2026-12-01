#!/bin/zsh
set -euo pipefail

# eぱちんこ押忍!番長 漢の頂 99ver. 大都技研 공식 새 스펙 99ver. 이미지 한국어 번역 스크립트.
# 원본(spec-source.png, 3836×2984, 72DPI)은 보존하고 spec-ko.png(폭 1200px)만 새로 만든다.
# 좌표는 2184px 폭 미리보기 기준이며 K배(원본 3836px)로 환산한다. size는 px 그대로.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
K=1.7564
ASSET_DIR="$PROJECT_ROOT/dist/assets/images/official/bancho-itadaki-99"

if [[ ! -x "$PHOTOCRAFT_BIN" ]]; then
  echo "PhotoCraft CLI not found: $PHOTOCRAFT_BIN" >&2
  exit 1
fi

k() { printf '%.0f' $(( $1 * K )) }

# cap x y w h size text name [fill] → 반투명 패널 + 가운데 정렬 문구(\n이 있으면 여러 줄)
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

cmds=()
cap 1115 225 660 135 88 "도전하기 쉬운" "헤드라인 1"
cap 900 360 1100 195 118 "신 스펙 등장!" "헤드라인 2"
cap 875 595 215 125 32 "정점 RUSH\n돌입률" "돌입률 라벨"
cap 1325 595 225 125 32 "정점 RUSH\n계속률" "계속률 라벨"
cap 1700 572 310 165 32 "초번장 2100\n보너스 비율" "비율 라벨"
cap 400 980 160 55 34 "스펙" "스펙 제목"
cap 170 1066 205 122 30 "대당첨\n확률" "대당첨 확률 라벨"
cap 378 1066 155 58 28 "통상 시" "통상 시 라벨"
cap 378 1126 155 60 28 "RUSH 중" "RUSH 중 라벨"
cap 170 1190 362 60 28 "RUSH 돌입률" "돌입률 표 라벨"
cap 170 1252 362 60 28 "RUSH 계속률" "계속률 표 라벨"
cap 170 1314 362 60 28 "ST 횟수" "ST 라벨"
cap 170 1376 362 60 28 "카운트 수" "카운트 라벨"
cap 170 1438 362 60 28 "상품구 수" "상품구 라벨"
cap 240 1560 480 58 28 "파칭코&스마파치 동시 등장!" "동시 등장"
cap 1345 976 290 62 34 "대당첨 배분" "배분 제목"
cap 1040 1030 115 46 24 "통상 시" "통상 시 탭"
cap 1775 1030 145 46 24 "RUSH 중" "RUSH 중 탭"
cap 1218 1116 220 178 32 "300개\n+RUSH\n33%" "300 RUSH 33" "[0.55,0.2,0.0,1]"
cap 1020 1243 172 170 30 "300개\n⇒통상\n67%" "300 통상 67" "[0.0,0.25,0.6,1]"
cap 1546 1203 192 138 32 "300개\n50%" "300 50" "[0.0,0.4,0.15,1]"
cap 1768 1193 262 152 36 "2100개\n50%" "2100 50" "[0.55,0.05,0.05,1]"
cap 985 1473 415 74 32 "33%로 RUSH 돌입!" "하단 설명 1"
cap 1578 1478 162 70 32 "50%로" "하단 설명 2"
cap 1005 1560 950 30 12 "※출옥은 지급 개수, V 입상이 조건  ※액정 표시에 따르지 않으면 본래 성능으로 유기할 수 없는 경우가 있음  ※1 2100개(1500개+300개×2)" "하단 각주"

"$PHOTOCRAFT_BIN" run "$ASSET_DIR/spec-source.png" "${cmds[@]}" --out "$ASSET_DIR/spec-ko.png" --format png >/dev/null 2>&1

# 번역본 가로 1200px로 통일(원본 3836px 폭, 비율 유지)
python3 - "$ASSET_DIR/spec-ko.png" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
im.resize((1200, round(h * 1200 / w)), Image.LANCZOS).save(sys.argv[1], optimize=True)
PY

echo "Korean PhotoCraft image written to $ASSET_DIR/spec-ko.png"
