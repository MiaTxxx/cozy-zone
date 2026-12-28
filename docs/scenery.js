// The scenery follows the same season and pause controls as the title screen.
(() => {
  const hero = document.querySelector(".hero");
  const canvas = hero.querySelector(".weather");
  const ctx = canvas.getContext("2d");
  const views = [...hero.querySelectorAll("[data-view]")];
  const panorama = hero.querySelector("#panorama");
  const scroller = panorama.querySelector(".pan-scroll");
  const scenery = hero.querySelector(".scenery");
  const reduced = matchMedia("(prefers-reduced-motion:reduce)");
  let season, width, height, visible = false, frame, previous = 0, time = 0;
  const rand = (a, b) => a + Math.random() * (b - a);
  const turn = Math.PI * 2;
  const density = { spring: 78, summer: 57, autumn: 40, winter: 240 };
  const colors = {
    spring: ["#fff2ef", "#ffc5d0", "#ffdae4", "#ffaabc"],
    autumn: ["#ed6a1e", "#eeb137", "#ce3720", "#f59227"]
  };
  const petal = new Path2D("M0 7 Q-8 0 -3 -6 Q-1 -7 0 -4 Q3 -8 4 -4 Q6 1 0 7Z");
  const maple = new Path2D("M0 -10 L2 -5 4 -6 3 -1 8 -5 7 -2 10 -2 6 3 7 5 1 5 0 7 -2 5 -7 6 -6 3 -10 -1 -7 -2 -8 -5 -3 -1 -4 -6 -2 -5Z");
  const veins = new Path2D("M0 10 L0 -6 M0 4 L6 -1 M0 4 L-6 -1");
  let particles = [];

  // Draw soft-edged light once, then scale it according to distance.
  function glow(center, middle, edge) {
    const tile = document.createElement("canvas");
    tile.width = tile.height = 64;
    const paint = tile.getContext("2d");
    const light = paint.createRadialGradient(32, 32, 0, 32, 32, 32);
    light.addColorStop(0, center);
    light.addColorStop(.25, middle);
    light.addColorStop(1, edge);
    paint.fillStyle = light;
    paint.fillRect(0, 0, 64, 64);
    return tile;
  }
  const amber = glow("#ffffeb", "#ffd85880", "#ffb50c00");
  const snow = glow("#fff", "#ffffffef", "#c8e6ff00");

  // Map normalized artwork coordinates through the same cover crop as the image.
  // This keeps reflected light and lanterns attached to their sources on phones.
  const lamps = {
    spring: [[.631, .52, 35]], summer: [[.723, .427, 67]],
    winter: [[.585, .487, 79], [.538, .63, 42], [.627, .63, 42], [.966, .293, 62]]
  };
  let lights = [], ripples = [];
  function placeLight() {
    const img = hero.querySelector(".landscape.visible");
    const [px, py] = getComputedStyle(img).objectPosition.split(" ").map(parseFloat);
    const scale = Math.max(width / img.naturalWidth, height / img.naturalHeight);
    const w = img.naturalWidth * scale, h = img.naturalHeight * scale;
    const x = u => (width - w) * px / 100 + u * w;
    const y = v => (height - h) * py / 100 + v * h;
    lights = (lamps[season] || []).map(([u, v, r]) => ({ x: x(u), y: y(v), r: r * scale }));
    ripples = [];
    if (season === "spring" || season === "summer") {
      for (let i = 0; i < 90; i++) {
        const creek = season === "spring";
        const v = creek ? rand(.747, .925) : rand(.522, .89);
        const u = creek ? .185 + (v - .75) * .49 + rand(-.034, .034) : rand(.005, .436);
        if (x(u) > 0 && x(u) < width) {
          ripples.push({ x: x(u), y: y(v), phase: rand(0, turn), speed: rand(1, 2.5) });
        }
      }
    }
  }
  function shimmer() {
    ctx.fillStyle = season === "spring" ? "#fffadb" : "#ffc790";
    for (const p of ripples) {
      const t = p.speed * time + p.phase;
      const strength = Math.max(0, Math.sin(t)) ** 5;
      ctx.globalAlpha = strength * .65;
      ctx.fillRect(p.x + 6 * Math.sin(.7 * t), p.y, strength * 11, 1.3);
    }
    for (const p of lights) {
      ctx.globalAlpha = .39 + .12 * Math.sin(time * 3 + p.x) + .05 * Math.cos(time * 8);
      ctx.drawImage(amber, p.x - p.r, p.y - p.r, 2 * p.r, 2 * p.r);
    }
  }

  function scatter() {
    if (!ctx || !season || !width) return;
    placeLight();
    const count = Math.round(density[season] * Math.min(2, Math.sqrt(width * height / 760000)));
    particles = Array.from({ length: count }, () => ({
      x: rand(0, width), y: rand(0, height), depth: rand(.26, 1.1),
      phase: rand(0, turn), speed: rand(.7, 1.4), spin: rand(-1.4, 1.4), tint: Math.floor(rand(0, 4))
    }));
    draw(0);
  }

  function drift(p, dt) {
    const winter = season === "winter";
    const mapleLeaf = season === "autumn";
    const t = time * p.speed + p.phase;
    const scale = winter ? p.depth : p.depth * 1.24;
    // A gust travels across the frame. Small distant flakes move more slowly.
    const wind = Math.sin(time * .74 + p.y / 180) + .5 * Math.sin(time * 1.61 + p.x / 320);
    const swing = (mapleLeaf ? 2.1 : 1.6) * t + .65 * Math.sin(.83 * t);
    const flutter = Math.sin(swing);
    const vx = winter ? -12 + wind * 19 + 12 * flutter : -46 + wind * 39 + 57 * flutter;
    // Broad leaves glide sideways, then drop faster when they turn edge-on.
    const tilt = Math.cos(swing + .4 * Math.sin(1.9 * t));
    const vy = winter ? 54 + Math.sin(t) * 7 :
      (mapleLeaf ? 38 : 23) + 46 * (1 - tilt * tilt) + wind * 16;
    p.x += dt * scale * vx;
    p.y += dt * scale * p.speed * vy;
    if (p.y > height + 18) {
      p.y = -18;
      p.x = rand(0, width);
    }
    if (p.x < -18) p.x = width + 18;
    if (p.x > width + 18) p.x = -18;
    ctx.globalAlpha = .36 + .55 * p.depth;
    if (winter) {
      const r = 1 + 5.5 * scale ** 3;
      ctx.drawImage(snow, p.x - r, p.y - r, r * 2, r * 2);
      return;
    }
    ctx.save();
    ctx.translate(p.x, p.y);
    ctx.rotate(p.phase + flutter * 1.15 + t * p.spin);
    ctx.scale(scale * (.18 + .82 * Math.abs(tilt)), scale);
    ctx.fillStyle = colors[season][tilt < 0 ? (p.tint + 1) % 4 : p.tint];
    ctx.fill(mapleLeaf ? maple : petal);
    ctx.strokeStyle = mapleLeaf ? "#84320faf" : "#de638f8c";
    ctx.lineWidth = .85;
    ctx.stroke(mapleLeaf ? maple : petal);
    if (mapleLeaf) ctx.stroke(veins);
    ctx.restore();
  }

  function firefly(p) {
    const t = time * p.speed + p.phase;
    const x = p.x + 24 * Math.sin(.8 * t) + 10 * Math.cos(1.9 * t);
    const y = height * .44 + .49 * p.y + 14 * Math.cos(t) + 6 * Math.sin(2.1 * t);
    const pulse = (.5 + .5 * Math.sin(2.4 * t)) ** 2;
    const r = (9 + pulse * 10) * p.depth;
    ctx.globalAlpha = .1 + .88 * pulse;
    ctx.drawImage(amber, x - r, y - r, 2 * r, 2 * r);
    ctx.fillStyle = "#fffcc1";
    ctx.beginPath();
    ctx.arc(x, y, 2 * p.depth, 0, turn);
    ctx.fill();
  }

  function draw(dt) {
    time += dt;
    ctx.clearRect(0, 0, width, height);
    shimmer();
    for (const p of particles) {
      if (season === "summer") firefly(p);
      else drift(p, dt);
    }
  }

  function tick(now) {
    if (now - previous >= 1000 / 60 - 1) {
      draw(Math.min((now - previous) / 1000, .05));
      previous = now;
    }
    frame = requestAnimationFrame(tick);
  }

  function updateMotion() {
    cancelAnimationFrame(frame);
    if (ctx && visible && !document.hidden && !hero.classList.contains("still") && !document.querySelector("#trailer[open]")) {
      previous = performance.now();
      frame = requestAnimationFrame(tick);
    }
  }

  function framePanorama() {
    if (!panorama.open) return;
    // Start at the same landmark as the portrait crop, then allow native panning.
    const focus = parseFloat(getComputedStyle(hero.querySelector(".landscape.visible")).objectPosition);
    scroller.scrollLeft = (scroller.scrollWidth - scroller.clientWidth) * focus / 100;
  }

  async function updateView() {
    const next = hero.dataset.season;
    const image = views.find(view => view.dataset.view === next);
    // Leave the previous view in place while loading, even on rapid switches.
    try { await image.decode(); } catch { return; }
    if (next !== hero.dataset.season || season === next) return;
    // Restart even when the incoming image was the previous backdrop.
    // Cancel a partial fade so the outgoing layer stays opaque throughout.
    for (const view of views) {
      view.getAnimations().forEach(animation => animation.cancel());
      view.classList.toggle("previous", view !== image && view.classList.contains("visible"));
      view.classList.toggle("visible", view === image);
      view.setAttribute("aria-hidden", view !== image);
    }
    if (season && !reduced.matches && !hero.classList.contains("still")) {
      image.animate({ opacity: [0, 1] }, { duration: 650, easing: "ease-in-out" });
    }
    season = next;
    framePanorama();
    scatter();
  }

  new ResizeObserver(() => {
    width = canvas.clientWidth;
    height = canvas.clientHeight;
    // Limit GPU memory on high-density displays, especially a wide panorama.
    const ratio = Math.min(window.devicePixelRatio, 1.5, Math.sqrt(4500000 / (width * height)));
    canvas.width = Math.round(width * ratio);
    canvas.height = Math.round(height * ratio);
    ctx?.setTransform(ratio, 0, 0, ratio, 0, 0);
    scatter();
  }).observe(scenery);
  new ResizeObserver(framePanorama).observe(scroller);
  new IntersectionObserver(([entry]) => {
    visible = entry.isIntersecting;
    updateMotion();
  }).observe(scenery);
  new MutationObserver(updateView).observe(hero, { attributeFilter: ["data-season"] });
  new MutationObserver(updateMotion).observe(hero, { attributeFilter: ["class"] });
  new MutationObserver(updateMotion).observe(document.querySelector("#trailer"), { attributeFilter: ["open"] });
  document.addEventListener("visibilitychange", updateMotion);
  updateView();
})();
