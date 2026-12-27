(() => {
  // Trusted Let's Encrypt short-lived IP certificate served by Nginx on https://8.139.5.28/health
  // with CORS headers so GitHub Pages (HTTPS) displays live server state directly.
  const panel = document.querySelector("[data-health]");
  const endpoint = new URL(panel.dataset.health);
  const dotEl = document.querySelector("#srv-dot");
  const pillEl = document.querySelector("#srv-pill");
  const playersEl = document.querySelector("#srv-players");
  const barEl = document.querySelector("#srv-bar");
  const progressEl = document.querySelector("#srv-progress");
  const dateEl = document.querySelector("#srv-date");
  const weatherEl = document.querySelector("#srv-weather");
  const clockEl = document.querySelector("#srv-clock");
  const uptimeEl = document.querySelector("#srv-uptime");
  const acEl = document.querySelector("#srv-ac");
  const listingsEl = document.querySelector("#srv-listings");
  const state = document.querySelector("#state");
  const refreshBtn = document.querySelector("#srv-refresh");

  const seasons = {
    spring: "🌸 春季",
    summer: "☀️ 夏季",
    autumn: "🍁 秋季",
    winter: "❄️ 冬季",
  };
  const weather = {
    sunny: "☀️ 晴天",
    cloudy: "⛅ 多云",
    rainy: "🌧️ 下雨",
    thunderstorm: "⛈️ 雷阵雨",
    light_snow: "❄️ 小雪",
    heavy_snow: "🌨️ 大雪",
  };

  function fmtClock(mins) {
    const raw = Math.max(0, Math.floor(Number(mins ?? 360)));
    const h = Math.floor(raw / 60) % 24;
    const m = raw % 60;
    const period = h < 6 ? "深夜" : h < 9 ? "清晨" : h < 12 ? "上午" : h < 17 ? "午后" : h < 20 ? "傍晚" : "夜晚";
    const icon = h < 6 ? "🌙" : h < 12 ? "🕕" : h < 18 ? "🕑" : "🌆";
    return `${icon} ${String(h).padStart(2, "0")}:${String(m).padStart(2, "0")} ${period}`;
  }

  function fmtUptime(sec) {
    const s = Math.max(0, Math.floor(Number(sec || 0)));
    const d = Math.floor(s / 86400);
    const h = Math.floor((s % 86400) / 3600);
    const m = Math.floor((s % 3600) / 60);
    if (d > 0) return `⏱️ 运行 ${d} 天 ${h} 小时`;
    if (h > 0) return `⏱️ 运行 ${h} 小时 ${m} 分钟`;
    return `⏱️ 运行 ${Math.max(1, m)} 分钟`;
  }

  let pollTimer = null;
  let inFlight = false;

  async function refreshStatus(force = false) {
    if ((!force && document.hidden) || inFlight) return;
    inFlight = true;
    if (refreshBtn) {
      refreshBtn.disabled = true;
      refreshBtn.classList.add("is-spinning");
    }
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 5000);
    try {
      const response = await fetch(endpoint, { cache: "no-store", signal: controller.signal });
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const d = await response.json();
      if (d.status !== "ok" || !Number.isInteger(d.online_players) || !Number.isInteger(d.max_players)) {
        throw new Error("Invalid payload");
      }
      const cur = Math.max(0, d.online_players);
      const max = Math.max(1, d.max_players);
      const pct = Math.min(100, (cur / max) * 100);

      dotEl.className = "status-dot";
      pillEl.className = "status-pill";
      pillEl.textContent = "运行正常";
      playersEl.textContent = `${cur} / ${max}`;
      barEl.style.width = `${pct.toFixed(1)}%`;
      progressEl.setAttribute("aria-valuemax", String(max));
      progressEl.setAttribute("aria-valuenow", String(cur));
      const sLabel = seasons[d.season] || d.season || "春季";
      dateEl.textContent = `${sLabel}第 ${d.day || 1} 天`;
      weatherEl.textContent = weather[d.weather] || d.weather || "晴天";
      clockEl.textContent = fmtClock(d.clock_minutes);
      uptimeEl.textContent = fmtUptime(d.uptime_sec);
      acEl.textContent = `🛡️ 反作弊拦截 ${d.anticheat_blocks || 0} 次`;
      listingsEl.textContent = `🏪 集市寄售 ${d.listings_count || 0} 件`;

      const now = new Date();
      state.textContent = `每 30 秒自动刷新 · ${now.toTimeString().slice(0, 8)}`;
    } catch {
      dotEl.className = "status-dot is-loading";
      pillEl.className = "status-pill is-loading";
      pillEl.textContent = "暂不可达";
      state.textContent = "实时状态暂不可达，点击刷新重试";
    } finally {
      clearTimeout(timeout);
      inFlight = false;
      if (refreshBtn) {
        refreshBtn.disabled = false;
        refreshBtn.classList.remove("is-spinning");
      }
    }
  }

  function schedulePoll() {
    clearInterval(pollTimer);
    pollTimer = setInterval(() => refreshStatus(false), 30000);
  }

  if (endpoint.protocol === "https:" || location.protocol === "http:") {
    refreshStatus(true);
    schedulePoll();
    if (refreshBtn) {
      refreshBtn.addEventListener("click", () => {
        refreshStatus(true);
        schedulePoll();
      });
    }
    document.addEventListener("visibilitychange", () => {
      if (!document.hidden) refreshStatus(false);
    });
  }

  const MP_MODULES = [
    {
      id: "m1",
      label: "好友与待领箱",
      title: "唯一好友码 · 好友名片 · 个人待领箱",
      desc: "每个角色都有独立的好友码（CZ-XXXX-XXXX）。改名后好友关系与权限完整保留。",
      img: "screenshots/mp_social_hub.webp",
      cap: "联机好友中心：展示我的好友码、在线状态、外观头像名片、快捷串门与个人待领箱入口",
      bullets: [
        "输入好友码、搜索昵称，或在公共地图上点其他玩家，核对名片后发送申请。",
        "重名时昵称后会加上 #2、#3 等编号。对方下线后仍会保留编号。",
        "打开待领箱，就能拿到寄售货款、撤单余货、收获分成和比赛奖励。",
      ],
    },
    {
      id: "m2",
      label: "私人农场与权限",
      title: "谁能来到我的农场？",
      desc: "每个人都有自己的小屋和田地。你可以邀请好友串门，也可以请他们在你离线时帮忙。",
      img: "screenshots/mp_farm_perms.webp",
      cap: "在农场权限面板中选择访问模式，并为每位好友设置权限和收获分成。",
      bullets: [
        "四种访问模式：申请访问（默认）、好友自由访问、仅限邀请、禁止访问（仅暂停通行权，重开自动恢复）。",
        "进门权限与参观 / 浇水 / 种植 / 收获 / 装修 / 主人离线可进入 6 项操作权限分开管理。",
        "撤销访问权限后，访客无法继续操作，10 秒后回到自家。已经拿到的物品会保留。",
      ],
    },
    {
      id: "m2b",
      label: "双人共享仓库",
      title: "共同收成和私人存货怎么分？",
      desc: "选择“完全共享”时，农场主人与每位获授权好友各有一个专属仓库，彼此严格隔离。",
      img: "screenshots/mp_shared_chest.webp",
      cap: "同一格里的物品会分开记录共同收成和两人的个人存入量。",
      bullets: [
        "只有你们两人能查看和存取这个仓库。",
        "先取共同收成，再取自己存入的物品。对方单独存入的物品只能由对方取出。",
        "解除共享或删除好友前先预览清算清单，确认后个人存入原路退回、共同收成平分（奇数 +1 归主人）。",
      ],
    },
    {
      id: "m5a",
      label: "摆摊与交易市场",
      title: "下线以后，摊位还能卖东西吗？",
      desc: "可以。风车集市有八个摊位，和全服交易市场共用库存。离开集市或者下线后，商品仍然在售。",
      img: "screenshots/mp_market_board.webp",
      cap: "全服交易市场：支持搜索、按价格/时间排序、标注最新出货参考价（南瓜 48 G）",
      bullets: [
        "两人同时买最后一件商品时，只有买到的那位会被扣款。",
        "上架与浏览均展示最新出货箱参考价（如南瓜基础价 48 G），标价低于基础价会弹出确认提醒。",
        "成交货款与撤单余货自动进入卖家个人待领箱，离线卖家的收益在下次登录即可领取。",
      ],
    },
    {
      id: "m5b",
      label: "面对面交易",
      title: "当面交换物品",
      desc: "在公共地图上打开其他玩家的名片，发起面对面交易。",
      img: "screenshots/mp_face_trade.webp",
      cap: "面对面安全交易：双方实时查看彼此金币与物品报价，修改任何项目立即取消双方确认",
      bullets: [
        "双方同时核对对方提供的物品明细与金币金额。",
        "防调包机制：任意一方修改金币或物品，立即将双方确认状态全部重置为“等待确认”。",
        "等两人都确认，物品和金币才会一起交给对方。",
      ],
    },
    {
      id: "ac",
      label: "公平交易",
      title: "服务器怎样检查交易？",
      desc: "移动、出货和交易都会经过服务器检查。",
      img: "screenshots/mp_windmill_stalls.webp",
      cap: "风车集市里的摊位与全服交易市场共用库存。",
      bullets: [
        "检查移动距离时，会把冲刺和咖啡带来的加速算进去。",
        "成交前，服务器会核对库存和金币余额。出货时，按游戏里的价格结算。",
        "短时间内反复发送过多请求时，服务器会限制操作频率。",
      ],
    },
  ];
  // ---------------- Hybrid MP Tabs ----------------
  const mpTabs = document.getElementById("mp-tabs");
  const mpDetail = document.getElementById("mp-detail-card");
  const mpShotImg = document.getElementById("mp-shot-img");
  const mpShotCap = document.getElementById("mp-shot-cap");

  function renderMpModule(id) {
    const m = MP_MODULES.find((x) => x.id === id) || MP_MODULES[0];
    mpTabs.querySelectorAll(".tab-btn").forEach((b) => {
      b.classList.toggle("active", b.dataset.mpId === m.id);
      b.setAttribute("aria-pressed", b.dataset.mpId === m.id);
    });
    mpDetail.innerHTML = `
      <span class="pill">${m.label}</span>
      <h3 style="margin-top:12px;font-size:1.25rem;">${m.title}</h3>
      <p style="margin-top:6px;">${m.desc}</p>
      <ul class="feature-list">
        ${m.bullets.map((b) => `<li>${b}</li>`).join("")}
      </ul>
    `;
    mpShotImg.src = m.img;
    mpShotImg.alt = m.title;
    document.querySelector('#mp-shot').setAttribute("data-lightbox", m.img);
    document.querySelector('#mp-shot').setAttribute("data-caption", m.cap);
    mpShotCap.textContent = m.cap;
  }

  MP_MODULES.forEach((m) => {
    const b = document.createElement("button");
    b.type = "button";
    b.className = "tab-btn";
    b.dataset.mpId = m.id;
    b.textContent = m.label;
    b.addEventListener("click", () => renderMpModule(m.id));
    mpTabs.appendChild(b);
  });
  renderMpModule("m1");

  // ---------------- Interactive Simulators ----------------
  const simPct = document.getElementById("sim-pct");
  const simPctVal = document.getElementById("sim-pct-val");
  const simQty = document.getElementById("sim-qty");
  const simCoins = document.getElementById("sim-coins");
  const splitResult = document.getElementById("split-result");
  const splitNote = document.getElementById("split-note");

  function updateSplitSim() {
    const pct = Math.max(0, Math.min(100, parseInt(simPct.value || "30", 10)));
    const qty = Math.max(1, parseInt(simQty.value || "10", 10));
    const coins = Math.max(0, parseInt(simCoins.value || "10", 10));
    simPctVal.textContent = String(pct);

    const cropRem = qty * pct % 100;
    const coinRem = coins * pct % 100;
    const vCrop = Math.floor(qty * pct / 100);
    const vCoins = Math.floor(coins * pct / 100);
    const oCrop = qty - vCrop;
    const oCoins = coins - vCoins;

    splitResult.innerHTML = `
      <div class="sim-col">
        <h4>🌿 好友实得（实际劳作者）</h4>
        <p>南瓜：<strong>${vCrop}</strong> 个</p>
        <p>品质金币：<strong>${vCoins}</strong> G</p>
        <p>耕种经验 &amp; 收获委托：<strong>100% 归好友</strong></p>
      </div>
      <div class="sim-col">
        <h4>🏡 农场主人（发往待领箱）</h4>
        <p>南瓜：<strong>${oCrop}</strong> 个</p>
        <p>品质金币：<strong>${oCoins}</strong> G</p>
        <p>留种：<strong>${qty}</strong> 份（100% 归主人）</p>
      </div>
    `;
    splitNote.textContent = `当前结转余数：作物 ${cropRem}/100 · 金币 ${coinRem}/100（下次收获自动累计，不丢零头）。`;
  }

  [simPct, simQty, simCoins].forEach((el) => el.addEventListener("input", updateSplitSim));
  updateSplitSim();

  const chestShared = document.getElementById("chest-shared");
  const chestOwner = document.getElementById("chest-owner");
  const chestFriend = document.getElementById("chest-friend");
  const chestResult = document.getElementById("chest-result");

  function updateChestSim() {
    const sh = Math.max(0, parseInt(chestShared.value || "0", 10));
    const od = Math.max(0, parseInt(chestOwner.value || "0", 10));
    const fd = Math.max(0, parseInt(chestFriend.value || "0", 10));
    const shFriend = Math.floor(sh / 2);
    const shOwner = sh - shFriend;
    const ownerTotal = od + shOwner;
    const friendTotal = fd + shFriend;

    chestResult.innerHTML = `
      <div class="sim-col">
        <h4>🏡 主人待领箱收到</h4>
        <p>合计：<strong>${ownerTotal}</strong> 件</p>
        <p style="font-size:0.8rem;color:var(--ink-muted);">个人退回 ${od} + 共同平分 ${shOwner}</p>
      </div>
      <div class="sim-col">
        <h4>🤝 好友待领箱收到</h4>
        <p>合计：<strong>${friendTotal}</strong> 件</p>
        <p style="font-size:0.8rem;color:var(--ink-muted);">个人退回 ${fd} + 共同平分 ${shFriend}</p>
      </div>
    `;
  }

  [chestShared, chestOwner, chestFriend].forEach((el) => el.addEventListener("input", updateChestSim));
  updateChestSim();
})();
