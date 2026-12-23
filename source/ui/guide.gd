extends "res://ui/ink.gd"
var terms=[]
var demo
var example_key=""
var lab
var lessons={}
var term_idx=0
var lesson=0
var question=-1
var solved=false
var lookup=""
var show_tip=""
var detail=""
var show_term=-1
var previous_line=""
var chapters=["source","registry","margin","delay","agency","links"]
const LABEL=["独立来源","登记与实物","误差范围","传播时延","授权边界","证据关联"]
# Each miniature has a playable exercise unrelated to the murder.
const PRACTICE=[
	["调度台有三页到站记录。哪两页可以独立比对？",["站钟原片与它的影印件","站钟原片与独立岗亭录像","影印件和转发截图"],1,"哪两份材料分别观察了这次到站？","两个观察设备能互相检查。复制件只传递同一次观察。"],
	["两张寄物凭条上都写着 17，怎样查清实物？",["核原柜封签与交接单","把两张凭条订在一起","任选一份直接领出"],0,"先想想 17 究竟是柜号还是批次。","用实物封签和交接把记录接回实际物品。"],
	["门口的钟显示 08:42，可能快慢两分钟。交接窗口该写什么？",["约 08:42:00.000","08:42 至 08:44","08:40 至 08:44"],2,"快两分和慢两分都应纳入。","两端都要保留。显示得更细并不会让钟走得更准。"],
	["单程四分钟，11:00 发件。对方读两分钟才回复，最早几点收到？",["11:06","11:10","11:08"],1,"回程也要时间，读信占用另外两分钟。","四分钟去、两分钟读、四分钟回。11:10 前暂时等不到人工答复。"],
	["授权写明周一可代收包裹。哪一项有据可依？",["周一代收并留凭据","周一出售包裹里的物品","周二继续代收"],0,"同时核对行为范围和有效期。","星期与收取行为都落在许可内。处置内容物须另行授权。"],
	["湿伞靠在门口，窗下有水。哪一条最能检验水来自窗外？",["伞柄上的店名","门厅里有几个人","从外窗沿连续流到水渍的痕迹"],2,"需要的是能把来源和结果接起来的观察。","找到了连续痕迹。可以支持窗外来水，仍要保留可能有其他水源的余地。"]]
