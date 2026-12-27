// Run with Node.js and playwright-core. Set BROWSER_CHANNEL=chrome or msedge
// to use an installed browser. No network access or production server needed.
const { chromium } = require("playwright-core");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const root = path.resolve(__dirname, "../docs");
const site = "https://example.test/cozy-zone/";
const pages = fs.readdirSync(root).filter(name => name.endsWith(".html"));

async function run(browser) {
  const page = await browser.newPage({ reducedMotion: "reduce" });
  page.setDefaultTimeout(5000);
  const errors = [];
  page.on("pageerror", error => errors.push(error.message));
  await page.route("**/*", route => {
    const url = route.request().url();
    const file = path.resolve(root, url.slice(site.length).split(/[?#]/)[0]);
    if (url.startsWith(site) && file.startsWith(root + path.sep) && fs.existsSync(file)) {
      return route.fulfill({ path: file });
    }
    errors.push(url);
    return route.abort();
  });
  const health = "https://8.139.5.28/health";
  await page.route(health, route => route.fulfill({
    headers: { "access-control-allow-origin": "*" },
    json: { status: "ok", online_players: 0, max_players: 200, season: "spring", day: 2, weather: "sunny" }
  }));
  async function checkWidth(label) {
    const [width, content] = await page.evaluate(() => [innerWidth, document.documentElement.scrollWidth]);
    assert.equal(content, width, label + " overflows at " + width);
  }
  for (const file of pages) {
    await page.goto(site + file);
    assert.equal(await page.locator("h1").count(), 1);
    const links = await page.locator("a[href]").evaluateAll(anchors => anchors.map(a => a.href));
    for (const url of links.filter(url => url.startsWith(site))) {
      const [target, fragment] = url.slice(site.length).replace(/\?[^#]*/, "").split("#");
      assert.ok(pages.includes(target) || target === "trailer.mp4", url);
      if (fragment) assert.ok(fs.readFileSync(path.join(root, target), "utf8").includes('id="' + fragment + '"'), url);
    }
    // Long commands and paths must scroll within their own boxes.
    await page.locator("details").evaluateAll(nodes => nodes.forEach(el => el.open = true));
    for (const width of [320, 360, 390, 768, 1024, 1191, 1440]) {
      await page.setViewportSize({ width, height: 844 });
      await checkWidth(file);
      assert.ok(await page.locator(".site-header .btn").evaluate(b => b.offsetHeight < 56), "wrapped download button at " + width);
    }
    console.log("PASS", file);
  }

  await page.setViewportSize({ width: 320, height: 700 });
  await page.goto(site + "index.html");
  await page.click(".menu");
  assert.ok(await page.isVisible("#nav"));
  await page.keyboard.press("Escape");
  assert.ok(!(await page.isVisible("#nav")));
  for (const season of ["summer", "autumn", "winter", "spring"]) {
    await page.click('[data-choice="' + season + '"]');
    assert.equal(await page.getAttribute(".hero", "data-season"), season);
    const scene = page.locator('.landscape.visible[data-view="' + season + '"]');
    await scene.waitFor();
    assert.equal(await scene.getAttribute("src"), "art/" + season + ".webp");
    assert.ok(await scene.evaluate(img => img.naturalWidth > 0 && getComputedStyle(img).filter === "none"));
    assert.equal(await page.locator('.landscape[aria-hidden="false"]').count(), 1);
  }
  // Reduced motion starts paused. Check that the canvas moves only when enabled.
  const canvasMoves = () => page.locator("canvas.weather").evaluate(async canvas => {
    const before = canvas.toDataURL();
    await new Promise(resolve => setTimeout(resolve, 175));
    return canvas.toDataURL() !== before;
  });
  assert.equal(await canvasMoves(), false);
  await page.click(".motion");
  assert.equal(await canvasMoves(), true);
  await page.click(".motion");
  assert.equal(await canvasMoves(), false);
  const videos = page.locator(".clip video, #trailer video");
  assert.equal(await videos.count(), 4);
  for (const video of await videos.all()) {
    const src = (await video.getAttribute("src")).split("?")[0];
    assert.equal(await video.getAttribute("preload"), "none");
    assert.ok(await video.evaluate(v => v.controls || v.nextElementSibling?.matches(".clip-start")));
    assert.ok(await video.evaluate(v => v.paused && !v.muted && !v.defaultMuted && v.volume > 0), src);
    // Chromium builds without AAC support can still check the MP4 audio track.
    const mp4 = fs.readFileSync(path.join(root, src));
    assert.ok(mp4.includes("soun") && mp4.includes("mp4a"), src + " missing AAC audio");
  }
  const music = page.locator("#music");
  const toggle = page.locator("#music-toggle");
  assert.ok(await music.evaluate(m => !m.src && m.paused && m.loop));
  const playing = season => page.waitForFunction(expected => {
    const m = document.querySelector("#music");
    return m.currentSrc.endsWith("/" + expected + ".mp3") && !m.paused && m.currentTime > 0.05;
  }, season);
  await toggle.click();
  await playing("spring");
  for (const season of ["summer", "autumn", "winter"]) {
    await page.click('[data-choice="' + season + '"]');
    await playing(season);
  }
  await page.evaluate(() => {
    for (const s of ["spring", "summer", "winter"]) document.querySelector('[data-choice="' + s + '"]').click();
  });
  await playing("winter");
  await page.locator('.landscape.visible[data-view="winter"]').waitFor();
  if (await page.locator("#trailer video").evaluate(v => v.canPlayType('video/mp4; codecs="avc1.64001F, mp4a.40.2"'))) {
    await page.click("#watch");
    await page.waitForFunction(() => document.querySelector("#music").paused);
    await page.keyboard.press("Escape");
    await playing("winter");
  }
  // Also cover browsers without an H.264 decoder by simulating media events.
  await page.evaluate(() => {
    const v = document.querySelector(".clip video");
    Object.defineProperty(v, "paused", { configurable: true, value: false });
    v.dispatchEvent(new Event("play"));
  });
  assert.ok(await music.evaluate(m => m.paused));
  await toggle.click();
  await page.evaluate(() => {
    const v = document.querySelector(".clip video");
    delete v.paused;
    v.dispatchEvent(new Event("ended"));
  });
  assert.ok(await music.evaluate(m => m.paused));
  assert.equal(await toggle.getAttribute("aria-pressed"), "false");
  await toggle.click();
  await playing("winter");
  await page.click(".site-header .brand");
  await page.waitForFunction(() => !document.querySelector("#music").paused ||
    document.querySelector("#music-toggle").title.includes("点击继续"));
  if (await music.evaluate(m => m.paused)) await toggle.click();
  await playing("winter");
  assert.equal(await page.getAttribute(".hero", "data-season"), "winter");
  await toggle.click();
  console.log("PASS seasonal music, video interruptions and opt-out");
  await page.goto(site + "villagers.html");
  const roster = page.locator("#roster a");
  assert.equal(await roster.count(), 14);
  for (const link of await roster.all()) {
    await link.click();
    assert.equal(await page.textContent("#name"), await link.textContent());
    assert.equal(await link.getAttribute("aria-current"), "true");
    assert.ok(await page.locator("#face").evaluate(async img => { await img.decode(); return img.naturalWidth > 0; }));
    await checkWidth("album");
  }
  await page.click("#related");
  assert.equal(await page.textContent("#name"), "梅婶");
  await page.goBack();
  assert.equal(await page.textContent("#name"), "白团");
  await page.reload();
  assert.equal(await page.textContent("#name"), "白团");
  await page.goto(site + "community.html");
  const drafts = await page.locator('a[href*="/issues/new"]').evaluateAll(links => links.map(a => a.href));
  assert.deepEqual(drafts.map(url => new URL(url).searchParams.get("title").trim()), ["【山谷作品】", "【问题反馈】", "【玩法建议】"]);
  assert.ok(drafts.every(url => new URL(url).searchParams.get("body").includes("\n")));
  await page.goto(site + "explore.html");
  assert.equal(await page.locator(".terrain button").count(), 11);
  for (const button of await page.locator(".terrain button").all()) {
    await button.click();
    assert.equal(await page.textContent(".place h2"), await button.getAttribute("aria-label"));
    assert.ok(await page.locator(".connections button").first().evaluate(b => b.offsetHeight < 60));
  }
  for (const button of await page.locator("#world-tabs button").all()) {
    await button.click();
    assert.equal(await page.locator(".map-card").count(), Number((await button.innerText()).match(/\d+/)[0]));
    await checkWidth("gallery");
  }
  await page.locator(".map-card").first().click();
  const before = await page.getAttribute("#viewer img", "src");
  await page.keyboard.press("ArrowRight");
  assert.notEqual(before, await page.getAttribute("#viewer img", "src"));
  await page.keyboard.press("Escape");
  assert.ok(!(await page.isVisible("#viewer")));
  await page.click("#story-next");
  assert.match(await page.textContent("#story-beat-label"), /第 2 幕/);
  await page.click("#story-img");
  await page.keyboard.press("ArrowRight");
  assert.match(await page.getAttribute("#viewer img", "src"), /cg_03_letter/);
  await page.keyboard.press("Escape");

  await page.goto(site + "atlas.html");
  assert.equal(await page.locator(".gifts").count(), 14);
  for (const button of await page.locator("#guide-tabs button").all()) {
    await button.click();
    await checkWidth(await button.innerText());
    if (await button.getAttribute("data-guide") === "crops") {
      await page.click('[data-season="autumn"]');
      assert.equal(await page.locator(".crop-item").count(), 4);
    }
  }
  await page.goto(site + "guide.html");
  assert.match(await page.innerText(".keys"), /M 世界地图/);
  await page.goto(site + "download.html");
  assert.match(await page.innerText(".warning"), /卸载.*清空/);
  assert.equal(await page.locator(".downloads a").count(), 2);
  assert.ok(!(await page.isVisible("#backup code")));
  await page.click("#backup summary");
  assert.match(await page.innerText("#backup"), /player_identity\.json/);
  await page.goto(site + "multiplayer.html");
  assert.doesNotMatch(await page.innerText("#state"), /在线运行中/);
  for (const button of await page.locator("#mp-tabs button").all()) {
    await button.click();
    await checkWidth(await button.innerText());
  }
  await page.click("#simulators summary");
  await page.fill("#sim-qty", "20");
  assert.equal(await page.locator("#split-result strong").first().innerText(), "6");
  await checkWidth("simulators");
  await page.getByText("运行正常", { exact: true }).waitFor();
  assert.equal(await page.textContent("#srv-players"), "0 / 200");
  assert.match(await page.textContent("#srv-date"), /春季第 2 天/);
  await page.route(health, route => route.fulfill({ status: 503, headers: { "access-control-allow-origin": "*" } }));
  await page.click("#srv-refresh");
  await page.getByText("暂不可达", { exact: true }).waitFor();
  assert.deepEqual(errors, []);
  console.log("PASS village profiles, issue drafts, navigation, seasons, routes, gallery, atlas, controls, downloads and multiplayer");
}

(async () => {
  const browser = await chromium.launch({ channel: process.env.BROWSER_CHANNEL });
  try { await run(browser); } finally { await browser.close(); }
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
