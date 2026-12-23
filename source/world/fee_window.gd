extends "res://world/binder.gd"
# The packet, its sequential duplicate and the separately issued notice are
# different physical examinations. Never write on a user's only signed copy.
const SEAL=Color("932c3d")
const BERRY=Color("551f54")
const STROKE=Color("3c3555")
const HEAT=Color("376a8d")
const LAND=Color("d5eff2")
const PINK=Color("eb9e9c")
const PAPER2=Color("faf3e3")
const TAG=Color("e4bc7e")
const DARK_A=Color("213759")
const MARK=Color("a85939")
const LINES={
"rpreceipt":[
	["留在外面的线头","姜大娘怕菜叶沾湿收条，给袋子缝了个防潮夹。捏住细红线，朝袋口抽。","提梁也编了红绳，只有细的那股穿过了纸角。"],
	["只开外夹","夹口有一对错开的白齿。捏住白陶扣，沿蓝边向右拨开。","纸留在衬里。别让菜汁碰到落款。"],
	["这一笔怎么收的","沿其他项目栏的横线，从左端的浓墨读到右端，检查有没有断笔。","用放大窗追笔，不在原联上描写。"],
	["她认的是哪一栏","横线连续，末端向回收笔。检查谁在两日保管下方签了字。","签字的位置和签字的人都要记下。"],
	["横线封住了空栏","保管两日下有本人签字。其他项目栏留下一笔长横，没有第二个项目。","保留原纸，连同红线和回钩一起收录。"]],
"rpcounter":[
	["找第一次结算","窗机把初次结算和后来发的通知分开收存。拨动内圈，找签字当天的那层。","两道弧槽。内圈先写入，外圈后来添。"],
	["取第一道留存","捏住槽口下方的双折边，拉出首打联。在窗机里核对，不能带走。","机内原联不会随公示内容更新。"],
	["签收范围","读片压着签字旁的一行小字。把下沿的铜舌沿槽向左拨。","比较首打与手里的收费项目。"],
	["选取有落款的项目","点取家属当时认领的收费项目。结算时间和后来收到通知的时间要分开记。","窗口机存的首打联上，没有检修费金额。"],
	["仅限本联所列","首打时，签收范围只有两个保管日。窗口经手的落款单独成栏。","通知交到了谁手上，仍得查另发的那张。"]],
"rpadd":[
	["浅灰色的圆角","检修备页上有一块灰影。沿着边缘找出它盖住了哪一行。","原件在玻璃后。手边这份副本可分层比照。"],
	["提起灰片","捏住右边翘角，向上提。让签字裁片和底下那行字分开。","不要把底纸一起揭走。"],
	["同一笔回锋","将右边的签影移到左边的首签上。对准末笔退墨留下的两处缺口。","灰片只跟随导槽左右移动。点按可自动套合。"],
	["还有新笔痕吗","签字和被截掉的尾钩同时重合。回头看检修项目的签收位，找第二次落笔。","经手栏只证明窗口发过单。"],
	["一枚旧签名","检修费另行核定。备页沿用了旧签字的影印片，底下没有第二次落笔。","检修费是否该收，和她有没有确认，分开查。"]]}
const NOTE={
	"rpreceipt":"防潮内夹靠两条交错的弹性边咬合。湿手能摸到粗细不同的两股线。线结系在穿孔上，留着给主人找单。",
	"rpcounter":"窗机把同次结算的两份联单一起压出。内圈只读，收单人仍保有独立纸联。追加项目另走外圈，不会覆盖首打。",
	"rpadd":"核对台只分离已贴上的影印层。笔端两处缺墨能帮助比对图样。单凭签迹像，不能判断是哪一位贴上的。"}