const HOW={
	"crossing25":["北门前的八分钟","点下方一支队伍，再点入口上方的放行时间。也可以从队名直接拖到时间。西坡能走两批，第一批做的事会影响下一批。","智核先试排。两支队伍要换时段，把一支拖到另一支的时段上。发现冲突会退回需要调整的队伍，原件和已排好的时段都留着。"],
	"sun25":["日照厅开了多久？","在现场点亮幕、值守台和门禁，读出三份本地记录。沿下方刻度拖出一段时间，也可以分别点起止两端。","挑出晚班能进厅、同时能看到日落的完整时段。右下角可重播操作示范。"],
	"receipts25":["同一件事，两份凭据","查看实物上的光点，找到能一起回答问题的两份记录。按 Tab 也可以逐件查看。","点一下保留，再点一次取消。选齐后核对证据。若记录的用途不对，可撤销重选。"],
	"tablelens25":["把原件拉近看","按住鼠标拖动画面，或用 A、D 横移。指向想细看的位置滚动滚轮。按 R 也能切换倍率。","点物件，或对准后按 E 检查。放大时按 Q 能看到标记。画面外的物件可以从左下方刻度直接调出。"],
	"linkup":["从病区看现场","现场人员已经把镜头接到床边。A、D 平移画面，Q 标出原件。","点原件直接调阅，或将取景框移到原件附近按 E。下方刻度标出镜头能到达的位置。"],
	"cotdesk":["坐着查原件","直接点桌上的实物。需要细看的记录会单独展开。琥珀色标记表示还没看过，青色标记旁会留下查明的事实。","A、D 或左右键换一件，E 检查。Q 标出桌上全部物件。看过每份材料，选择「继续核对」。"],
	"flight":["两端的回执","提交申请时，灯就亮了。工人开工前，能收到远端的回信吗？先在下方标出远端最早收到申请的时间。再从那里出发，标出回信最快能在几点回到本站。","每格一分钟。拖动菱形，或直接点轨道。只算信号在路上花的时间。推算完，翻开三份原件，一条条核对。"],
	"exposures":["补发的两帧","光点为什么跳回去了？智核按收到的先后播放。点一张补帧，再点下方的空位，或直接拖进去。看帧内的相对时标，每格相隔一个拍摄间隔。","暂停后可以逐格比较。排好再看回放，选一条待核实的说法，翻到能查它的原件，判断凭这份材料能不能下结论。"],
	"dispatch":["先核实，再通知","接应人员需要确认在哪儿清点、怎么联系值班台。左边这份草稿里掺了几条没核实的消息。先选一句，再点上方能检验它的实物。","核对现场摘录，判断这句话是属实、与记录相反，还是暂时无法确认。复核完成后，只把核实过的消息发给生活区。"],
	"minutes":["校对底稿","左页是尚未核实的说法。选一句，再翻右边的原件。也能把句子拖到甲、乙、丙任一页签。","找到与这句直接相关的原件，再判属实、相反或无法确认。原件没有记载，不能当作它明确否认。落印后仍可修改。"],
	"clinic":["隔离复算","先选拍法相同的三组影像，比较智核勾出的轮廓。可点选，也可拖进片槽。再点一次就能取出。","读外科记录，再决定试哪种处置状态。只动试验副本，比较两张回执，想想还有什么问题无法回答。"],
	"chronometry":["用证据校时","智核能算出时差。选哪两件事来比、两份记录能说明什么，得由你判断。","点亮时环上的字母，也可从右侧记录取时间。只有一项需要校正时，取一次就能选方向。提交前可撤回。"],
	"berth25":["沿货轨找泊位","把自己放在货舱门口。箭头朝前，横杠是矮墙，水滴是补水口。先按舟工的回忆，点亮所有可能的泊位。","再次点亮同一处可以取消。核对后用两次过闸的时间排除不可能的路线，最后选择货单能证明的事。"],
	"index25":["谁在现场，谁抄了记录","左页是原始材料。读完来源，再决定它能证明什么。同一个人的名字出现好几次，也可能全抄自一份记录。","点下沿的数字页签翻页，点右页归档。也能直接拖页签。页签上的字母表示归档去向，点回去随时能改。"],
	"interval25":["给两地校时","两只钟各有快慢。先把实到和封签改成广场时间。两次记时各有前后一分钟误差，色带相距最远的两端，就是这个人可能用上的最长时间。","上下选一行，左右微调，或拖动光点。最后一行量间隔，红针从最早的端点出发，每格一分钟。再看最快多久能到。"],
	"notice25":["把能公开的写上去","签发前，考虑在场的人能为哪一部分作证。有人愿意公开处理结果，也可能不愿公开家里的情况。","点右页选条款，再点可以撤销。左页是这次会公开的内容，核对好再签发。"],
	"flyby25":["飞掠记录从哪儿来","船经过指定位置，消息才从那里出发。天线真正收到它还要等一段时间。先查飞掠时刻和传播距离，再决定哪份记录可以用。","点图或拖动读针，左右键微调。先确定信号何时到近台，再把实测尺拉到预计范围的左边。这里的范围只适用于档案中记载的那条轨道。"],
	"sky25":["换个地方看同一片天","北台和舟台同时拍下九个光点。先排除镜头朝向的不同，才能判断哪个光点会随观测位置改变。这种位置差叫视差。","按 Q、E 转动金色星图，拖动或按方向键平移。八颗星重合后锁定。点一对还有间距的光点，智核会量出视差。"],
	"echo25":["从四组回波里找近标","副天线同时收到几组信号。反射会保留发射脉冲的长短顺序，信号跑一趟要经过发出和反射两段路。","点左侧波形，或用左右键换一组，核对时间和脉冲。一次选择只作试验，核对无误才会保存。"],
	"pulses25":["读头的十二个灯位","每轮发送十二帧，三个槽分头接收。找遍三处，有一处显示“本轮”，这个号码就算收到了。同号重发只算一次。","点左边的灯，标出没收到的编号。上轮的旧记录和没验完的都不能算。选错了再点一次。"],
	"cash25":["同一笔钱，怎么有两张票？","选票角或按 1 至 5 翻票。完整的收款号包括站名。两张票号相同，签收时间相同，说明只领过一次。","把票角拖到对应的位置，或点选后用 A、D、F 归档。预记单还没付钱。全核完再交，归错了可以改。"],
	"quorum25":["差一票能过吗","先看宪章怎样定义「全体席位」。按 Q 或点代投席，决定是否把它们计入总数。点亮青灯才算投赞成票。","点席位或拖动，左右键微调。试着撤掉一票，看看还能不能通过。试投可以反复做，不会改动正式表决。"],
	"north25":["把灯留在哪儿","十四盏灯，三盏还能用。这一批只有九个灯芯。点一下坏灯装上，再点一次就能取回。先保住橙色标记的坡口、弯道和接驳点。","按 R 看夜班车试跑。直路上缺一盏，两侧的光能照过来。别让相邻两盏一起熄。能通车的排法都可以报给工班。"],
	"ballots25":["最后一票","先看日期和议题，把今天开会的厅册放进读槽。接着分五份凭证，能投的计入，不能投的另存备查。","可以拖动，或点材料再点槽口。按数字取件，R 对原件，A 另存，D 送入。改主意可以重新分，试排不限次数。"],
	"scores25":["同一个零","广播说甘勤的风险为零。要更正它，先弄清「衡」有没有替他算过。原屏保留播报时的样子，你只改副屏。","按 Q 换小数位，按 E 改空栏。点芯片看系统把谁和谁配在一起，给四份底单标记。可以反复试，原件不受影响。"],
	"exposure":["照读夹与窗光","左页保留原照，夹臂采光后把细部送到右页。拖动左页照读框，或点鞋跟、耳边的小角标。翻到背面，按棚号核对当日记录。","回到正面看齐三处后点「试窗光」。弧线上的窗只能改变试照片的影子。只比较方向，不从长短推算时刻。附页没有记录补灯，不保证现场没有其他光源。"],
	"custodygap":["同一组数字的三个出处","纸册与电子镜像都记登记号。箱号记的是箱子，试读尾号只保留两位。水平拖动斜光和绿片，随后把中间的铜扣拖到两个名册都能读出的那一行。","两枚夹子停在零点两侧。上夹对最后动作，下夹对双签时刻。直接点铆扣也能对时。空档表示缺少保管记录，不能倒推出谁动了纸。保全是请求暂存原件，仍须另行核查。"],
	"astrometry":["底图和展层","底图把远星位置和原始拍摄编号对应起来。近标是航线上已有的辅助标记。展层是后来盖在底图上的补充页，里面可以添地名或计算结果。","上孔横移、下臂转角。点落扣后扫过每对拍号。再从新增地名追到第十一版，跟着引文走回纸舌。两个地方都转引同一份材料，只算一份来源。"],
	"wellproof":["工务照与转运签","拖动照片上的取景框，把人和衣着、工务设施分开看。翻过原照，在相纸两端试斜光。纸上的压印和后来添的字，能核实的事情不同。","回到正面，抽出家信与转运签。用签上标明的机务位去找照片中的部位。相同的机务位只能协助核对货物，不能单独证明人物或航线。"],
	"rivertext":["三合口的触读管","每段文字转写成七组凸纹，每组用一根管表示词序的位置。点按纸带或听整段可以辅助辨认。声音只是为读纸作的提示，不是当事人的原声。","切换旅程和建国段，拖动纸带底部的铜把手或点停靠槽，对齐红孔后压扣。两段话能对上时要查转写签。收到材料和物理靠泊需要不同的记录。"],
	"readerfocus":["读头是怎么看的","智核用旧读头的参数重读一张印着 5 的测试票。先让画面失焦，看它会报几。点两侧的轮，或在镜片上往上或往下拖，就能调节焦距。先留误读，再留清晰读数。","肉眼能看见深浅，旧读头却只分黑白。选「看读头取点」可见它把哪些地方当成笔画。两次留影后，拖动放大圈比较同一部位。测试能查出机器怎样认错字。母片上脱落的那行字，智核也读不回来。"],
	"trackglass":["比对轮迹","验片台把两张底片的光叠在一起，不触碰原件。先看偏斜和缺口能否叠合，再沿同一条横线量两道轮印的中心距。两束细光可以独立调节。","照内的标尺告诉你一段影像有多长。锁定轮印后，轮流查看原照与送审页的十厘米。相同的影像，标尺画得越短，换算出的轮距越大。最后翻开井内交接簿和井外收据，各投一次实车轮距。"],
	"pressure":["落笔和抬笔","取两份案卷片装入照读槽。读针只比较压感，图形把各自两百个采样位置画在同一条基准上。","移动读针或点铜钮，观察行笔和抬笔时的两条线。校验弹迹只用来认轻重，不能当作本人手写档。"],
	"custody":["会签人和收件人","令上三方的署名已经核过。现在检查关停以后，谁收存了什么。拨开箱外的活动件，读出交接联，再送到对应位置。","原模块不可再次启用。外签的折纹用来记共同出处，不代替法庭认证。可以直接点击外扣，再点击收存处。"],
	"grain":["压痕看不见，还是根本没有？","改变光的方向。斜光下先找一处肯定存在的浅沟，能看到它，才知道这个角度有用。","右边换纸，正面看墨，翻到背面查托片的短沟。纸背和署名之间用同一支别针对位。托片上的短沟属于检查工具。"],
	"vacancy":["空床能立刻接人吗？","把当晚的记录分三层看。床上有没有人、设备是否可用、当班人能不能接收是不同的问题。","铜钮左右拖动或点选一层。展开每张床的床夹，再挑出需要核对授权的那一张。只能调记录，不会真的分配床位。"],
	"sleeve":["送达、带回和决定","转动干柜上的两只贝柄，看两联回执、外衣和接诊夹。露在外面的线头不能说明一个人作了什么决定。","点开留痕，读外签。用对应的那份记录回答柜边的问题。随时可以回到前一件。敷护和后来接救可能由不同的人完成。"],
	"parallax":["换一个位置看灯","船换了位置，近处的灯相对远星也会移位。拖动次班影像，让四颗远星套进圆圈，再固定镜框。","给初班的灯找出次班的对应点。两个班开录的时刻不同，留意每次亮多久、停多久。再查灯壳、替换灯和转发联。"],
	"kp_plate":["席背旧漆", "先看铜牌右下角露出的底色，智核可以扫出旧漆下的线。", "用席位登记图核对原钉的位置。铜牌能说明是哪张椅子，不能证明持卡人是谁。"],
	"kp_hand":["谁的工具", "看清箱里的五样东西。先查木楔，再看夹层。", "机构的借用件都有领用号。认清哪些是私人刻记，再签收。"],
	"kp_shared":["进门", "钥匙和木钩各有深浅两色。", "将钥匙拖到同色挂钩下，也可以轻点钥匙。"],
	"weigh":["一趟要回到原来这边","发站和库房的计重范围不同。先留存空轮架的两处磨痕和检定页，沿轨道分别让空台、带架的台子各走一次。","从右到左，回来才算一趟。点击峰顶或拖动光标就能标记。用键盘时按 Tab 选取峰或谷，回车确认。按「怎么看这条轨？」可看换算。"],
	"reading":["读完还要留出处","先在实物上找活动件。顺着指示拖到止口，也能点一下走完。操作说明下方有要核对的问题。","接着在工作副本上留取原词。按题目的先后顺序，拖页边夹或点虚线。点「回看原件」能核对出处。两份夹页也可能只有一个来源。"],
	"valve":["住舱回水", "楼上开热水，换热器就会从楼里的供热管取热。白序家的接头一受压就漏。六点恢复供暖前，得给整栋楼留条回水路。", "重放两次声响，再进模拟。点圆环试着改道，看看哪一边还在进水。右上角可以重看演示。"],
	"gauge":["两期扫描", "两次扫描都得留下一段完好的管壁，才能量出变化。", "比较同一接头和旁边的整段管壁。"],
	"street":["在路上遇见谁","街坊各有想要的东西，能留下的只有两样。最先遇见谁，会改变大家的做法。你也可以直接回到原案。","点人像亲自选，或让本机模型依照偏好或抽一次签。结果可改。只有手动选择才会教它了解你。"],
	"seek":["三站相连的长街","点地面或按 A、D 走动，点人交谈，点实物动手试用。每站还藏有一件可选的生活细节，按 Q 看周围。","下方导航可走到画面外，按 E 查看近旁。三人三物都看过，再回到中段决定留下什么。"],
	"make":["先试，再决定","先选两样不同的物件，点取后放下，或拖进空位。试摆时随时能换样、重来或回到街上。","照着设施的图例做完动作。按下确认之前都可以换。剩下的一位会亲自告诉你代价。"],
	"rehearse":["重建现场","时间只够找一位证人。三条路线都会交付足够的观察，区别在于你们听见的私事、拿到的线索和最后能做的事。","点一条路，或请纪行舟按你们以往的做法代选。确认前随时可以换人。解开现场后，选定的处置将决定通关后的「后来」。"],
	"diorama":["把四刻摆回原位","点底部的人或物，再点图上的位置。也可以直接拖。每一刻放三枚，每处最多一枚。滚轮或左右键切换时刻。","相邻两刻间可以不动或沿直连线走一步。至少一枚要动，不能迎面互换。点右侧观察可跳到相关时刻。问号会给你一条线索。"],
	"partners":["分头走","先选白序去的地方，再指定纪行舟的方向。也可以让他根据当前协作记录选择。按「分工依据」能看到他怎样考虑。","两处同时调查，依次操作。汇合时比较两条记录。按 T 可回到分工时改选，没去过的地方不会凭空留下证据。"],
	"westshed25":["西棚的交饭口","卢师傅腾不出手。替他试试，两份饭怎么过门才稳。智核已经扫过实物，你来选两处作为依据。","先看右上方的问题，再点实物上的两个圆圈。点错了可以撤回。核对完两处，带着记录和搭档碰头。"],
	"measure":["从实物取数","在物件上移动量规，点按或拖到观察位置，也可以用左右方向键调整。按右边提示收齐观察。","现场的每条记录都能回看。两位调查员在同一处会记下不同的细节。"],
	"mail":["留港信箱","每卷有一封本地来信。接下后会在另外两章遇到同一桩事情。每次决定都会改变下一封送来的内容。","按 M 重看本次交接和历次收集的纪念页。只校验材料，不会把处置选择分成对错。"],
	"strip":["拼合拓片","拖动或先后点选，交换两片。检查外边缘及各片交界，三条线都要对上。","缝上方的菱形亮起表示断口吻合。全部吻合后，提取原文再复核。"],
	"tone":["把声波对回底轨","各条底轨的细峰都有不同宽度。左右拖动琥珀色滑块，或点加减号微调。","整条轮廓与青线重合，才算还原这一轨。"],
	"veil":["逐色对齐","右边三个圆盘控制三张分色片。点一次会顺时针转九十度。每个形状都要落进对应颜色的线框。","点单看可以暂时隐去其他颜色。再次点击恢复。"],
	"press":["交叉压印","要把所有印都压成实心。点中一格，整行整列都会翻一次，交点也只翻一次。","同一格按两次会复原。试着数一格所在行和列的空心印，交点只算一回。"],
	"fork":["前面的选择在这里相遇","左边两条是你亲历的决定。它们使这一次额外调查成为可能，换一个决定，能接触的当事人和证物也会改变。","要不要接案由你决定。已接事件会有后续回音，主案的必备证据仍可以独立取得。"],
	"episode":["一件事，三次见面","接下这起小案后，第一次调查的结果会改变后两次见面能查什么。","下方横线标明三次见面的章节。可以先保留手动档，以后比较另一条路。"],
	"reed":["一块干垫，一处空位","蒲垫会挪动。先在窗边找出老廖记得原位的两块，抽出垫子边上的白陶拉片。看浅色芯线有没有变深，给核实过的位置扣上铜扣。","按架子两边的水滴数推回原来的湿位。一滴代表一格。标好四块湿垫，核对完毕，给窗边长椅送两块干垫。"],
	"grid":["按行列复原痕迹","右方与下方的数字是各行、各列的已标数量和实测总数。先从全满、全空或有角钉的地方推。","按住拖过多个格子，就能连续做记号。排除符号不计入实印。有疑问时可回看证物。"],
	"overlap":["两张纸，分两次核对","朱色圆圈属于正页，青色菱形是底页。拖动纸张或用方向键，让所有菱形都落进圆圈，再固定。","固定后，逐一圈出只有朱印的格子。切换正页或底页时，另一层只是暂时隐藏。"],
	"trace":["看波形之间的间隔","从两个相邻的尖峰开始，在上下两条记录中找到间距相同的图案。","左右拖动下排，或在刻度上单击。竖线逐个位置显示两边的采样值，暂停后也可以移动。"],
	"path":["用现场记录试走一遍","点地标或从当前站沿箭头拖到下一站。线上的数字是用时，单位为分钟。试走不会让游戏里的时间往前走。","点走过的站可以退回。留一条路线对照，再试另一条。读右侧问题，选原件并引用，最后复核。"],
	"interior":["沿着声音走","点地面，或用 A、D 横移，W、S 走近墙边或退回前景。点物件会自动走近。用 E 看身边的东西，Q 可以短暂标出细节。","按 R 换人，观察手法也会变。青色细节可以两两比对，按 C 打开。琥珀色指向主案。离开前可以回头找漏看的东西。"],
	"specimen":["让物件自己说话","在图上点按两处，或按住拖动。对照声音、回波和接触面。左下可随时放回，已收录的观察会留在手册里。","图上的脉冲和下方的文字都能代替听觉。比较两个物件时，可以直接拖到一起，也可以先后点选。"],
	"field":["在现场行走","点击地面行走，点击物件会走近再检查。也可以用 A、D 和 E。琥珀色是必查物，白色是可选观察。","按 Q 扫视现场，左下方横条可以直接定位。完成必查项目后自行决定何时离开。"],
	"reports":["三份报告，几只钟","从左侧翻页，点按时刻或拖到右侧，检查哪一幅图只能给出范围。拖动透光片对准黑三角，逐张取出页脚暗纹。","拓片展开后，每张各选一处，按橙色压舌合印。可以随时改取其他栏。三个数字完全相同，能说明它们是谁写的吗？"],
	"cross":["把物证指向一句话","选一句陈述再追问。翻页选择右边的证物，点出示。首章也能把证物拖到那句话上。","找出说法的依据。首章会在桌上复查原件，可以拖动或点选，随时收起。"],
	"link":["让两件物证互相检验","用上端铜扣切换问题。将两件物证牵到一起，或依次点选。悬停能读到来源和记录。","首章翻开档夹后，移到铜扣上放大细节。左右各取一处，牵线后写意见。实线已核，虚线待证，再连一次可撤回。"],
	"writes":["车窗上的两卷副本","上卷是身份锚的追加摘要，每笔四字节。下卷是另行办理的签收。横拨或点选，把同年同月的两笔移到中央。月齿能合上，再按右侧铜舌。","立约后每七年复验。下卷末端有折层，揭开查收讫章。无签收的写入要单独扣住。左侧蓝片能对照已有证物。"],
	"registry":["同号，能查到哪一层？","拉开弧架里的两片记录。滑动铜片上的字影，让两排细纹接起来，揭起右端灰角。再连起两处能用来调档的字段。每步都可点按。","想象两间仓库用了同一个取件号。两张底联都能查到，可谁领了哪件货，还得看各库当时的原始记录。"],
	"verdict":["署名前的复核","把双联签附到相应的行，留下有证据支持的说法。能拖动，也能直接点。可交换执笔和扶页的人。","铁夹松动时，两联的半菱会错开。试按一端让它们重合，移螺印到压口，再翻右下角查下联。署名方式另选。"],
	"dental":["从患者的视角数牙","面对患者，患者的左侧在你右边。门牙向后数，点选齿位。指套沿留影上两处纹路移动，旧检视记录可直接复看。","对照收据上的字与两张拓片。再滚动船医卷，转检材盘，分别圈出修复日期。船上年序要查换算页，诊所进货和就诊分开记。"],
	"route":["同一班船，只够办一件事","三份委托各有不同的人和物证，选择一份就会占用这段空档。你也可以一份都不接。","推荐来自本机对本轮选择的估计。按 T 可查看记录，改选没有惩罚。"],
	"device":["专案复核","这张操作台只针对本卷的证据。点击材料阅读原始观察，根据案情操作左侧仪器。","按 B 随时翻证物手册。需要进一步帮助时，按问号查看分级提示。"]}
