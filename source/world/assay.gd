extends "res://world/assay_shared.gd"
# Only the non-invasive reader is handled. The sealed original never moves.
const ORDER={
	"weld":["popcover","backleaf","unfinished","handover"],
	"plate":["turnfilms","proofglass","refute"],
	"claim":["feed","clockface","signedby","terminal"],
	"base":["foot0","shim0","gap0","foot1","shim1","gap1","foot2","shim2","gap2","foot3","shim3","gap3","peak","floor","hairline"],
	"rope":["grazing","curl","drawn","hold"],
	"annual":["rift","overlap","scope"],
	"box":["tools","redtail","return"],
	"meter":["orient","carry","witness","afterwork"],
	"signed":["unseal","marshal","value","putative","maker"],
	"init":["fanout","counter","firstparty","reply"],
	"actual":["bridge","separate","docksite","clinic"],
	"original":["salmon","fiducial","low","fore"],
	"model":["ribbon","record","heel","arcfirst","arcsecond"],
	"surrogate":["amber","iris","empty"],
	"cut":["lip","mark0","mark1","mark2","path"],
	"clock":["spindle","log","seal","late"],
	"med":["sample","last","burst","span"]}
const BAD={
	"dye":"橙色封套归还后可再用。要查的是套内原票。",
	"front":"这面是项目名和交船看护签认。翻到背面才能核施工后的状态。",
	"passweld":"补缮是已记载的施工项目。再找一行说施工之后要查什么。",
	"blankweld":"出厂栏没有签名。看护与出厂签在两处。",
	"slots":"这是装片的提柄。让右侧压轮走满一程，逐格查看对应物。",
	"proofnone":"备用仪尚未核查，领片柜没有记录，不能据此断定从未检查。",
	"stampclaim":"这个印记是折纸轴的止口。拨动左轮才能读原回执。",
	"notdate":"这是模板落款，不能代替领取时间。",
	"pretend":"报到时间不能代签收。附页里哪一处该签却没签？",
	"ownerclaim":"相同格式可以批量生成。谁领了钱、谁经手发放，还得另查。",
	"repairship0":"这一格有船形底纹。找一找哪一格只有同心校准环。",
	"repairship1":"这一格有船形底纹。找一找哪一格只有同心校准环。",
	"repairship2":"这一格有船形底纹。找一找哪一格只有同心校准环。",
	"repairship3":"这一格有船形底纹。找一找哪一格只有同心校准环。",
	"repairship5":"这一格有船形底纹。找一找哪一格只有同心校准环。",
	"repairship6":"这一格有船形底纹。找一找哪一格只有同心校准环。",
	"clouds":"那条亮边是水面反光。去看底座下四个承力点。",
	"samefoot":"初测已经写下。等四角都量完，选出间隙最大的一处再回去复测。",
	"zeroonly":"现在只有甲板的位置。往上扫过缝口，还需要找垫脚底面。",
	"paintlip":"这是补漆的外缘。先沿下方的甲板取一条准线。",
	"firsttwo":"半毫米是前左和前右两处之差。比较全距需要找全四张里最大和最小的。",
	"falsepeak":"这张不是四角里读数最大的。四张纸条的顺序按船头排。",
	"falsefloor":"再看一眼，另外一张的间隙还要小。",
	"reach":"这条裂纹提示要复查。只凭它定不出补漆和断缆的先后。",
	"direct":"断口是采样位置。移动挡光片就能看清，别拉拽散股。",
	"fold":"这边受光后是一道细亮线。另一边的纤维弯回去了。",
	"braid":"这段编织还完整，关注断口另一侧被拉亮的窄带。",
	"wearout":"卷曲和延展的分布可以保全。纤维在船上用了几年，断口没有日期。",
	"printed":"蓝色回纹是纸上的边饰。右上方的裂缝在塑封上。",
	"inside":"纸内只有部分印迹。点红章落到透明边上的那半圈。",
	"validwinch":"检验合格要看检过什么。这张单子里找不到绞车水平度和补焊后的探伤。",
	"cover":"干区没有事故当时的连续记录。这里能确认的是现在留下的东西。",
	"otherhandle":"那几把都没缠旧胶布。找被压在最下面的长柄。",
	"keepwrench":"这是许芮自领的私物，记录外观后应归还。不能把收下它当作保全了事发现场。",
	"backwards":"纸页若倒过来，左前会变成右后。两枚船头记号要指到同一边。",
	"stale":"这是一栏施工记录，和原位的四张纸条无关。",
	"signedall":"卢盛是在场签认。这里没有签出厂合格，也不能代领理赔款。",
	"beforework":"这是七月九日事后测量。没有补焊前的基线，不能把四个数倒填回去。",
	"centre":"这是簿封上的压花。真正能转动的是右边有细纹的白色拨耳。",
	"single":"这里只标出托管中心的出库号。原簿还得跟入站回执对读。",
	"oldvalue":"原值在这次修改之前已经生效。找出这一笔提交后的值。",
	"alias":"展示姓名可以沿用。把遮在上面的名牌推开，看谁执行了这一行。",
	"other":"登记在谁名下，和这笔修改由谁执行，是两项记录。",
	"axle":"铆轴固定着两页的出处，不能从这里撬。顺着白叶的弧线向右拨。",
	"nearby":"两个日期相同仍可能是两笔申请。让两页的事务纹合在一起。",
	"onsite":"这一页是现场的回答。没有请求，哪来回答？",
	"double":"刚才留存了请求。另一页记录的是谁在现场应答。",
	"prefix":"两枚记录共用的索引只能用来查找。提起横扣，保留下面的实物来源。",
	"merged":"编号虽然相同，来源栏里的两份原档不能叠作一份。",
	"second":"这一枚取自边境监护。先查谁在事发台上完成现场确认。",
	"same":"现场确认与边境监护各留一栏。已核对过的来源不能兼作另一枚的记录。",
	"spark":"亮斑在相纸表层。用右侧凸耳送片，别碰影像。",
	"reprint":"翻印时会变倍率。先对齐原片同框拍下的三枚标。",
	"flat":"前两道都贴着基线。找偏出那条线的一道。",
	"peel":"撕开条封会破坏留样。沿上面的轴退开挂签。",
	"label":"这一格只写装夹布局。还要看右下角盖着哪个状态。",
	"pin":"针足能落点，不能沿弧计长。翻转梭背，把轮足露出来。",
	"straight":"两点之间的直线是弦。柜上要的是轮子贴着金边走过的距离。",
	"skipII":"跨过中间落点会把两段混成一个数。到第二处先落一次读数。",
	"vents":"侧边三道凸纹方便戴手套拿取。封条应该跨过接缝。",
	"open":"运输壳不用打开。对着观察窗移动读光即可。",
	"owner":"这是保管处。看下面那一行有没有个人登记。",
	"shine":"匣面的亮弧跟着视角动。看封在垫里的那条暗弧。",
	"laminate":"这是垫底的编织衬层。上方紧贴焦缩处才有炭化。",
	"face":"同一秒内仍有先后。两个钟面贴合不能证明是同一笔操作。",
	"early":"这一行的提交标记紧挨着上沿。沿着同笔事务往下找后发生的一行。",
	"report":"三张纸都从 P-7 出单。打开封存的设备页才能查到事务的先后。",
	"after":"灰带里的尖峰标着设备干扰。不能拿它充作有效神经采样。",
	"precise":"外部对时存在误差。抹去这个范围，会把一次采样停止写成精确的死亡时刻。"}
