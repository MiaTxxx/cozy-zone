(() => {
  const page = document.body.dataset.page;
  const links = [
    ["index", "首页"], ["explore", "探索山谷"], ["atlas", "田园图鉴"],
    ["villagers", "遇见村民"], ["multiplayer", "好友联机"], ["guide", "新手指南"], ["updates", "版本动态"], ["community", "山谷社区"]
  ];
  // Keep bookmarks to the old single-page site working on GitHub Pages.
  if (page === "index") {
    const redirects = {
      story: "explore.html#story", world: "explore.html#gallery", encyclopedia: "atlas.html",
      multiplayer: "multiplayer.html", simulators: "multiplayer.html#simulators",
      deploy: "download.html", faq: "guide.html#faq"
    };
    const hash = location.hash.slice(1);
    if (Object.hasOwn(redirects, hash)) return location.replace(redirects[hash]);
  }
  const paths = {
    music: "M9 18V5l12-2v13M9 9l12-2M9 18a3.5 2.6 0 1 1-7 0 3.5 2.6 0 1 1 7 0M21 16a3.5 2.6 0 1 1-7 0 3.5 2.6 0 1 1 7 0",
    download: "M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5",
    expand: "M4 9V4h5m6 0h5v5m0 6v5h-5m-6 0H4v-5",
    play: "M7 4v16l13-8z", pause: "M6 5h4v14H6zM14 5h4v14h-4z",
    windows: "M2 5l9-1v7H2zM13 3.7 22 2v9h-9zM2 13h9v7l-9-1zM13 13h9v9l-9-1.7z",
    menu: "M3 5h18M3 12h18M3 19h18", close: "M5 5l14 14M5 19 19 5"
  };
  const icon = name => `<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"
    fill="${["play","pause","windows"].includes(name) ? "currentColor" : "none"}"
    stroke="currentColor" stroke-width="${name === "windows" ? 0 : 2.2}" stroke-linejoin="round" stroke-linecap="round">
    <path d="${paths[name]}"/></svg>`;
  const nav = links.map(([id, title]) =>
    `<a href="${id}.html" ${page === id ? 'aria-current="page"' : ''}>${title}</a>`).join("");
  document.querySelector(".site-header").innerHTML = `
    <a href="#main" class="skip">跳至正文</a>
    <div class="container bar">
      <a class="brand" href="index.html"><img src="art/cottage.png" alt="">Cozy Zone</a>
      <nav id="nav" aria-label="主导航">${nav}</nav>
      <button id="music-toggle" type="button" aria-pressed="false" aria-label="背景音乐" data-icon="music"><span>音乐</span></button>
      <audio id="music" loop preload="none"></audio>
      <a class="btn primary small" href="download.html" data-icon="download">下载游戏</a>
      <button class="menu" aria-controls="nav" aria-expanded="false" aria-label="主菜单" data-icon="menu"></button>
    </div>`;
  document.querySelector(".site-footer").innerHTML = `
    <div class="container bar">
      <a class="brand" href="index.html"><img loading="lazy" src="art/cottage.png" alt="">Cozy Zone</a>
      <a href="guide.html#faq">常见问题</a><a href="developers.html">开发与开服</a>
      <a href="community.html">作品与反馈</a>
      <a href="https://github.com/MiaTxxx/cozy-zone">GitHub ↗</a>
    </div>`;
  document.body.insertAdjacentHTML("beforeend", `
    <div class="toast" role="status"></div>
    <dialog id="viewer" aria-label="查看大图">
      <button class="close" data-icon="close" aria-label="关闭大图"></button>
      <img alt="">
      <div class="viewer-row" aria-live="polite"><button aria-label="上一张">‹</button>
        <span></span><button aria-label="下一张">›</button>
        <p></p>
      </div>
    </dialog>`);
  document.querySelectorAll("[data-icon]").forEach(el => el.insertAdjacentHTML("afterbegin", icon(el.dataset.icon)));

  const menu = document.querySelector(".menu");
  function setMenu(open) {
    menu.setAttribute("aria-expanded", open);
    menu.innerHTML = icon(open ? "close" : "menu");
    document.querySelector("#nav").classList.toggle("open", open);
  }
  menu.onclick = e => {
    const open = menu.getAttribute("aria-expanded") !== "true";
    setMenu(open);
    if (open && !e.detail) document.querySelector("#nav a").focus();
  };
  document.querySelector(".site-header").addEventListener("focusout", e => {
    if (e.relatedTarget && !e.currentTarget.contains(e.relatedTarget) && menu.getAttribute("aria-expanded") === "true") setMenu(false);
  });
  matchMedia("(max-width:1190px)").addEventListener("change", () => setMenu(false));
  document.addEventListener("keydown", e => {
    if (e.key === "Escape" && menu.getAttribute("aria-expanded") === "true") {
      setMenu(false);
      menu.focus();
    }
  });
  const toast = document.querySelector(".toast");
  let toastTimer;
  async function copy(value) {
    try {
      await navigator.clipboard.writeText(value);
      toast.textContent = "已复制到剪贴板";
    } catch {
      window.prompt("请手动复制", value);
      return;
    }
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { toast.textContent = ""; }, 2200);
  }
  const viewer = document.querySelector("#viewer");
  const [prev, next] = viewer.querySelectorAll(".viewer-row button");
  let items = [], current = 0;
  function showPhoto(index) {
    current = (index + items.length) % items.length;
    const item = items[current];
    const img = viewer.querySelector("img");
    img.src = item.dataset.lightbox || item.dataset.slide;
    img.alt = item.querySelector("img")?.alt || item.alt;
    viewer.querySelector("span").textContent =
      (items.length > 1 && !item.dataset.slide ? `${current + 1} / ${items.length}　` : "") + (item.dataset.caption || img.alt);
    viewer.querySelector("p").textContent = item.dataset.description || "";
    prev.hidden = next.hidden = items.length < 2;
  }
  prev.onclick = () => showPhoto(current - 1);
  next.onclick = () => showPhoto(current + 1);
  // A short tap, a pinch and a mostly vertical gesture should never turn a page.
  let swipe;
  const photo = viewer.querySelector("img");
  photo.addEventListener("touchstart", e => {
    swipe = e.touches.length === 1 ? e.touches[0] : null;
  }, { passive: true });
  photo.addEventListener("touchcancel", () => { swipe = null; });
  photo.addEventListener("touchend", e => {
    if (!swipe || items.length < 2) return;
    const dx = e.changedTouches[0].clientX - swipe.clientX;
    const dy = e.changedTouches[0].clientY - swipe.clientY;
    swipe = null;
    if (Math.abs(dx) > Math.max(42, Math.abs(dy) * 1.5)) showPhoto(current - Math.sign(dx));
  });
  viewer.addEventListener("close", () => {
    if (items[current]?.dataset.slide) items[current].click();
  });
  viewer.onkeydown = e => {
    if (e.key === "ArrowLeft") prev.click();
    if (e.key === "ArrowRight") next.click();
  };
  document.addEventListener("click", e => {
    if (!e.composedPath().includes(menu) && menu.getAttribute("aria-expanded") === "true") setMenu(false);
    const close = e.target.closest(".close");
    if (close) close.closest("dialog").close();
    if (e.target.matches("dialog")) e.target.close();
    const btn = e.target.closest("[data-copy]");
    if (btn) copy(btn.dataset.copy || btn.parentElement.querySelector("code").textContent);
    const shot = e.target.closest("[data-lightbox]");
    if (!shot) return;
    items = shot.dataset.group
      ? [...document.querySelectorAll(`[data-lightbox][data-group="${shot.dataset.group}"]`)] : [shot];
    if (shot.dataset.group === "story") {
      items = [...document.querySelectorAll("[data-slide]")];
      showPhoto(items.findIndex(item => item.dataset.slide === shot.dataset.lightbox));
    } else {
      showPhoto(items.indexOf(shot));
    }
    viewer.showModal();
  });
  const music = document.querySelector("#music");
  const toggle = document.querySelector("#music-toggle");
  const seasons = { spring: "春", summer: "夏", autumn: "秋", winter: "冬" };
  const choices = [...document.querySelectorAll(".hero [data-choice]")];
  const valleyChoices = [...document.querySelectorAll("[data-valley-choice]")];
  valleyChoices.forEach(b => b.onclick = () => {
    needsGesture = false;
    selectSeason(b.dataset.valleyChoice);
  });
  const track = document.querySelector(".season-switch");
  const videos = [...document.querySelectorAll("video")];
  let season = "spring", enabled = false, needsGesture = false, position = 0;

  // Keep the choice and playback position within this tab, even on back/forward.
  function rememberMusic() {
    try {
      sessionStorage.setItem("valleyMusic", JSON.stringify({
        season, enabled, position: music.dataset.season === season ? music.currentTime : 0
      }));
    } catch { /* Storage can be disabled. The switch still works locally. */ }
  }
  function restoreMusic() {
    try {
      const saved = JSON.parse(sessionStorage.getItem("valleyMusic"));
      if (saved && Object.hasOwn(seasons, saved.season)) {
        season = saved.season;
        enabled = saved.enabled === true;
        position = Number.isFinite(saved.position) ? Math.max(0, saved.position) : 0;
      }
    } catch { /* Start silently on a fresh visit. */ }
    needsGesture = false;
    if (music.dataset.season === season) music.currentTime = position;
    selectSeason(season);
  }
  function selectSeason(next) {
    if (next !== season) {
      position = 0;
      const order = Object.keys(seasons);
      track?.classList.toggle("reverse", order.indexOf(next) < order.indexOf(season));
    }
    season = next;
    document.body.dataset.valley = season;
    valleyChoices.forEach(b => b.setAttribute("aria-pressed", b.dataset.valleyChoice === season));
    document.querySelectorAll("[data-journal]").forEach(page => {
      page.hidden = page.dataset.journal !== season;
    });
    if (choices.length) {
      const selected = choices.find(b => b.dataset.choice === season);
      document.querySelector("#invitation").textContent = selected.dataset.line;
      document.querySelector(".hero").dataset.season = season;
    }
    choices.forEach(b => b.setAttribute("aria-pressed", b.dataset.choice === season));
    syncMusic();
  }
  function syncMusic() {
    const watching = videos.some(v => !v.paused && !v.ended && !v.error);
    const label = needsGesture ? "续播" : !enabled ? "音乐" : watching ? "暂停" : seasons[season] + "曲";
    toggle.setAttribute("aria-pressed", enabled && !needsGesture);
    toggle.dataset.waiting = enabled && watching;
    toggle.querySelector("span").textContent = label;
    toggle.setAttribute("aria-label", seasons[season] + "季背景音乐" + (enabled && watching ? "，视频播放期间暂停" : ""));
    toggle.title = (enabled ? "关闭" : "开启") + seasons[season] + "季背景音乐" +
      (enabled && watching ? "（视频播放中，音乐已暂停）" : "");
    if (needsGesture) {
      toggle.title = "点击继续播放" + seasons[season] + "季背景音乐";
      toggle.setAttribute("aria-label", toggle.title);
      return;
    }
    if (!enabled || watching || document.hidden) {
      music.pause();
      return;
    }
    if (music.dataset.season !== season) {
      music.pause();
      music.dataset.season = season;
      music.src = "music/" + season + ".mp3";
      if (position) music.currentTime = position;
      position = 0;
    }
    if (!music.paused) return;
    music.play().catch(error => {
      // A rapid switch, a video starting, or a hidden tab can interrupt play().
      if (error.name === "AbortError" || !music.paused) return;
      if (!enabled) return;
      // Back/forward navigation may require a fresh gesture for audio.
      needsGesture = error.name === "NotAllowedError";
      enabled = needsGesture;
      syncMusic();
      if (!needsGesture) toggle.title = "点击重试播放背景音乐";
      if (music.error) music.removeAttribute("data-season");
    });
  }
  toggle.onclick = () => {
    enabled = needsGesture || !enabled;
    needsGesture = false;
    syncMusic();
  };
  for (const v of videos) {
    for (const event of ["play", "pause", "ended", "error"]) v.addEventListener(event, syncMusic);
  }
  document.addEventListener("visibilitychange", syncMusic);
  window.addEventListener("pagehide", () => {
    rememberMusic();
    music.pause();
  });
  window.addEventListener("pageshow", e => { if (e.persisted) restoreMusic(); });
  restoreMusic();

  if (track) {
    // Move the lens during a drag, but change the music and landscape only on release.
    let drag, suppressClick = false;
    track.addEventListener("pointerdown", e => {
      const button = e.target.closest("[data-choice]");
      if (!button || !e.isPrimary || e.button !== 0) return;
      drag = { id: e.pointerId, x: e.clientX };
      suppressClick = false;
      button.setPointerCapture(e.pointerId);
    });
    function dragPosition(x) {
      const rect = track.getBoundingClientRect();
      return Math.min(choices.length - 1, Math.max(0, (x - rect.left) / rect.width * choices.length - .5));
    }
    track.addEventListener("pointermove", e => {
      if (drag?.id !== e.pointerId || (!drag.moving && Math.abs(e.clientX - drag.x) < 5)) return;
      drag.moving = true;
      track.classList.add("dragging");
      const slot = dragPosition(e.clientX);
      track.style.setProperty("--slot", slot);
      choices.forEach((b, i) => b.classList.toggle("preview", i === Math.round(slot)));
    });
    function endDrag(e) {
      if (drag?.id !== e.pointerId) return;
      const commit = drag.moving && e.type === "pointerup";
      drag = null;
      track.classList.remove("dragging");
      choices.forEach(b => b.classList.remove("preview"));
      track.style.removeProperty("--slot");
      // Touch swipes may end without a click. Commit now and ignore a trailing
      // pointer click on the captured button, while preserving keyboard clicks.
      if (commit) {
        suppressClick = true;
        const button = choices[Math.round(dragPosition(e.clientX))];
        if (e.pointerType !== "touch") button.focus({ preventScroll: true });
        needsGesture = false;
        selectSeason(button.dataset.choice);
      }
    }
    for (const type of ["pointerup", "pointercancel", "lostpointercapture"]) track.addEventListener(type, endDrag);
    choices.forEach(b => b.onclick = e => {
      if (e.detail && suppressClick) return;
      needsGesture = false;
      selectSeason(b.dataset.choice);
    });
    track.addEventListener("keydown", e => {
      const i = choices.indexOf(e.target);
      const target = { ArrowLeft: i - 1, ArrowRight: i + 1, Home: 0, End: choices.length - 1 }[e.key];
      if (target === undefined || i < 0) return;
      e.preventDefault();
      const button = choices[(target + choices.length) % choices.length];
      button.focus({ preventScroll: true });
      button.click();
    });
  }

  const clips = document.querySelectorAll(".clip video");
  function pauseClips(except) {
    clips.forEach(clip => { if (clip !== except) clip.pause(); });
  }
  const reels = document.querySelectorAll(".reels button");
  reels.forEach(button => button.onclick = () => {
    if (button.getAttribute("aria-pressed") === "true") return;
    pauseClips();
    const video = document.getElementById(button.getAttribute("aria-controls")).querySelector("video");
    if (!video.poster && video.dataset.poster) video.poster = video.dataset.poster;
    reels.forEach(other => {
      other.setAttribute("aria-pressed", other === button);
      document.getElementById(other.getAttribute("aria-controls")).hidden = other !== button;
    });
  });
  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) if (!entry.isIntersecting) entry.target.pause();
  });
  for (const clip of clips) {
    const start = clip.nextElementSibling;
    function resetClip() {
      clip.controls = false;
      start.hidden = false;
    }
    resetClip();
    start.onclick = () => {
      start.hidden = true;
      clip.controls = true;
      clip.play().catch(error => {
        if (error.name === "AbortError") return;
        resetClip();
        start.querySelector("span").lastChild.textContent = "播放失败，重试";
      });
      clip.focus();
    };
    clip.addEventListener("ended", () => {
      clip.load();
      resetClip();
      if (document.activeElement === clip) start.focus({ preventScroll: true });
    });
    clip.addEventListener("play", () => pauseClips(clip));
    observer.observe(clip);
  }
  document.addEventListener("visibilitychange", () => {
    if (document.hidden) pauseClips();
  });

  if (page !== "index") return;
  const trailer = document.querySelector("#trailer");
  const video = trailer.querySelector("video");
  document.querySelector("#watch").onclick = e => {
    e.preventDefault();
    pauseClips();
    trailer.showModal();
    video.play().catch(() => { video.controls = true; });
  };
  trailer.onclose = () => video.pause();

  const hero = document.querySelector(".hero");
  // Move the live scene and its controls so playback and user choices survive
  // opening the panorama. The native dialog handles Escape and focus isolation.
  const panorama = hero.querySelector("#panorama");
  const openPanorama = hero.querySelector(".panorama-open");
  const scenery = hero.querySelector(".scenery");
  const dock = hero.querySelector(".season-controls");
  const panScroll = panorama.querySelector(".pan-scroll");
  let pan;
  panScroll.addEventListener("pointerdown", e => {
    if (e.pointerType !== "mouse" || e.button !== 0) return;
    pan = { id: e.pointerId, x: e.clientX, left: panScroll.scrollLeft };
    panScroll.setPointerCapture(e.pointerId);
  });
  panScroll.addEventListener("pointermove", e => {
    if (pan?.id === e.pointerId) panScroll.scrollLeft = pan.left + pan.x - e.clientX;
  });
  panScroll.addEventListener("lostpointercapture", () => { pan = null; });
  openPanorama.onclick = () => {
    panScroll.append(scenery);
    panorama.append(dock, toggle);
    panorama.showModal();
  };
  panorama.addEventListener("close", () => {
    hero.prepend(scenery);
    hero.querySelector(".hero-inner").append(dock);
    music.before(toggle);
    openPanorama.focus({ preventScroll: true });
  });
  const motion = hero.querySelector(".motion");
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  function setMotion(paused) {
    hero.classList.toggle("still", paused);
    motion.innerHTML = icon(paused ? "play" : "pause");
    motion.setAttribute("aria-label", paused ? "播放景色动效" : "暂停景色动效");
    motion.title = motion.getAttribute("aria-label");
  }
  motion.onclick = () => setMotion(!hero.classList.contains("still"));
  reduced.addEventListener("change", () => setMotion(reduced.matches));
  setMotion(reduced.matches);
})();