func room(r,shade,sec):
	var p=r.position+r.size*Vector2(.241,.628)
	var f=r.size.y/846.
	var left=r.position.x
	var top=r.position.y
	for x in [116.,274.]:
		var q=r.position+Vector2(x,684.)*f
		g.draw_set_transform(q,.0,Vector2(1.,.16))
		disc(0.,0.,78.*f,fade(DEEP,.5))
		restore()
	draw_tex("waitingpair",left-14.*f,top+313.*f,384.*f,384.*f,shade*Color("b7c8eb"))
	var middle=r.position+Vector2(929,487)*f
	if g.has_tex("staffcounter"):
		var close=g.s.stage_x>.418 and g.s.stage_x<.651
		var giving=g.s.get("temp",{}).get("pending","")=="rpcounter" or g.s.ev.has("rpadd")
		var idx=2 if giving else 1 if close and (not g.cfg.motion or fposmod(sec,5.9)<2.2) else 0
		var sub=Rect2(idx*627+9,0.,609.,836.)
		var dest=Rect2(middle-Vector2(61.,170.)*f,Vector2(124.,170.)*f)
		image_part("staffcounter",sub,dest,shade*Color("cad8f4"))
		ln(middle.x-92*f,middle.y-89.*f,middle.x+76.*f,middle.y-113.*f,fade(LENS,.22),4.*f)
		image_part("feeport",Rect2(820,480,294,13),Rect2(r.position+Vector2(820,480)*f,Vector2(294,13)*f),shade)
	var exit_=r.position+r.size*Vector2(.532,.57)
	var lit=Color("ffc78f") if not g.s.ev.has("rpcounter") else LENS
	disc(exit_.x+104*f,exit_.y-11*f,3.*f,lit*shade)
	var standing=g.s.flags.has("001.rpnotice") and g.flow.active().get("type","")=="talk"
	var tg=r.position+r.size*Vector2(.803,.492)
	place(tg,.0,f)
	edge(-33,-57,66,63,3,Color("e8dbcf")*shade)
	center("未收",-30,-28,60,20,SEAL,"bold")
	ln(-23,-18,20,-18,MARK,1.4)
	for i in 3:disc(-8.+8.*i,-9.,1.5,MARK)
	if standing:
		var up=1. if g.s.line>0 or not g.cfg.motion else smoothstep(.18,1.21,g.flow.char_time)
		var pos=1-up
		edge(-51,-58*up,102,58*up+1,5,Color("133c58"),TAG)
		if pos<.45: center("待复核",-50,-14*up,100,22,LIT,"bold")
	restore()
	if g.cfg.motion:
		g.stage.drizzle(Rect2(r.position+r.size*Vector2(.012,.044),r.size*Vector2(.173,.456)),41,.49,.74)

func draw(d):
	var k=d.key()
	var b=g.s.bag
	match k:
		"rpreceipt": pouch(d,b)
		"rpcounter": press(d,b)
		"rpadd": notice(d,b)
	var a=LINES[k][int(b.step)]
	d.guide(a[0],a[1],a[2],NOTE[k],1112.,390.)

func missed(d,part):
	match part:
		"rope":
			g.s.bag.note="提梁连着整个袋子。线头从纸角的小孔穿过去了。"
			g.sound.fx("feestring",.39,.68)
		"amount":d.refuse(part,"这段墨是金额回拉。找下边那道横过整栏的手写线。")
		"office":d.refuse(part,"窗口的经手印说明有人办理，不能代替家属确认收费项目。")
		"second":d.refuse(part,"外圈是后来另发的通知。先看签收当时已经列出了什么。")
		"extra":d.refuse(part,"这个栏头是预印的。金额和签字都是空白。")
		"duplicate":d.refuse(part,"这块灰影能和首签套合。新通知的底纸上有什么？")
		"sum":d.refuse(part,"检修金额确已核定。能把这一笔和家属的第二次落款联系起来吗？")
	g.checkpoint()

# A reproducible, broken ink return is more informative here than a typed name.
func signer(x,y,shade=STROKE,a=1.,size=1.):
	var c=fade(shade,a)
	place(Vector2(x,y),-.031,size)
	var curves=[
		[Vector2(6,-38),Vector2(18,-25)],[Vector2(50,-44),Vector2(35,-24)],
		[Vector2(-1,-22),Vector2(60,-25),Vector2(31,-25),Vector2(28,2)],
		[Vector2(7,-11),Vector2(55,-14)],[Vector2(0,1),Vector2(66,-3)],
		[Vector2(31,-5),Vector2(15,17),Vector2(55,28),Vector2(62,31)],
		[Vector2(46,4),Vector2(36,18),Vector2(9,32)],
		[Vector2(-5,13),Vector2(74,7),Vector2(88,-1),Vector2(86,-11),Vector2(75,4),Vector2(92,18),Vector2(125,-23),Vector2(96,17),Vector2(128,8),Vector2(144,12),Vector2(166,3)],
		[Vector2(170,1),Vector2(179,-1)],[Vector2(186,-2),Vector2(198,-12),Vector2(194,-6)]]
	for i in curves.size():
		path(curves[i],c,3.55 if i in [2,5,7] else 2.5)
	restore()

