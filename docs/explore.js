(() => {
  // ---------------- 6-Beat Opening Cutscene CGs ----------------
  const STORY_BEATS = [
    {
      src: "screenshots/cg_01_grandpa.webp",
      short: "1. 托付",
      label: "第 1 幕 / 6 · 壁炉边的托付",
      title: "外公的橡木信封",
      text: "“当你觉得城市的水泥墙压得喘不过气时，就拆开这封信吧。”——外公在暖炉旁递来那封盖着红漆蜡印的旧信。",
    },
    {
      src: "screenshots/cg_02_cubicle.webp",
      short: "2. 疲惫",
      label: "第 2 幕 / 6 · 多年以后……",
      title: "灰暗格子间里的微光",
      text: "日光灯嗡嗡作响，窗外是无尽加班的雨夜。直到拉开抽屉，那枚旧蜡印在暗处闪烁起久违的暖光。",
    },
    {
      src: "screenshots/cg_03_letter.webp",
      short: "3. 拆信",
      label: "第 3 幕 / 6 · 交互启封",
      title: "亲手拆开这封信",
      text: "“微风山谷的橡树小屋永远留给你。去呼吸青草、照料土地，认识那些还记得你名字的人。”",
    },
    {
      src: "screenshots/cg_04_train.webp",
      short: "4. 启程",
      label: "第 4 幕 / 6 · 清晨蒸汽列车",
      title: "穿过花海驶向山谷",
      text: "车窗外掠过樱花与晨雾，列车汽笛拖着长长白烟，带你一点点远离喧嚣的城市。",
    },
    {
      src: "screenshots/cg_05_valley.webp",
      short: "5. 抵达",
      label: "第 5 幕 / 6 · 宁静小站",
      title: "沉睡的林间驿站",
      text: "老站长周伯仍每天清晨为站台挂钟上发条，他微笑着迎上来：“欢迎回家，孩子。”",
    },
    {
      src: "screenshots/cg_06_morning.webp",
      short: "6. 清晨",
      label: "第 6 幕 / 6 · 第一缕阳光",
      title: "属于你的第一天",
      text: "推开橡树小屋的木门，门前信箱正静静躺着第一封手写信——田园生活，从这一刻正式开始。",
    },
  ];

  // ---------------- Unified World & System Gallery (18 Unique WebP Shots) ----------------
  const WORLD_SHOTS = [
    { name: "橡树小屋庭院", id: "cottage_yard", cats: ["private", "refresh"], tag: "私人农场", img: "screenshots/world_cottage_yard.webp", desc: "照料樱树下的田地和牧场动物。联机时，每个人都拥有独立的庭院。" },
    { name: "橡树小屋室内", id: "cottage_interior", cats: ["private", "refresh"], tag: "私人室内", img: "screenshots/world_cottage_interior.webp", desc: "打开电视学一道新菜，再用自家种的蔬菜做一顿晚餐。" },
    { name: "松林矿洞", id: "mine", cats: ["public", "refresh"], tag: "组队副本", img: "screenshots/world_mine.webp", desc: "沿木梯深入土岩、冰晶和熔岩矿层。联机时每五层有一位首领。" },
    { name: "风车集市", id: "windmill_market", cats: ["public"], tag: "商业 / 丰收祭", img: "screenshots/mp_windmill_stalls.webp", desc: "去铁匠铺升级工具，看看委托板，或和朋友在风车下碰头。秋 16 日记得来参加丰收祭。" },
    { name: "镜湖浅滩", id: "mirror_lake", cats: ["public"], tag: "水域 / 灯会", img: "screenshots/world_mirror_lake.webp", desc: "沿着北岸找宝箱，乘圆舟探一探湖面。夏 11 日的夏夜灯会也在这里举行。" },
    { name: "林间小站", id: "station_path", cats: ["public"], tag: "枢纽 / 花祭", img: "screenshots/world_station_path.webp", desc: "和老站长周伯打声招呼，去社区中心了解旧礼堂的故事。春 13 日，这里会举办花祭。" },
    { name: "云顶滑雪场", id: "tiny_ski", cats: ["public"], tag: "雪山 / 排行榜", img: "screenshots/world_tiny_ski.webp", desc: "坐缆车上山，和雪怪白团打个招呼。穿过六道红蓝旗门，试着挤进滑雪榜前二十名。" },
    { name: "微风松林", id: "whispering_woods", cats: ["public"], tag: "公共森林", img: "screenshots/world_whispering_woods.webp", desc: "采蘑菇、砍木材，和朋友一起开采稀有矿脉。从林子也能直接登上星光山丘。" },
    { name: "溪流花谷", id: "stream_valley", cats: ["public"], tag: "公共野外", img: "screenshots/world_stream_valley.webp", desc: "跟着柳叔在溪边垂钓，或找找正在写生的沈墨。向东走就能回到橡树小屋。" },
    { name: "星光山丘", id: "starlight_hill", cats: ["public"], tag: "高地 / 星光夜", img: "screenshots/world_starlight_hill.webp", desc: "登高看秋色，在山坡找水晶。冬 8 日，来这里和邻居们一起过星光夜。" },
    { name: "晴空微缩小镇", id: "tiny_city", cats: ["public"], tag: "公共小镇", img: "screenshots/world_tiny_city.webp", desc: "到小城的杂货铺买杯手冲咖啡，再去找阿速接一份鲜食快递订单。" },
    { name: "每日橡木信箱", id: "mailbox_modal", cats: ["ui", "refresh"], tag: "新系统", img: "screenshots/feat_mailbox.webp", desc: "36 封手写山谷来信：第 2/4 天寄送垂钓竿与木剑，第 5 天寄来旧礼堂铜钥匙。" },
    { name: "田园出货箱面板", id: "shipping_bin_modal", cats: ["ui", "refresh"], tag: "新系统", img: "screenshots/feat_shipping_bin.webp", desc: "逐件或整组投入、支持取回上一笔与实时预计入账金币预览，夜间自动结算。" },
    { name: "联机好友与待领箱", id: "social_hub", cats: ["ui"], tag: "混合联机", img: "screenshots/mp_social_hub.webp", desc: "唯一好友码、在线状态、三入口名片、快捷串门与个人待领箱。" },
    { name: "私人农场权限", id: "farm_perms", cats: ["ui"], tag: "混合联机", img: "screenshots/mp_farm_perms.webp", desc: "4 种访问模式、6 项细粒度操作授权、按好友收获分成与 10 秒请离。" },
    { name: "双人共享仓库", id: "shared_chest", cats: ["ui"], tag: "混合联机", img: "screenshots/mp_shared_chest.webp", desc: "独立双人隔离仓库，三桶溯源（共同收成 / 主人存入 / 好友存入）与自动清算。" },
    { name: "全服交易市场", id: "market_board", cats: ["ui"], tag: "混合联机", img: "screenshots/mp_market_board.webp", desc: "与集市实体摊位共用托管库存，标注最新出货参考价（南瓜 48 G）。" },
    { name: "面对面安全交易", id: "face_trade", cats: ["ui"], tag: "混合联机", img: "screenshots/mp_face_trade.webp", desc: "双方核对金币和物品，报价一变，双方都要重新确认。" },
  ];
  // Each edition draws the same connections it lists in the location card.
  const places = {
    mine: [10, 25, "矿洞"], whispering_woods: [32, 26, "松林"],
    tiny_ski: [64, 24, "滑雪场"], starlight_hill: [89, 19, "山丘"],
    tiny_city: [10, 54, "小镇"], station_path: [31, 53, "小站"],
    stream_valley: [55, 54, "花谷"], cottage_yard: [74, 58, "庭院"],
    cottage_interior: [91, 53, "小屋"], mirror_lake: [36, 85, "镜湖"],
    windmill_market: [72, 86, "集市"]
  };
  const paths = [
    ["mine", "whispering_woods"], ["whispering_woods", "tiny_ski"],
    ["whispering_woods", "starlight_hill", "Q58 -8"],
    ["whispering_woods", "station_path"], ["tiny_ski", "starlight_hill"],
    ["tiny_city", "station_path"], ["station_path", "stream_valley"],
    ["cottage_yard", "cottage_interior"], ["stream_valley", "mirror_lake"],
    ["mirror_lake", "windmill_market"], ["windmill_market", "cottage_yard"],
    ["tiny_city", "windmill_market", "C8 95 20 97 45 95 Q63 94"]
  ];
  const shots = Object.fromEntries(WORLD_SHOTS.map(shot => [shot.id, shot]));
  const terrain = document.querySelector(".terrain");
  const card = document.querySelector(".place");
  const versions = document.querySelectorAll("[data-edition]");
  const params = new URLSearchParams(location.search);
  let preview = params.get("edition") === "preview";
  let current = Object.hasOwn(places, params.get("place")) ? params.get("place") : "station_path";

  for (const [id, [x, y, name]] of Object.entries(places)) {
    const button = document.createElement("button");
    button.style.left = x + "%";
    button.style.top = y + "%";
    button.setAttribute("aria-label", shots[id].name);
    button.innerHTML = `<span>${name}</span>`;
    button.dataset.place = id;
    terrain.append(button);
  }
  function selectPlace(id) {
    current = id;
    const shot = shots[id];
    versions.forEach(b => b.setAttribute("aria-pressed", (b.dataset.edition === "preview") === preview));
    terrain.querySelectorAll("button").forEach(b => b.setAttribute("aria-pressed", b.dataset.place === id));
    const text = preview && id === "stream_valley" ? "沿溪边找柳叔钓鱼。回家时先去风车集市，再从公共村道走进自家庭院。" : shot.desc;
    const edition = preview ? "开发预览 · 尚未发布" : "正式版 v0.7.1";
    const open = card.querySelector("[data-lightbox]");
    card.querySelector("h2").textContent = shot.name;
    card.querySelector("p").textContent = text;
    card.querySelector(".edition-name").textContent = edition;
    open.dataset.caption = shot.name + " · " + edition;
    open.dataset.description = text;
    open.querySelector("img").src = open.dataset.lightbox = preview ? `preview/${id}.webp` : shot.img;
    open.querySelector("img").alt = shot.name;
    const neighbors = RESIDENTS.filter(person => (preview || !person.preview) &&
      (person.spot.includes(shot.name) || (id === "mine" && person.id === "skeleton")));
    card.querySelector(".meet").innerHTML = neighbors.map(person =>
      `<a href="villagers.html?who=${person.id}"><img src="${person.portrait}" alt="">${person.name}</a>`).join("");
    const junction = preview ? "windmill_market" : "cottage_yard";
    const routes = [...paths, ["stream_valley", junction], ["starlight_hill", junction, preview ? "C101 37 100 78" : "Q80 30"]];
    const exits = routes.filter(([a,b]) => a === id || b === id);
    terrain.querySelector(".roads").innerHTML = exits.map(([a,b,curve = "L"]) =>
      `<path d="M${places[a][0]} ${places[a][1]}${curve} ${places[b][0]} ${places[b][1]}"/>`).join("");
    card.querySelector(".connections").innerHTML = "可前往 " + exits.map(([a,b]) => {
      const next = a === id ? b : a;
      return `<button data-place="${next}">${shots[next].name}</button>`;
    }).join("");
  }
  function navigate(id) {
    selectPlace(id);
    const url = new URL(location.href);
    url.searchParams.set("place", id);
    if (preview) url.searchParams.set("edition", "preview");
    else url.searchParams.delete("edition");
    history.replaceState(null, "", url);
  }
  versions.forEach(b => b.onclick = () => {
    preview = b.dataset.edition === "preview";
    navigate(current);
  });
  document.querySelector(".atlas-map").onclick = e => {
    const button = e.target.closest("[data-place]");
    if (!button) return;
    navigate(button.dataset.place);
    if (!terrain.contains(button)) terrain.querySelector('[aria-pressed="true"]').focus({ preventScroll: true });
  };
  selectPlace(current);

  const storyMainImg = document.getElementById("story-main-img");
  const storyLabel = document.getElementById("story-beat-label");
  const storyTitle = document.getElementById("story-beat-title");
  const storyText = document.getElementById("story-beat-text");
  const storyThumbs = document.getElementById("story-thumbs");
  const storyAutoBtn = document.getElementById("story-autoplay-btn");
  let storyIdx = 0;
  let storyAuto = false;
  let storyTimer = null;

  const storyImg = document.getElementById("story-img");

  function selectStoryBeat(idx) {
    storyIdx = ((idx % STORY_BEATS.length) + STORY_BEATS.length) % STORY_BEATS.length;
    const b = STORY_BEATS[storyIdx];
    storyMainImg.src = b.src;
    storyMainImg.alt = `${b.label} ${b.title}`;
    storyImg.setAttribute("data-lightbox", b.src);
    storyImg.dataset.group = "story";
    storyImg.setAttribute("data-caption", `${b.label} · ${b.title} — ${b.text}`);
    storyLabel.textContent = b.label;
    storyTitle.textContent = b.title;
    storyText.textContent = b.text;
    storyThumbs.querySelectorAll(".story-thumb").forEach((el, i) => {
      el.classList.toggle("active", i === storyIdx);
      el.setAttribute("aria-pressed", i === storyIdx);
    });
  }

  function resetStoryTimer() {
    clearInterval(storyTimer);
    if (storyAuto) {
      storyTimer = setInterval(() => { if (!document.hidden && !document.querySelector("dialog[open]")) selectStoryBeat(storyIdx + 1); }, 6200);
    }
    storyAutoBtn.setAttribute("aria-pressed", String(storyAuto));
    storyAutoBtn.textContent = storyAuto ? "暂停播放" : "自动播放";
  }

  STORY_BEATS.forEach((b, i) => {
    const el = document.createElement("button");
    el.type = "button";
    el.className = "story-thumb" + (i === 0 ? " active" : "");
    el.setAttribute("aria-label", b.title);
    el.dataset.slide = b.src;
    el.dataset.caption = b.label;
    el.dataset.description = b.text;
    el.innerHTML = `<img src="${b.src}" alt="${b.title}" loading="lazy" /><span>${b.short}</span>`;
    el.addEventListener("click", () => {
      selectStoryBeat(i);
      resetStoryTimer();
    });
    storyThumbs.appendChild(el);
  });
  document.getElementById("story-prev").addEventListener("click", () => { selectStoryBeat(storyIdx - 1); resetStoryTimer(); });
  document.getElementById("story-next").addEventListener("click", () => { selectStoryBeat(storyIdx + 1); resetStoryTimer(); });
  storyAutoBtn.addEventListener("click", () => { storyAuto = !storyAuto; resetStoryTimer(); });
  selectStoryBeat(0);
  resetStoryTimer();

  function renderWorld(filter) {
    const items = WORLD_SHOTS.filter(shot => filter === "all" || shot.cats.includes(filter));
    document.querySelector("#world-grid").innerHTML = items.map(shot => `
      <button class="map-card" data-lightbox="${shot.img}" data-group="world" data-description="${shot.desc}">
        <img src="${shot.img}" alt="${shot.name}" loading="lazy">
        <b>${shot.name}</b><span>${shot.tag}</span>
      </button>`).join("");
    document.querySelectorAll("[data-world-filter]").forEach(b => {
      b.setAttribute("aria-pressed", b.dataset.worldFilter === filter);
    });
  }
  document.querySelector("#world-tabs").onclick = e => {
    const b = e.target.closest("[data-world-filter]");
    if (b) renderWorld(b.dataset.worldFilter);
  };
  renderWorld("all");
})();
