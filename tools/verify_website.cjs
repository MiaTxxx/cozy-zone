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
  async function checkWidth(label) {
    const [width, content] = await page.evaluate(() => [innerWidth, document.documentElement.scrollWidth]);
    assert.equal(content, width, label + " overflows at " + width);
  }
  for (const file of pages) {
    await page.goto(site + file);
    assert.equal(await page.locator("h1").count(), 1);
    const links = await page.locator("a[href]").evaluateAll(anchors => anchors.map(a => a.href));
    for (const url of links.filter(url => url.startsWith(site))) {
      const [target, fragment] = url.slice(site.length).split("#");
      assert.ok(pages.includes(target) || target === "trailer.mp4", url);
      if (fragment) assert.ok(fs.readFileSync(path.join(root, target), "utf8").includes('id="' + fragment + '"'), url);
    }
    // Long commands and paths must scroll within their own boxes.
    await page.locator("details").evaluateAll(nodes => nodes.forEach(el => el.open = true));
    for (const width of [320, 390, 768, 1024, 1440]) {
      await page.setViewportSize({ width, height: 844 });
      await checkWidth(file);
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
  }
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
  // The status widget must support HTTPS deployments without sending mixed-content requests.
  await page.route(site + "multiplayer.html", route => route.fulfill({
    contentType: "text/html",
    body: fs.readFileSync(path.join(root, "multiplayer.html"), "utf8")
      .replace(/data-health="[^"]+"/, 'data-health="https://example.test/health"')
  }));
  await page.route("https://example.test/health", route => route.fulfill({
    json: { status: "ok", online_players: 0, max_players: 200, season: "spring", year: 1, day: 2, weather: "sunny" }
  }));
  await page.reload();
  await page.getByText("在线 0 / 200 人 · 第 1 年春 2 日 晴").waitFor();
  await page.route("https://example.test/health", route => route.fulfill({ status: 503 }));
  await page.reload();
  await page.getByText("暂时查不到在线人数", { exact: false }).waitFor();
  assert.deepEqual(errors, []);
  console.log("PASS navigation, seasons, routes, gallery, atlas, controls, downloads and multiplayer");
}

(async () => {
  const browser = await chromium.launch({ channel: process.env.BROWSER_CHANNEL });
  try { await run(browser); } finally { await browser.close(); }
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
