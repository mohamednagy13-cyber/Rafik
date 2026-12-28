// Draws the app icon in every size, from the drawing below.
// Run from flutter_app with Playwright installed: node tool/build_app_icon.js
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const gold = `<linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="#FBE9BE"/><stop offset=".45" stop-color="#DDB468"/><stop offset="1" stop-color="#A97830"/></linearGradient>`;
const defs = `<defs>${gold}
<radialGradient id="r" cx=".5" cy=".36" r=".78"><stop offset="0" stop-color="#5A4524"/><stop offset=".5" stop-color="#20180E"/><stop offset="1" stop-color="#0A0806"/></radialGradient>
<linearGradient id="l" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3A332A"/><stop offset="1" stop-color="#16120E"/></linearGradient>
<linearGradient id="k" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#211C16"/><stop offset="1" stop-color="#080604"/></linearGradient></defs>`;

// The Kaaba seen from a corner, with its gold belt and door.
const kaaba = `<path d="M54 25 80 37 54 49 28 37z" fill="#5A4E3D"/>
<path d="M28 37 54 49V85L28 72z" fill="url(#l)"/><path d="M80 37 54 49V85L80 72z" fill="url(#k)"/>
<path d="M28 44.5 54 56.5V63.5L28 51.5z" fill="url(#g)"/><path d="M80 44.5 54 56.5V63.5L80 51.5z" fill="#B98A41"/>
<path d="M61.5 81.4V68.5L69 65V77.7z" fill="url(#g)"/>
<path d="M28 37 54 25 80 37V72L54 85 28 72zM28 37 54 49 80 37M54 49V85" fill="none" stroke="url(#g)" stroke-width="1.5" stroke-linejoin="round"/>`;

/** The mark at a scale, on black cloth, a rounded tile, or nothing. */
function svg({ scale, ground = true, radius = 0 }) {
  const cloth = ground ? `<rect width="108" height="108" rx="${radius}" fill="url(#r)"/>` : '';
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108">${defs}${cloth}<g transform="translate(54 54) scale(${scale}) translate(-54 -55)">${kaaba}</g></svg>`;
}

const full = svg({ scale: 1.28 });
const safe = svg({ scale: 1.02 }); // inside the circle that masks may cut
const jobs = [];
const add = (file, size, drawing) => jobs.push({ file, size, drawing });

add('assets/images/icon-512.png', 512, full);
add('assets/images/icon-maskable-512.png', 512, safe);
add('assets/images/logo.png', 384, svg({ scale: 1.28, radius: 25 }));
for (const [folder, size, foreground] of [
  ['mdpi', 48, 108], ['hdpi', 72, 162], ['xhdpi', 96, 216], ['xxhdpi', 144, 324], ['xxxhdpi', 192, 432],
]) {
  const res = 'android/app/src/main/res';
  add(`${res}/mipmap-${folder}/ic_launcher.png`, size, svg({ scale: 1.28, radius: 22 }));
  add(`${res}/drawable-${folder}/ic_launcher_foreground.png`, foreground, svg({ scale: 1.02, ground: false }));
}
const ios = 'ios/Runner/Assets.xcassets';
for (const name of fs.readdirSync(`${ios}/AppIcon.appiconset`)) {
  const m = name.match(/-([\d.]+)x[\d.]+@(\d)x\.png$/);
  if (m) add(`${ios}/AppIcon.appiconset/${name}`, Math.round(m[1] * m[2]), full);
}
for (const [suffix, size] of [['', 168], ['@2x', 336], ['@3x', 504]]) {
  add(`${ios}/LaunchImage.imageset/LaunchImage${suffix}.png`, size, svg({ scale: 1.28, ground: false }));
}
for (const size of [192, 512]) {
  add(`web/icons/Icon-${size}.png`, size, full);
  add(`web/icons/Icon-maskable-${size}.png`, size, safe);
}
add('web/favicon.png', 192, svg({ scale: 1.3, radius: 22 }));
add('../icon-192.png', 192, full);
add('../icon-512.png', 512, full);
add('../icon-maskable-512.png', 512, safe);

(async () => {
  fs.writeFileSync('design/rafik_mark.svg', full);
  const browser = await chromium.launch();
  const page = await browser.newPage();
  for (const { file, size, drawing } of jobs) {
    await page.setViewportSize({ width: size, height: size });
    await page.setContent(`<style>*{margin:0}svg{display:block;width:${size}px;height:${size}px}</style>${drawing}`);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await page.screenshot({ path: file, omitBackground: true });
  }
  await browser.close();
  console.log(`${jobs.length} pictures`);
})();
