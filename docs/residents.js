// Shared by the field guide and the village album. Stories adapt the in-game daily dialogue.
const RESIDENTS = [
  {
    id: "wenjing", name: "文静", role: "手账旅人", preview: true,
    spot: "镜湖浅滩 · 风车集市 · 星光山丘", gifts: "桂花珍珠奶茶、暖心蜂蜜茶点、草莓、清香花草茶、山野花", portrait: "portraits/wenjing_portrait.png",
    quote: "“我把今天遇到的可爱小事都写进手账啦，不过最喜欢的一页，还是留给傍晚的星光山丘。”",
    story: "初次在镜湖遇见，文静就分给你一杯温热的桂花奶茶。她的手账里夹着一枚梧桐叶书签。要是好奇它的来历，傍晚去山丘的长椅上，陪她坐一会儿吧。", next: "painter"
  },
  {
    id: "companion", name: "苏晴", role: "山谷伙伴", spot: "橡树小屋庭院 · 林间小站", birthday: "春 21 日", gifts: "山野花、暖心蜂蜜茶点、清香花草茶", portrait: "portraits/girl_portrait.png",
    quote: "“早安！今天的山谷空气里有一股刚割过青草的甜味。”",
    story: "苏晴还记得外公在樱树下修剪枝叶的样子。你回到山谷后，她发现周伯每天擦站牌时，又开始哼小曲了。", next: "station_master"
  },
  {
    id: "station_master", name: "周伯", role: "老站长", spot: "林间小站", birthday: "冬 22 日", gifts: "旧站台明信片、晴空手冲咖啡", portrait: "portraits/station_master_portrait.png",
    quote: "“老站台的挂钟我每天清晨都要上一次发条，总觉得它停了，盼头也就停了。”",
    story: "最后一班蒸汽列车开走后，小站忽然只剩下蝉鸣。周伯守着挂钟，有时也惦记着年轻时最爱吃的梅婶的蜂蜜茶点。", next: "grandma"
  },
  {
    id: "florist", name: "杏儿", role: "花匠", spot: "林间小站 · 风车集市", birthday: "春 8 日", gifts: "山野花、清香花草茶", portrait: "portraits/florist_portrait.png",
    quote: "“早上露水还没散的时候采花，花瓣能多鲜亮整整两天呢！”",
    story: "花摊收了，剩下的小花还有个去处。杏儿把它们插进玻璃罐，转头又托你提醒桥边的沈墨，画画别忘了喝水。", next: "painter"
  },
  {
    id: "painter", name: "沈墨", role: "采风画师", spot: "溪流花谷 · 镜湖浅滩", birthday: "夏 20 日", gifts: "山野花、四季溪谷速写", portrait: "portraits/painter_portrait.png",
    quote: "“木桥在清晨六点和傍晚五点半的光影完全不同，前者清透，后者像融化的琥珀。”",
    story: "在城里办画展，大家只问画值多少钱。回到溪谷，沈墨想在周伯的旧明信片上，找回最初提笔时的心情。", next: "station_master"
  },
  {
    id: "grandma", name: "梅婶", role: "茶点奶奶", spot: "林间小站 · 风车集市", birthday: "秋 3 日", gifts: "暖心蜂蜜茶点、清香花草茶、果香红莓", portrait: "portraits/grandma_portrait.png",
    quote: "“人这一辈子呀，就像腌果酱，急不得，慢慢熬才能熬出回甜。”",
    story: "孙子去了远海，秋节很久没回来。梅婶听见门口的风铃响就高兴，舀汤时还不忘夸阿禾一早就去帮人照看菜畦。", next: "farmer"
  },
  {
    id: "farmer", name: "阿禾", role: "农场姑娘", spot: "橡树小屋庭院", birthday: "春 16 日", gifts: "胡萝卜、向日葵、暖心蜂蜜茶点", portrait: "portraits/farmer_portrait.png",
    quote: "“土地是最诚实的伙伴，你今天给它一瓢水，过几天它就还你一颗饱满的瓜！”",
    story: "家里人劝她进城，阿禾却想靠双手把农场撑起来。听阿锻说矿晶能做洒水器，她已经在盘算能多睡多久了。", next: "blacksmith"
  },
  {
    id: "blacksmith", name: "阿锻", role: "铁匠", spot: "风车集市 · 林间小站", birthday: "春 12 日", gifts: "黑铁矿、金矿石、蓝晶宝石", portrait: "portraits/blacksmith_portrait.png",
    quote: "“火候差一分，铁锭就脆一分。干打铁这一行，最忌讳心浮气躁。”",
    story: "阿锻的师父当年抢修矿轨，把家传的铜锤落在了深处。矿洞口的咔咔也听说了这件事。", next: "skeleton"
  },
  {
    id: "angler", name: "柳叔", role: "钓客", spot: "溪流花谷 · 镜湖浅滩", birthday: "夏 5 日", gifts: "鲜鱼、扇贝壳、橙海星", portrait: "portraits/angler_portrait.png",
    quote: "“钓鱼讲究一个‘静’字——鱼没咬钩的时候，其实是在考验谁的心更沉。”",
    story: "柳叔年轻时是个急性子，在河边坐了十年，脾气才被水流磨平。清晨去溪流花谷，除了他的钓竿，还能见到沈墨的画夹。", next: "painter"
  },
  {
    id: "lumberjack", name: "阿木", role: "樵夫", spot: "微风松林", birthday: "秋 18 日", gifts: "木材、松林红菇", portrait: "portraits/lumberjack_portrait.png",
    quote: "“松木清香、橡木结实，砍倒老树时记得听那声清脆的裂响！”",
    story: "旧礼堂的大梁，是阿木的爷爷带人扛下山的。如今阿木在林间巡走，碰到咕噜，还会分它半个烤红薯。", next: "goblin"
  },
  {
    id: "goblin", name: "咕噜", role: "蘑菇哥布林", spot: "微风松林", birthday: "冬 10 日", gifts: "荧光蓝菇、松林红菇", portrait: "portraits/goblin_portrait.png",
    quote: "“咕噜噜！荧光蓝菇晚上会一闪一闪的，像掉进草丛里的小星星！”",
    story: "以前有人一见尖耳朵就跑，阿木却肯留下来聊天。咕噜藏在树洞里的蓝石头，可千万别告诉阿锻。", next: "lumberjack"
  },
  {
    id: "skeleton", name: "咔咔", role: "矿洞守卫", spot: "微风松林 · 矿洞口", birthday: "秋 24 日", gifts: "蓝晶宝石", portrait: "portraits/skeleton_portrait.png",
    quote: "“咔咔！每往矿洞深处走 5 层，电梯就会为你自动记录一次层数！”",
    story: "咔咔守了三十年矿洞，最盼有人陪它比剑。想切磋就带上木剑，想听铜锤的故事就去问阿锻。", next: "blacksmith"
  },
  {
    id: "city_grocer", name: "小城", role: "杂货店长", spot: "晴空微缩小镇", birthday: "夏 14 日", gifts: "晴空手冲咖啡、小麦、南瓜", portrait: "portraits/city_grocer_portrait.png",
    quote: "“手冲咖啡除了提神，喝完还能让你跑得跟风一样快，逛大地图必备！”",
    story: "城里人买咖啡熬夜，山谷的人端着咖啡看风景。雨天店里清静，小城一边听唱片记账，一边想着哪天也背个画夹出门。", next: "painter"
  },
  {
    id: "city_courier", name: "阿速", role: "城乡快递员", spot: "晴空微缩小镇", birthday: "秋 9 日", gifts: "手作木艺礼盒、晴空手冲咖啡、旧站台明信片", portrait: "portraits/city_courier_portrait.png",
    quote: "“有朝一日我想把邮袋送到火车站，亲眼看蒸汽列车再发一次车！”",
    story: "给城里送铁器的包裹总是特别沉。阿速在小城的店里喝杯冰咖啡，又骑上车，盼着有天能把邮袋送上蒸汽列车。", next: "city_grocer"
  },
  {
    id: "yeti", name: "白团", role: "雪山雪怪", spot: "云顶滑雪场", birthday: "冬 4 日", gifts: "果香红莓、鲜菇奶香浓汤", portrait: "portraits/ski_yeti_portrait.png",
    quote: "“要是冻着了，白团可以把大毛爪借你捂手！山谷冬夜的星星超亮哦。”",
    story: "白团每晚数完星座才睡，还给山上的雪人安了胡萝卜鼻子。要是能把梅婶炉子上的热南瓜汤带上山就好了。", next: "grandma"
  },
];