func streak(x,y,u):
	var pts=[Vector2(x,y),Vector2(x+83,y-2),Vector2(x+151,y+1),Vector2(x+217,y-2),Vector2(x+300,y-5),Vector2(x+282,y+1)]
	path(pts,STROKE,3.55)
	disc(x,y,4,STROKE)
	var head=Vector2(x+300*u,y-5*u)
	if u>0:
		ln(x,y+13,head.x,head.y+13,MARK,1.6)
		circle(head.x,head.y,27,MARK,2.)
		disc(head.x,head.y,25,fade(MINT,.19))
		if u>.91:
			disc(x+310,y-89,53,BACK)
			disc(x+310,y-89,48,PAPER2)
			path([Vector2(x+265,y-84),Vector2(x+340,y-97),Vector2(x+289,y-75)],STROKE,7.2)
			ln(x+300,y-27,x+307,y-39,BACK,2.)

func pouch(d,b):
	env("ticketbag")
	var u=d.blend("thread")
	var a=d.blend("seal")
	var c=Vector2(220.-45.*u,471.-223.*u)
	var q=Vector2(849-45*u,510-223*u)
	var curve=Curve2D.new()
	curve.add_point(q,Vector2.ZERO,Vector2(171,-67))
	curve.add_point(q+Vector2(120,-51),Vector2(56,-71),Vector2(18,59))
	curve.add_point(q+Vector2(32,-81),Vector2(11,59))
	var rope=curve.get_baked_points()
	edge(c.x-24,c.y-21,704,451,32,Color("274577"),LAND)
	edge(c.x-9,c.y-8,675,423,24,Color("7daac0"),LENS)
	shim(c.x,c.y,647,404,PAPER2)
	place(c)
	fit("第三殡仪馆     /     保管结算",40,61,359,24,TINT,"heading")
	right("家属   留存",371,60,223,20,MARK,"bold")
	ln(41,86,596,86,HEAT,1.7)
	txt("保管",49,146,24,TINT,"bold")
	txt("两日",201,146,26,TINT,"serif")
	path([Vector2(405,139),Vector2(476,135),Vector2(525,144),Vector2(548,117),Vector2(528,136),Vector2(534,152)],TINT,3.)
	txt("其他项目",49,221,22,TINT)
	ln(49,179,591,179,FAINT)
	ln(49,259,591,259,FAINT)
	txt("家属签收",49,328,21,MARK,"bold")
	txt("经手",461,329,18,HEAT)
	flake(552,321,32,SEAL)
	center("收",530,330,44,20,SEAL,"heading")
	restore()
	signer(c.x+209,c.y+310)
	streak(c.x+202,c.y+214,d.blend("line"))
	path(rope,Color("5e1c34"),12.)
	path(rope,Color("e5384e"),8.)
	path(rope,Color("ff9c8a"),1.35)
	disc(q.x,q.y,11.,SEAL)
	circle(q.x,q.y,11.,TAG,3.)
	if a<.985:
		var py=c.y+84.+341.*a
		if py<c.y+417:
			edge(c.x+3,py,641,c.y+417-py,19,Color("34649e"),Color("92cac9"))
			var end_y=c.y+392.
			if end_y-py>58:light_strip(c.x+26,py+18,582,end_y-py)
			ln(c.x+30,py+19,c.x+605,py+19,DARK_A,9.)
			ln(c.x+30,py+17,c.x+605,py+17,LAND,2.)
			for j in 26:
				var x=c.x+67+j*20.
				ln(x,py+8,x+6,py+26,LENS if j<int(26*a) else HEAT,3.)
			var tab=c.x+112.+382.*a
			edge(tab-41,py-14,82,63,15,PAPER2,BACK)
			edge(tab-22,py+2,44,30,6,TAG,BACK)
			arrow(tab-5,py+18,TINT,.97)
			if b.step==1:
				var hot=hit("nh:seal",tab-55,py-21,117,78)
				d.mark_at("seal",Vector2(tab,py+19),54.,hot)
	if u<1.:
		var y=538.+u*207.
		poly([Vector2(105,y),Vector2(937,y+27),Vector2(1121,971),Vector2(40,971)],Color("1b2965"))
		path([Vector2(107,y),Vector2(544,y+17),Vector2(940,y+27)],Color("4890cb"),10.)
	if b.step==0:
		hit("nh:rope",243,112,646,87)
		var hot=hit("nh:thread",q.x-22,q.y-129,218,157)
		d.mark_at("thread",q+Vector2(98,-71),49.,hot)
		ln(q.x+146,q.y-141,q.x+110,q.y-209,PAPER,2.)
		poly([Vector2(q.x+110,q.y-209),Vector2(q.x+110,q.y-194),Vector2(q.x+122,q.y-201)],PAPER)
	if b.step==2:
		hit("nh:amount",c.x+348,c.y+101,203,59)
		var lit=hit("nh:line",c.x+161,c.y+173,395,89)
		d.mark_at("line",c+Vector2(203,214),27.,lit,MARK)
	if b.step==3:
		hit("nh:office",c.x+443,c.y+277,173,95)
		var hot=hit("nh:signature",c.x+174,c.y+259,265,105)
		if hot or g.cfg.help:ln(c.x+188,c.y+353,c.x+417,c.y+353,MARK,2.7)
	if b.step==4:
		ln(c.x+188,c.y+353,c.x+417,c.y+353,MARK,2.7)
		draw_note("保管两日   /   家属签字",c.x+142,c.y+440,349)
	gradient(0,738,W,162,fade(DEEP,.0),fade(DEEP,.94))
	
