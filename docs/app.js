(() => {
  // ---------------- Data ----------------
  const HERO_SLIDES = [
    {
      src: "screenshots/world_cottage_yard.png",
      title: "橡树小屋庭院",
      cap: "橡树小屋庭院（私人农场）：农田、牧场围栏、出货箱与双人共享仓库",
    },
    {
      src: "screenshots/mp_windmill_stalls.png",
      title: "风车集市",
      cap: "风车集市：8 个玩家实体摆摊位、全服交易市场板与每日委托板",
    },
    {
      src: "screenshots/world_mirror_lake.png",
      title: "镜湖浅滩",
      cap: "镜湖浅滩：多人垂钓点、湖心宝箱、夏夜灯会与钓鱼大赛报名板",
    },
    {
      src: "screenshots/world_tiny_ski.png",
      title: "云顶滑雪场",
      cap: "云顶滑雪场：索道登顶、红蓝回转旗门计时赛与 Top-20 滑雪排行榜",
    },
  ];

  const MP_MODULES = [
    {
      id: "m1",
      label: "M1 好友与待领箱",
      title: "唯一好友码 · 三入口名片 · 个人待领箱",
      desc: "以持久化角色身份 player_uid 为主键，自动分配防混淆唯一好友码（CZ-XXXX-XXXX）。改名后好友关系与权限完整保留。",
      img: "screenshots/mp_social_hub.png",
      cap: "联机好友中心：展示我的好友码、在线状态、外观头像名片、快捷串门与个人待领箱入口",
      bullets: [
        "三种加好友入口：输入好友码、点击公共地图远程玩家、或搜索昵称，均先展示完整名片再申请。",
        "重名自动追加 #2 / #3 后缀，离线档案继续占位防止冒充。",
        "个人待领箱（claim_box）支持在线实时推送与离线落盘，统一领取寄售货款、撤单余货、代收/分成收益与赛奖。",
      ],
    },
    {
      id: "m2",
      label: "M2 私人农场与权限",
      title: "独立私人农场 · 细粒度权限 · 10 秒请离",
      desc: "每位玩家的私人农场独立保存在 farms/<owner_uid>.json，服务端按 peer_farm_owner 严格隔离同图可见性与状态同步。",
      img: "screenshots/mp_farm_perms.png",
      cap: "私人农场权限面板：访问模式切换、长期通行权、6 项细粒度权限勾选与按好友收获分成规则",
      bullets: [
        "四种访问模式：申请访问（默认）、好友自由访问、仅限邀请、禁止访问（仅暂停通行权，重开自动恢复）。",
        "进门权限与参观 / 浇水 / 种植 / 收获 / 装修 / 主人离线可进入 6 项操作权限分开管理；长期通行不自动开放离线访问。",
        "撤销进门权限时立即拦截后续操作、自动关闭共享仓 UI，顶部 10 秒倒计时结束后送回自家并保留已获物品。",
      ],
    },
    {
      id: "m2b",
      label: "M2 双人共享仓库",
      title: "独立双人共享仓库 · 三桶溯源 · 自动清算",
      desc: "选择“完全共享”时，农场主人与每位获授权好友各有一个专属仓库（例如小雨与主人的仓库和阿明与主人的仓库严格隔离）。",
      img: "screenshots/mp_shared_chest.png",
      cap: "独立双人共享仓库：同格物品精确追踪共同收成、主人存入与好友存入三桶来源",
      bullets: [
        "仅主人与对应好友两人可见可存取，第三方好友即使在同一农场也无法窥视或操作。",
        "取出顺序严格遵循「共同收成 → 本人存入」，严禁取走对方个人存入的物品。",
        "解除共享或删除好友前先预览清算清单，确认后个人存入原路退回、共同收成平分（奇数 +1 归主人），发往双方待领箱。",
      ],
    },
    {
      id: "m5a",
      label: "M5 实体摊位与市场",
      title: "风车集市 8 实体摊位 · 离线寄售 · 全服交易市场",
      desc: "同一批寄售商品在风车集市实体摊位与全服交易市场共用服务端托管库存，卖家离开或下线后依然可以成交。",
      img: "screenshots/mp_market_board.png",
      cap: "全服交易市场：支持搜索、按价格/时间排序、标注出货箱基础参考价并支持撤单退回待领箱",
      bullets: [
        "并发购买最后 1 件时由服务端原子结算：仅首位买家成交，次位买家 0 扣款。",
        "上架与浏览均展示出货箱参考价（如南瓜基础价 11 G），若标价低于基础价会弹出确认提醒。",
        "成交货款与撤单余货自动进入卖家个人待领箱，离线卖家的收益在下次登录即可领取。",
      ],
    },
    {
      id: "m5b",
      label: "M5 防骗面对面交易",
      title: "双向透明核对 · 任意改价重置双方确认",
      desc: "在公共地图点击远程玩家名片即可发起面对面交易，由服务端托管交易会话并保障原子交换。",
      img: "screenshots/mp_face_trade.png",
      cap: "面对面安全交易：双方实时查看彼此金币与物品报价，修改任何项目立即取消双方确认",
      bullets: [
        "双方同时核对对方提供的物品明细与金币金额。",
        "防调包机制：任意一方修改金币或物品，立即将双方确认状态全部重置为“等待确认”。",
        "仅当双方均再次确认后，服务端执行原子交换并立即双端落盘。",
      ],
    },
  ];

  const MAPS = [
    { name: "橡树小屋庭院", id: "cottage_yard", cat: "private", tag: "私人农场", img: "screenshots/world_cottage_yard.png", desc: "联机按人隔离的私人农场庭院，含农田、自由开垦草地、牧场动物、出货箱与双人共享仓库。" },
    { name: "橡树小屋室内", id: "cottage_interior", cat: "private", tag: "私人室内", img: "screenshots/world_cottage_interior.png", desc: "休息日结存档、12 道菜谱料理灶台、电视天气/运势/食谱频道、衣橱换装与室内装修。" },
    { name: "风车集市", id: "windmill_market", cat: "event", tag: "商业 / 丰收祭", img: "screenshots/mp_windmill_stalls.png", desc: "8 个玩家实体摆摊位、全服交易市场板、铁匠铺、种子铺、每日委托板与秋季丰收祭会场。" },
    { name: "镜湖浅滩", id: "mirror_lake", cat: "event", tag: "水域 / 灯会", img: "screenshots/world_mirror_lake.png", desc: "多人个人结算垂钓点、镜湖钓鱼大赛报名板、圆舟湖心寻宝与夏季夏夜灯会会场。" },
    { name: "林间小站", id: "station_path", cat: "event", tag: "枢纽 / 花祭", img: "screenshots/world_station_path.png", desc: "社区中心 6 大收集包实景修复区、矿车快速传送枢纽与春季花祭会场。" },
    { name: "云顶滑雪场", id: "tiny_ski", cat: "event", tag: "雪山 / 排行榜", img: "screenshots/world_tiny_ski.png", desc: "索道缆车登顶、6 道红蓝回转旗门计时赛、雪怪教练与全服 Top-20 持久化滑雪榜。" },
    { name: "微风松林", id: "whispering_woods", cat: "public", tag: "公共森林", img: "screenshots/world_whispering_woods.png", desc: "多人探索、个人木材/蘑菇采集、合作稀有矿脉、清除荆棘与林间木工坊。" },
    { name: "松林矿洞", id: "mine", cat: "public", tag: "组队副本", img: "screenshots/world_mine.png", desc: "土岩/冰晶/熔岩无限矿层、电梯与梯子、服务端权威怪物与每 5 层组队首领独立掉落。" },
    { name: "溪流花谷", id: "stream_valley", cat: "public", tag: "公共野外", img: "screenshots/world_stream_valley.png", desc: "沿河垂钓点、季节野花采集、钓客柳叔与采风画师。" },
    { name: "星光山丘", id: "starlight_hill", cat: "public", tag: "高地 / 星光夜", img: "screenshots/world_starlight_hill.png", desc: "观景高地、水晶矿脉与冬季星光夜祭典会场。" },
    { name: "晴空微缩小镇", id: "tiny_city", cat: "public", tag: "公共小镇", img: "screenshots/world_tiny_city.png", desc: "杂货铺（浓缩咖啡与精选种子）、城乡鲜食快递订单。" },
  ];

  const CROPS = [
    { name: "胡萝卜", icon: "🥕", season: "spring", regrow: false },
    { name: "卷心菜", icon: "🥬", season: "spring", regrow: false },
    { name: "花椰菜", icon: "🥦", season: "spring", regrow: false },
    { name: "防风草", icon: "🌱", season: "spring", regrow: false },
    { name: "土豆", icon: "🥔", season: "spring", regrow: false },
    { name: "樱桃萝卜", icon: "🌶️", season: "spring", regrow: false },
    { name: "草莓", icon: "🍓", season: "spring", regrow: true },
    { name: "大蒜", icon: "🧄", season: "spring", regrow: false },
    { name: "向日葵", icon: "🌻", season: "summer", regrow: false },
    { name: "甜菜", icon: "🫜", season: "summer", regrow: false },
    { name: "羽衣甘蓝", icon: "🥬", season: "summer", regrow: true },
    { name: "小麦", icon: "🌾", season: "summer", regrow: false },
    { name: "蓝莓", icon: "🫐", season: "summer", regrow: true },
    { name: "甜瓜", icon: "🍈", season: "summer", regrow: false },
    { name: "番茄", icon: "🍅", season: "summer", regrow: true },
    { name: "玉米", icon: "🌽", season: "summer", regrow: true },
    { name: "南瓜", icon: "🎃", season: "autumn", regrow: false },
    { name: "蔓越莓", icon: "🍒", season: "autumn", regrow: true },
    { name: "茄子", icon: "🍆", season: "autumn", regrow: true },
    { name: "山药", icon: "🍠", season: "autumn", regrow: false },
  ];

  const TOOLS = [
    { slot: "1", name: "播种袋", how: "开局自带", buy: "—", desc: "播种当季种子或施用生长/保湿/品质肥料" },
    { slot: "2", name: "洒水壶", how: "开局自带", buy: "—", desc: "升级后解锁 3~15 格连片浇水与更大蓄水量" },
    { slot: "3", name: "采收篮", how: "开局自带", buy: "—", desc: "收获成熟作物与照料牧场动物产出" },
    { slot: "4", name: "伐木斧", how: "微风松林 · 樵夫阿木", buy: "120 G", desc: "砍伐森林树木取材、清除荆棘灌木" },
    { slot: "5", name: "采矿镐", how: "风车集市 · 铁匠阿锻", buy: "150 G", desc: "开采岩石矿脉与合作稀有矿、复原开垦草地" },
    { slot: "6", name: "寻宝铲", how: "小屋庭院 · 阿禾", buy: "100 G", desc: "自由开垦草地建新农田、挖掘闪光宝藏" },
    { slot: "7", name: "垂钓竿", how: "溪流花谷 · 钓客柳叔", buy: "140 G", desc: "垂钓 21 种水域鱼类、传奇鱼王与钓鱼宝箱" },
    { slot: "8", name: "练习木剑", how: "松林矿洞口 · 咔咔", buy: "80 G", desc: "击退矿洞权威怪物与每 5 层组队首领" },
  ];

  const RECIPES = [
    { name: "香煎太阳蛋", src: "初始解锁", energy: "+60", buff: "基础回复" },
    { name: "鲜菇奶香浓汤", src: "初始解锁", energy: "+90", buff: "基础回复" },
    { name: "暖心蜂蜜茶点", src: "初始解锁", energy: "+45", buff: "基础回复" },
    { name: "清香花草茶", src: "初始解锁", energy: "+35", buff: "基础回复" },
    { name: "金秋南瓜浓汤", src: "电视美食频道", energy: "+110", buff: "高额回体" },
    { name: "蜜汁烤胡萝卜", src: "电视美食频道", energy: "+75", buff: "高额回体" },
    { name: "鲜鱼奶油烩汤", src: "电视美食频道", energy: "+125", buff: "高额回体" },
    { name: "暖阳葵花果挞", src: "电视美食频道", energy: "+95", buff: "高额回体" },
    { name: "三倍浓缩咖啡", src: "小镇咖啡制作", energy: "+45", buff: "移速 +25%（180s）" },
    { name: "香辣熔岩鳗", src: "矿洞渔获制作", energy: "+115", buff: "移速 +20% · 幸运 +8%（240s）" },
    { name: "海浪布丁", src: "料理 / 祭典", energy: "+95", buff: "钓鱼等级 +2（240s）" },
    { name: "矿工能量餐", src: "料理制作", energy: "+105", buff: "采矿 +2 · 防御 +2（240s）" },
  ];

  const GALLERY = [
    { src: "screenshots/world_cottage_yard.png", cat: "world", cap: "橡树小屋庭院：私人农场、牧场围栏、出货箱与双人共享仓库" },
    { src: "screenshots/world_cottage_interior.png", cat: "world", cap: "橡树小屋室内：料理灶台、电视机、衣橱换装与卧室休息" },
    { src: "screenshots/mp_windmill_stalls.png", cat: "world", cap: "风车集市：8 个玩家实体摆摊位与全服交易市场板" },
    { src: "screenshots/world_mirror_lake.png", cat: "world", cap: "镜湖浅滩：多人垂钓点、湖心宝箱与钓鱼大赛报名板" },
    { src: "screenshots/world_station_path.png", cat: "world", cap: "林间小站：社区中心修复区与春季花祭会场" },
    { src: "screenshots/world_whispering_woods.png", cat: "world", cap: "微风松林：多人探索、林木采集与合作稀有矿脉" },
    { src: "screenshots/world_mine.png", cat: "world", cap: "松林矿洞：无限矿层、权威怪物与每 5 层首领挑战" },
    { src: "screenshots/world_stream_valley.png", cat: "world", cap: "溪流花谷：沿河垂钓、野花采集与溪畔写生" },
    { src: "screenshots/world_starlight_hill.png", cat: "world", cap: "星光山丘：秋日高地观景与冬季星光夜会场" },
    { src: "screenshots/world_tiny_city.png", cat: "world", cap: "晴空微缩小镇：杂货铺咖啡与城乡快递订单" },
    { src: "screenshots/world_tiny_ski.png", cat: "world", cap: "云顶滑雪场：雪怪教练、红蓝回转旗门与雪山赛道" },
    { src: "screenshots/mp_social_hub.png", cat: "mp", cap: "M1 联机好友与串门中心（唯一好友码 + 名片检索）" },
    { src: "screenshots/mp_farm_perms.png", cat: "mp", cap: "M2 私人农场权限、访问模式、10 秒请离与收获分成" },
    { src: "screenshots/mp_shared_chest.png", cat: "mp", cap: "M2 独立双人共享仓库（共同收成 / 主人存入 / 好友存入）" },
    { src: "screenshots/mp_market_board.png", cat: "mp", cap: "M5 全服交易市场（与实体摊位共用库存 + 出货参考价）" },
    { src: "screenshots/mp_face_trade.png", cat: "mp", cap: "M5 面对面安全交易（改价重置双方确认 + 原子交换）" },
  ];

  // ---------------- Toast & Clipboard ----------------
  const toastEl = document.getElementById("toast");
  let toastTimer = null;
  function showToast(msg) {
    toastEl.textContent = msg;
    toastEl.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove("show"), 2200);
  }

  document.addEventListener("click", (e) => {
    const btn = e.target.closest("[data-copy]");
    if (!btn) return;
    const text = btn.getAttribute("data-copy");
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).then(() => showToast("已复制到剪贴板！"));
    } else {
      const ta = document.createElement("textarea");
      ta.value = text;
      document.body.appendChild(ta);
      ta.select();
      document.execCommand("copy");
      ta.remove();
      showToast("已复制到剪贴板！");
    }
  });

  // ---------------- Lightbox ----------------
  const lb = document.getElementById("lightbox");
  const lbImg = document.getElementById("lightbox-img");
  const lbCap = document.getElementById("lightbox-cap");
  function openLightbox(src, cap) {
    lbImg.src = src;
    lbImg.alt = cap || "";
    lbCap.textContent = cap || "";
    lb.classList.add("open");
  }
  function closeLightbox() {
    lb.classList.remove("open");
  }
  document.getElementById("lightbox-close").addEventListener("click", closeLightbox);
  lb.addEventListener("click", (e) => {
    if (e.target === lb) closeLightbox();
  });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") closeLightbox();
  });
  document.addEventListener("click", (e) => {
    const el = e.target.closest("[data-lightbox]");
    if (!el) return;
    openLightbox(el.getAttribute("data-lightbox"), el.getAttribute("data-caption") || el.getAttribute("alt") || "");
  });

  // ---------------- Hero Slider ----------------
  const heroMainImg = document.getElementById("hero-main-img");
  const heroMainCap = document.getElementById("hero-main-cap");
  const heroThumbs = document.getElementById("hero-thumbs");
  heroMainImg.src = HERO_SLIDES[0].src;

  function selectHero(idx) {
    const s = HERO_SLIDES[idx];
    heroMainImg.src = s.src;
    heroMainImg.setAttribute("data-lightbox", s.src);
    heroMainImg.setAttribute("data-caption", s.cap);
    heroMainCap.textContent = s.cap;
    heroThumbs.querySelectorAll(".hero-thumb").forEach((b, i) => {
      b.classList.toggle("active", i === idx);
    });
  }

  HERO_SLIDES.forEach((s, i) => {
    const b = document.createElement("button");
    b.type = "button";
    b.className = "hero-thumb" + (i === 0 ? " active" : "");
    b.setAttribute("aria-label", s.title);
    b.innerHTML = `<img src="${s.src}" alt="${s.title}" />`;
    b.addEventListener("click", () => selectHero(i));
    heroThumbs.appendChild(b);
  });

  // ---------------- Hybrid MP Tabs ----------------
  const mpTabs = document.getElementById("mp-tabs");
  const mpDetail = document.getElementById("mp-detail-card");
  const mpShotImg = document.getElementById("mp-shot-img");
  const mpShotCap = document.getElementById("mp-shot-cap");

  function renderMpModule(id) {
    const m = MP_MODULES.find((x) => x.id === id) || MP_MODULES[0];
    mpTabs.querySelectorAll(".tab-btn").forEach((b) => {
      b.classList.toggle("active", b.dataset.mpId === m.id);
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
    mpShotImg.setAttribute("data-lightbox", m.img);
    mpShotImg.setAttribute("data-caption", m.cap);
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

    let cropRem = 0;
    let vCrop = 0;
    let coinRem = 0;
    let vCoins = 0;
    for (let i = 0; i < qty; i++) {
      cropRem += pct;
      const g = Math.floor(cropRem / 100);
      vCrop += g;
      cropRem %= 100;
    }
    if (coins > 0) {
      coinRem = coins * pct;
      vCoins = Math.floor(coinRem / 100);
      coinRem %= 100;
    }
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

  // ---------------- 11-Map World Atlas ----------------
  const atlasGrid = document.getElementById("atlas-grid");
  function renderAtlas(filter) {
    const items = filter === "all" ? MAPS : MAPS.filter((m) => m.cat === filter);
    atlasGrid.innerHTML = items
      .map((m) => {
        const cls = m.cat === "private" ? "tag-private" : m.cat === "event" ? "tag-event" : "tag-public";
        return `
          <article class="map-card" data-lightbox="${m.img}" data-caption="${m.name}（${m.id}）— ${m.desc}">
            <div class="map-thumb-wrap">
              <img src="${m.img}" alt="${m.name} 实机画面" loading="lazy" />
              <span class="map-zoom-badge">🔍 点击查看大图</span>
            </div>
            <div class="map-card-body">
              <div class="map-card-top">
                <h3>${m.name}</h3>
                <span class="tag ${cls}">${m.tag}</span>
              </div>
              <p>${m.desc}</p>
              <span class="map-id">${m.id}</span>
            </div>
          </article>
        `;
      })
      .join("");
  }
  document.getElementById("map-filter-tabs").addEventListener("click", (e) => {
    const b = e.target.closest("[data-map-filter]");
    if (!b) return;
    document.querySelectorAll("#map-filter-tabs .tab-btn").forEach((x) => x.classList.remove("active"));
    b.classList.add("active");
    renderAtlas(b.dataset.mapFilter);
  });
  renderAtlas("all");

  // ---------------- Gameplay Encyclopedia ----------------
  const guideBody = document.getElementById("guide-body");
  let activeSeason = "all";

  function renderGuide(tab) {
    if (tab === "crops") {
      const seasonCn = { spring: "春季", summer: "夏季", autumn: "秋季" };
      const list = activeSeason === "all" ? CROPS : CROPS.filter((c) => c.season === activeSeason);
      guideBody.innerHTML = `
        <div class="tabs" id="season-subtabs" style="margin-bottom:14px;">
          <button class="tab-btn ${activeSeason === "all" ? "active" : ""}" data-season="all">全部 (20)</button>
          <button class="tab-btn ${activeSeason === "spring" ? "active" : ""}" data-season="spring">🌸 春季 (8)</button>
          <button class="tab-btn ${activeSeason === "summer" ? "active" : ""}" data-season="summer">☀️ 夏季 (8)</button>
          <button class="tab-btn ${activeSeason === "autumn" ? "active" : ""}" data-season="autumn">🍁 秋季 (4)</button>
        </div>
        <div class="crop-grid">
          ${list
            .map(
              (c) => `
            <div class="crop-item">
              <div>
                <div class="crop-name">${c.icon} ${c.name}</div>
                <div class="crop-meta">${seasonCn[c.season]}${c.regrow ? " · 收获后连收" : " · 单次收获"}</div>
              </div>
              ${c.regrow ? '<span class="tag tag-public">连收</span>' : '<span class="tag tag-private">单收</span>'}
            </div>`
            )
            .join("")}
        </div>
      `;
      guideBody.querySelector("#season-subtabs").addEventListener("click", (ev) => {
        const sb = ev.target.closest("[data-season]");
        if (!sb) return;
        activeSeason = sb.dataset.season;
        renderGuide("crops");
      });
      return;
    }

    if (tab === "tools") {
      guideBody.innerHTML = `
        <table class="data-table">
          <thead><tr><th>槽位</th><th>工具</th><th>免费获赠途径</th><th>铁匠铺补买</th><th>核心能力（木→铜→铁→金→铱 5 阶）</th></tr></thead>
          <tbody>
            ${TOOLS.map((t) => `<tr><td><strong>${t.slot}</strong></td><td><strong>${t.name}</strong></td><td>${t.how}</td><td>${t.buy}</td><td>${t.desc}</td></tr>`).join("")}
          </tbody>
        </table>
      `;
      return;
    }

    if (tab === "cooking") {
      guideBody.innerHTML = `
        <table class="data-table">
          <thead><tr><th>菜品名称</th><th>解锁方式</th><th>体力恢复</th><th>增益效果</th></tr></thead>
          <tbody>
            ${RECIPES.map((r) => `<tr><td><strong>${r.name}</strong></td><td>${r.src}</td><td>${r.energy}</td><td>${r.buff}</td></tr>`).join("")}
          </tbody>
        </table>
      `;
      return;
    }

    guideBody.innerHTML = `
      <div class="cards-2">
        <div class="card">
          <h3>💍 6 件装备饰品与战靴</h3>
          <ul class="feature-list">
            <li><strong>微光戒指</strong>：显著扩大矿洞照明光圈</li>
            <li><strong>磁铁戒指</strong>：击败怪物额外掉落 +2 金币</li>
            <li><strong>红宝石戒指</strong>：武器攻击伤害 +15%</li>
            <li><strong>吸血戒指</strong>：击败怪物恢复 4 点生命</li>
            <li><strong>皮革长靴</strong>：防御 +2 · 移速 +5%</li>
            <li><strong>星界战靴</strong>：防御 +5 · 移速 +10%</li>
          </ul>
        </div>
        <div class="card">
          <h3>🏛️ 社区中心 6 大收集包</h3>
          <ul class="feature-list">
            <li><strong>春季作物包</strong>：解锁四季温室（冬季可种）</li>
            <li><strong>矿工的工具包</strong>：矿车特快养护与矿石收益加成</li>
            <li><strong>河畔鱼篓</strong>：河岸淘金祝福（渔获售价 +15%）</li>
            <li><strong>森林采集包</strong>：修复林间小站生态角落</li>
            <li><strong>工艺工坊包</strong>：解锁高阶工坊制作奖励</li>
            <li><strong>金库筹建包</strong>：推进小镇全区域基础设施复兴</li>
          </ul>
        </div>
      </div>
    `;
  }

  document.getElementById("guide-tabs").addEventListener("click", (e) => {
    const b = e.target.closest("[data-guide]");
    if (!b) return;
    document.querySelectorAll("#guide-tabs .tab-btn").forEach((x) => x.classList.remove("active"));
    b.classList.add("active");
    renderGuide(b.dataset.guide);
  });
  renderGuide("crops");

  // ---------------- Gallery ----------------
  const galGrid = document.getElementById("gallery-grid");
  function renderGallery(cat) {
    const items = cat === "all" ? GALLERY : GALLERY.filter((g) => g.cat === cat);
    galGrid.innerHTML = items
      .map(
        (g) => `
        <figure class="gallery-card" data-lightbox="${g.src}" data-caption="${g.cap}">
          <img src="${g.src}" alt="${g.cap}" loading="lazy" />
          <figcaption>${g.cap}</figcaption>
        </figure>`
      )
      .join("");
  }
  document.getElementById("gallery-tabs").addEventListener("click", (e) => {
    const b = e.target.closest("[data-gal]");
    if (!b) return;
    document.querySelectorAll("#gallery-tabs .tab-btn").forEach((x) => x.classList.remove("active"));
    b.classList.add("active");
    renderGallery(b.dataset.gal);
  });
  renderGallery("all");

  // ---------------- Gentle Sunlit Petals Canvas ----------------
  const canvas = document.getElementById("petal-canvas");
  if (canvas && canvas.getContext) {
    const ctx = canvas.getContext("2d");
    let w = 0;
    let h = 0;
    const petals = Array.from({ length: 22 }, () => ({
      x: Math.random() * 1400,
      y: Math.random() * 600,
      r: 3 + Math.random() * 4,
      vx: 0.25 + Math.random() * 0.45,
      vy: 0.35 + Math.random() * 0.55,
      ang: Math.random() * Math.PI * 2,
      spin: (Math.random() - 0.5) * 0.025,
      color: Math.random() > 0.45 ? "rgba(246, 184, 198, 0.55)" : "rgba(244, 190, 79, 0.42)",
    }));

    function resize() {
      w = canvas.width = canvas.offsetWidth;
      h = canvas.height = canvas.offsetHeight;
    }
    window.addEventListener("resize", resize);
    resize();

    function tick() {
      ctx.clearRect(0, 0, w, h);
      for (const p of petals) {
        p.x += p.vx + Math.sin(p.ang) * 0.25;
        p.y += p.vy;
        p.ang += p.spin;
        if (p.y > h + 10) {
          p.y = -10;
          p.x = Math.random() * w;
        }
        if (p.x > w + 10) p.x = -10;
        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate(p.ang);
        ctx.fillStyle = p.color;
        ctx.beginPath();
        ctx.ellipse(0, 0, p.r, p.r * 0.55, 0, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
      }
      requestAnimationFrame(tick);
    }
    tick();
  }

  // ---------------- Live Go Server Health Poll (best-effort; skips mixed-content silently) ----------------
  const liveStatus = document.getElementById("server-live-status");
  const liveMeta = document.getElementById("server-live-meta");
  if (liveStatus && window.location.protocol !== "https:") {
    fetch("http://8.139.5.28:7778/health", { mode: "cors" })
      .then((r) => (r.ok ? r.json() : null))
      .then((d) => {
        if (!d || d.status !== "ok") return;
        const seasonMap = { spring: "春", summer: "夏", autumn: "秋", winter: "冬" };
        const sCn = seasonMap[d.season] || d.season;
        const hh = String(Math.floor((d.clock_minutes || 360) / 60)).padStart(2, "0");
        const mm = String((d.clock_minutes || 360) % 60).padStart(2, "0");
        liveStatus.textContent = `Go 高并发服在线 · 当前 ${d.online_players}/${d.max_players} 人`;
        if (liveMeta) {
          liveMeta.textContent = `第 ${d.year} 年${sCn} ${d.day} 日 ${hh}:${mm} · 内存 ${(d.mem_alloc_mb || 0.5).toFixed(1)} MB`;
        }
      })
      .catch(() => {});
  }
})();
