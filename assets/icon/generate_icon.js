// Notice 101 launcher icon generator — pure Node, no deps.
// Design: teal rounded-square notice board, white board card, teal text
// lines, red pin. Canonical render at 1024 then downscaled by area sampling.
const fs = require('fs'), path = require('path'), zlib = require('zlib');

// ---------- PNG encode ----------
const CRC_T = (() => { const t = new Uint32Array(256); for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xffffffff; for (let i = 0; i < buf.length; i++) c = CRC_T[(c ^ buf[i]) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; }
function chunk(type, data) { const b = Buffer.alloc(12 + data.length); b.writeUInt32BE(data.length, 0); b.write(type, 4); data.copy(b, 8); b.writeUInt32BE(crc32(b.subarray(4, 8 + data.length)), 8 + data.length); return b; }
function encodePNG(w, h, rgba) {
  const raw = Buffer.alloc(h * (1 + w * 4));
  for (let y = 0; y < h; y++) { raw[y * (1 + w * 4)] = 0; rgba.copy(raw, y * (1 + w * 4) + 1, y * w * 4, (y + 1) * w * 4); }
  const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4); ihdr[8] = 8; ihdr[9] = 6; // 8-bit RGBA
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ihdr), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}

// ---------- pixel buffer ----------
class Img { constructor(w, h) { this.w = w; this.h = h; this.d = Buffer.alloc(w * h * 4); } set(x, y, r, g, b, a = 255) { if (x < 0 || y < 0 || x >= this.w || y >= this.h) return; const i = (y * this.w + x) * 4; const fa = a / 255; const da = this.d[i + 3] / 255; const oa = fa + da * (1 - fa); if (oa <= 0) return; this.d[i] = (r * fa + this.d[i] * da * (1 - fa)) / oa; this.d[i + 1] = (g * fa + this.d[i + 1] * da * (1 - fa)) / oa; this.d[i + 2] = (b * fa + this.d[i + 2] * da * (1 - fa)) / oa; this.d[i + 3] = oa * 255; } fillRect(x, y, w, h, c) { for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) this.set(i, j, ...c); } circle(cx, cy, r, c) { for (let y = Math.floor(cy - r); y <= cy + r; y++) for (let x = Math.floor(cx - r); x <= cx + r; x++) if ((x - cx) ** 2 + (y - cy) ** 2 <= r * r) this.set(x, y, ...c); } rrect(x, y, w, h, rad, c) { // rounded rect
    const x0 = Math.floor(x), y0 = Math.floor(y), x1 = Math.ceil(x + w), y1 = Math.ceil(y + h);
    for (let j = y0; j < y1; j++) for (let i = x0; i < x1; i++) {
      const dx = Math.max(x0 + rad - i, 0, i - (x1 - 1 - rad)), dy = Math.max(y0 + rad - j, 0, j - (y1 - 1 - rad));
      if (dx * dx + dy * dy <= rad * rad || (i >= x0 + rad && i <= x1 - 1 - rad) || (j >= y0 + rad && j <= y1 - 1 - rad)) this.set(i, j, ...c);
    }
  }
  scaled(s) { const o = new Img(this.w * s, this.h * s); for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) { const sx = Math.floor(x / s), sy = Math.floor(y / s); const si = (sy * this.w + sx) * 4, di = (y * o.w + x) * 4; for (let k = 0; k < 4; k++) o.d[di + k] = this.d[si + k]; } return o; }
  png() { return encodePNG(this.w, this.h, this.d); }
}

const TEAL = [8, 145, 178], TEAL_D = [15, 37, 48], WHITE = [255, 255, 255], RED = [229, 72, 77];
function drawIcon(S, fgOnly) {
  const im = new Img(S, S);
  if (!fgOnly) im.rrect(0, 0, S, S, S * 0.22, TEAL);
  // board card (white rounded rect)
  const bw = S * 0.56, bh = S * 0.66, bx = (S - bw) / 2, by = S * 0.17;
  im.rrect(bx, by, bw, bh, S * 0.08, WHITE);
  // red pin
  im.circle(S * 0.5, S * 0.24, S * 0.05, RED);
  // teal text lines inside board
  const lx = bx + bw * 0.14, lw = bw * 0.72, ly = by + bh * 0.24, lh = bh * 0.09, gap = bh * 0.14;
  for (let i = 0; i < 3; i++) im.rrect(lx + (i === 2 ? bw * 0.18 : 0), ly + i * (lh + gap), lw - (i === 2 ? bw * 0.18 : 0), lh, lh / 2, TEAL);
  // bottom accent bar on board
  im.rrect(bx + bw * 0.14, by + bh - bh * 0.16, bw * 0.4, bh * 0.05, bh * 0.025, TEAL_D);
  return im;
}

const root = process.cwd();
// canonical 1024px source asset
put('assets/icon/notice_101_icon_1024.png', drawIcon(1024));
const jobs = [];
function put(rel, img) { const p = path.join(root, rel); fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, img.png()); console.log('wrote', rel, img.w + 'x' + img.h); }

// Android legacy mipmaps (full-bleed teal square)
for (const [dpi, s] of [['mdpi', 48], ['hdpi', 72], ['xhdpi', 96], ['xxhdpi', 144], ['xxxhdpi', 192]])
  put(`android/app/src/main/res/mipmap-${dpi}/ic_launcher.png`, drawIcon(s).scaled(Math.max(1, Math.round(1024 / s))).scaled(1) && nearest(drawIcon(1024), s));