func draw_note(text_,x,y,w):
	edge(x,y,w,54,13,fade(BACK,.93),TAG)
	center(text_,x,y+35,w,20,SUN,"bold")

func press(d,b):
	env("feeslot")
	var p=Vector2(602,476)
	if b.step==0:
		for n in [1,0]:
			var r=202.+81.*n
			g.draw_arc(p,r-12.,-.37,PI+1.36,72,fade(DEEP,.48),33.,true)
			g.draw_arc(p,r,-.8,PI+1.36,72,BRONZE if n else LENS,9.,true)
			g.draw_arc(p,r+6.,-.8,PI+1.36,72,PAPER2,1.2,true)
			for i in 18:
				var t=-.73+float(i)*.293
				var v=Vector2.from_angle(t)
				var pt=p+v*r
				ln(pt.x,pt.y,pt.x-v.x*21,pt.y-v.y*21,LAND if n==0 else TAG,1.5)
			var a=p+Vector2.from_angle(-.29 if n else 2.96)*r
			var k="nh:second" if n else "nh:original"
			var hot=hit(k,a.x-126,a.y-44,252,88)
			disc(a.x,a.y,53.,TINT)
			edge(a.x-104,a.y-34,208,68,32,PAPER2 if hot else TAG if n else LAND,INK)
			center("追加通知" if n else "签收首打",a.x-93,a.y+8,186,24,STROKE,"heading")
			peg(a.x-81,a.y,7)
		disc(p.x,p.y,80.,fade(DEEP,.7))
		flake(p.x,p.y,78.,MINT)
		center("同  号",p.x-57,p.y+9,114,25,SNOW,"heading")
		return
	var u=d.blend("feed")
	var y=272.+349.*u
	var x=363.
	var rim=d.blend("scope")
	var top=164.
	var hi=y+84.-top
	edge(x+6,top,532.,hi+7.,6,fade(DEEP,.57))
	edge(x,top,532.,hi,9,PAPER2)
	for j in range(11):
		if y-367.+j*42.>top+28:disc(x+504,y-367+j*42,4,HEAT)
	if y>593.:
		txt("首次结算",x+35,y-365,27,DARK_A,"heading")
		txt("家属收费    /    原副联",x+227,y-364,20,MARK,"bold")
		ln(x+29,y-338,x+495,y-338,HEAT,2.)
	if y>516.:
		txt("结算时标",x+34,y-288,20,HEAT)
		txt("首打     ·     通知前",x+193,y-288,22,STROKE,"bold")
	if y>448.:
		rect(x+24,y-253,460,55,Color("dedcca"))
		txt("保管",x+35,y-215,25,TINT,"bold")
		txt("两个保管日",x+193,y-215,24,TINT,"bold")
	if y>374.:
		txt("其他项目",x+35,y-155,21,TINT)
		ln(x+182,y-151,x+446,y-151,INK2,1.5)
	if y>325.:
		txt("家属签收",x+35,y-93,21,HEAT)
		signer(x+190,y-111,STROKE,1.,.73)
		edge(x+32,y-68,437,49,11,Color("dce4db"),HEAT)
		txt("签收仅及本联所列项目",x+102,y-35,20,SEA,"bold")
		var tab_x=x+67.-106.*rim
		var tab_w=386.-254.*rim
		edge(tab_x,y-76.,tab_w,63,16,DARK_A,TAG)
		edge(tab_x+4,y-66,81,42,14,TAG,TINT)
		arrow(tab_x+53,y-44,STROKE,1.12,true)
		if b.step==2:
			var hot=hit("nh:scope",tab_x-5,y-92,tab_w+8,93)
			d.mark_at("scope",Vector2(tab_x+44,y-44),42.,hot)
	for j in range(2): ln(x+9,y+12+j*6,x+523,y+12+j*6,HEAT,1.5)
	center("复核副本   /   窗内阅毕归位",x,y+60,532,20,HEAT,"bold")
	gradient(x,top,532,21,fade(INK,.46),fade(INK,.0))
	if b.step==1:
		var hot=hit("nh:feed",x,y-24,532,104)
		d.mark_at("feed",Vector2(x+263,y+39),57.,hot)
		ln(x+266,y+89,x+266,y+143,PAPER,2.5)
		poly([Vector2(x+258,y+132),Vector2(x+274,y+132),Vector2(x+266,y+145)],PAPER)
	if b.step==3:
		hit("nh:extra",x+25,y-187,460,63)
		var hot=hit("nh:duration",x+24,y-253,460,60)
		if hot:corner(x+22,y-253,462,57,SEAL)
	elif b.step==4:
		corner(x+22,y-253,462,57,SEA)
		draw_note("当次签收    /    两日保管",427,717,383)

