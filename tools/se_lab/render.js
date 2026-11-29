const { chromium } = require('playwright'); const fs = require('fs');
(async () => { const b = await chromium.launch(); const p = await b.newPage();
  p.on('pageerror', (e) => console.log('ERR', e.message));
  await p.goto('file://' + __dirname + '/pukun.html');
  for (const k of ['g1_red','g1_orange','g1_green','g1_blue','g1_white','g2_red','g2_orange','g2_green','g2_blue','g2_white']) { const s = await p.evaluate((k) => render(k), k); fs.writeFileSync(`${__dirname}/pukun_${k}.wav`, Buffer.from(s, 'base64')); }
  await b.close(); })();
