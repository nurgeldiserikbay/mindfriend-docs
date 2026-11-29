const { chromium } = require('playwright');
const assert = require('node:assert/strict');
const { pathToFileURL } = require('node:url');
const path = require('node:path');
(async () => {
 const browser = await chromium.launch({headless:true});
 try {
  for (const width of [360, 1280]) {
   const page = await browser.newPage({viewport:{width,height:800}});
   const errors=[]; page.on('pageerror',e=>errors.push(e.message));
   for(const [file,count] of [['mockups/mobile/index.html',9],['mockups/mobile/screen-map.html',22],['mockups/admin/index.html',14]]) {
    await page.goto(pathToFileURL(path.resolve(file)).href);
    const nav=page.locator('#nav button');
    assert.equal(await nav.count(),count);
    for(let i=0;i<count;i++){
     await nav.nth(i).click();
     assert.equal(await nav.nth(i).getAttribute('aria-current'),'page');
     assert.equal(await page.locator('section h1, section h2').count(),1);
     if(file.includes('screen-map')||file.includes('admin/')){
      await page.locator('section button').click();
      assert.equal(await page.locator('#nav button[aria-current="page"]').count(),1);
     }
    }
    if(file==='mockups/mobile/index.html'){
     await page.locator('#help').click();
     assert.match(await page.locator('section h1').innerText(),/Быстрая помощь/);
     await page.locator('#disable').click();
     assert.match(await page.locator('#status').innerText(),/отключены/);
     await page.locator('section button').nth(1).click();
     assert.match(await page.locator('#status').innerText(),/отключены/);
    }
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'horizontal overflow '+file);
    assert.deepEqual(errors,[]);
    console.log('PASS',width,file,count);
   }
   await page.close();
  }
 } finally { await browser.close(); }
})().catch(e=>{console.error(e);process.exitCode=1});
