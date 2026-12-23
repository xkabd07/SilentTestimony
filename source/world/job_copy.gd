extends "res://world/binder.gd"
# What a party authorized lives in the save. Gallery unlocks from other runs
# never decide what may appear on these two leaves.
const CHOICE_IDS=["001.rpnotice","001.rkstamp","001.rlmeal"]
const TYPE=["收费复核","轮架退回","柳塘送餐"]
const CUTS=[["freenote","freenote"],["twinprint","loaderhand"],["mealwalk","mealhold"]]
const PUBLIC=[
	["本人同意具名听证","听证人    姜大娘","补收检修项目需另行通知，重新确认。其他家属与子女姓名不予列出。"],
	["只公示更正规则","姓名    依意愿封存","新增项目另行告知，另行确认。不得把原保管费的签收移作他用。"],
	["分开具名核验","计重与见证各签一联","含架三十三公斤。轮架八公斤，净重二十五公斤。封号另验。"],
	["保管员双人复核","交接班各核一联","称量的范围和所见封号分别记录。两人在现场核对，不移动封盒。"],
	["当面更换收件单","只登记办理方式","到楼梯口当面换单。路段办结不代替逐户签收。"],
	["茶铺暂存","限时指定代领","委托依当事人指定的期限办理。铺外不张贴姓名、住址和联系约定。"]]
const PRIVATE=[
	["家属保管","首打两日    /    检修待核","姜大娘保留自存联。听证只用她自己的名字，子女不列入公示。"],
	["家属保管","首打两日    /    检修待核","姜大娘收好自己的那一联，更正时按她的意思封存姓名。另开的检修项目留空待签。"],
	["各自留存","白序    /    纪行舟","白序只签称量，纪行舟只签封号和见证。每份原件各留一处。"],
	["留给原保管员","交接队    /    原地复核","项信生和同事各核一联。白序与纪行舟只写下所见，封纸收存单独编号。"],
	["只交收件人","龚绮    /    柳塘巷二十七号","走临梯上二层。先在楼下喊姓，听到桶响三下再上楼。补送和两天退款分别留凭。"],
	["只交收件人","龚绮    /    授权女儿代领","这两天由女儿去茶铺代取，周末过后本人来领。补送和两天退款分别留凭。"]]
const AFTER=["更正告知已另发，首签不沿用。","重量口径并排，封纸仍另列。","逐栋分记楼层，退款另有回执。"]
var inner=false
var turn=.0
var reviewed=false
var from_inside=false

func info(s):
	var flags=s.get("flags",{})
	var which=int(flags.get("001.rr",-1))
	if which<0 or which>2 or not flags.has(CHOICE_IDS[which]):return []
	var picked=int(flags[CHOICE_IDS[which]])
	if picked not in [0,1]:return []
	return [which,picked,2*which+picked]

func present():
	return g.s.get("chapter","")=="001" and g.s.get("mode","")=="finish" and not info(g.s).is_empty()

func open():
	if not present():return
	inner=false
	from_inside=false
	reviewed=false
	turn=-1.
	g.shell.open("jobcopy")
	g.sound.fx("paper",.48)

func flip():
	if not present() or g.shell.panel!="jobcopy":return
	from_inside=inner
	inner=not inner
	turn=g.shell.age
	reviewed=true
	g.sound.fx("leafup",.73,.93 if inner else 1.13)
	g.reset_focus()

func card(a,inside,p,angle,size):
	var k=int(a[0])
	var ix=int(a[2])
	var data=PRIVATE[ix] if inside else PUBLIC[ix]
	var accent=VERMILION if inside else SEA
	var paper=Color("f9e9d3") if inside else Color("e5ede9")
	place(p,angle,size)
	shim(-341,-266,682,532,paper)
	txt("望津    /    "+TYPE[k],-294,-201,21,accent,"bold")
	right(("当事人联" if k!=1 else "经手人联") if inside else ("公示联" if k==0 else "交接联" if k==1 else "铺外留条"),14,-201,266,21,accent,"bold")
	ln(-296,-174,291,-174,accent,1.6)
	fit(data[0],-296,-95,578,40,TINT,"heading")
	edge(-295,-60,8,45,3,accent)
	fit(data[1],-272,-30,561,24,accent,"bold")
	para(data[2],-294,39,582,23,38,INK2,"ui",3)
	ln(-296,164,291,164,fade(INK2,.48))
	txt("委托当日    /    保留原件",-293,219,18,accent)
	flake(242,207,40.,accent)
	center("留" if inside else "核",206,216,72,22,accent,"bold")
	restore()

func draw():
	var a=info(g.s)
	if a.is_empty():return
	var k=int(a[0])
	var img=CUTS[k][int(a[1])]
	var t=1. if not g.cfg.motion or turn<0 else smoothstep(.0,.46,g.shell.age-turn)
	photo(img,Rect2(0,0,W,H),Color.WHITE,1.06,Vector2(.31,.36))
	gradient(0,0,W,H,fade(BACK,.96),fade(BACK,.19),true)
	gradient(0,634,W,266,fade(BACK,.0),fade(BACK,.97))
	gradient(0,0,W,183,fade(BACK,.83),fade(BACK,.0))
	var dim=1. if not g.cfg.motion else smoothstep(.0,.27,g.shell.age)
	var pivot=Vector2(496,439.+69.*(1.-dim))
	var card_turn=sin(t*PI)
	var back=pivot+Vector2(44,19)
	shim(back.x-334,back.y-266,672,528,Color("e3cea1"))
	if t<.5:card(a,from_inside,pivot+Vector2(-43.,65.)*card_turn,-.02-.07*card_turn,.99-.028*card_turn)
	else:card(a,inner,pivot+Vector2(-43.,65.)*card_turn,-.02-.07*card_turn,.99-.028*card_turn)
	txt("01    /    当日留底",126,102,20,MINT,"bold")
	txt("随本次调查归档",1247,96,19,PAPER)
	var tagtext=["家属保管","经手人保管","本人保管"][k] if inner else ["公示范围","站内交接","铺外可见"][k]
	var q=Vector2(894.,445.)
	var hot=hit("turncopy",139,158,805,569)
	edge(q.x-48,q.y-104,84,207,15,BRONZE if hot else INK2,SUN)
	for j in range(4):center(tagtext[j],q.x-42,q.y-53+j*41.,73,22,INK if hot else SNOW,"bold")
	pill("back","返回章末",112,801,191,57)
	pill("turncopykey","看"+("公开范围" if inner else "另一联")+"   ›",605,801,303,57,true)
	fit("可翻看两联。身份与权限按当前存档显示。",970,839,557,18,LIT)
	
func callback(b):
	if b.get("callback","")!="001" or g.s.chapter!="003" or g.s.mode!="talk":return false
	var a=info(g.s)
	if a.is_empty():return false
	var k=int(a[0])
	if g.s.line!=2:return false
	var asset=["feeslot","carbonport","mealtray"][k]
	photo(asset,Rect2(0,0,W,H))
	gradient(657,0,943,H,fade(BACK,.0),fade(BACK,.98),true)
	var t=1. if not g.cfg.motion else smoothstep(.0,.84,g.flow.char_time)
	card(a,false,Vector2(556,385-93.*(1.-t)),.017-.18*(1.-t),.98)
	edge(912,314,579,189,19,fade(BACK,.84),BRONZE)
	txt("回访   /   "+TYPE[k],951,365,20,MINT,"bold")
	para(AFTER[k],951,427,508,24,38,PAPER,"heading")
	if not g.text_hidden:g.stage.close_caption(g.s.who)
	return true

