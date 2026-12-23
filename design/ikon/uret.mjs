// Uygulama ikonu ve açılış görseli üreticisi (A7 Parça 5).
//
//   node design/ikon/uret.mjs              önerilen seçenek (A) uygulamaya yazılır
//   node design/ikon/uret.mjs --secim B    uygulamaya B seçeneği yazılır
//
// Eklenti ve paket kullanmaz: Node 22+ ve kurulu bir Chrome/Edge yeter
// (başka yol için CHROME ortam değişkeni). Vektör çıktılar (SVG, Android
// VectorDrawable) her çalıştırmada bayt bayt aynıdır; PNG'lerin kenar
// yumuşatması tarayıcı sürümüne göre küçük farklar gösterebilir.
//
// Kaynak çizimler: A = design/assets/avatars/amblem-kitap.svg (uygulamanın ana
// ekranındaki amblem); B = design/canvas-kaynak/Oyun-Ana.dc.html logosu.
// Küçük boyda okunsun diye ince ayrıntılar (ışın, sayfa yazı çizgileri)
// sadeleştirildi. Ayet, yazı ve insan figürü yoktur.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { deflateSync } from 'node:zlib';

const here = dirname(fileURLToPath(import.meta.url));
const app = join(here, '..', '..', 'apps', 'ilim_yolu');
const res = join(app, 'android', 'app', 'src', 'main', 'res');
const assets = join(app, 'ios', 'Runner', 'Assets.xcassets');

const argv = process.argv.slice(2);
const secim = argv.includes('--secim') ? argv[argv.indexOf('--secim') + 1] : 'A';
if (!['A', 'B'].includes(secim)) throw new Error('--secim A ya da B olmalı');

// Açılış arka planı: profil yokken uygulama Cam temasıyla açılır
// (theme_providers.dart); değerler Cam gündüz/gece zemininin orta rengidir
// (design/tokens/ilim-yolu.tokens.json, themes.cam bgMid).
const SPLASH_LIGHT = '#D6EEF6';
const SPLASH_DARK = '#05223B';

// ---------------------------------------------------------------- çizimler
// Bütün koordinatlar 108×108 (Android uyarlanabilir ikon tuvali). Güvenli alan
// merkezi (54,54), yarıçapı 33 olan dairedir.
const circle = (cx, cy, r) =>
  `M${cx - r} ${cy}A${r} ${r} 0 1 1 ${cx + r} ${cy}A${r} ${r} 0 1 1 ${cx - r} ${cy}Z`;

