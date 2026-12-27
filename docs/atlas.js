(() => {
  // ---------------- 14 Valley Residents (real lines from NpcDialogueBank) ----------------
  const RESIDENTS = [
    { name: "苏晴", role: "山谷伙伴", spot: "橡树小屋庭院 · 林间小站", birthday: "春 21 日", gifts: "山野花、暖心蜂蜜茶点、清香花草茶", portrait: "portraits/girl_portrait.png", icon: "🌸", quote: "“早安！今天的山谷空气里有一股刚割过青草的甜味。”" },
    { name: "周伯", role: "老站长", spot: "林间小站", birthday: "冬 22 日", gifts: "旧站台明信片、晴空手冲咖啡", portrait: "portraits/station_master_portrait.png", icon: "🚂", quote: "“老站台的挂钟我每天清晨都要上一次发条，总觉得它停了，盼头也就停了。”" },
    { name: "杏儿", role: "花匠", spot: "林间小站 · 风车集市", birthday: "春 8 日", gifts: "山野花、清香花草茶", portrait: "portraits/florist_portrait.png", icon: "🌻", quote: "“早上露水还没散的时候采花，花瓣能多鲜亮整整两天呢！”" },
    { name: "沈墨", role: "采风画师", spot: "溪流花谷 · 镜湖浅滩", birthday: "夏 20 日", gifts: "山野花、四季溪谷速写", portrait: "portraits/painter_portrait.png", icon: "🎨", quote: "“木桥在清晨六点和傍晚五点半的光影完全不同，前者清透，后者像融化的琥珀。”" },
    { name: "梅婶", role: "茶点奶奶", spot: "林间小站 · 风车集市", birthday: "秋 3 日", gifts: "暖心蜂蜜茶点、清香花草茶、果香红莓", portrait: "portraits/grandma_portrait.png", icon: "🥧", quote: "“人这一辈子呀，就像腌果酱，急不得，慢慢熬才能熬出回甜。”" },
    { name: "阿禾", role: "农场姑娘", spot: "橡树小屋庭院", birthday: "春 16 日", gifts: "胡萝卜、向日葵、暖心蜂蜜茶点", portrait: "portraits/farmer_portrait.png", icon: "🥕", quote: "“土地是最诚实的伙伴，你今天给它一瓢水，过几天它就还你一颗饱满的瓜！”" },
    { name: "阿锻", role: "铁匠", spot: "风车集市 · 林间小站", birthday: "春 12 日", gifts: "黑铁矿、金矿石、蓝晶宝石", portrait: "portraits/blacksmith_portrait.png", icon: "⚒️", quote: "“火候差一分，铁锭就脆一分。干打铁这一行，最忌讳心浮气躁。”" },
    { name: "柳叔", role: "钓客", spot: "溪流花谷 · 镜湖浅滩", birthday: "夏 5 日", gifts: "鲜鱼、扇贝壳、橙海星", portrait: "portraits/angler_portrait.png", icon: "🎣", quote: "“钓鱼讲究一个‘静’字——鱼没咬钩的时候，其实是在考验谁的心更沉。”" },
    { name: "阿木", role: "樵夫", spot: "微风松林", birthday: "秋 18 日", gifts: "木材、松林红菇", portrait: "portraits/lumberjack_portrait.png", icon: "🪓", quote: "“松木清香、橡木结实，砍倒老树时记得听那声清脆的裂响！”" },
    { name: "咕噜", role: "蘑菇哥布林", spot: "微风松林", birthday: "冬 10 日", gifts: "荧光蓝菇、松林红菇", portrait: "portraits/goblin_portrait.png", icon: "🍄", quote: "“咕噜噜！荧光蓝菇晚上会一闪一闪的，像掉进草丛里的小星星！”" },
    { name: "咔咔", role: "矿洞守卫", spot: "微风松林 · 矿洞口", birthday: "秋 24 日", gifts: "蓝晶宝石", portrait: "portraits/skeleton_portrait.png", icon: "⚔️", quote: "“咔咔！每往矿洞深处走 5 层，电梯就会为你自动记录一次层数！”" },
    { name: "小城", role: "杂货店长", spot: "晴空微缩小镇", birthday: "夏 14 日", gifts: "晴空手冲咖啡、小麦、南瓜", portrait: null, icon: "☕", quote: "“手冲咖啡除了提神，喝完还能让你跑得跟风一样快，逛大地图必备！”" },
    { name: "阿速", role: "城乡快递员", spot: "晴空微缩小镇", birthday: "秋 9 日", gifts: "手作木艺礼盒、晴空手冲咖啡、旧站台明信片", portrait: null, icon: "🚲", quote: "“有朝一日我想把邮袋送到火车站，亲眼看蒸汽列车再发一次车！”" },
    { name: "白团", role: "雪山雪怪", spot: "云顶滑雪场", birthday: "冬 4 日", gifts: "果香红莓、鲜菇奶香浓汤", portrait: null, icon: "⛄", quote: "“要是冻着了，白团可以把大毛爪借你捂手！山谷冬夜的星星超亮哦。”" },
  ];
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
                ${r.portrait ? `<img src="${r.portrait}" alt="${r.name}" loading="lazy" />` : `<span>${r.icon}</span>`}
              </div>
              <div class="resident-info">
                <div class="resident-top">
                  <h4>${r.name}</h4>
                  <span class="tag tag-private">${r.role}</span>
                </div>
                <div class="resident-spot">${r.spot}</div>
                <div class="gifts"><b>生日</b> ${r.birthday}　<b>喜爱</b> ${r.gifts}</div>
                <p class="resident-quote">${r.quote}</p>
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