// adaptive: foreground 432x432 transparent-safe + background color + xml
put('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png', fg432());
fs.writeFileSync(path.join(root, 'android/app/src/main/res/values/colors.xml'),
  '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#0891B2</color>\n</resources>\n');
fs.mkdirSync(path.join(root, 'android/app/src/main/res/mipmap-anydpi-v26'), { recursive: true });
fs.writeFileSync(path.join(root, 'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml'),
  '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n    <background android:drawable="@color/ic_launcher_background"/>\n    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n</adaptive-icon>\n');
// web icons
put('web/icons/Icon-192.png', nearest(drawIcon(1024), 192));
put('web/icons/Icon-512.png', nearest(drawIcon(1024), 512));
put('web/icons/Icon-maskable-192.png', fg432().scaled ? nearest(fg432(), 192) : fg432());
put('web/icons/Icon-maskable-512.png', nearest(fg432(), 512));
put('web/favicon.png', nearest(drawIcon(1024), 64));
// iOS appiconset sizes
const iosDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
for (const [nm, s] of [['Icon-App-20x20@2x.png', 40], ['Icon-App-20x20@3x.png', 60], ['Icon-App-29x29@1x.png', 29], ['Icon-App-29x29@2x.png', 58], ['Icon-App-29x29@3x.png', 87], ['Icon-App-40x40@2x.png', 80], ['Icon-App-40x40@3x.png', 120], ['Icon-App-60x60@2x.png', 120], ['Icon-App-60x60@3x.png', 180], ['Icon-App-76x76@1x.png', 76], ['Icon-App-76x76@2x.png', 152], ['Icon-App-83.5x83.5@2x.png', 167], ['Icon-App-1024x1024@1x.png', 1024]])
  put(`${iosDir}/${nm}`, nearest(drawIcon(1024), s));
// macOS appiconset (standard set)
const macDir = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
for (const [nm, s] of [['app_icon_16.png', 16], ['app_icon_16@2x.png', 32], ['app_icon_32.png', 32], ['app_icon_32@2x.png', 64], ['app_icon_128.png', 128], ['app_icon_128@2x.png', 256], ['app_icon_256.png', 256], ['app_icon_256@2x.png', 512], ['app_icon_512.png', 512], ['app_icon_512@2x.png', 1024]])
  put(`${macDir}/${nm}`, nearest(drawIcon(1024), s));
// Windows ICO (PNG-compressed entries)
const icoSizes = [16, 24, 32, 48, 64, 128, 256];
const pngs = icoSizes.map(s => ({ s, png: nearest(drawIcon(1024), s).png() }));
const header = Buffer.alloc(6), entries = [];
header.writeUInt16LE(0, 0); header.writeUInt16LE(1, 2); header.writeUInt16LE(pngs.length, 4);
let off = 6 + pngs.length * 16;
for (const p of pngs) { const e = Buffer.alloc(16); e[0] = p.s >= 256 ? 0 : p.s; e[1] = e[0]; e[2] = 0; e[3] = 0; e.writeUInt16LE(1, 4); e.writeUInt16LE(32, 6); e.writeUInt32LE(p.png.length, 8); e.writeUInt32LE(off, 12); entries.push(e); off += p.png.length; }
fs.writeFileSync(path.join(root, 'windows/runner/resources/app_icon.ico'), Buffer.concat([header, ...entries, ...pngs.map(p => p.png)]));
console.log('wrote windows/runner/resources/app_icon.ico');
console.log('DONE');

function nearest(img, s) { const o = new Img(s, s); const k = img.w / s; for (let y = 0; y < s; y++) for (let x = 0; x < s; x++) { const sx = Math.min(img.w - 1, Math.floor((x + 0.5) * k)), sy = Math.min(img.h - 1, Math.floor((y + 0.5) * k)); const si = (sy * img.w + sx) * 4, di = (y * s + x) * 4; for (let c = 0; c < 4; c++) o.d[di + c] = img.d[si + c]; } return o; }
function fg432() { // adaptive foreground: symbol only, centered in safe zone, transparent bg
  const S = 432, im = new Img(S, S);
  // reuse drawIcon geometry scaled into central 66%: draw on temp then blit center-cropped? Simpler: draw symbol manually scaled.
  const sc = S / 1024;
  const tmp = drawIcon(1024, true); // symbol incl. no bg — but drawIcon(fgOnly) still draws board etc on transparent
  // blit tmp scaled by nearest into im at offset to fit 66% safe zone: symbol occupies ~full 1024; scale to ~0.62 of S
  const tw = Math.round(S * 0.66), th = Math.round(S * 0.66), ox = (S - tw) / 2, oy = (S - th) / 2;
  for (let y = 0; y < th; y++) for (let x = 0; x < tw; x++) {
    const sx = Math.min(1023, Math.floor(x / tw * 1024)), sy = Math.min(1023, Math.floor(y / th * 1024));
    const si = (sy * 1024 + sx) * 4, di = ((y + oy) * S + (x + ox)) * 4;
    for (let c = 0; c < 4; c++) im.d[di + c] = tmp.d[si + c];
  }
  return im;
}