func notice(d,b):
	env("feeslot",.07)
	var up=d.blend("lift")
	var slide=d.blend("align")
	var pos=Vector2(796.-383.*slide,574.-174.*up)
	# Align only in a registration cradle. The old original never leaves its sleeve.
	shim(128,236,418,477,Color("e9e6d9"))
	shim(579,205,502,512,Color("fff0db"))
	txt("首签留样",170,295,25,SEA,"heading")
	txt("首打    /    两日保管",170,332,19,SEA)
	ln(157,352,520,352,HEAT)
	signer(314,400)
	ln(168,455,516,455,HEAT,1.8)
	txt("本联项目内生效",169,510,21,TINT,"bold")
	txt("尾笔",169,591,20,SEA)
	ln(227,575,491,575,FAINT,1.6)
	path([Vector2(232,583),Vector2(315,547),Vector2(334,563),Vector2(389,556)],TINT,6.2)
	ln(401,553,437,546,TINT,4.7)
	path([Vector2(451,540),Vector2(486,514),Vector2(479,535)],TINT,4.8)
	for col in [395.,444.]:
		ln(col,534,col,583,SEAL,2.)
		dia(col,600,6,SEAL)
	fit("检修结算备页",617,268,284,28,STROKE,"heading")
	txt("另行通知",907,266,19,SEAL,"bold")
	ln(614,292,1041,292,MARK,2.)
	txt("出柜检修",623,339,26,STROKE,"bold")
	right("追加核定",871,337,161,20,SEAL,"bold")
	edge(620,466,410,172,18,Color("eee1d2"),MARK)
	txt("新增项目    /    另行签收",651,501,21,MARK,"bold")
	ln(649,520,1001,520,MARK,1.4)
	ln(650,607,1005,607,INK2,1.)
	txt("经手",826,685,18,MARK)
	flake(970,673,30,SEAL)
	center("发",949,680,42,19,SEAL,"bold")
	if up>.57:
		g.draw_arc(Vector2(641,489),30,3.14,4.73,21,MARK,2.7,true)
	if slide>.0:
		ln(413,455,796,455,fade(SEA,.55),1.6)
		dia(413,455,6,SEA)
	var x=pos.x-140.
	var y=pos.y-104.
	edge(x+7,y+7,326,152,16,fade(INK,.22*(1.-slide)))
	edge(x,y,326,152,16,fade(Color("c2c6d0"),.97-.66*slide),Color("6d7382"))
	for i in range(11):ln(x+13,y+11+i*12,x+302,y+11+i*12,fade(DARK_A,.13),1.)
	signer(pos.x-99,pos.y,Color("585963") if slide<.96 else Color("198375"),.95)
	path([Vector2(x+297,y+151),Vector2(x+299,y+123),Vector2(x+325,y+123)],STROKE,2.)
	poly([Vector2(x+297,y+151),Vector2(x+299,y+123),Vector2(x+325,y+123)],LAND)
	if b.step in [0,1]:
		hit("nh:sum",610,300,433,62)
		if b.step==0:d.signal_at("rim",Vector2(x+10,y+8),38.,SEAL)
		if b.step==1:
			var hot=hit("nh:lift",x+117,y+32,221,128)
			d.mark_at("lift",Vector2(x+300,y+130),32.,hot,SEAL)
	elif b.step==2:
		var hot=hit("nh:align",x,y,326,152)
		if hot or g.cfg.help:
			ln(pos.x-115,pos.y+28,pos.x-48,pos.y+28,TINT,2.1)
			arrow(pos.x-111,pos.y+28,TINT,1.1,true)
			for n in [0.,17.]:
				circle(480.+n,401.-n*.12,5.5,SEA,1.7)
	if b.step>=3:
		center("两处缺墨重合",219,653,285,19,SEA,"bold")
		if b.step==3:
			hit("nh:duplicate",x,y,326,152)
			hit("nh:office",790,642,235,68)
			var hot=hit("nh:blank",644,523,370,90)
			if hot or g.cfg.help:corner(643,526,370,79,MARK,13,2.2)
		else:
			corner(643,526,370,79,MARK,13,2.2)
			draw_note("备页底纸    /    未见重签",656,720,351)


