#!/usr/bin/env bash
# يولّد أيقونة التطبيق وشاشة البداية من شعار «موسوعة الطالب»
# المصدر: assets/logo.png إن وُجد، وإلا يُجلب من موقع الخزنة الرسمي.
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p assets

if [ ! -s assets/logo.png ]; then
  curl -fsSL --retry 3 --max-time 60 \
    "https://khaznat-altalib.vercel.app/logo-stamp.png" -o assets/logo.png
fi

if [ ! -s assets/logo.png ]; then
  echo "logo source missing" >&2
  exit 1
fi

if command -v magick >/dev/null 2>&1; then
  IM="magick"
else
  IM="convert"
fi

# أيقونة 1024x1024 على خلفية بيضاء
$IM assets/logo.png -background white -alpha remove -alpha off -resize 984x984 \
  -background white -gravity center -extent 1024x1024 assets/icon.png
cp assets/icon.png assets/icon-only.png

# طبقات الأيقونة التكيّفية لأندرويد (الشعار داخل المنطقة الآمنة 68%)
$IM assets/logo.png -fuzz 10% -transparent white -resize 696x696 \
  -background none -gravity center -extent 1024x1024 assets/icon-foreground.png
$IM -size 1024x1024 xc:white assets/icon-background.png

# شاشة بداية 2732x2732 على خلفية بيضاء
$IM assets/logo.png -background white -alpha remove -alpha off -resize 1300x1300 \
  -background white -gravity center -extent 2732x2732 assets/splash.png
cp assets/splash.png assets/splash-dark.png

echo "assets generated:"
ls -l assets
