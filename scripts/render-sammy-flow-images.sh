#!/bin/zsh
set -euo pipefail

# サミー 공식 게임 플로우 이미지 한국어 번역 스크립트(北斗の拳 暴凶星, e獣王 獅子の一撃).
# flow-source.jpg: 북두는 img/feature/shosai-pc.jpg의 게임 플로우 구간을 잘라 2배 확대, 獣王는 img/guide/gu_04.jpg 원본.
# 원본은 보존하고 flow-ko.png(폭 1600px)만 새로 만든다. 좌표는 flow-source px 기준.
PHOTOCRAFT_BIN="${PHOTOCRAFT_CLI:-/Users/oww/.local/bin/photocraft-cli}"
PROJECT_ROOT="${0:A:h:h}"
MEDIA="$PROJECT_ROOT/dist/assets/images/official"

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

W="#ffffff" K="#000000" YEL="#ffe23a"
cmds=()

# ── e獣王 獅子の一撃 ──
cap 395 20 1020 140 100 "게임 플로우" "#4a0a06" $YEL
cap 46 298 52 46 34 "좌" "#1a1a1a" $YEL
cap 820 530 58 60 34 "우" "#5a0a08" $YEL
cap 1900 300 52 46 34 "우" "#5a0a08" $YEL
cap 52 672 44 52 38 "통" "#12509c" $W
cap 52 736 44 52 38 "상" "#12509c" $W
cap 52 800 44 52 38 "시" "#12509c" $W
cap 122 578 182 56 40 "약 1/319" "#2a1206" $YEL
cap 402 490 380 52 36 "수왕 RUSH 챌린지" "#242424" $W
cap 414 824 104 36 30 "300개" "#140604" $W
cap 620 612 254 38 28 "2가지 모드 중 선택!" "#1a0c04" $W
cap 324 890 272 42 32 "최종 결전" "#561474" $W
cap 620 890 264 42 32 "패트카바 챈스" "#1a5a1c" $W
cap 322 1152 292 38 27 "하이에나에 승리하면" "#160d08" $W
cap 322 1190 292 38 27 "수왕 RUSH!?" "#160d08" $W
cap 616 1152 276 38 27 "패트램프가 켜지면" "#160d08" $W
cap 616 1190 276 38 27 "수왕 RUSH!?" "#160d08" $W
cap 1038 278 140 30 26 "계속률" "#4a1d08" $W
cap 1028 310 160 48 40 "약 50%" "#4a1d08" $W
cap 1356 262 318 50 40 "수왕 RUSH" "#7a1208" $YEL
cap 1544 344 378 72 56 "ST 100회" "#2a0c0c" $W
cap 926 538 184 38 28 "RUSH 돌입률" "#7a0a0a" $W
cap 930 578 178 74 62 "50%" "#7a0a0a" $W
cap 1512 712 396 40 29 "대당첨 후 출옥을 정하는" "#1a0808" $W
cap 1512 752 396 42 29 "수왕 JUDGEMENT로!!" "#1a0808" $W
cap 1098 812 814 74 42 "대당첨의 약 50%로 사바나 챈스 획득!!" "#5a0a08" $YEL
cap 1146 956 114 32 26 "약 33%" "#3c6e24" $W
cap 1136 988 132 36 30 "1500개" "#3c6e24" $W
cap 1322 980 106 30 26 "약 50%" "#b32a1e" $W
cap 1298 1010 152 34 30 "사바챈" "#b32a1e" $W
cap 1278 1044 190 30 23 "(평균 9800개)" "#b32a1e" $W
cap 1172 1106 106 30 26 "약 17%" "#a8701c" $W
cap 1154 1136 138 34 30 "3000개" "#a8701c" $W
cap 1478 1050 478 98 29 "추가 출옥이 이어지는 한 계속!!" "#3a0a06" $W
cap 1478 1148 478 88 56 "평균 9800개!!" "#3a0a06" $YEL
cap 640 1270 1350 38 21 "※출옥은 지급 기준 ※대당첨 출옥·시단 돌입은 V 통과 조건 ※3000개=1500개×2회 ※평균 9800개=최저 보장 4500개+추가 평균 약 5306개" $K $W
render juoh-shishi

# ── 北斗の拳 暴凶星 ──
cap 130 96 262 66 44 "주목 연출" "#0d3d85" $W
cap 140 464 236 44 32 "폭흉성 연출" "#0d4a9a" $W
cap 140 788 236 44 32 "폭흉 ZONE" "#0d4a9a" $W
cap 136 1112 240 46 32 "신권 BATTLE" "#0a3a80" $W
cap 186 1436 142 46 32 "투신화" "#0a2c63" $W
cap 1022 76 86 36 28 "우타" "#b01010" $W
cap 2496 90 86 36 28 "우타" "#b01010" $W
cap 668 112 374 42 29 "궁극 W HYPERBONUS" "#a01808" $W
cap 836 336 182 56 42 "3,000개" "#7a1004" $YEL
cap 848 690 170 54 40 "1,500개" "#7a1004" $YEL
cap 726 816 252 42 30 "권왕군 BONUS" "#a01808" $W
cap 848 1040 170 54 40 "1,500개" "#7a1004" $YEL
cap 696 1142 308 44 30 "권왕 RUSH 챌린지" "#a01808" $W
cap 556 1326 70 40 28 "실패" "#0a3c8c" $W
cap 1078 1326 74 40 28 "성공" "#b01010" $W
cap 1246 88 182 36 26 "RUSH 돌입률" "#f6e9a8" $K
cap 1468 54 652 184 112 "권왕 RUSH" "#5a0808" $YEL
cap 2160 76 306 38 25 "(ST 10회+잔여 보류 4개)" "#4a0606" $YEL
cap 1738 718 306 58 40 "RUSH 계속률" $W $K
cap 1736 800 84 96 46 "약" $W "#c01010"
cap 1766 898 292 62 22 "※10회+보류 4개 합산" "#4a0808" $W
cap 1322 1030 322 40 27 "궁극 W HYPERBONUS" "#8a0c06" $W
cap 2150 1030 282 40 30 "천랑성" "#8a0c06" $W
cap 1470 1274 204 62 44 "3,000개" "#7a1004" $YEL
cap 1896 1276 190 60 42 "1,500개" "#7a1004" $YEL
cap 2312 1276 196 60 40 "약 200개" "#7a1004" $YEL
cap 1316 1386 1182 64 40 "특투 [SPECIALBATTLE BONUS]　평균 4,500개 OVER!?" "#fbf0d4" "#9a0a0a"
cap 1660 1522 940 36 22 "※출옥은 지급 기준 ※대당첨 출옥·시단 돌입은 V 통과 조건 ※3,000개=1,500개×2회" $K $W
render hokuto-bokyosei

python3 - "$MEDIA/juoh-shishi/flow-ko.png" "$MEDIA/hokuto-bokyosei/flow-ko.png" <<'PY'
import sys
from PIL import Image
for p in sys.argv[1:]:
    im = Image.open(p).convert("RGB")
    im.resize((1600, round(im.height * 1600 / im.width)), Image.LANCZOS).save(p, optimize=True)
PY

echo "Korean PhotoCraft images written to $MEDIA"