const SLIDES={
	"popcover":Vector2(0.,-117.),
	"backleaf":Vector2(-155.,0.),
	"turnfilms":Vector2(0.,218.),
	"feed":Vector2(0.,149.),
	"grazing":Vector2(209.,0.),
	"rift":Vector2(0.,-118.),
	"tools":Vector2(208.,0.),
	"return":Vector2(209.,0.),
	"orient":Vector2(0.,-139.),
	"carry":Vector2(171.,0.),
	"uncatch":Vector2(0.,-99.),
	"shimAgain":Vector2(174.,0.),
	"gapAgain":Vector2(0.,-124.),
	"shim0":Vector2(174.,0.),
	"gap0":Vector2(0.,-124.),
	"shim1":Vector2(174.,0.),
	"gap1":Vector2(0.,-124.),
	"shim2":Vector2(174.,0.),
	"gap2":Vector2(0.,-124.),
	"shim3":Vector2(174.,0.),
	"gap3":Vector2(0.,-124.),
	"unseal":Vector2(-160.,160.),
	"marshal":Vector2(-213.,0.),
	"putative":Vector2(0.,-113.),
	"fanout":Vector2(168.,42.),
	"counter":Vector2(0.,-112.),
	"bridge":Vector2(0.,-201.),
	"separate":Vector2(206.,0.),
	"salmon":Vector2(227.,0.),
	"fiducial":Vector2(-105.,0.),
	"fore":Vector2(0.,29.),
	"ribbon":Vector2(-147.,0.),
	"heel":Vector2(0.,137.),
	"arcfirst":Vector2(1.,0.),
	"arcsecond":Vector2(1.,0.),
	"iris":Vector2(122.,-33.),
	"lip":Vector2(174.,.0),"path":Vector2(579.,.0),
	"spindle":Vector2(.0,151.),"log":Vector2(338.,.0),"seal":Vector2(-226.,.0),
	"sample":Vector2(.0,-131.),"span":Vector2(223.,.0)}