const HELP=[
	["行走和调查","点地面或用 A / D 移动。点发光物件会走近调查。Q 扫视，E 互动。"],
	["读对话","点击或按空格推进。A 自动，F 快进，H 隐藏。L 回看已读台词与行为。"],
	["检验证物","B 打开证物手册，点两张卡可记下假设。出示物证时先选择证人说过的那句话。"],
	["随身图鉴","I 翻开图鉴，F 星标。见闻里可点两处细节，再答小问。读完第一章后，去白序或纪行舟的人物页。"],
	["专案操作","能拖动的材料也可以分两次点选。检查同一对象的不同来源，保留误差和异议。"],
	["分支与委托","T 查看决策树。委托可能在数章后回访。旧案重读会在完成一次完整历程后开放。"],
	["键盘和手柄","Tab 轮换焦点，回车确认，Esc 返回。手柄左摇杆行走，十字键选项，A 确认，B 返回。"],
	["随时暂停","F5 存档，F9 读档，G 词典，F1 教学。按 / 请求提示。F11 切换全屏。"]]

func setup():
	demo=preload("res://ui/action_demo.gd").new(g)
	lab=preload("res://world/field_lab.gd").new(g)
	terms=g.files.read_json("res://data/terms.json").get("terms",[])
	lessons=g.files.read_json("res://data/lessons.json")
	if not g.files.profile.has("tutorials"): g.files.profile.tutorials=[]