const designs = {
  A: {
    ad: 'Turkuaz amblem',
    background: { from: '#47A29C', to: '#2C6F6B' },
    // amblem-kitap.svg koordinatları (merkez 140,130) 108 tuvaline taşınır.
    group: { scale: 0.275, x: 54 - 140 * 0.275, y: 54 - 131 * 0.275 },
    color: [
      { d: circle(140, 131, 117), stroke: '#F1DDA6', width: 4 },
      { d: 'M140 112C118 98 86 94 54 100V200C86 194 118 196 140 210C162 196 194 194 226 200V100C194 94 162 98 140 112Z', fill: '#1E5553' },
      { d: 'M140 112C122 98 94 92 64 95V186C94 182 122 187 140 200Z', fill: '#FDFBF5' },
      { d: 'M140 112C158 98 186 92 216 95V186C186 182 158 187 140 200Z', fill: '#FDFBF5' },
      { d: 'M140 112C133 107 126 103 118 100C130 112 134 132 135.5 196.5L140 200Z', fill: '#E4DCCB' },
      { d: 'M80 123C96 121 112 124 126 131M80 147C96 145 112 148 126 155M200 123C184 121 168 124 154 131M200 147C184 145 168 148 154 155', stroke: '#5E8F8C', width: 6 },
      { d: 'M152 104C156 101.5 160 100 165 98.5V208L158.5 201L152 210Z', fill: '#C8505E' },
      { d: 'M140 40C143 61 149 69 170 72C149 75 143 83 140 104C137 83 131 75 110 72C131 69 137 61 140 40Z', fill: '#F5D07C' },
    ],
    mono: [
      { d: circle(140, 131, 117), stroke: '#FFFFFF', width: 7 },
      { d: 'M135 114C118 100 92 95 62 98V188C92 184 119 189 135 201Z', fill: '#FFFFFF' },
      { d: 'M145 114C162 100 188 95 218 98V188C188 184 161 189 145 201Z', fill: '#FFFFFF' },
      { d: 'M140 40C143 61 149 69 170 72C149 75 143 83 140 104C137 83 131 75 110 72C131 69 137 61 140 40Z', fill: '#FFFFFF' },
    ],
  },
  B: {
    ad: 'Mavi yıldızlı kitap',
    background: { from: '#35C3C9', to: '#1766C0' },
    group: { scale: 0.8, x: 54 - 50 * 0.8, y: 54 - 50 * 0.8 },
    color: [
      { d: 'M50 80C43 75 32 74 22 75.5V54C32 52.5 43 53.5 50 58.5Z', fill: '#FFFFFF', stroke: '#0B2545', width: 2.8 },
      { d: 'M50 80C57 75 68 74 78 75.5V54C68 52.5 57 53.5 50 58.5Z', fill: '#FFFFFF', stroke: '#0B2545', width: 2.8 },
      { d: 'M28 62C34 61 40 61.5 45 64M28 69C34 68 40 68.5 45 71M55 64C60 61.5 66 61 72 62M55 71C60 68.5 66 68 72 69', stroke: '#8AB4D8', width: 2.2 },
      { d: 'M50 19L53.1 28.4L62 24L57.6 32.9L67 36L57.6 39.1L62 48L53.1 43.6L50 53L46.9 43.6L38 48L42.4 39.1L33 36L42.4 32.9L38 24L46.9 28.4Z', fill: '#FFD23F', stroke: '#0B2545', width: 2.6 },
    ],
    mono: [
      { d: 'M48 79C41 74.5 32 73.5 22 75V54C32 52.5 42 53.5 48 58Z', fill: '#FFFFFF' },
      { d: 'M52 79C59 74.5 68 73.5 78 75V54C68 52.5 58 53.5 52 58Z', fill: '#FFFFFF' },
      { d: 'M50 19L53.1 28.4L62 24L57.6 32.9L67 36L57.6 39.1L62 48L53.1 43.6L50 53L46.9 43.6L38 48L42.4 39.1L33 36L42.4 32.9L38 24L46.9 28.4Z', fill: '#FFFFFF' },
    ],
  },
};

// ---------------------------------------------------------------- SVG
function svgPaths(design, layer) {
  const { scale, x, y } = design.group;
  const body = design[layer]
    .map((s) => {
      const stroke = s.stroke
        ? ` stroke="${s.stroke}" stroke-width="${s.width}" stroke-linecap="round" stroke-linejoin="round"`
        : '';
      return `<path d="${s.d}" fill="${s.fill ?? 'none'}"${stroke}/>`;
    })
    .join('');
  return `<g transform="translate(${x} ${y}) scale(${scale})">${body}</g>`;
}

const gradient = (d) =>
  `<defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">` +
  `<stop offset="0" stop-color="${d.background.from}"/><stop offset="1" stop-color="${d.background.to}"/>` +
  `</linearGradient></defs>`;

/// `viewBox` 108 tuvalinin görünen kare parçası; `clip` arka plan biçimi.
function svg(design, { view = [0, 0, 108], clip = 'square', layer = 'color', back = true } = {}) {
  const [vx, vy, size] = view;
  const mid = vx + size / 2;
  let ground = '';
  if (back) {
    if (clip === 'square') ground = `<rect x="${vx}" y="${vy}" width="${size}" height="${size}" fill="url(#bg)"/>`;
    if (clip === 'circle') ground = `<circle cx="${mid}" cy="${mid}" r="${size / 2}" fill="url(#bg)"/>`;
    if (clip === 'rounded') ground = `<rect x="${vx}" y="${vy}" width="${size}" height="${size}" rx="${size * 0.22}" fill="url(#bg)"/>`;
  }
  return (
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${vx} ${vy} ${size} ${size}">` +
    gradient(design) + ground + svgPaths(design, layer) + `</svg>`
  );
}

// ------------------------------------------------------ VectorDrawable
const HEADER = '<?xml version="1.0" encoding="utf-8"?>\n<!-- design/ikon/uret.mjs üretir; elle düzenlemeyin. -->\n';
const argb = (hex) => `#FF${hex.slice(1).toUpperCase()}`;