const PHOTOCENTER=[Vector2(313.,425.),Vector2(572.,425.),Vector2(833.,425.)]
const NOTE={
	"weld":[["从封套取工票","按住单扣往上提，露出检修原件。","一张工票可以记多道手续。不要用项目名替后面空着的一格作答。"],
		["看背面详单","抓右侧的纸角向左翻，注意装订处是不是同一张票。","正面有交船看护签认。"],
		["补缮后还有一步","点出背面写着的施工后状态。","孔缘的漆和补焊痕迹不能说明后续检验已经做过。"],
		["核实签认范围","哪一格实际有班组签认？","把交船看护和允许出厂分开。"],
		["出厂栏仍空","工票写了焊缝补缮，施工后栏待检测。已签的是交船看护。","还应核查是否另有探伤记录。"]],
	"plate":[["逐槽过片","下压右侧齿轮拨片，让斜光依次扫过三个月内的七次领片。","每格有自己的底片索引。图上的一至七只表示本柜的排放位置。"],
		["找出机校那格","六枚都指向别的船。哪一格留下的是同心校验圆，而非船体轮廓？","过片顺序为本次整理所用，不表示作业日期。"],
		["能否排除检查","七处关联项已对完。为这只柜子的查询结果选择一条表述。","班长提到过备用仪。它的使用时段还没有调到。"],
		["本柜未见七号记录","七条均能对到底片。六艘别船和一次机校，没有津渡七号的领片或底片。","另查备用仪的时段和保存情况。"]],
	"claim":[["放出附页","按住左侧的轮缘往下拉，展开拒付通知的附页。","注意回执和签收页分别记了什么。"],
		["找领款时间","点出窗口声称见到许芮的时刻。","先记下钟面时间，再查许芮的行踪。"],
		["附页少了什么","若要证明有人当面领取，哪一处还空着？","钟面有读数，签收栏可不一定有人署名。"],
		["查页脚来处","点一下页脚，查这份回执是在哪儿印的。","相同落款可以出现在许多回执上。"],
		["须向别处复核","回执写 13:06 见到领款人。附页没有签名，也没有付款流水。页脚标着市政重印。","找病区当天的登记，对照两边的钟。"]],
	# Keep all four acquisition triplets for saves already in a partial survey.
	"base":[["先选一角","点一个垫脚，给智核定下船头方向。它会把四角都扫一遍。","绞车的底座如果翘起，缆绳可能会偏向一边。先查四角离甲板各有多远。"],
		["取甲板作参照","沿甲板向右拖动光点，把下方的青线送过垫脚边缘。也可以点一下光点。","只取甲板平整的那一段。垫脚侧面的漆比金属凸出来，不能拿来当底面。"],
		["扫过缝口","向上拖动光点，扫过黑色缝口和上沿。点一下也能让光束走完全程。","四个读头沿同一方向取样。智核会按船头方位把读数印在四张水签上。"],
		["继续扫描","点一个还没记录的垫脚，给智核定下船头方向。它会把四角都扫一遍。","绞车的底座如果翘起，缆绳可能会偏向一边。先查四角离甲板各有多远。"],
		["取甲板作参照","沿甲板向右拖动光点，把下方的青线送过垫脚边缘。也可以点一下光点。","只取甲板平整的那一段。垫脚侧面的漆比金属凸出来，不能拿来当底面。"],
		["扫过缝口","向上拖动光点，扫过黑色缝口和上沿。点一下也能让光束走完全程。","四个读头沿同一方向取样。智核会按船头方位把读数印在四张水签上。"],
		["继续扫描","点一个还没记录的垫脚，给智核定下船头方向。它会把四角都扫一遍。","绞车的底座如果翘起，缆绳可能会偏向一边。先查四角离甲板各有多远。"],
		["取甲板作参照","沿甲板向右拖动光点，把下方的青线送过垫脚边缘。也可以点一下光点。","只取甲板平整的那一段。垫脚侧面的漆比金属凸出来，不能拿来当底面。"],
		["扫过缝口","向上拖动光点，扫过黑色缝口和上沿。点一下也能让光束走完全程。","四个读头沿同一方向取样。智核会按船头方位把读数印在四张水签上。"],
		["继续扫描","点一个还没记录的垫脚，给智核定下船头方向。它会把四角都扫一遍。","绞车的底座如果翘起，缆绳可能会偏向一边。先查四角离甲板各有多远。"],
		["取甲板作参照","沿甲板向右拖动光点，把下方的青线送过垫脚边缘。也可以点一下光点。","只取甲板平整的那一段。垫脚侧面的漆比金属凸出来，不能拿来当底面。"],
		["扫过缝口","向上拖动光点，扫过黑色缝口和上沿。点一下也能让光束走完全程。","四个读头沿同一方向取样。智核会按船头方位把读数印在四张水签上。"],
		["找出最宽的缝","哪一角最可能翘起？点它的水签，回到原位验证。","水签上的数字是毫米。四张按垫脚位置排列，小字记着扫描的先后。"],
		["找出最窄的缝","前右已经复测。再找出最小值，算算四角最大的差。","前两角相差半毫米。加上后两角，答案变了吗？"],
		["查前右螺孔","补漆处有两道痕迹。沿孔边看，哪一道分了岔？","光能照见表面的裂纹。要知道底下的焊缝怎么样，还得另做探伤。"],
		["留下四角原页","两处前脚相差 0.5 毫米。最宽和最窄处相差 0.6 毫米。前右孔边有一道约四厘米长的细裂纹。","这是今天的读数。再看断缆两侧，查查上次年检到底验了什么。"]],
	"rope":[["让侧光扫过断口","沿下缘移开挡光片，比较断口上下两侧的反光。","手不要碰散开的纤维。先留原方向。"],
		["找卷曲的尖端","仔细看散股末端。哪边有细丝折回来？","蓝色深浅用来追踪绳股，颜色本身不证明它受过什么力。"],
		["留住另一侧的窄带","在对侧找一段伸得直、被侧光照亮的细丝。","成对记录。把亮带和卷曲拍在同一张图里。"],
		["哪项可随照片归档","为这次取样留一条有依据的说明。","对照绞车四角，才能进一步提出受力假设。"],
		["断口方向已保留","一侧卷曲，对侧沿绳股拉亮。照片已和断口朝向一并留底。","形态提示受力不均。使用年限、负载和责任另查。"]],
	"annual":[["塑封里有哪一层","从右上方的裂缝处往上推读光。纸和封套都留在原处。","纸角卷起，折线不一定落在纸上。"],
		["红章压到哪一层","点出留在透明封边上的红色印迹。","印章跨出纸边。上面的裂口不能当成纸页被换过的证明。"],
		["核对年检范围","在塑封单上指出这次实际列明的检验对象。","序号能和旧缆签对上。请区分合格章和受检范围。"],
		["只有缆绳年检","纸上列的是缆绳本体及外套。没有底座水平度和焊缝探伤栏。","不能把这张单子用成绞车检修结论。"]],
	"box":[["打开干区内层","托住封唇旁的拉耳向右移，按原位查看许芮正在领走的物品。","本次只记自领时的状态。"],
		["找最大的那把","七把扳手旁有一副备用手套。顺着旧胶布，找末端露红的手柄。","工具的防滑缠带在握持处起毛。"],
		["把扳手交还","把平放的那把收进许芮手边的袋口。","保留现在的观察记录。不能推定事故时它也在这里。"],
		["七件工具已交还","留存外观和自领说明。最大一把的胶布下只露了两毫米红柄。","事故发生时是谁在用，仍然不能确定。"]],
	"meter":[["先认船头","将七月九日的四角读页推上托板，让两处指向船头的记号对齐。","把现场朝向转过来，会把前左写成右后。"],
		["核对四张留底","把现场留存的四个读数向右推，与理赔台上的抄页比对。","先读七月九日的留底，再看抄页有没有换位。"],
		["谁在场签认","找出四角读数的在场人签认。","在场人不一定是检修人。也不一定领过理赔款。"],
		["原页能回填到何时","给原始读页圈出一个能证明的时点。","检修之前的四角没有留测。"],
		["原页回到案卷","四角顺序、断缆朝向和在场签认相符。这是七月九日的读数。","检修是否完成，另核工票、探伤片和出厂记录。"]],
	"signed":[["翻出原簿","握住右侧白色拨耳，沿弧往下转四分之一圈。","拨耳上的短纹便于借力。庭上只开阅件窗，原封由保管人持有。"],
		["从另一端复核","把右边的入站联向左推入缺口，让两地留存的事务纹接成一圈。","左半来自托管中心，右半来自锚检站。两者不是同一张纸的两份复印件。"],
		["哪一个值生效","点出这次提交后写进原簿的容差值。","先读这一笔发生的日期，再对照第八章的留存快照。"],
		["展示名压住了哪一行","只见姓名不足以认定经手。把名牌往上推，露出下面一行。","同一个登记名可能有不同的执行者。"],
		["留下执行者标识","找到原簿里为这笔修改签名的具体执行者。","不要把这行缩写成账户显示的两个字。"],
		["一月九日的原始改动","04:11，容差由 0.700 改成 0.020。执行者为陆原-续存-03。","这一笔证明参数改动。十月案发台是否实际引用，还需对照另一份记录。"]],
	"init":[["分开两份回执","按住靠右的白叶向外拨，轴钉留在下方。","收在同一枚册扣里的两页各有保管来源。"],
		["是不是同一笔","让本地回执的齿纹向上扣合托管页。两边的齿缺应当逐个对上。","只对日期，会把同一天的别笔业务也带进来。"],
		["谁先提出请求","读两页各自记录的动作。先点发出预核验请求的一页。","同一笔里允许有不同的行为人。"],
		["谁在场确认","现在点出须有人到场才能留下的一页。","确认可以证明人到了现场。究竟是哪一个人，还要看独立的接触档。"],
		["请求与确认分列","十月六日，续存零三发起预核验。事发台收到请求并记录了自然人的现场同意。","两页分别归档。"]],
	"actual":[["把索引抬起来","扣住两枚阅件罩之间的横扣向上提，看看同一编号下面藏着什么。","蓝、琥珀两色只区分本庭的两个读座。"],
		["让两份来源各自落座","把右罩推到最右边的空座，读出两份独立的保管记录。","两罩显示的是已验证原档。把罩分开不会制造另一枚锚。"],
		["谁在事发台","沿各自的读座查来源，点出能够证明当事人在事发台上接触和确认的那一枚。","不要从姓名相似或罩子的颜色判断。"],
		["另一具身体在哪里","点出能核对来访本源在另处接受监护的那一枚。","两个位置有各自持续的实物和监护记录。"],
		["保留两个实体","现场接触者为承名者陆衡，来访的本源陆原另有监护原档。物理锚各有来源。","共同的登记索引不代表一具身体。发起核验的权限仍须查另一套记项。"]],
	"original":[["把原照送入光台","拿住红框右侧的凸耳，顺着导槽推到右边。","照片来自事发现场。教学台尚未开始对照。"],
		["先校正倍率","拖动下方内标向左，让三条红线分别对上原片的短白线。","若量翻印件本身的大小，放大过几次，答案就会有几个。"],
		["找偏离的那一道","沿虚线看三道焦痕。哪一道的位置偏出了基线？","局部放大示意。三道宽窄不同，先看各自的位置。"],
		["把读线移到偏痕","向下推右侧的游线，与偏痕底部贴齐。","右尺三小格为半毫米。这里的上下仅指照片里的方向。"],
		["偏移半毫米","第三道又宽了一些。现场照片和之后的对照影像分别保留。","照片能留住形状。谁碰过设备，得从别处查。"]],
	"model":[["退开检验册挂签","把缺口里的圆扣向左推。条封留在原处，露出背面的检验册。","色带缝在签片上，挂轴留着侧向行程。"],
		["核对检验条件","册页上的三处记号与现场布局相同。找到封存时的状态戳。","同型号不保证同一套参数。事发台的原参数还没调来。"],
		["把梭背翻到掌内","按住红点往下翻，藏起针尖。这次要量曲面，换轮足。","这把尺原来用两足落点。背面的小轮能沿着弧面计长。"],
		["第一段弧距","按住梭身，带着右轮沿金边从Ⅰ走到Ⅱ。对齐第二处铜钉后松手。","弧样固定在隔罩外。走轮压住边沿才计数，离开弧面须从本段重来。"],
		["第二段另记","从Ⅱ继续贴着弧面走到Ⅲ。第二段从零计长。","第一段已留存。第二段更长还是更短？"],
		["两段相差六毫米","第一段 11.4 厘米，第二段 10.8 厘米。记入同型台对照页。","两段都是罩外弧样的读数。不能把教学台的设定填回案发台。"]],
	"surrogate":[["找运输封带","沿着模拟件外壳的接缝，找到从上缘绕到底面的那条封带。","封带完好才能把观察窗里的记录和这件标本对应起来。"],
		["从观察窗读标","保持封带不动，把蓝窗里的亮线沿窗面向右移过。","这一步读的是随件教学标记。"],
		["查登记归属","指出哪一行可以排除这是一枚在用的个人身份锚。","保管单位和登记持有人是两栏。"],
		["只作模拟","保留无个人登记的教学标记。留存的非活体标本只作对照。","这套对照没有在案中任何人身上做过。"]],
	"cut":[
	["把匣推进读座","左下的铜片是推手。压着它向右推，直到倒角卡进读座。","夹匣单向入座，封口留在外侧。"],
	["垫面有三处暗弧","把读环移到一处焦缩上。观察边缘收缩的位置，再读它的宽度。","三处都要核，先看哪一道由你定。"],
	["对准下一处","环里是局部放大。沿同一方向比较现场与同型旧样。","焦痕有宽度，不能在同一道上反复计数。"],
	["还有一处没量","找最后一处，留心最深的那道。放大后的弧口差多少？","对照样是另做的，宽窄相近不能代替计时。"],
	["沿炭层走一遍","从左侧的光标向右拖过整块切面。留心黑边是否中断或折回。","看相连的暗线，别跟着下面的编织衬走。"],
	["一层相连的炭化","三处焦缩，第三处最深。整段切面只有一层相连的炭化。","保留三个宽度和切片原编号。事件先后另核。"]],
	"clock":[
	["启开读口","握住环右侧的铜钮往下转。读口只认封存件的缺口。","左手的封边不能动。旁边的三张纸是出单副本。"],
	["展开发生顺序","沿右边露出的金色侧舌向外拖，读出设备留存的相邻记项。","设备在同一事务里逐项追加。"],
	["核对同一笔","拖动下联向左，让索引两处缺齿分别咬合。观察两行是不是同一笔操作。","对钟可以帮你找记录，不能替代事务索引。"],
	["哪件事发生得更晚","两行已经扣上。点出同笔事务里排在后面的记项。","看追加顺序。钟面数字相同，也不必假定同时。"],
	["提交在前，保护在后","第五次写入已提交，保护动作紧随其后。相邻记项共用事务索引。","能证明设备内的先后。不能说明是谁发起。"]],
	"med":[
	["先接本地读头","沿蓝罩里的三道接点向上推起读头，调出仪器的本地记录。","操作的是罩外读头，原始采样保留在封存件里。"],
	["有效采样止于哪里","在上面一行点出最后一个完整的圆点。下行是独立的干扰标记。","图为时序示意，间距不能用来换算毫秒。"],
	["干扰也有记录","核对停采附近的另一行。哪段标记可能影响你看到的尾端？","信号停下和生命终止是两项判断。"],
	["保住对时误差","外部时标还压着一条细线。把右边的蓝叶向外推，展开完整误差带。","上下行先后可读。跨设备时刻没有精确到同一个点。"],
	["只留能读到的部分","本地末段采样停止，附近有保护动作的干扰。保留外部对时误差。","不要单凭这一页填入精确死亡秒值。"]]}