func watch():
	var s=g.s
	if not g.cfg.help or g.shell.panel!="" or s.mode=="slate": return
	var k=s.bag.get("tool","") if s.mode=="bench" else s.mode
	if g.environs.roaming(): k="interior"
	if k=="field" and g.flow.active().has("bedtray25"): k="cotdesk"
	if k=="field" and g.flow.active().get("linkup25",false):k="linkup"
	if k=="field" and g.stage.lens25().active():k="tablelens25"
	if k=="annex" and s.annex.stage=="inspect": k="specimen"
	if k=="route":
		var b=g.flow.active()
		if b.get("group","")=="mail": k="mail"
		elif b.get("group","")=="fork": k="fork"
		elif b.id=="episode": k="episode"
		elif b.id!="rr": return
	if k=="kept" and g.bench.kept.active(): k="kp_"+g.bench.kept.kind()
	if k=="study":k=g.cases.study.key
	if k=="grid" and g.imprint.rack.active():k="reed"
	if k=="postal": k=s.temp.method
	if k=="cloth25" and s.temp.get("cloth25","")!="a":k="receipts25"
	if k=="partners" and s.partner.step=="measure": k="westshed25" if g.partners.workshop.port.active() else "measure"
	if k=="rehearse" and s.rehearsal.step=="floor": k="diorama"
	if g.street.active():
		if s.walk.step=="seek": k="seek"
		elif s.walk.step=="bench": k="make"
		elif s.walk.step!="invite": return
	if k=="sort" and g.cases.minutes.active():k="dispatch" if g.flow.active().minutes.get("deck",false) else "minutes"
	if k=="sort" and g.cases.flight.active():k="flight"
	if k=="sort" and g.cases.exposures.active():k="exposures"
	if k=="match" and g.flow.active().has("crossing25"):k="crossing25"
	if k=="dial" and g.cases.chrono.active():k="chronometry"
	if g.cases.sky.active():k="echo25" if s.mode=="dial" else "sky25"
	if k=="dial" and g.cases.pulses.active():k="pulses25"
	if k=="dial" and g.cases.cash.active():k="cash25"
	if k=="dial" and g.cases.quorum.active():k="quorum25"
	if g.cases.berth.active():k="berth25"
	if k=="device" and g.device.port_hearing.active():k=g.device.port_hearing.guide()
	if k=="device" and g.device.flyby.active():k="flyby25"
	if k=="device" and g.device.clinic.active():k="clinic"
	if k=="device" and g.device.ballots.active():k="ballots25"
	if k=="device" and g.device.scores.active():k="scores25"
	if g.cases.north.active():k="north25"
	if not HOW.has(k) or k in g.files.profile.tutorials: return
	if g.cut>.06: return
	g.files.profile.tutorials.append(k)
	g.files.dirty=true
	show_tip=k
	g.shell.open("tutorial")
	example_key=k
	demo.restart()