function vdGroup(design, layer) {
  const { scale, x, y } = design.group;
  const paths = design[layer]
    .map((s) => {
      const lines = [`android:pathData="${s.d}"`];
      lines.push(`android:fillColor="${s.fill ? argb(s.fill) : '#00000000'}"`);
      if (s.stroke) {
        lines.push(
          `android:strokeColor="${argb(s.stroke)}"`,
          `android:strokeWidth="${s.width}"`,
          'android:strokeLineCap="round"',
          'android:strokeLineJoin="round"',
        );
      }
      return `        <path\n            ${lines.join('\n            ')} />`;
    })
    .join('\n');
  return (
    `    <group\n        android:scaleX="${scale}"\n        android:scaleY="${scale}"\n` +
    `        android:translateX="${+x.toFixed(3)}"\n        android:translateY="${+y.toFixed(3)}">\n` +
    `${paths}\n    </group>\n`
  );
}

const vdBackgroundPath = (design, pathData) =>
  `    <path android:pathData="${pathData}">\n` +
  '        <aapt:attr name="android:fillColor">\n' +
  '            <gradient\n                android:type="linear"\n' +
  '                android:startX="54"\n                android:startY="18"\n' +
  '                android:endX="54"\n                android:endY="90"\n' +
  `                android:startColor="${argb(design.background.from)}"\n` +
  `                android:endColor="${argb(design.background.to)}" />\n` +
  '        </aapt:attr>\n    </path>\n';

const vector = (dp, body) =>
  HEADER +
  '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n' +
  '    xmlns:aapt="http://schemas.android.com/aapt"\n' +
  `    android:width="${dp}dp"\n    android:height="${dp}dp"\n` +
  '    android:viewportWidth="108"\n    android:viewportHeight="108">\n' +
  body +
  '</vector>\n';