const LEARN={
	"weld":"补焊属于施工。看护人签认交船，并不替检测人签认探伤，也不能代替出厂验收。留空只说明目前这张原票上没有记录。",
	"plate":"检具校准也会领片，计入总数。片柜在断电时可以目视复查。其他设备可能另存，不能把本柜的查询结果写成所有仪器的结论。",
	"claim":"拒付通知附了一张重印回执。重印机能照着模板填上「已领」，谁拿了钱还得另查。现场见人、签收和入账要查不同的材料。",
	"base":"智核从侧面投一条窄光带。照到甲板和垫脚时，光带会错开。换个角度再照一次，反光会跑，两块金属的边界却还在原处。只读外露的缝口，里面的焊缝不在视野内。",
	"rope":"侧光会把沿同一方向延展的纤维照成连续亮带。方向不同会产生不同的亮度。记录卷曲和亮带在哪一侧，保留原照让他人重看。",
	"annual":"合格章只对应表内列明的项目。绳套、缆绳和承重底座不是同一件东西。底座补焊后的检查须找另一份工票和相应记录。",
	"box":"海上有盐雾。工装袋的分瓣封唇会在抽走物品后自行合上，减少进水。三角套口配合带筋的舱件，手套潮湿也能扣稳。这些都不记录工具曾在哪里。",
	"meter":"现场页按船头定方向、逐角编号，便于复量。业主在场签认的是这一次的读数。检修完成前若没有另一份实测页，没人能从今天的缝隙推出原值。",
	"signed":"快照像账本在某一天的影印页，只能说明那天读到什么。修改簿保留动作、改前值、改后值和执行者。收发两端分别留存的记录可以互相核对。",
	"init":"托管方先登记请求，本地设备收到后还须记录现场同意。这里的齿纹是阅件台把同一笔事务标识转成的对合标记。它不代表人，也不是身份锚。",
	"actual":"名字像书架上的索书号。查到同一个索书号，仍要逐件核对原档和实物的来处。读座用自己的外形区别两份来源，不用颜色来判断人是谁。",
	"original":"内标是和检材一起拍下的尺寸参照。放大后，内标与痕迹一起变大。沿它读数才有意义。照片里没有事情发生的顺序。",
	"model":"同型台与事发台的装夹位置可以对照。前者按教学条件封存，后者当时的参数未取。即使留下的痕迹相近，能确认的也只有这种形态有可能出现。",
	"surrogate":"模拟件没有个人登记，也不能做真实写入。材料、对象和运行条件都不同。教学台可见的形状不能当作案中人的受伤记录。",
	"cut":"读环放大的是夹匣的留样影像。铜角固定方向，测宽按原片刻度换算。三个落点配三个触点，不能由落点数推出发生次数。",
	"clock":"一次设备操作从开始到结束，可以追加多行记录。带相同事务索引的行能用内部序号排先后。缺齿是读台将索引转成的对位标记。",
	"med":"地面钟、设备钟和采样起点各有误差。误差带只表示对齐时的范围。它不是心电图，也没有给出人的死亡区间。"}