func find_term(quote):
	for i in range(terms.size()):
		var a=terms[i]
		if quote.contains(a[0]): return i
		# An alias on the evening news would answer the next day's case.
		# An explicit term, or looking it up by hand, remains available.
		if a[0]=="未评估" and g.s.chapter in ["051","052"]:
			if g.s.chapter=="051" or int(g.flow.active().get("shore25",-1))<9:continue
		for alias in a[4].split("|"):
			# A local receipt is often just evidence of custody. Do not teach
			# light-travel time for a complaint, a meal or a medicine receipt.
			if alias=="回执" and a[0]=="传播时延":
				if not ["信号","深井","转发","跨站","外站","首站","远站","井口","远台","远端","光秒","传回"].any(func(term):return term in quote):continue
			if alias!="" and quote.contains(alias): return i
	return -1

func badge():
	if g.s.mode!="talk": return
	if g.s.quote!=previous_line:
		previous_line=g.s.quote
		show_term=find_term(previous_line)
	if show_term<0 or g.text_hidden: return
	var label="注   /   "+terms[show_term][0]
	var wid=clampf(measure(label,17)+39,138,330)
	tag("term",label,785-wid,842,wid,37,false,17)

func open_term():
	g.shell.open("dictionary")
	term_idx=maxi(0,show_term)
	g.shell.page=floori(term_idx/10.)

