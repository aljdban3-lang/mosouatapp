// يولّد أيقونة التطبيق وشاشة البداية من شعار «موسوعة الطالب» باستخدام sharp
import sharp from 'sharp';
import fs from 'node:fs';

const LOGO_URL = 'https://khaznat-altalib.vercel.app/logo-stamp.png';
const LOGO = 'assets/logo.png';

fs.mkdirSync('assets', { recursive: true });

if (!fs.existsSync(LOGO) || fs.statSync(LOGO).size === 0) {
  const res = await fetch(LOGO_URL);
  if (!res.ok) throw new Error(`logo download failed: ${res.status}`);
  fs.writeFileSync(LOGO, Buffer.from(await res.arrayBuffer()));
}

const W = '#ffffff';

// أيقونة 1024x1024 على خلفية بيضاء
await sharp(LOGO).flatten({ background: W }).resize(984, 984, { fit: 'contain', background: W })
  .extend({ top: 20, bottom: 20, left: 20, right: 20, background: W })
  .png().toFile('assets/icon.png');
fs.copyFileSync('assets/icon.png', 'assets/icon-only.png');

// الأيقونة التكيّفية لأندرويد: الشعار داخل المنطقة الآمنة (68%) وبقية الإطار شفاف
await sharp(LOGO).flatten({ background: W }).resize(696, 696, { fit: 'contain', background: W })
  .extend({ top: 164, bottom: 164, left: 164, right: 164, background: { r: 255, g: 255, b: 255, alpha: 0 } })
  .png().toFile('assets/icon-foreground.png');
await sharp({ create: { width: 1024, height: 1024, channels: 4, background: { r: 255, g: 255, b: 255, alpha: 1 } } })
  .png().toFile('assets/icon-background.png');

// شاشة بداية 2732x2732 على خلفية بيضاء
await sharp(LOGO).flatten({ background: W }).resize(1300, 1300, { fit: 'contain', background: W })
  .extend({ top: 716, bottom: 716, left: 716, right: 716, background: W })
  .png().toFile('assets/splash.png');
fs.copyFileSync('assets/splash.png', 'assets/splash-dark.png');

console.log('assets generated:', fs.readdirSync('assets'));
