#!/bin/bash
# キャラ1人ぶんのシート(assets/sprites/<id>/ の8枚、または正面だけの4枚)を、img/dot/<id>_<向き><動き>_<番号>.webp に切り分ける。
# 使い方: bash tools/sprites/slice_char.sh <id> [体の大きさの倍率(ふつう1、子ども0.86、大柄1.04など)]
# 向き:f=正面(相手のとき)、b=後ろ姿(自分のとき)。動き:i=立ち8、a=攻撃12、s=必殺と強化8、h=やられと勝ち8
set -e
id=$1; k=${2:-1}; d=assets/sprites/$id; here=$(dirname "$0")
for spec in "01-front-idle fi 4 2" "02-front-attack fa 6 2" "03-front-special fs 4 2" "04-front-hit-victory fh 4 2" "05-back-idle bi 4 2" "06-back-attack ba 6 2" "07-back-special bs 4 2" "08-back-hit-victory bh 4 2"; do
  set -- $spec
  [ -f "$d/$1.png" ] || continue
  python3 "$here/slice.py" "$d/$1.png" $3 $4 img/dot/kaji_b_1.webp "img/dot/${id}_$2_" 543 91 150 $k
done