func nearby_term():
	if g.screen!="play":return 0
	if g.s.get("mode","")=="talk":
		return maxi(0,find_term(g.s.get("quote","")))
	var page0=current_lesson()
	if page0<0:return 0
	var keys=["同径对照","同面留尺","掠光","交叉偏光","登记号","独立来源","观测间隔","定向留影","恒牙编号"]
	for i in terms.size():
		if terms[i][0]==keys[page0]:return i
	return 0

func switch_lesson(i):
	lesson=clampi(i,0,chapters.size()-1)
	question=-1
	solved=false

func hint():
	if g.screen!="play" or g.s.mode=="slate": return
	g.current_hint=get_hint(false)
	detail=""
	g.shell.open("hint")
	example_key=g.s.bag.get("tool","") if g.s.mode=="bench" else g.s.mode
	if g.environs.roaming():example_key="interior"
	if example_key=="partners" and g.s.partner.step=="measure" and g.partners.workshop.port.active():example_key="westshed25"
	if example_key=="field" and g.flow.active().has("bedtray25"):example_key="cotdesk"
	if example_key=="field" and g.flow.active().get("linkup25",false):example_key="linkup"
	if example_key=="field" and g.stage.lens25().active():example_key="tablelens25"
	if g.cases.minutes.active():example_key="dispatch" if g.flow.active().minutes.get("deck",false) else "minutes"
	if g.cases.flight.active():example_key="flight"
	if g.cases.exposures.active():example_key="exposures"
	if example_key=="match" and g.flow.active().has("crossing25"):example_key="crossing25"
	if g.cases.chrono.active():example_key="chronometry"
	if g.cases.sky.active():example_key="echo25" if g.s.mode=="dial" else "sky25"
	if g.cases.pulses.active():example_key="pulses25"
	if g.cases.cash.active():example_key="cash25"
	if g.cases.quorum.active():example_key="quorum25"
	if g.cases.berth.active():example_key="berth25"
	if g.device.port_hearing.active():example_key=g.device.port_hearing.guide()
	if g.device.flyby.active():example_key="flyby25"
	if g.device.clinic.active():example_key="clinic"
	if g.device.ballots.active():example_key="ballots25"
	if g.device.scores.active():example_key="scores25"
	if g.cases.north.active():example_key="north25"
	if example_key=="annex" and g.s.annex.stage=="inspect":example_key="specimen"
	if example_key=="grid" and g.imprint.rack.active():example_key="reed"
	if g.street.active() and g.s.walk.step=="seek":example_key="seek"
	demo.restart()