var grabbed=""
var from=Vector2.ZERO
var at=Vector2.ZERO
var amount=.0
var last=""
var age=.0
var transition=.0
var prior=-1
var view
var tutor
var tribunal
var dock
var retreat=.0
const WHARF=["base","rope","annual","box"]
const COPIES=["meter","weld","plate","claim"]
var jam=false
var furthest=.0
const COURT=["signed","init","actual"]
const TEACH=["original","model","surrogate"]
const RIDES=["arcfirst","arcsecond"]

func _init(owner_game):
	super(owner_game)
	dock=preload("res://world/mooring.gd").new(g)
	tribunal=preload("res://world/tribunal.gd").new(g)
	tutor=preload("res://world/teaching.gd").new(g)
	view=preload("res://world/assay_view.gd").new(g)

func key():
	return str(g.s.temp.pending)

func reset():
	retreat=.0
	age=.0
	transition=.0
	amount=.0
	last=""
	grabbed=""
	prior=-1

func prepare():
	reset()
	var b=g.s.bag
	if b.has("assay"):return
	b.tool="assay"
	b.step=0
	b.wrong=.0
	b.note=""
	b.assay={"id":key(),"observed":[],"miss":[],"explain":false}
	if key()=="base":b.assay["second"]=0

func ready():
	return g.s.bag.step==ORDER[key()].size()