func hearing(d):
	# The issuer's signature and the beneficiary's consent describe two different acts.
	env("feeslot",.34)
	shim(128,202,614,509,Color("e7eff1"))
	shim(795,178,651,529,PAPER2)
	txt("窗口办理记录",177,266,31,TINT,"heading")
	txt("检修追加结算",845,245,31,TINT,"heading")
	txt("先找出何盛然能亲自证明的那件事。",179,321,21,HEAT,"bold")
	txt("哪一栏缺少当事人的确认？",846,300,21,MARK,"bold")
	for i in [0,1]:
		var y=360+i*139.
		var a=hit("iw_issue:"+str(i),169,y,529,118)
		ln(172,y-3,694,y-3,HEAT,1.5)
		if a or d.keep==i:
			gradient(171,y+1,524,110,fade(HEAT,.22),fade(HEAT,.0),true)
			corner(172,y+1,523,110,HEAT)
		txt(["经手  /  另发检修通知","代家属确认新增费用"][i],202,y+48,24,TINT,"bold")
		txt(["窗口经办留记","没有代理委托"][i],202,y+86,19,HEAT)
		if i==0:
			flake(614,y+53,40,SEAL)
			center("发",581,y+63,66,23,SEAL,"bold")
		else:ln(535,y+74,668,y+74,TINT)
		var h=hit("iw_right:"+str(i),837,y-23,562,136,d.keep==0)
		ln(839,y-24,1398,y-24,MARK)
		if h or d.marked==i:
			gradient(839,y-18,556,125,fade(MARK,.17),fade(MARK,.0),true)
			corner(839,y-18,556,125,MARK)
		txt(["首联    保管两日","备页    出柜检修"][i],856,y+33,23,TINT,"bold")
		txt(["家属签收","家属重签"][i],859,y+75,19,MARK)
		if i==0:signer(1154,y+37)
		else:
			edge(1115,y-2,258,93,14,Color("e9e5e3"),FAINT)
			signer(1149,y+44,INK2,.31,.8)
			txt("复印",1303,y+78,18,INK2,"bold")
		ln(1115,y+86,1372,y+86,STROKE)
	ln(171,621,692,621,HEAT)
	center("查验    •    窗口经手人",173,673,518,19,SEA,"bold")
	ln(840,618,1398,618,MARK)
	center("查验    •    家属确认范围",845,663,549,19,MARK,"bold")
	if d.keep!=0:
		edge(810,322,622,375,19,fade(DEEP,.68))
		center("先区分两份责任",820,525,596,25,SNOW,"heading")