func get_hint(deep):
	if g.cases.cash.active():return g.cases.cash.hint(deep)
	if g.cases.berth.active():return g.cases.berth.hint(deep)
	if g.cases.sky.active():return g.cases.sky.hint(deep)
	if g.cases.north.active():return g.cases.north.hint(deep)
	if g.handling.active():return g.handling.hint(deep)
	if g.cases.study.active():return g.cases.study.hint(deep)
	if g.environs.active() and g.s.mode in ["annex","field"]: return g.environs.hint(deep)
	if g.street.active(): return g.street.hint(deep)
	var s=g.s
	var b=g.flow.active()
	match s.mode:
		"bench":
			if s.bag.get("tool","")=="valve":return g.bench.circuit.hint(deep)
			if s.bag.get("tool","")=="air":return g.bench.air.show_hint(deep)
			if g.optics.active() and not deep:return g.optics.clue()
			if s.bag.get("tool","") in g.bench.Cold.PLATES:return g.bench.cold_station(s.bag.tool).hint(s.bag,deep)
			return g.bench.hint() if deep else b.get("hint",g.bench.title()+"。先观察有描边的物件。")
		"field":
			if b.get("tablelens25",false):
				for item in b.spots:
					if item.id not in s.temp.seen and not item.get("optional",false):
						return "「"+item.name+"」还没检查。按 Q 看位置，也可以点下方刻度上的亮点。" if deep else "用滚轮或 R 放大。按住鼠标拖动画面，找到物件后松开，再点它。"
				return "必要的原件都查过了。按 E 继续，或点刻度上的标记再看一眼。"
			if b.get("linkup25",false):
				for item in b.spots:
					if item.id not in s.temp.seen:
						return "还没核到「"+item.name+"」。点下方刻度上的亮点，镜头会移向原件。" if deep else "你在病区调阅现场。点原件，或按 A、D 移动取景框，再按 E。"
				return "记录已经集齐。结束调阅后，可以在病区逐份比对。"
			if b.has("bedtray25"):
				for item in b.spots:
					if item.id in s.temp.seen:continue
					var mark=b.bedtray25.labels[item.id]
					var side="左边" if mark[0]<420 else "右边" if mark[0]>970 else "中间"
					return "看看"+side+"的「"+mark[4]+"」。点实物就能查看。" if deep else "现在坐在床边。点桌上的实物，或用 A、D 选中后按 E。看过的原件可以再查。"
				return "材料都在手边了。点青色标签查看已查到的事实，点「继续核对」往下推。"
			for e in b.spots:
				if not e.get("optional",false) and e.id not in s.temp.seen:
					if deep: return ("左边" if e.at[0]<.33 else "右边" if e.at[0]>.66 else "正中附近")+"有「"+e.name+"」。按 Q 扫视或点左下横条上相应的点。"
					return "先在现场寻找必查项，查看琥珀色标记。点底部横条也能走到镜头之外。"
			return "必查物已经齐全，可以探索剩余地点或离开。"
		"postal": return g.postal.hint(deep)
		"partners": return g.partners.hint(deep)
		"rehearse": return g.rehearsals.hint(deep)
		"device": return g.device.hint(deep)
		"trace","path": return g.transit.hint(deep)
		"grid","overlap": return g.imprint.hint(deep)
		"choice","route": return "这里由你决定。不同回应会改变证物、回访或与同伴合作的方式。可按 T 查看决策树。"
		"talk","finish": return "按 L 回顾，按 G 查阅术语。"
		_:
			if g.cases.minutes.active():return g.cases.minutes.hint(deep)
			if g.cases.flight.active():return g.cases.flight.hint(deep)
			if g.cases.exposures.active():return g.cases.exposures.hint(deep)
			if g.cases.chrono.active():return g.cases.chrono.hint(deep)
			if g.cases.quorum.active():return g.cases.quorum.hint(deep)
			if g.cases.transfer.active():return g.cases.transfer.hint(deep)
			if g.cases.writ.active():return g.cases.writ.hint(b,s.temp,deep)
			if deep:
				match s.mode:
					"order": return g.cases.well.hint(b,s.temp,true)
					"match":
						var sample=b.get("pair_labels25",b.pairs)[0]
						return "先看「"+sample[0]+"」与「"+sample[1]+"」为什么能对应。"
					"sort": return "把「"+b.items[0][0]+"」放在「"+b.get("group_labels25",b.groups)[int(b.items[0][1])]+"」，再观察其他条目是否满足同一标准。"
					"dial": return "把单位换算到"+b.unit+"。检查 "+str(int(b.answer))+" "+b.unit+" 与题面是否相符。"
					"argue": return "逐项核对已知材料支持的最窄范围。尤其检查选项 "+String.chr(65+int(b.answer))+"。"
			return g.cases.hint(deep)

func current_lesson():
	if g.optics.active():
		return {"homebook":0,"seal":1,"boots":2,"palm":3}.get(g.s.temp.get("pending",""),-1)
	if g.s.get("mode","")=="bench":
		var b=g.s.bag
		if b.tool in ["valve","gauge"]:return 6 if b.step==3 else 0
		if b.tool in ["registry","writes"]:return 4
		if b.tool=="reports":return 5
		if b.tool=="chair":return 7
		if b.tool in ["body","dental"]:return 8
	return -1