func valid(s,beat):
	var b=s.get("bag",{})
	if s.get("mode","")!="bench" or b.get("tool","")!="assay":return true
	if beat.type!="field" or s.chapter not in ["006","008","012","075","080"] or not b.get("assay") is Dictionary:return false
	var k=s.temp.get("pending","")
	var a=b.assay
	if (s.chapter=="075")!=(k in WHARF):return false
	if (s.chapter=="080")!=(k in COPIES):return false
	if (s.chapter=="012")!=(k in COURT):return false
	if (s.chapter=="006")!=(k in TEACH):return false
	if not ORDER.has(k) or a.get("id","")!=k or not a.get("observed") is Array or not a.get("miss") is Array:return false
	if typeof(a.get("explain"))!=TYPE_BOOL or typeof(b.get("step"))!=TYPE_INT or a.observed.size()!=b.step or b.step>ORDER[k].size():return false
	if not dock.reseat.valid(b):return false
	for j in b.step:
		var part=a.observed[j]
		if part not in ORDER[k] or a.observed.find(part)!=j:return false
		if k=="base" and j<12:
			if not dock.valid_pos(a.observed,j):return false
			continue
		if ORDER[k][j]!=part and not (k=="cut" and j in [1,2,3] and part in ["mark0","mark1","mark2"]):return false
	return true

