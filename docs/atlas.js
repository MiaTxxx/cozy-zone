(() => {
  // ---------------- Crops (updated prices & fast_grow flags!) ----------------
  const CROPS = [
    { name: "防风草", icon: "🌱", season: "spring", regrow: false, fast: true, price: 20 },
    { name: "樱桃萝卜", icon: "🌶️", season: "spring", regrow: false, fast: true, price: 22 },
    { name: "大蒜", icon: "🧄", season: "spring", regrow: false, fast: true, price: 30 },
    { name: "胡萝卜", icon: "🥕", season: "spring", regrow: false, fast: false, price: 24 },
    { name: "土豆", icon: "🥔", season: "spring", regrow: false, fast: false, price: 28 },
    { name: "卷心菜", icon: "🥬", season: "spring", regrow: false, fast: false, price: 30 },
    { name: "花椰菜", icon: "🥦", season: "spring", regrow: false, fast: false, price: 52 },
    { name: "草莓", icon: "🍓", season: "spring", regrow: true, fast: false, price: 54 },
    { name: "小麦", icon: "🌾", season: "summer", regrow: false, fast: false, price: 26 },
    { name: "甜菜", icon: "🫜", season: "summer", regrow: false, fast: false, price: 30 },
    { name: "羽衣甘蓝", icon: "🥬", season: "summer", regrow: true, fast: false, price: 32 },
    { name: "向日葵", icon: "🌻", season: "summer", regrow: false, fast: false, price: 34 },
    { name: "番茄", icon: "🍅", season: "summer", regrow: true, fast: false, price: 36 },
    { name: "玉米", icon: "🌽", season: "summer", regrow: true, fast: false, price: 38 },
    { name: "蓝莓", icon: "🫐", season: "summer", regrow: true, fast: false, price: 46 },
    { name: "甜瓜", icon: "🍈", season: "summer", regrow: false, fast: false, price: 64 },
    { name: "茄子", icon: "🍆", season: "autumn", regrow: true, fast: false, price: 36 },
    { name: "山药", icon: "🍠", season: "autumn", regrow: false, fast: false, price: 40 },
    { name: "南瓜", icon: "🎃", season: "autumn", regrow: false, fast: false, price: 48 },
    { name: "蔓越莓", icon: "🍒", season: "autumn", regrow: true, fast: false, price: 50 },
  ];

  // ---------------- Tools (synced to current Day-1 starter kit & mail unlocks!) ----------------
  const TOOLS = [
    { slot: "1", name: "播种袋", how: "开局自带", buy: "—", desc: "播种当季种子或施用生长 / 保湿 / 品质肥料" },
    { slot: "2", name: "洒水壶", how: "开局自带", buy: "—", desc: "升级后解锁 3–15 格连片浇水与更大蓄水量" },
    { slot: "3", name: "采收篮", how: "开局自带", buy: "—", desc: "收获成熟作物与照料牧场动物产出" },
    { slot: "4", name: "伐木斧", how: "开局自带", buy: "120 G", desc: "砍伐森林树木取材、清除荆棘灌木" },
    { slot: "5", name: "采矿镐", how: "开局自带", buy: "150 G", desc: "开采岩石矿脉与合作稀有矿、复原开垦草地" },
    { slot: "6", name: "开垦锄", how: "开局自带", buy: "100 G", desc: "自由开垦草地拓展农田、挖掘闪光宝藏" },
    { slot: "7", name: "垂钓竿", how: "第 2 天信箱获赠（柳叔寄来）", buy: "140 G", desc: "垂钓 21 种水域鱼类、传奇鱼王与钓鱼宝箱" },
    { slot: "8", name: "练习木剑", how: "第 4 天信箱获赠（阿锻寄来）", buy: "80 G", desc: "击退矿洞怪物与每 5 层组队首领" },
  ];

  const RECIPES = [
    { name: "桂花珍珠奶茶", src: "开发预览 · 牛奶和山野花各 1 份", energy: "+75", buff: "文静最爱的半糖奶茶" },
    { name: "香煎太阳蛋", src: "初始解锁", energy: "+60", buff: "基础回复" },
    { name: "鲜菇奶香浓汤", src: "初始解锁", energy: "+90", buff: "基础回复" },
    { name: "暖心蜂蜜茶点", src: "初始解锁（开局赠 ×3）", energy: "+45", buff: "基础回复" },
    { name: "清香花草茶", src: "初始解锁", energy: "+35", buff: "基础回复" },
    { name: "蜜汁烤胡萝卜", src: "第 3 天梅婶来信解锁", energy: "+75", buff: "高额回体" },
    { name: "金秋南瓜浓汤", src: "电视美食频道", energy: "+110", buff: "高额回体" },
    { name: "鲜鱼奶油烩汤", src: "电视美食频道", energy: "+125", buff: "高额回体" },
    { name: "暖阳葵花果挞", src: "电视美食频道", energy: "+95", buff: "高额回体" },
    { name: "三倍浓缩咖啡", src: "小镇咖啡制作", energy: "+45", buff: "移速 +25%（180s）" },
    { name: "香辣熔岩鳗", src: "矿洞渔获制作", energy: "+115", buff: "移速 +20% · 幸运 +8%（240s）" },
    { name: "海浪布丁", src: "料理 / 祭典", energy: "+95", buff: "钓鱼等级 +2（240s）" },
    { name: "矿工能量餐", src: "料理制作", energy: "+105", buff: "采矿 +2 · 防御 +2（240s）" },
  ];

  // ---------------- Residents & Gameplay Encyclopedia ----------------
  const guideBody = document.getElementById("guide-body");
  let activeSeason = "all";

  function renderGuide(tab) {
    if (tab === "residents") {
      guideBody.innerHTML = `
        <div class="resident-grid">
          ${RESIDENTS.map(
            (r) => `
            <article class="resident-card">
              <div class="resident-avatar">
                <img src="${r.portrait}" alt="" loading="lazy">
              </div>
              <div class="resident-info">
                <div class="resident-top">
                  <h4>${r.name}</h4>
                  <span class="tag tag-private">${r.role}${r.preview ? " · 开发预览" : ""}</span>
                </div>
                <div class="resident-spot">${r.spot}</div>
                <div class="gifts">${r.birthday ? `<b>生日</b> ${r.birthday}　` : ""}<b>喜爱</b> ${r.gifts}</div>
                <a href="villagers.html?who=${r.id}">读读${r.name}的故事 →</a>
              </div>
            </article>`
          ).join("")}
        </div>
      `;
      return;
    }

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
                <div class="crop-meta">${seasonCn[c.season]} · 出货 ${c.price} G${c.regrow ? " · 连收" : ""}</div>
              </div>
              ${
                c.fast
                  ? '<span class="tag tag-event">极速</span>'
                  : c.regrow
                  ? '<span class="tag tag-public">连收</span>'
                  : '<span class="tag tag-private">单收</span>'
              }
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
        updatePressed();
        guideBody.querySelector(".active").focus({ preventScroll: true });
      });
      return;
    }

    if (tab === "tools") {
      guideBody.innerHTML = `
        <div class="table-scroll">
          <table class="data-table">
            <thead><tr><th>槽位</th><th>工具</th><th>获取方式</th><th>铁匠铺补买</th><th>核心能力（木→铜→铁→金→铱 5 阶）</th></tr></thead>
            <tbody>
              ${TOOLS.map((t) => `<tr><td><strong>${t.slot}</strong></td><td><strong>${t.name}</strong></td><td>${t.how}</td><td>${t.buy}</td><td>${t.desc}</td></tr>`).join("")}
            </tbody>
          </table>
        </div>
      `;
      return;
    }

    if (tab === "cooking") {
      guideBody.innerHTML = `
        <div class="table-scroll">
          <table class="data-table">
            <thead><tr><th>菜品名称</th><th>解锁方式</th><th>体力恢复</th><th>增益效果</th></tr></thead>
            <tbody>
              ${RECIPES.map((r) => `<tr><td><strong>${r.name}</strong></td><td>${r.src}</td><td>${r.energy}</td><td>${r.buff}</td></tr>`).join("")}
            </tbody>
          </table>
        </div>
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
          <h3>🏛️ 旧礼堂 6 枚四季心石（收集包）</h3>
          <ul class="feature-list">
            <li><strong>春季作物包</strong>：解锁四季温室（冬季照常种植）</li>
            <li><strong>矿工的工具包</strong>：矿车特快养护与矿石收益加成</li>
            <li><strong>河畔鱼篓</strong>：河岸淘金祝福（渔获售价 +15%）</li>
            <li><strong>森林采集包</strong>：修复林间小站生态角落</li>
            <li><strong>工艺工坊包</strong>：全品类工坊加工售价额外 +10%</li>
            <li><strong>金库筹建包</strong>：豪华家居 8 折与全村友情祝福</li>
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
    updatePressed();
  });
  function updatePressed() {
    document.querySelectorAll(".tab-btn").forEach(b => b.setAttribute("aria-pressed", b.classList.contains("active")));
  }
  renderGuide("residents");
  updatePressed();
})();