func popover():
	var tutorial=g.shell.panel=="tutorial"
	var h=HOW.get(show_tip,["","",""])
	var name=h[0] if tutorial else "调查提示"
	var copy=h[1] if tutorial else g.current_hint
	var copy2=h[2] if tutorial else detail
	var show=demo.SETS.has(example_key)
	var off=-80 if show else 0
	var buttons=665 if show else 581
	rect(325,230+off,950,433-2*off,Color("102633"))
	rect(325,230+off,6,433-2*off,MINT)
	txt("FIELD MANUAL     /     "+("首次操作" if tutorial else "当前难点"),380,290+off,16,MINT,"bold")
	txt(name,377,352+off,36,PAPER,"heading")
	para(copy,380,413+off,828,22,34,PALE,"ui",3)
	if copy2!="":para(copy2,381,510+off,827,19,29,DIM if tutorial else SUN,"ui",3)
	if not tutorial and copy2=="":
		pill("deepen","再提示一步",378,buttons,204,54)
		txt("计入提示次数",603,buttons+35,16,DIM)
	elif tutorial:pill("help","详细教学",378,buttons,183,54)
	if current_lesson()>=0:
		pill("openlab","实物练习",768,buttons,194,54,false,true,19)
	pill("back","知道了     ›",984,buttons,225,54,true,true,21)
	if show:demo.paint(example_key,380.,506.)

func draw():
	var p=g.shell.panel
	for i in range(3):
		var id=["help","training","dictionary"][i]
		tag("tab:"+id,["操作","双人实习","术语注释"][i],703+i*197,54,181,45,p==id,18)
	match p:
		"help":
			for i in range(HELP.size()):
				var y=187+74*i
				txt("%02d"%(i+1),111,y,17,MINT,"mono")
				txt(HELP[i][0],191,y+2,22,PAPER,"bold")
				para(HELP[i][1],457,y,1004,20,29,PALE,"ui",2)
				ln(106,y+49,1499,y+49,fade(LINE,.59))
			var lesson_index=current_lesson()
			var material="实物练习   ›" if lesson_index<0 else "实物练习   /   "+lab.PLATES[lesson_index][0]
			pill("openlab",material,812,780,279,64,false,true,22)
			pill("training","进入双人实习   ›",1129,780,317,64,true,true,22)
			txt("练习使用独立案例，不改变调查进度。调查引导可在设置中调整。",113,811,19,DIM)
		"dictionary": draw_dictionary()
		"training": draw_training()

func draw_dictionary():
	var start=g.shell.page*10
	for i in range(start,mini(terms.size(),start+10)):
		var y=162.+(i-start)*60
		var a=terms[i]
		var hot=hit("word:"+str(i),108,y,432,53)
		var selected=i==term_idx
		rect(108,y,432,53,fade(MINT,.185 if selected else .11 if hot else .041))
		if selected: rect(108,y,3,53,MINT)
		txt(a[0],133,y+34,20,PAPER if selected else PALE,"bold")
		right(a[1],393,y+34,116,16,MINT)
	var e=terms[term_idx]
	txt("GLOSSARY    /    %02d"%(term_idx+1),644,228,18,MINT,"mono")
	if e[0] in lab.MAP:
		pill("openlab","实物练习    /    "+lab.PLATES[lab.MAP[e[0]]][0],1171.,165.,277.,52.,false,true,19)
	txt(e[0],639,305,47,PAPER,"heading")
	para(e[2],645,390,786,24,41,PALE,"ui",5)
	ln(644,574,1454,574,LINE)
	dia(654,627,7,SUN)
	txt("放到现实里想一想",683,635,19,SUN,"bold")
	para(e[3],644,696,799,22,36,PAPER,"serif",3)
	g.shell.pager()
	txt("对话下方出现「注」时，点它可以直接翻到相关词条。",108,829,19,DIM)

func draw_training():
	for i in range(6):
		tag("lesson:"+str(i),LABEL[i],92+i*238,159,222,54,lesson==i,19)
	var lines=lessons[chapters[lesson]]
	var q=PRACTICE[lesson]
	txt("方法    /    独立练习",107,283,19,MINT,"bold")
	txt("试一试",834,284,26,SUN,"heading")
	ln(770,256,770,766,LINE)
	for i in range(lines.size()):
		var p=lines[i].split("|",true,2)
		var y=351+i*119
		var c=MINT if p[0]=="b" else SUN
		txt(g.flow.names[p[0]],109,y,20,c,"bold")
		para(p[2],219,y,487,20,30,PAPER,"ui",3)
	para(q[0],833,353,626,25,38,PAPER,"heading",3)
	for i in range(3):
		var y=444+i*74
		var on=question==i
		var hot=hit("answer:"+str(i),834,y,631,59)
		rect(834,y,631,59,fade(MINT,.18 if hot or on else .055))
		var color=(MINT if solved else RED) if on else PALE
		txt(String.chr(i+65),856,y+36,18,color,"mono")
		fit(q[1][i],910,y+37,530,20,color,"bold")
	if question!=-1: para(q[5] if solved else q[4],835,715,620,20,32,MINT if solved else SUN,"ui",3)
	txt("教学情境独立于主线，不消耗时间或线索。",111,833,18,DIM)
	if solved: pill("advance_lesson","下一项" if lesson<5 else "返回调查",1259,791,206,55,true)

func click(id,pos):
	var n=int(id.get_slice(":",1))
	match id.get_slice(":",0):
		"preview_step":
			if n in [-1,0,1,2]:demo.choose(n)
		"openlab":
			var index=lab.MAP.get(terms[term_idx][0],0) if g.shell.panel=="dictionary" else maxi(0,current_lesson())
			lab.open(index)
		"lesson": switch_lesson(n)
		"word": term_idx=n
		"answer":
			question=n
			solved=n==PRACTICE[lesson][2]
			g.sound.fx("confirm" if solved else "fault")
		"advance_lesson":
			if lesson<5: switch_lesson(lesson+1)
			else: g.shell.back()
		"deepen":
			if detail!="": return
			g.s.hints+=1
			g.s.director.hints+=1
			g.hint_depth=2
			detail=get_hint(true)
			g.checkpoint()