func cue_line():
	var check=dock.reseat.current(g.s.bag)
	if check>=0:return dock.reseat.NOTES[check][1]
	return NOTE[key()][g.s.bag.step][1]

func next_part():
	var check=dock.reseat.current(g.s.bag)
	if check>=0:return dock.reseat.WAY[check]
	if key()=="base" and g.s.bag.step<12:return dock.expected(g.s.bag)
	for p in ORDER[key()]:
		if p not in g.s.bag.assay.observed:return p
	return ""

func delta_for(k):
	if k in RIDES:return tutor.motion_vector(k)
	return SLIDES[k]

func slip_label():
	if key() in dock.KEYS:return dock.SLIPS[dock.KEYS.find(key())]
	if key() in COURT:return tribunal.SLIPS[tribunal.index(key())]
	if key() in TEACH:return tutor.SLIPS[tutor.identifier(key())]
	return {"clock":"留存事务顺序","med":"附对时误差","cut":"留存切面记录"}[key()]

func begin(id,p):
	if retreat>.0:return
	if not id.begins_with("aq:"):return
	var t=id.trim_prefix("aq:")
	if t!="loupe" and (not SLIDES.has(t) or t!=next_part()):return
	grabbed=t
	jam=false
	furthest=.0
	g.s.bag.note=""
	g.s.bag.wrong=.0
	if t in RIDES:tutor.mark_grip()
	from=p
	at=p
	amount=.0

func move(id,p):
	if grabbed=="" or id!="aq:"+grabbed:return
	at=p
	if grabbed=="loupe":return
	furthest=maxf(furthest,p.distance_to(from))
	if grabbed.begins_with("shim") and absf(p.y-from.y)>26.:jam=true
	var d=delta_for(grabbed)
	var old=amount
	var f=tutor.ride(grabbed,p,from,amount) if grabbed in RIDES else (p-from).dot(d)/d.length_squared()
	if grabbed=="unseal": f=Vector2(160.+p.x-from.x,p.y-from.y).angle()/(PI*.5)
	amount=clampf(f,.0,1.)
	if floori(old*5.)!=floori(amount*5.):
		g.sound.fx("scan" if grabbed=="path" else "tick",.16,.86+.27*amount)

func release(id,p):
	if grabbed=="" or id!="aq:"+grabbed:return false
	move(id,p)
	var act=grabbed
	var f=amount
	var travel=p.distance_to(from)
	grabbed=""
	amount=.0
	if act=="loupe":
		if travel<9.:
			click(next_part())
			return true
		for i in 3:
			if p.distance_to(PHOTOCENTER[i])<105.:
				click("mark"+str(i))
				transition=.0
				return true
		decline("offaxis","环心停在了两条刻线之间。把它移到暗弧中央。")
		return true
	if (act.begins_with("shim") or act.begins_with("gap")) and furthest>8.:
		if jam:
			decline("tilted","光点离开了甲板。沿下边的青线往右拖。")
			return true
		if f<.91 or (act.begins_with("gap") and absf(p.x-from.x)>74.):
			decline("released_"+act,"还没扫完。拖到箭头末端再松手，或点一下光点自动扫完。")
			return true
	if act in RIDES:
		if tutor.jump:
			decline("lifted_"+act,"走轮脱离轨迹，这一段没有连续读数。从刚才那颗铜钉重走。")
			return true
		if furthest>8. and ((p-from)-delta_for(act)).length()>23.:
			decline("short_"+act,"轮还没停在下一颗铜钉上。让右轮贴住金边，到标线再松手。")
			return true
	elif travel>8.:
		var side=absf((p-from).cross(delta_for(act).normalized()))
		if act=="unseal" and p.distance_to(from+delta_for(act))>57.:
			decline("end_arc","白色拨耳还没落到底。沿金色弧线转到最下面的止点。")
			return true
		if f<.78 or side>(110. if act=="spindle" else 73.) or (act=="fore" and travel>56.):
			decline("off_"+act,"还没到止点。"+cue_line())
			return true
	click(act)
	if travel>8.:transition*=1.-f
	if act.begins_with("gap") and travel>8. and f>.91:retreat=1.33 if g.cfg.motion else .0
	return true

