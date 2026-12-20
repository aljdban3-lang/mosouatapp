#!/usr/bin/env bash
# يولّد أيقونة التطبيق وشاشة البداية من شعار «موسوعة الطالب» المضمّن في assets/logo.b64.part*
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p assets

if [ -f assets/logo.jpg ] && [ ! -s assets/logo.jpg ]; then
  rm -f assets/logo.jpg
fi

if [ ! -f assets/logo.jpg ]; then
  if [ -f assets/logo.b64 ]; then
    base64 -d assets/logo.b64 > assets/logo.jpg
  elif ls assets/logo.b64.part* >/dev/null 2>&1; then
    cat assets/logo.b64.part* | tr -d '\n' | base64 -d > assets/logo.jpg
  fi
fi

if [ ! -f assets/logo.jpg ]; then
  echo "logo source missing" >&2
  exit 1
fi

if command -v magick >/dev/null 2>&1; then
  IM="magick"
else
  IM="convert"
fi

# أيقونة 1024x1024 على خلفية بيضاء
$IM assets/logo.jpg -resize 984x984 -background white -gravity center -extent 1024x1024 assets/icon.png
cp assets/icon.png assets/icon-only.png

# طبقات الأيقونة التكيّفية لأندرويد (الشعار داخل المنطقة الآمنة 68%)
$IM assets/logo.jpg -fuzz 10% -transparent white -resize 696x696 -background none -gravity center -extent 1024x1024 assets/icon-foreground.png
$IM -size 1024x1024 xc:white assets/icon-background.png

# شاشة بداية 2732x2732 على خلفية بيضاء
$IM assets/logo.jpg -resize 1300x1300 -background white -gravity center -extent 2732x2732 assets/splash.png
cp assets/splash.png assets/splash-dark.png

echo "assets generated:"
ls -l assets