// Bend only the backdrop at the rounded rim. Text and icons stay sharp.
(() => {
  const controls = document.querySelectorAll(".site-header .bar, .season-controls, .hero .btn, .close, .story-viewport .prev, .story-viewport .next");
  const reflective = matchMedia("(hover:hover) and (pointer:fine) and (prefers-reduced-motion:no-preference)");
  for (const el of controls) {
    el.addEventListener("pointermove", event => {
      if (!reflective.matches) return;
      const box = el.getBoundingClientRect();
      el.style.setProperty("--light", (event.clientX - box.left) / box.width * 100 + "%");
    });
    el.addEventListener("pointerleave", () => el.style.removeProperty("--light"));
  }

  // SVG backdrop displacement is an enhancement over the CSS-only tinted glass.
  if (!window.ResizeObserver || !CSS.supports("backdrop-filter", "url(#lens)") ||
      matchMedia("(prefers-reduced-transparency:reduce), (prefers-contrast:more)").matches) return;
  const ns = "http://www.w3.org/2000/svg";
  const svg = document.createElementNS(ns, "svg");
  svg.setAttribute("aria-hidden", "true");
  svg.style.cssText = "position:absolute;width:0;height:0;pointer-events:none";
  document.body.append(svg);
  const canvas = document.createElement("canvas");
  const ctx = canvas.getContext("2d");
  if (!ctx) return;

  function lensMap(w, h) {
    canvas.width = w;
    canvas.height = h;
    const map = ctx.createImageData(w, h);
    const r = h / 2;
    const rim = Math.min(16, r * .6);
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        // Nearest point on the central line of a capsule (a point for a circle).
        const dx = Math.max(r - x - .5, 0) + Math.min(w - r - x - .5, 0);
        const dy = r - y - .5;
        const distance = Math.hypot(dx, dy);
        const bend = Math.max(0, 1 - Math.abs(r - distance) / rim);
        // A curved bevel compresses the scene into the last few pixels.
        const strength = 127 * Math.pow(bend, 1.55) / Math.max(1, distance);
        const i = (y * w + x) * 4;
        map.data[i] = 128 + dx * strength;
        map.data[i + 1] = 128 + dy * strength;
        map.data[i + 3] = 255;
      }
    }
    ctx.putImageData(map, 0, 0);
    return canvas.toDataURL();
  }

  // Reuse each filter while the scenery animates. Only a size change needs a new map.
  const observer = new ResizeObserver(entries => {
    for (const { target } of entries) {
      const w = target.offsetWidth, h = target.offsetHeight;
      if (!w || !h) continue;
      const filter = svg.querySelector("#" + target.dataset.lens);
      const image = filter.querySelector("feImage");
      if (image.getAttribute("width") === String(w) && image.getAttribute("height") === String(h)) continue;
      image.setAttribute("width", w);
      image.setAttribute("height", h);
      image.setAttribute("href", lensMap(w, h));
      target.style.setProperty("--lens", "url(#" + filter.id + ")");
    }
  });
  controls.forEach((el, index) => {
    const filter = document.createElementNS(ns, "filter");
    filter.id = el.dataset.lens = "glass-rim-" + index;
    filter.setAttribute("color-interpolation-filters", "sRGB");
    filter.setAttribute("x", "0");
    filter.setAttribute("y", "0");
    filter.setAttribute("width", "100%");
    filter.setAttribute("height", "100%");
    filter.innerHTML = '<feImage result="rim" preserveAspectRatio="none"/>' +
      '<feDisplacementMap in="SourceGraphic" in2="rim" scale="39" xChannelSelector="R" yChannelSelector="G"/>';
    svg.append(filter);
    observer.observe(el, { box: "border-box" });
  });
})();
