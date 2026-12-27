// Temporary: small copies of the screenshots in the job log, for review.
const fs = require('fs');
const path = require('path');
const Jimp = require('jimp-compact');

const files = (dir) =>
  fs.existsSync(dir)
    ? fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
        const file = path.join(dir, entry.name);
        return entry.isDirectory() ? files(file) : [file];
      })
    : [];

(async () => {
  for (const file of files('device-check')) {
    if (file.endsWith('.png')) {
      const image = (await Jimp.read(file)).resize(420, Jimp.AUTO).quality(62);
      const data = (await image.getBufferAsync(Jimp.MIME_JPEG)).toString('base64');
      console.log(`@@IMG ${path.basename(file, '.png').replace(/[^\w-]+/g, '_')} ${data}`);
    } else if (file.endsWith('at-failure.json')) {
      const text = fs.readFileSync(file, 'utf8');
      const labels = text.match(/"(text|accessibilityText|hintText)"\s*:\s*"[^"]+"/g) ?? [];
      console.log(`@@UI ${path.basename(file)} ${labels.join(' | ')}`);
    }
  }
})();
