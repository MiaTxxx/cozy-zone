(() => {
  // ---------------- Hero Slides (5 Showcase Highlights) ----------------
  const HERO_SLIDES = [
    {
      src: "screenshots/world_cottage_yard.webp",
      title: "橡树小屋庭院",
      cap: "橡树小屋庭院（私人农场）：极简竖条活力 HUD、实景小地图、温馨小屋与樱树庭院",
    },
    {
      src: "screenshots/world_cottage_interior.webp",
      title: "橡树小屋室内",
      cap: "全新手绘橡树小屋室内：温暖原木地板、石砌壁炉、窗边阳光与电视灶台",
    },
    {
      src: "screenshots/world_mine.webp",
      title: "松林矿洞",
      cap: "全新手绘岩壁矿洞：摇曳火把光晕、复古电梯与蓝色矿晶",
    },
    {
      src: "screenshots/cg_04_train.webp",
      title: "清晨列车",
      cap: "6 幕像素 CG 开场剧情：搭乘清晨蒸汽列车穿过樱花山谷",
    },
    {
      src: "screenshots/mp_windmill_stalls.webp",
      title: "风车集市",
      cap: "风车集市：8 个玩家实体摆摊位、全服交易市场板与每日委托板",
    },
  ];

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
    { name: "橡树小屋庭院", id: "cottage_yard", cats: ["private", "refresh"], tag: "私人农场", tagCls: "tag-private", isNew: true, img: "screenshots/world_cottage_yard.webp", desc: "极简竖条体力 HUD、实景小地图、樱树庭院与牧场动物；联机按人隔离存档。" },
    { name: "橡树小屋室内", id: "cottage_interior", cats: ["private", "refresh"], tag: "私人室内", tagCls: "tag-private", isNew: true, img: "screenshots/world_cottage_interior.webp", desc: "全新手绘原木地板、石砌壁炉与阳光窗景；内置灶台料理、电视与衣橱换装。" },
    { name: "松林矿洞", id: "mine", cats: ["public", "refresh"], tag: "组队副本", tagCls: "tag-public", isNew: true, img: "screenshots/world_mine.webp", desc: "全新手绘岩壁、木梁与摇曳火把光晕；土岩/冰晶/熔岩矿层与每 5 层首领掉落。" },
    { name: "风车集市", id: "windmill_market", cats: ["public"], tag: "商业 / 丰收祭", tagCls: "tag-event", isNew: false, img: "screenshots/mp_windmill_stalls.webp", desc: "8 个玩家实体摆摊位、全服交易市场板、铁匠铺、每日委托板与秋季丰收祭会场。" },
    { name: "镜湖浅滩", id: "mirror_lake", cats: ["public"], tag: "水域 / 灯会", tagCls: "tag-event", isNew: false, img: "screenshots/world_mirror_lake.webp", desc: "多人个人结算垂钓点、北岸宝箱、圆舟寻宝与夏季夏夜灯会报名板。" },
    { name: "林间小站", id: "station_path", cats: ["public"], tag: "枢纽 / 花祭", tagCls: "tag-event", isNew: false, img: "screenshots/world_station_path.webp", desc: "旧礼堂 6 枚四季心石修复区、矿车特快传送枢纽与春季花祭会场。" },
    { name: "云顶滑雪场", id: "tiny_ski", cats: ["public"], tag: "雪山 / 排行榜", tagCls: "tag-event", isNew: false, img: "screenshots/world_tiny_ski.webp", desc: "索道缆车登顶、6 道红蓝回转旗门计时赛、雪怪白团与 Top-20 持久化滑雪榜。" },
    { name: "微风松林", id: "whispering_woods", cats: ["public"], tag: "公共森林", tagCls: "tag-public", isNew: false, img: "screenshots/world_whispering_woods.webp", desc: "个人结算木材/蘑菇采集、合作稀有矿脉、清除荆棘与林间木工坊。" },
    { name: "溪流花谷", id: "stream_valley", cats: ["public"], tag: "公共野外", tagCls: "tag-public", isNew: false, img: "screenshots/world_stream_valley.webp", desc: "沿河垂钓点、季节野花采集、钓客柳叔与采风画师沈墨。" },
    { name: "星光山丘", id: "starlight_hill", cats: ["public"], tag: "高地 / 星光夜", tagCls: "tag-public", isNew: false, img: "screenshots/world_starlight_hill.webp", desc: "秋日观景高地、水晶矿脉与冬季星光夜祭典会场。" },
    { name: "晴空微缩小镇", id: "tiny_city", cats: ["public"], tag: "公共小镇", tagCls: "tag-public", isNew: false, img: "screenshots/world_tiny_city.webp", desc: "杂货铺（手冲咖啡与精选种子）、城乡鲜食快递订单。" },
    { name: "每日橡木信箱", id: "mailbox_modal", cats: ["ui", "refresh"], tag: "新系统", tagCls: "tag-ui", isNew: true, img: "screenshots/feat_mailbox.webp", desc: "36 封手写山谷来信：第 2/4 天寄送垂钓竿与木剑，第 5 天寄来旧礼堂铜钥匙。" },
    { name: "田园出货箱面板", id: "shipping_bin_modal", cats: ["ui", "refresh"], tag: "新系统", tagCls: "tag-ui", isNew: true, img: "screenshots/feat_shipping_bin.webp", desc: "逐件或整组投入、支持取回上一笔与实时预计入账金币预览，夜间自动结算。" },
    { name: "联机好友与待领箱", id: "social_hub", cats: ["ui"], tag: "混合联机", tagCls: "tag-ui", isNew: false, img: "screenshots/mp_social_hub.webp", desc: "唯一好友码、在线状态、三入口名片、快捷串门与个人待领箱。" },
    { name: "私人农场权限", id: "farm_perms", cats: ["ui"], tag: "混合联机", tagCls: "tag-ui", isNew: false, img: "screenshots/mp_farm_perms.webp", desc: "4 种访问模式、6 项细粒度操作授权、按好友收获分成与 10 秒请离。" },
    { name: "双人共享仓库", id: "shared_chest", cats: ["ui"], tag: "混合联机", tagCls: "tag-ui", isNew: false, img: "screenshots/mp_shared_chest.webp", desc: "独立双人隔离仓库，三桶溯源（共同收成 / 主人存入 / 好友存入）与自动清算。" },
    { name: "全服交易市场", id: "market_board", cats: ["ui"], tag: "混合联机", tagCls: "tag-ui", isNew: false, img: "screenshots/mp_market_board.webp", desc: "与集市实体摊位共用托管库存，标注最新出货参考价（南瓜 48 G）。" },
    { name: "面对面安全交易", id: "face_trade", cats: ["ui"], tag: "混合联机", tagCls: "tag-ui", isNew: false, img: "screenshots/mp_face_trade.webp", desc: "双方实时核对金币与物品，任意改动自动重置双方确认，服务端原子交换。" },
  ];

  // ---------------- 14 Valley Residents (real lines from NpcDialogueBank) ----------------
  const RESIDENTS = [
    { name: "苏晴", role: "山谷伙伴", spot: "橡树小屋庭院 · 林间小站", portrait: "portraits/girl_portrait.png", icon: "🌸", quote: "“早安！今天的山谷空气里有一股刚割过青草的甜味。”" },
    { name: "周伯", role: "老站长", spot: "林间小站", portrait: "portraits/station_master_portrait.png", icon: "🚂", quote: "“老站台的挂钟我每天清晨都要上一次发条，总觉得它停了，盼头也就停了。”" },
    { name: "杏儿", role: "花匠", spot: "林间小站 · 风车集市", portrait: "portraits/florist_portrait.png", icon: "🌻", quote: "“早上露水还没散的时候采花，花瓣能多鲜亮整整两天呢！”" },
    { name: "沈墨", role: "采风画师", spot: "溪流花谷 · 镜湖浅滩", portrait: "portraits/painter_portrait.png", icon: "🎨", quote: "“木桥在清晨六点和傍晚五点半的光影完全不同，前者清透，后者像融化的琥珀。”" },
    { name: "梅婶", role: "茶点奶奶", spot: "林间小站 · 风车集市", portrait: "portraits/grandma_portrait.png", icon: "🥧", quote: "“人这一辈子呀，就像腌果酱，急不得，慢慢熬才能熬出回甜。”" },
    { name: "阿禾", role: "农场姑娘", spot: "橡树小屋庭院", portrait: "portraits/farmer_portrait.png", icon: "🥕", quote: "“土地是最诚实的伙伴，你今天给它一瓢水，过几天它就还你一颗饱满的瓜！”" },
    { name: "阿锻", role: "铁匠", spot: "风车集市 · 林间小站", portrait: "portraits/blacksmith_portrait.png", icon: "⚒️", quote: "“火候差一分，铁锭就脆一分。干打铁这一行，最忌讳心浮气躁。”" },
    { name: "柳叔", role: "钓客", spot: "溪流花谷 · 镜湖浅滩", portrait: "portraits/angler_portrait.png", icon: "🎣", quote: "“钓鱼讲究一个‘静’字——鱼没咬钩的时候，其实是在考验谁的心更沉。”" },
    { name: "阿木", role: "樵夫", spot: "微风松林", portrait: "portraits/lumberjack_portrait.png", icon: "🪓", quote: "“松木清香、橡木结实，砍倒老树时记得听那声清脆的裂响！”" },
    { name: "咕噜", role: "蘑菇哥布林", spot: "微风松林", portrait: "portraits/goblin_portrait.png", icon: "🍄", quote: "“咕噜噜！荧光蓝菇晚上会一闪一闪的，像掉进草丛里的小星星！”" },
    { name: "咔咔", role: "矿洞守卫", spot: "微风松林 · 矿洞口", portrait: "portraits/skeleton_portrait.png", icon: "⚔️", quote: "“咔咔！每往矿洞深处走 5 层，电梯就会为你自动记录一次层数！”" },
    { name: "小城", role: "杂货店长", spot: "晴空微缩小镇", portrait: null, icon: "☕", quote: "“手冲咖啡除了提神，喝完还能让你跑得跟风一样快，逛大地图必备！”" },
    { name: "阿速", role: "城乡快递员", spot: "晴空微缩小镇", portrait: null, icon: "🚲", quote: "“有朝一日我想把邮袋送到火车站，亲眼看蒸汽列车再发一次车！”" },
    { name: "白团", role: "雪山雪怪", spot: "云顶滑雪场", portrait: null, icon: "⛄", quote: "“要是冻着了，白团可以把大毛爪借你捂手！山谷冬夜的星星超亮哦。”" },
  ];

  // ---------------- Hybrid Multiplayer Modules (incl. Go Anti-Cheat) ----------------
  const MP_MODULES = [
    {
      id: "m1",
      label: "M1 好友与待领箱",
      title: "唯一好友码 · 三入口名片 · 个人待领箱",
      desc: "以持久化角色身份为全局主键，自动分配防混淆唯一好友码（CZ-XXXX-XXXX）。改名后好友关系与权限完整保留。",
      img: "screenshots/mp_social_hub.webp",
      cap: "联机好友中心：展示我的好友码、在线状态、外观头像名片、快捷串门与个人待领箱入口",
      bullets: [
        "三种加好友入口：输入好友码、点击公共地图远程玩家、或搜索昵称，均先展示完整名片再申请。",
        "重名自动追加 #2 / #3 后缀，离线档案继续占位防止冒充。",
        "个人待领箱支持在线实时推送与离线落盘，统一领取寄售货款、撤单余货、代收/分成收益与赛奖。",
      ],
    },
    {
      id: "m2",
      label: "M2 私人农场与权限",
      title: "独立私人农场 · 细粒度权限 · 10 秒请离",
      desc: "每位玩家的私人农场独立保存在专属存档文件中，服务端严格隔离同图可见性与状态同步。",
      img: "screenshots/mp_farm_perms.webp",
      cap: "私人农场权限面板：访问模式切换、长期通行权、6 项细粒度权限勾选与按好友收获分成规则",
      bullets: [
        "四种访问模式：申请访问（默认）、好友自由访问、仅限邀请、禁止访问（仅暂停通行权，重开自动恢复）。",
        "进门权限与参观 / 浇水 / 种植 / 收获 / 装修 / 主人离线可进入 6 项操作权限分开管理。",
        "撤销进门权限时立即拦截后续操作、自动关闭共享仓界面，顶部 10 秒倒计时结束后送回自家并保留已获物品。",
      ],
    },
    {
      id: "m2b",
      label: "M2 双人共享仓库",
      title: "独立双人共享仓库 · 三桶溯源 · 自动清算",
      desc: "选择“完全共享”时，农场主人与每位获授权好友各有一个专属仓库，彼此严格隔离。",
      img: "screenshots/mp_shared_chest.webp",
      cap: "独立双人共享仓库：同格物品精确追踪共同收成、主人存入与好友存入三桶来源",
      bullets: [
        "仅主人与对应好友两人可见可存取，第三方好友即使在同一农场也无法窥视或操作。",
        "取出顺序严格遵循「共同收成 → 本人存入」，严禁取走对方个人存入的物品。",
        "解除共享或删除好友前先预览清算清单，确认后个人存入原路退回、共同收成平分（奇数 +1 归主人）。",
      ],
    },
    {
      id: "m5a",
      label: "M5 摆摊与交易市场",
      title: "风车集市 8 实体摊位 · 离线寄售 · 全服交易市场",
      desc: "同一批寄售商品在风车集市实体摊位与全服交易市场共用服务端托管库存，卖家离开或下线后依然可以成交。",
      img: "screenshots/mp_market_board.webp",
      cap: "全服交易市场：支持搜索、按价格/时间排序、标注最新出货参考价（南瓜 48 G）",
      bullets: [
        "并发购买最后 1 件时由服务端原子结算：仅首位买家成交，次位买家 0 扣款。",
        "上架与浏览均展示最新出货箱参考价（如南瓜基础价 48 G），标价低于基础价会弹出确认提醒。",
        "成交货款与撤单余货自动进入卖家个人待领箱，离线卖家的收益在下次登录即可领取。",
      ],
    },
    {
      id: "m5b",
      label: "M5 面对面交易",
      title: "双向透明核对 · 任意改价重置双方确认",
      desc: "在公共地图点击远程玩家名片即可发起面对面交易，由服务端托管交易会话并保障原子交换。",
      img: "screenshots/mp_face_trade.webp",
      cap: "面对面安全交易：双方实时查看彼此金币与物品报价，修改任何项目立即取消双方确认",
      bullets: [
        "双方同时核对对方提供的物品明细与金币金额。",
        "防调包机制：任意一方修改金币或物品，立即将双方确认状态全部重置为“等待确认”。",
        "仅当双方均再次确认后，服务端执行原子交换并立即双端落盘。",
      ],
    },
    {
      id: "ac",
      label: "🛡️ Go 反作弊",
      title: "Go 独立服三层反作弊 · 护航公平交易",
      desc: "200 人并发 Go 独立服仅占约 7.5 MB 内存，同时内置三层轻量化服务端反作弊，防止变速、刷金与刷包攻击。",
      img: "screenshots/mp_windmill_stalls.webp",
      cap: "风车集市公共世界：全服交易、摆摊与社交均受 Go 独立服权威规则保护",
      bullets: [
        "第一层 · 移动速率钳位：服务端校验每帧位移上限（兼容冲刺与咖啡 Buff），异常瞬移与变速立即回弹钳制。",
        "第二层 · 权威经济结算：出货、买卖、摆摊、交易、分成与首领掉落全部由服务端按实时库存与目录价重算，拒绝伪造金币。",
        "第三层 · 滑动窗口限流：对高频 RPC 请求实施速率窗口限制与拦截计数，可通过 /health 接口实时观测拦截统计。",
      ],
    },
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
    { slot: "8", name: "练习木剑", how: "第 4 天信箱获赠（咔咔寄来）", buy: "80 G", desc: "击退矿洞怪物与每 5 层组队首领" },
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

  // ---------------- Toast & Clipboard ----------------
  const toastEl = document.getElementById("toast");
  let toastTimer = null;
  function showToast(msg) {
    toastEl.textContent = msg;
    toastEl.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove("show"), 2400);
  }

  document.addEventListener("click", (e) => {
    const btn = e.target.closest("[data-copy]");
    if (!btn) return;
    const text = btn.getAttribute("data-copy");
    const msg = btn.getAttribute("data-toast") || "已复制到剪贴板！";
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).then(() => showToast(msg));
    } else {
      const ta = document.createElement("textarea");
      ta.value = text;
      document.body.appendChild(ta);
      ta.select();
      document.execCommand("copy");
      ta.remove();
      showToast(msg);
    }
  });

  // ---------------- Mobile Hamburger Menu ----------------
  const navToggle = document.getElementById("nav-toggle");
  const mobileDrawer = document.getElementById("mobile-drawer");
  function setDrawerOpen(open) {
    navToggle.setAttribute("aria-expanded", String(open));
    mobileDrawer.hidden = !open;
  }
  navToggle.addEventListener("click", () => {
    const expanded = navToggle.getAttribute("aria-expanded") === "true";
    setDrawerOpen(!expanded);
  });
  mobileDrawer.addEventListener("click", (e) => {
    if (e.target.closest("a")) setDrawerOpen(false);
  });

  // ---------------- Lightbox with Prev/Next & Keyboard Nav ----------------
  const lb = document.getElementById("lightbox");
  const lbImg = document.getElementById("lightbox-img");
  const lbCap = document.getElementById("lightbox-cap");
  const lbCounter = document.getElementById("lightbox-counter");
  const lbPrev = document.getElementById("lightbox-prev");
  const lbNext = document.getElementById("lightbox-next");
  let lbItems = [];
  let lbIndex = 0;

  function renderLightboxItem() {
    if (!lbItems.length) return;
    const item = lbItems[lbIndex];
    lbImg.src = item.src;
    lbImg.alt = item.cap || "";
    lbCap.textContent = item.cap || "";
    if (lbItems.length > 1) {
      lbCounter.textContent = `${lbIndex + 1} / ${lbItems.length}`;
      lbCounter.hidden = false;
      lbPrev.hidden = false;
      lbNext.hidden = false;
    } else {
      lbCounter.hidden = true;
      lbPrev.hidden = true;
      lbNext.hidden = true;
    }
  }

  function openLightbox(items, startIdx = 0) {
    lbItems = items;
    lbIndex = ((startIdx % items.length) + items.length) % items.length;
    renderLightboxItem();
    lb.classList.add("open");
  }

  function stepLightbox(delta) {
    if (lbItems.length <= 1) return;
    lbIndex = (lbIndex + delta + lbItems.length) % lbItems.length;
    renderLightboxItem();
  }

  function closeLightbox() {
    lb.classList.remove("open");
  }

  document.getElementById("lightbox-close").addEventListener("click", closeLightbox);
  lbPrev.addEventListener("click", (e) => { e.stopPropagation(); stepLightbox(-1); });
  lbNext.addEventListener("click", (e) => { e.stopPropagation(); stepLightbox(1); });
  lb.addEventListener("click", (e) => { if (e.target === lb) closeLightbox(); });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      if (lb.classList.contains("open")) closeLightbox();
      else if (!mobileDrawer.hidden) setDrawerOpen(false);
    } else if (lb.classList.contains("open")) {
      if (e.key === "ArrowLeft") stepLightbox(-1);
      else if (e.key === "ArrowRight") stepLightbox(1);
    }
  });

  document.addEventListener("click", (e) => {
    const el = e.target.closest("[data-lightbox]");
    if (!el) return;
    const src = el.getAttribute("data-lightbox");
    const cap = el.getAttribute("data-caption") || el.getAttribute("alt") || "";
    const group = el.getAttribute("data-group");
    if (group === "story") {
      const list = STORY_BEATS.map((b) => ({ src: b.src, cap: `${b.label} · ${b.title} — ${b.text}` }));
      const idx = Math.max(0, list.findIndex((x) => x.src === src));
      openLightbox(list, idx);
    } else if (group === "hero") {
      const list = HERO_SLIDES.map((s) => ({ src: s.src, cap: s.cap }));
      const idx = Math.max(0, list.findIndex((x) => x.src === src));
      openLightbox(list, idx);
    } else if (group === "world") {
      const cards = Array.from(document.querySelectorAll("#world-grid [data-lightbox]"));
      const list = cards.map((c) => ({ src: c.getAttribute("data-lightbox"), cap: c.getAttribute("data-caption") || "" }));
      const idx = Math.max(0, cards.indexOf(el));
      openLightbox(list, idx);
    } else {
      openLightbox([{ src, cap }], 0);
    }
  });

  // ---------------- Hero Slider ----------------
  const heroMainImg = document.getElementById("hero-main-img");
  const heroMainCap = document.getElementById("hero-main-cap");
  const heroThumbs = document.getElementById("hero-thumbs");
  let heroIdx = 0;

  heroMainImg.setAttribute("data-group", "hero");

  function selectHero(idx) {
    heroIdx = ((idx % HERO_SLIDES.length) + HERO_SLIDES.length) % HERO_SLIDES.length;
    const s = HERO_SLIDES[heroIdx];
    heroMainImg.src = s.src;
    heroMainImg.alt = s.title;
    heroMainImg.setAttribute("data-lightbox", s.src);
    heroMainImg.setAttribute("data-caption", s.cap);
    heroMainCap.textContent = s.cap;
    heroThumbs.querySelectorAll(".hero-thumb").forEach((b, i) => {
      b.classList.toggle("active", i === heroIdx);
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
  document.getElementById("hero-prev").addEventListener("click", () => selectHero(heroIdx - 1));
  document.getElementById("hero-next").addEventListener("click", () => selectHero(heroIdx + 1));

  // ---------------- 6-Beat Opening Story Player ----------------
  const storyMainImg = document.getElementById("story-main-img");
  const storyLabel = document.getElementById("story-beat-label");
  const storyTitle = document.getElementById("story-beat-title");
  const storyText = document.getElementById("story-beat-text");
  const storyThumbs = document.getElementById("story-thumbs");
  const storyAutoBtn = document.getElementById("story-autoplay-btn");
  let storyIdx = 0;
  let storyAuto = !window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  let storyTimer = null;

  storyMainImg.setAttribute("data-group", "story");

  function selectStoryBeat(idx) {
    storyIdx = ((idx % STORY_BEATS.length) + STORY_BEATS.length) % STORY_BEATS.length;
    const b = STORY_BEATS[storyIdx];
    storyMainImg.src = b.src;
    storyMainImg.alt = `${b.label} ${b.title}`;
    storyMainImg.setAttribute("data-lightbox", b.src);
    storyMainImg.setAttribute("data-caption", `${b.label} · ${b.title} — ${b.text}`);
    storyLabel.textContent = b.label;
    storyTitle.textContent = b.title;
    storyText.textContent = b.text;
    // Restart Ken Burns smoothly
    storyMainImg.classList.remove("story-ken-burns");
    void storyMainImg.offsetWidth;
    storyMainImg.classList.add("story-ken-burns");
    storyThumbs.querySelectorAll(".story-thumb").forEach((el, i) => {
      el.classList.toggle("active", i === storyIdx);
    });
  }

  function resetStoryTimer() {
    clearInterval(storyTimer);
    if (storyAuto) {
      storyTimer = setInterval(() => selectStoryBeat(storyIdx + 1), 6200);
    }
    storyAutoBtn.setAttribute("aria-pressed", String(storyAuto));
    storyAutoBtn.textContent = storyAuto ? "⏸ 自动播放" : "▶ 自动播放";
  }

  STORY_BEATS.forEach((b, i) => {
    const el = document.createElement("button");
    el.type = "button";
    el.className = "story-thumb" + (i === 0 ? " active" : "");
    el.setAttribute("aria-label", b.title);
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

  // ---------------- Unified World & System Gallery ----------------
  const worldGrid = document.getElementById("world-grid");
  function renderWorld(filter) {
    const items = filter === "all" ? WORLD_SHOTS : WORLD_SHOTS.filter((m) => m.cats.includes(filter));
    worldGrid.innerHTML = items
      .map(
        (m) => `
          <article class="map-card" data-lightbox="${m.img}" data-group="world" data-caption="${m.name}（${m.tag}）— ${m.desc}">
            <div class="map-thumb-wrap">
              <img src="${m.img}" alt="${m.name} 实机画面" loading="lazy" />
              ${m.isNew ? '<span class="map-new-badge">✨ 新翻新</span>' : ""}
              <span class="map-zoom-badge">🔍 点击查看大图</span>
            </div>
            <div class="map-card-body">
              <div class="map-card-top">
                <h3>${m.name}</h3>
                <span class="tag ${m.tagCls}">${m.tag}</span>
              </div>
              <p>${m.desc}</p>
              <span class="map-id">${m.id}</span>
            </div>
          </article>
        `
      )
      .join("");
  }
  document.getElementById("world-tabs").addEventListener("click", (e) => {
    const b = e.target.closest("[data-world-filter]");
    if (!b) return;
    document.querySelectorAll("#world-tabs .tab-btn").forEach((x) => x.classList.remove("active"));
    b.classList.add("active");
    renderWorld(b.dataset.worldFilter);
  });
  renderWorld("all");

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
                <div class="resident-spot">📍 ${r.spot}</div>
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
  });
  renderGuide("residents");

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
    mpShotImg.alt = m.title;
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

  // ---------------- Gentle Sunlit Petals Canvas ----------------
  const canvas = document.getElementById("petal-canvas");
  if (canvas && canvas.getContext && !window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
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

  // ---------------- Live Go Server Health Poll (only on plain HTTP to avoid HTTPS mixed-content) ----------------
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
          liveMeta.textContent = `第 ${d.year} 年${sCn} ${d.day} 日 ${hh}:${mm} · 反作弊拦截 ${d.anticheat_blocks || 0}`;
        }
      })
      .catch(() => {});
  }
})();