// ---------------------------------------------------------------- tarayıcı
function findBrowser() {
  const list = [
    process.env.CHROME,
    'C:/Program Files/Google/Chrome/Application/chrome.exe',
    'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/usr/bin/google-chrome',
    '/usr/bin/chromium',
  ];
  const found = list.find((p) => p && existsSync(p));
  if (!found) throw new Error('Chrome/Edge bulunamadı; CHROME ortam değişkenini verin');
  return found;
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function openBrowser() {
  const profile = mkdtempSync(join(tmpdir(), 'ilim-ikon-'));
  const child = spawn(
    findBrowser(),
    ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--disable-gpu', '--no-first-run', 'about:blank'],
    { stdio: 'ignore' },
  );
  const portFile = join(profile, 'DevToolsActivePort');
  let port;
  for (let i = 0; i < 100 && !port; i++) {
    await sleep(100);
    if (existsSync(portFile)) port = readFileSync(portFile, 'utf8').split('\n')[0];
  }
  if (!port) throw new Error('Tarayıcı başlatılamadı');
  let page;
  for (let i = 0; i < 100 && !page; i++) {
    const targets = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
    page = targets.find((t) => t.type === 'page');
    if (!page) await sleep(100);
  }
  const socket = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((ok, fail) => {
    socket.onopen = ok;
    socket.onerror = fail;
  });
  let id = 0;
  const waiting = new Map();
  socket.onmessage = (event) => {
    const message = JSON.parse(event.data);
    waiting.get(message.id)?.(message);
    waiting.delete(message.id);
  };
  const send = (method, params) =>
    new Promise((ok) => {
      waiting.set(++id, ok);
      socket.send(JSON.stringify({ id, method, params }));
    });
  return {
    async evaluate(expression) {
      const answer = await send('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
      if (answer.result?.exceptionDetails) throw new Error(JSON.stringify(answer.result.exceptionDetails));
      return answer.result.result.value;
    },
    async close() {
      await send('Browser.close', {});
      socket.close();
      await new Promise((ok) => (child.exitCode !== null ? ok() : child.once('exit', ok)));
      try {
        rmSync(profile, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 });
      } catch {
        // Geçici klasör kalırsa zararsızdır.
      }
    },
  };
}

// ---------------------------------------------------------------- PNG
const crcTable = Array.from({ length: 256 }, (_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c >>> 0;
});
const crc = (bytes) => {
  let c = 0xffffffff;
  for (const b of bytes) c = crcTable[(c ^ b) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
};
function chunk(type, data) {
  const body = Buffer.concat([Buffer.from(type, 'ascii'), data]);
  const out = Buffer.alloc(body.length + 8);
  out.writeUInt32BE(data.length, 0);
  body.copy(out, 4);
  out.writeUInt32BE(crc(body), body.length + 4);
  return out;
}
/// RGBA piksellerinden PNG; `alpha: false` saydamlık kanalı olmayan RGB yazar.
function png(width, height, rgba, alpha) {
  const channels = alpha ? 4 : 3;
  const raw = Buffer.alloc((width * channels + 1) * height);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const from = (y * width + x) * 4;
      if (!alpha && rgba[from + 3] !== 255) throw new Error('Saydam piksel: alpha kanalsız yazılamaz');
      rgba.copy(raw, y * (width * channels + 1) + 1 + x * channels, from, from + channels);
    }
  }
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width, 0);
  header.writeUInt32BE(height, 4);
  header[8] = 8;
  header[9] = alpha ? 6 : 2;
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', header),
    chunk('IDAT', deflateSync(raw, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

// Sayfada çalışan yardımcı: SVG'leri ve yazıları bir tuvale çizer.
async function paint(spec) {
  const canvas = document.createElement('canvas');
  canvas.width = spec.width;
  canvas.height = spec.height;
  const c = canvas.getContext('2d', { willReadFrequently: true });
  for (const item of spec.items) {
    if (item.svg) {
      const image = new Image();
      image.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(item.svg.replace('<svg ', `<svg width="${item.w}" height="${item.h}" `));
      await image.decode();
      c.drawImage(image, item.x, item.y, item.w, item.h);
    } else if (item.fill) {
      c.fillStyle = item.fill;
      c.beginPath();
      c.roundRect(item.x, item.y, item.w, item.h, item.r ?? 0);
      c.fill();
    } else {
      c.fillStyle = item.color ?? '#10222E';
      c.font = item.font;
      c.textAlign = 'center';
      c.fillText(item.text, item.x, item.y);
    }
  }
  const data = c.getImageData(0, 0, spec.width, spec.height).data;
  let text = '';
  for (let i = 0; i < data.length; i += 0x8000) text += String.fromCharCode(...data.subarray(i, i + 0x8000));
  return btoa(text);
}

let browser;
async function render(path, width, height, items, { alpha = true } = {}) {
  const spec = { width, height, items };
  const base64 = await browser.evaluate(`(${paint.toString()})(${JSON.stringify(spec)})`);
  write(path, png(width, height, Buffer.from(base64, 'base64'), alpha));
}
const square = (path, size, source, options) =>
  render(path, size, size, [{ svg: source, x: 0, y: 0, w: size, h: size }], options);

function write(path, content) {
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, content);
}

// ---------------------------------------------------------------- çıktılar
// Uyarlanabilir ikonun maskesi ortadaki 72×72'yi gösterir.
const MASK = [18, 18, 72];
// iOS ve mağaza ikonu: maske yok; amblem tuvalin ~%85'ini doldurur.
const STORE = [16, 16, 76];

const designXmlSources = (design) => ({
  'drawable/ic_launcher_background.xml': vector(108, vdBackgroundPath(design, 'M0 0H108V108H0Z')),
  'drawable/ic_launcher_foreground.xml': vector(108, vdGroup(design, 'color')),
  'drawable/ic_launcher_monochrome.xml': vector(108, vdGroup(design, 'mono')),
  // Android 12+: 288 dp tuval, görünen daire 192 dp (108 tuvalinde r=36).
  'drawable/splash_icon.xml': vector(288, vdBackgroundPath(design, circle(54, 54, 36)) + vdGroup(design, 'color')),
});

async function writeApp(design) {
  for (const [name, xml] of Object.entries(designXmlSources(design))) write(join(res, name), xml);
  // API 24–25: hazır yuvarlak PNG.
  const legacy = svg(design, { view: [16, 16, 76], clip: 'circle' });
  for (const [density, size] of Object.entries({ mdpi: 48, hdpi: 72, xhdpi: 96, xxhdpi: 144, xxxhdpi: 192 })) {
    await square(join(res, `mipmap-${density}`, 'ic_launcher.png'), size, legacy);
  }

  const iconDir = join(assets, 'AppIcon.appiconset');
  const contents = JSON.parse(readFileSync(join(iconDir, 'Contents.json'), 'utf8'));
  const done = new Set();
  for (const image of contents.images) {
    if (done.has(image.filename)) continue;
    done.add(image.filename);
    const size = Math.round(parseFloat(image.size) * parseFloat(image.scale));
    await square(join(iconDir, image.filename), size, svg(design, { view: STORE }), { alpha: false });
  }
  const launch = svg(design, { view: MASK, clip: 'circle' });
  for (const [suffix, size] of [['', 192], ['@2x', 384], ['@3x', 576]]) {
    await square(join(assets, 'LaunchImage.imageset', `LaunchImage${suffix}.png`), size, launch);
  }
  await square(join(here, 'cikti', 'play-512.png'), 512, svg(design, { view: STORE }));
  await square(join(here, 'cikti', 'appstore-1024.png'), 1024, svg(design, { view: STORE }), { alpha: false });
}

// Seçenek dosyaları design/ikon/secenek-<a|b>/ altında her zaman üretilir.
async function writeOption(key) {
  const design = designs[key];
  const dir = join(here, `secenek-${key.toLowerCase()}`);
  write(join(dir, 'ikon.svg'), svg(design, { view: STORE }));
  write(join(dir, 'monochrome.svg'), svg(design, { view: MASK, layer: 'mono', back: false }));
  await square(join(dir, 'ikon-1024.png'), 1024, svg(design, { view: STORE }), { alpha: false });
}

async function preview() {
  const width = 1200;
  const height = 1480;
  const bold = 'bold 26px Segoe UI, sans-serif';
  const small = '18px Segoe UI, sans-serif';
  const items = [{ fill: '#FFFFFF', x: 0, y: 0, w: width, h: height }];
  const text = (value, x, y, font = small, color) => items.push({ text: value, x, y, font, color });
  const image = (source, x, y, size) => items.push({ svg: source, x, y, w: size, h: size });
  for (const [index, key] of ['A', 'B'].entries()) {
    const design = designs[key];
    const left = index * 600;
    const mid = left + 300;
    text(`Seçenek ${key}: ${design.ad}${key === 'A' ? ' (önerilen)' : ''}`, mid, 44, bold);

    image(svg(design, { view: MASK, clip: 'circle' }), left + 40, 70, 250);
    image(svg(design, { view: MASK, clip: 'rounded' }), left + 310, 70, 250);
    text('Yuvarlak maske', left + 165, 348);
    text('Yuvarlak kare maske', left + 435, 348);

    // Temalı (monochrome) ikon: sistem tek renge boyar.
    const mono = (tint) => svg(design, { view: MASK, layer: 'mono', back: false }).replaceAll('#FFFFFF', tint);
    items.push({ fill: '#CFE7E4', x: left + 90, y: 375, w: 170, h: 170, r: 85 });
    image(mono('#123B38'), left + 90, 375, 170);
    items.push({ fill: '#1D2B33', x: left + 340, y: 375, w: 170, h: 170, r: 85 });
    image(mono('#A9D6D1'), left + 340, 375, 170);
    text('Monochrome (açık)', left + 175, 572);
    text('Monochrome (koyu)', left + 425, 572);

    // 48 px: gerçek küçük boy.
    items.push({ fill: '#E8ECEF', x: left + 90, y: 595, w: 420, h: 80, r: 14 });
    image(svg(design, { view: MASK, clip: 'circle' }), left + 150, 611, 48);
    image(svg(design, { view: MASK, clip: 'rounded' }), left + 276, 611, 48);
    image(svg(design, { view: [16, 16, 76], clip: 'circle' }), left + 402, 611, 48);
    text('48 px (yuvarlak, yuvarlak kare, Android 7)', mid, 702);

    // Açılış ekranı: 360×720 dp telefonun 2/3 ölçekli görünümü.
    for (const [i, [ground, label]] of [[SPLASH_LIGHT, 'Açılış (açık)'], [SPLASH_DARK, 'Açılış (koyu)']].entries()) {
      const x = left + 50 + i * 270;
      items.push({ fill: '#3A464E', x: x - 4, y: 731, w: 238, h: 478, r: 28 });
      items.push({ fill: ground, x, y: 735, w: 230, h: 470, r: 24 });
      image(svg(design, { view: MASK, clip: 'circle' }), x + 53, 908, 123);
      text(label, x + 115, 1240);
    }
    image(svg(design, { view: STORE }), left + 200, 1262, 180);
    text('Mağaza ikonu (maskesiz)', mid, 1466);
  }
  items.push({ fill: '#D5DDE2', x: 599, y: 60, w: 2, h: 1400 });
  await render(join(here, 'onizleme.png'), width, height, items);
}

browser = await openBrowser();
try {
  await writeOption('A');
  await writeOption('B');
  await writeApp(designs[secim]);
  await preview();
} finally {
  await browser.close();
}
console.log(`İkon ve açılış görselleri üretildi (uygulanan seçenek: ${secim})`);