func decline(part,words):
	var b=g.s.bag
	if part not in b.assay.miss:
		b.assay.miss.append(part)
		g.bench.wrong(words)
	else:
		b.wrong=1.27
		b.note=words
		g.sound.fx("fault",.36)
		g.checkpoint()

func click(part):
	var b=g.s.bag
	var a=b.assay
	b.note=""
	b.wrong=.0
	if part=="learn":
		a.explain=not a.explain
		g.sound.fx("paper",.47)
		g.checkpoint()
		return
	if BAD.has(part):
		decline(part,BAD[part])
		return
	if key()=="base" and dock.reseat.click(self,b,part):return
	if part=="loupe" and key()=="cut":part=next_part()
	var any_order=key()=="cut" and b.step in [1,2,3] and part in ["mark0","mark1","mark2"]
	if key()=="base" and b.step<12 and b.step%3==0 and part in ["foot0","foot1","foot2","foot3"]:
		if part in a.observed:
			decline("samefoot",BAD.samefoot)
			return
		any_order=true
	if not any_order and (ready() or part!=next_part()):return
	if part in a.observed:
		b.note="这一处已经留样。看看另外两道。"
		g.checkpoint()
		return
	a.explain=false
	prior=last_contact()
	a.observed.append(part)
	# A single non-contact survey. Legacy snapshots may contain one or
	# more completed passes in arbitrary order. Never replace those.
	if key()=="base" and part.begins_with("gap"):
		var start=int(part.right(1))
		for phase in range(1,4):
			var other=str((start+phase)%4)
			if "foot"+other not in a.observed:
				a.observed.append_array(["foot"+other,"shim"+other,"gap"+other])
	b.step=a.observed.size()
	age=.0
	last=part
	transition=(.48 if SLIDES.has(part) else .24) if g.cfg.motion else .0
	var cue={"feed":"feeprint","turnfilms":"wheel","backleaf":"paper","popcover":"feeclip","proofglass":"scan","tools":"feeclip","grazing":"scan","rift":"shift","scope":"paper","return":"pocketseam","carry":"feeprint","hairline":"scan","unseal":"wheel","marshal":"link","value":"tick","putative":"shift","maker":"feeclip","fanout":"paper","counter":"link","bridge":"shift","separate":"scan","salmon":"feeclip","fiducial":"link","fore":"scan","ribbon":"feeprint","record":"paper","heel":"shift","arcfirst":"wheel","arcsecond":"wheel","amber":"tick","iris":"scan","empty":"link","spindle":"wheel","sample":"scan","path":"scan","span":"shift","seal":"link","burst":"tick","last":"tick","log":"feeprint","lip":"feeclip"}.get(part,"ink")
	if part.begins_with("shim"):cue="scan"
	if part.begins_with("gap"):
		cue="scan"
		retreat=1.74 if g.cfg.motion else .0
	g.sound.fx(cue,.75)
	g.reset_focus()
	g.checkpoint()

func last_contact():
	var picked=g.s.bag.assay.observed
	for i in range(picked.size()-1,-1,-1):
		if picked[i].begins_with("mark"):return int(picked[i].right(1))
	return -1

func update(dt):
	var prior_time=retreat
	retreat=maxf(.0,retreat-dt)
	if prior_time>.76 and retreat<=.76:g.sound.fx("tick",.32,1.48)
	if prior_time>.42 and retreat<=.42:g.sound.fx("pencil",.45)
	age+=dt
	transition=maxf(.0,transition-dt)
	if g.down=="" and grabbed!="":
		grabbed=""
		amount=.0

func blend(part):
	if grabbed==part:return amount
	if last==part and transition>.0:
		return smoothstep(.0,1.,1.-transition/(.48 if SLIDES.has(part) else .24))
	if part in dock.reseat.WAY:return 1. if g.s.bag.assay.get("second",0)>dock.reseat.WAY.find(part) else .0
	return 1. if part in g.s.bag.assay.observed else .0

func draw():
	if key() in dock.KEYS:dock.draw(self)
	elif key() in COURT:tribunal.draw(self)
	elif key() in TEACH:tutor.draw(self)
	else:view.draw(self)




