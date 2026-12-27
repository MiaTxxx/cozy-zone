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
    play: "M7 4v16l13-8z", pause: "M6 5h4v14H6zM14 5h4v14h-4z",
    windows: "M2 5l9-1v7H2zM13 3.7 22 2v9h-9zM2 13h9v7l-9-1zM13 13h9v9l-9-1.7z",
    menu: "M3 5h18M3 12h18M3 19h18", close: "M5 5l14 14M5 19 19 5",
    flower: "M12 7C5 -4 0 11 7 11c-11 5 1 15 5 6 5 10 16-1 5-6 8 0 2-15-5-4zM12 11v2",
    sun: "M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1 1m12 12 1 1M5 19l1-1M18 6l1-1M17 12a5 5 0 1 0-10 0 5 5 0 1 0 10 0",
    leaf: "M3 21 15 9M6 18C0 4 15 7 20 3c1 12-3 18-14 15z",
    snow: "M12 2v20m-9-5L21 7M3 7l18 10M9 4l3 3 3-3M9 20l3-3 3 3M3 10l4-1-1-4m15 9-4 1 1 4M3 14l4 1-1 4M21 10l-4-1 1-4"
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
      <div class="viewer-row"><button aria-label="上一张">‹</button>
        <span aria-live="polite"></span><button aria-label="下一张">›</button>
      </div>
    </dialog>`);
  document.querySelectorAll("[data-icon]").forEach(el => el.insertAdjacentHTML("afterbegin", icon(el.dataset.icon)));

  const menu = document.querySelector(".menu");
  function setMenu(open) {
    menu.setAttribute("aria-expanded", open);
    menu.innerHTML = icon(open ? "close" : "menu");
    document.querySelector("#nav").classList.toggle("open", open);
  }
  menu.onclick = () => setMenu(menu.getAttribute("aria-expanded") !== "true");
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
    img.alt = item.dataset.caption || item.querySelector("img")?.alt || item.alt;
    viewer.querySelector("span").textContent =
      (items.length > 1 ? `${current + 1} / ${items.length}　` : "") + img.alt;
    prev.hidden = next.hidden = items.length < 2;
  }
  prev.onclick = () => showPhoto(current - 1);
  next.onclick = () => showPhoto(current + 1);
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
  const choices = document.querySelectorAll(".hero [data-choice]");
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
    if (next !== season) position = 0;
    season = next;
    if (choices.length) document.querySelector(".hero").dataset.season = season;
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
  choices.forEach(b => b.onclick = () => {
    needsGesture = false;
    selectSeason(b.dataset.choice);
  });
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

  if (page !== "index") return;

  const clips = document.querySelectorAll(".feature video");
  function pauseClips(except) {
    clips.forEach(clip => { if (clip !== except) clip.pause(); });
  }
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
  const weather = hero.querySelector(".weather");
  const motion = hero.querySelector(".motion");
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  function setMotion(paused) {
    hero.classList.toggle("still", paused);
    motion.innerHTML = icon(paused ? "play" : "pause");
    motion.setAttribute("aria-label", paused ? "播放景色动效" : "暂停景色动效");
  }
  motion.onclick = () => setMotion(!hero.classList.contains("still"));
  reduced.addEventListener("change", () => setMotion(reduced.matches));
  setMotion(reduced.matches);
  for (let n = 0; n < 32; n++) {
    const petal = document.createElement("i");
    petal.style.left = Math.random() * 105 - 5 + "%";
    petal.style.animationDelay = -Math.random() * 16 + "s";
    petal.style.animationDuration = 7 + Math.random() * 10 + "s";
    petal.style.setProperty("--size", 4 + Math.random() * 7 + "px");
    weather.append(petal);
  }
})();
