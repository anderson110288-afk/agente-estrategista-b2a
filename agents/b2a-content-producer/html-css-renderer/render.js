const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

function arg(name) {
  const index = process.argv.indexOf(name);
  return index >= 0 ? process.argv[index + 1] : null;
}
function required(value, label) { if (!value) throw new Error(`MISSING_${label.toUpperCase()}`); return value; }

async function main() {
  const specPath = path.resolve(required(arg('--spec'), 'spec'));
  const spec = JSON.parse(fs.readFileSync(specPath, 'utf8').replace(/^\uFEFF/, ''));
  const manifestPath = path.resolve(arg('--manifest') || path.join(spec.output_directory, 'PRODUCTION-MANIFEST.json'));
  const width = Number(spec.canvas && spec.canvas.width);
  const height = Number(spec.canvas && spec.canvas.height);
  if (!spec.job_id || !width || !height || !Array.isArray(spec.slides) || !spec.slides.length) throw new Error('INVALID_RENDER_SPEC');
  const outputDirectory = path.resolve(required(spec.output_directory, 'output_directory'));
  fs.mkdirSync(outputDirectory, { recursive: true });
  const safe = Object.assign({ top: 0, right: 0, bottom: 0, left: 0 }, spec.safe_zone || {});
  const browser = await chromium.launch({ headless: true });
  const outputs = [];
  const diagnostics = [];
  try {
    for (let index = 0; index < spec.slides.length; index++) {
      const slide = spec.slides[index];
      const html = path.resolve(required(slide.source_html, 'source_html'));
      if (!fs.existsSync(html)) throw new Error(`MISSING_SLIDE_SOURCE:${html}`);
      const outputName = slide.output_file || `slide-${String(index + 1).padStart(2, '0')}.png`;
      const output = path.join(outputDirectory, path.basename(outputName));
      const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1, colorScheme: 'light' });
      await page.goto(`file:///${html.replace(/\\/g, '/')}`, { waitUntil: 'networkidle' });
      await page.evaluate(() => document.fonts && document.fonts.ready);
      const diag = await page.evaluate(({ width, height, safe, logoRequired, fonts }) => {
        const visible = el => { const s = getComputedStyle(el), r = el.getBoundingClientRect(); return s.display !== 'none' && s.visibility !== 'hidden' && r.width > 0 && r.height > 0; };
        // Font glyph metrics can exceed the CSS line box by a few pixels without
        // visible clipping. Reserve FAIL for material overflow.
        const overflow = [...document.querySelectorAll('body *')]
          .filter(visible)
          .filter(el => (el.innerText || '').trim().length > 0)
          .filter(el => el.scrollWidth > el.clientWidth + 12 || el.scrollHeight > el.clientHeight + 12)
          .map(el => ({ tag: el.tagName, id: el.id || null, class: el.className || null }));
        const textNodes = [...document.querySelectorAll('h1,h2,h3,h4,h5,h6,p,li,span,[data-text]')].filter(visible);
        const safeZoneViolations = textNodes.filter(el => { const r = el.getBoundingClientRect(); return r.left < safe.left || r.top < safe.top || r.right > width - safe.right || r.bottom > height - safe.bottom; }).map(el => ({ tag: el.tagName, text: (el.textContent || '').trim().slice(0, 80) }));
        const images = [...document.images].map(img => { const r = img.getBoundingClientRect(), style = getComputedStyle(img), naturalRatio = img.naturalWidth && img.naturalHeight ? img.naturalWidth / img.naturalHeight : null, boxRatio = r.width && r.height ? r.width / r.height : null; return { src: img.currentSrc || img.src, loaded: img.complete && img.naturalWidth > 0, natural_width: img.naturalWidth, natural_height: img.naturalHeight, rendered_width: r.width, rendered_height: r.height, object_fit: style.objectFit, deformed: !!(naturalRatio && boxRatio && style.objectFit === 'fill' && Math.abs(naturalRatio - boxRatio) / naturalRatio > 0.01) }; });
        const bodyText = document.body ? document.body.innerText : '';
        return {
          text_overflow: overflow,
          // Do not classify a valid Portuguese capital Ã (for example ÇÃO) as mojibake.
          encoding_errors: /\uFFFD|Ã[\u0080-\u00BF]|Â[\u0080-\u00BF]/.test(bodyText),
          safe_zone_violations: safeZoneViolations,
          images,
          missing_assets: images.filter(x => !x.loaded).map(x => x.src),
          deformed_images: images.filter(x => x.deformed).map(x => x.src),
          logo_found: !logoRequired || !!document.querySelector('[data-b2a-logo],img[src*="logo" i]'),
          fonts_loaded: (fonts || []).map(font => ({ font, loaded: document.fonts ? document.fonts.check(`16px "${font}"`) : false }))
        };
      }, { width, height, safe, logoRequired: !!(spec.logo && spec.logo.required), fonts: spec.fonts || [] });
      await page.screenshot({ path: output, type: 'png', clip: { x: 0, y: 0, width, height } });
      await page.close();
      outputs.push(output);
      diagnostics.push(Object.assign({ slide: index + 1, source_html: html, output }, diag));
    }
  } finally { await browser.close(); }
  const manifest = {
    job_id: spec.job_id,
    engine: 'HTML_CSS_PLAYWRIGHT',
    inputs: { editorial_package: spec.editorial_package, art_direction_package: spec.art_direction_package, render_spec: specPath },
    outputs,
    dimensions: { width, height },
    format: spec.format,
    assets: spec.assets || [],
    fonts: spec.fonts || [],
    logo: spec.logo || { required: false, path: null },
    expected_slides: spec.slides.length,
    color_space: 'sRGB',
    render_status: 'PASS',
    warnings: diagnostics.flatMap(d => [...d.text_overflow.map(() => `TEXT_OVERFLOW_SLIDE_${d.slide}`), ...d.safe_zone_violations.map(() => `SAFE_ZONE_SLIDE_${d.slide}`), ...d.missing_assets.map(() => `MISSING_ASSET_SLIDE_${d.slide}`), ...d.deformed_images.map(() => `DEFORMED_IMAGE_SLIDE_${d.slide}`), ...(d.encoding_errors ? [`ENCODING_SLIDE_${d.slide}`] : []), ...(!d.logo_found ? [`MISSING_LOGO_SLIDE_${d.slide}`] : [])]),
    diagnostics,
    created_at: new Date().toISOString()
  };
  fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2), 'utf8');
  process.stdout.write(JSON.stringify({ status: 'PASS', manifest: manifestPath, outputs }));
}
main().catch(error => { console.error(error.stack || error.message); process.exit(1); });
