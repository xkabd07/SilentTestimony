extends "res://world/worktop.gd"
# Three different privileges: view the emulsion, inspect a relative's own
# letter and consult the shipping description. None grants a name to a face.
const FACE=Rect2(116.,225.,788.,443.5)
const PAPER_SIZE=Vector2(1672.,941.)
# The second key stays "shoes" in serialized turns. Before 0.25 the
# magnifier targeted both sandals; only the brace can be identified.
var legacy=false
var POS=[Vector2(606.,285.),Vector2(776.,590.),Vector2(1456.,338.)]
const EYE=["worker","shoes","flange"]
const KD=["printnum","lateink"]
const SELECT=["wellcrate","wellletter"]
const WARM=Color("ffda98")
const PARCH=Color("ffedc3")
const NAVY=Color("2e2b47")
const MOSS=Color("226365")
const STOPS=[Vector2(206,510),Vector2(808,510)]
func begin():
	if legacy:POS[1]=Vector2(701.,817.)
	return init_state({"side":false,"detail":-1,"found":0,"seen_back":0,"lens":0,"read":false,"crate":false,"compare":false,"bound":false,"px":833,"py":455})
func done(v):return v.bound
func receipt(_v):return "相纸号能追到北辰，背面地名后加。家信写修井，水箱有抵达安置地的记录。照片中人和远行经历均未核定。"
func hint(v,deep):
	if done(v):return "保留未确证的两项。"
	if v.side:
		if v.seen_back!=3:return "沿光槽移动照明片。看相纸号和浅字，哪一层压在上面？" if not deep else "在照片背面沿下方光槽往左右各拖一次。也能点金色刻线。"
		return "翻回正面。别把后来写的地名当成快门当时的记录。"
	if v.found!=7:return "拖动取景框检查照片。至少看一处人物细节、一处穿着和一处工务设施。" if not deep else "看头发下的脸、膝上的护垫和水箱的金色侧口。" if not legacy else "看低下的脸、脚上的鞋和水箱的金色侧口。"
	if v.seen_back!=3:return "翻到背面，查相纸号和后写的字。"
	if not v.read:return "抽出右侧的家信，核对写信人怎样称呼自己的工作。"
	if not v.crate:return "取出转运签。找到签上的机务位，再点原照上同一部位。"
	if not v.compare:return "拖动转运签上的轮廓，套到照片的侧口。也能直接点选照片。"
	return "按核实过的范围，在签袋上标明还须调查的事。"
func to_screen(p):return FACE.position+p/PAPER_SIZE*FACE.size
func in_print(p):return ((p-FACE.position)/FACE.size*PAPER_SIZE).clamp(Vector2(4,4),Vector2(1668,937))
func detail(p):
	for i in 3:
		var d=(p-POS[i])/([Vector2(124,116),Vector2(197,81) if legacy else Vector2(106,111),Vector2(151,147)][i])
		if d.length()<=1.:return EYE[i]
	return "aim_%d_%d"%[roundi(p.x),roundi(p.y)]
func gesture(v,id,to,d,p):
	if id=="flipwell":return "flipwell"
	if id=="slider" or id in KD:return KD[int(p.x>=506.)]
	if id in EYE or id=="photo" or id=="template":
		if not FACE.grow(10.).has_point(p):return ""
		return detail(in_print(p))
	if id in SELECT and (d.x< -30 or d.y< -30):return id
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="slider":return KD[int(v.lens!=1)]
	if id=="template":return "wellcrate"
	if id=="photo":return detail(in_print(p))
	return id
func key_action(v,id):
	if id=="photo":return EYE[(v.detail+1)%3]
	return filter_click(v,id,Vector2.ZERO)
func react(v,op):
	if done(v):return false
	if op=="flipwell":
		v.side=not v.side
		v.crate=false
		return set_msg(v,op,"背面有纸厂压印和后写的字。把照明片分别推到光槽两端，比对两层印迹。" if v.side else "正面未写姓名。旁边另有家信和转运签。")
	if v.side:
		if op not in KD:return false
		v.lens=-1 if op=="printnum" else 1
		v.seen_back|=1<<KD.find(op)
		return set_msg(v,op,"按独立相纸号查回洗印联。地点在北辰旧航段，没记人物姓名。" if v.lens<0 else "笔墨跨过旧压印，地名是后来添的。日期只写了一半。","scan")
	if op in EYE or op.begins_with("aim_"):
		var i=EYE.find(op)
		if i<0:
			var q=op.split("_")
			if q.size()!=3 or not q[1].is_valid_int() or not q[2].is_valid_int():return false
			var p=Vector2(q[1].to_int(),q[2].to_int())
			if not Rect2(4,4,1665,934).has_point(p) or detail(p)!=op:return false
			v.detail=-1
			v.px=int(p.x)
			v.py=int(p.y)
			if v.crate:return set_msg(v,op,"这里看不清机务位。看随附侧口的外圈与接管方向。","fault")
			return set_msg(v,op,"沿照片移动取景框。看看穿着和水箱的接口。","tick")
		v.detail=i
		v.found|=1<<i
		v.px=int(POS[i].x)
		v.py=int(POS[i].y)
		if v.crate:
			if i!=2:return set_msg(v,op,"货签能核验的是水箱。它的接管朝右下，签上没有同车人的资料。","fault")
			v.compare=true
			return set_msg(v,op,"右下接管与图上的机务位相符。申报和接货对应一件储水箱，行程到安置地为止。","stamp")
		return set_msg(v,op,["他正低头，脸被发梢挡住一部分。没有工号或姓名。","鞋上没有名字。光凭这双鞋认不出是谁。" if legacy else "裤腿上绑着一块护膝。黎先生认得这种绑法，看不清谁替他绑的。","四瓣侧口在水箱右侧，弯管通向右下。转运签上也写了机务位。"][i],"scan")
	if v.found!=7 or v.seen_back!=3:return false
	if op=="wellletter":
		v.read=true
		v.crate=false
		v.detail=3
		return set_msg(v,op,"祖父写的是北仓工务、轮班、修井和学诗。这段没写国名。")
	if op=="wellcrate" and v.read:
		if v.crate:return set_msg(v,op,"把轮廓拖到照片上，或点一下照片中对应的位置。","tick")
		v.crate=true
		return set_msg(v,op,"对照转运签。拖动侧口轮廓，或在原照上选出能同这件货对应的部位。")
	if op in ["rename","separate","migrate"] and v.read and v.compare and v.crate:
		if op=="rename":return set_msg(v,op,"这张工务照正面没署名。相像和做过同样的工种，还不足以认人。","fault")
		if op=="migrate":return set_msg(v,op,"能查到的是水箱运抵安置处。照片上没有哪颗星的独立观测或靠泊记录。","fault")
		v.bound=true
		return set_msg(v,op,"图、信、转运签各留一份出处。照片里的人和他去过哪里，暂时空着。","confirm")
	return false

func lens_frame(p):
	var a=Vector2(334.,209.)
	return Rect2((p-.5*a).clamp(Vector2.ZERO,PAPER_SIZE-a),a)
func locator(v):
	var p=Vector2(v.px,v.py)
	if pressed in EYE or pressed=="photo":
		if dragged.length()>9.:p=in_print(from+dragged)
	return p
func opening(v):
	area("photo",FACE.get_center(),FACE.size.x,FACE.size.y)
	for i in 3:
		var p=to_screen(POS[i])
		var has=(v.found&(1<<i))!=0
		var hot=area(EYE[i],p,104.,78.)
		var col=LIT if hot else MINT if has else SUN
		corner(p.x-34,p.y-23.,68.,46.,col,14.,2.4)
		if not has:dia(p.x+43.,p.y-23.,5.,col)
	var q=lens_frame(locator(v))
	var pos=to_screen(q.position)
	var w=q.size.x*FACE.size.x/PAPER_SIZE.x
	var h=q.size.y*FACE.size.y/PAPER_SIZE.y
	if v.detail<3 and not v.crate:
		frame(pos.x,pos.y,w,h,fade(BACK,.81),4.)
		frame(pos.x,pos.y,w,h,SNOW,1.42)
		for p in [0.,1.]:
			ln(pos.x+w,pos.y+p*h,954.,436.+(p-.5)*61.,fade(BONE_TIP,.68),1.27)
			ln(964.,436.+(p-.5)*61.,1121.,332.+p*207.,fade(BONE_TIP,.48),1.3)
const BONE_TIP=Color("ffe2bf")
func reverse_piece(_v,x):
	var lo=clampf(-x,.0,1.)
	var hi=clampf(x,.0,1.)
	shim(111,222,797,450,Color("eddfc5"))
	for j in 4:
		ln(151.,292.+j*53.,854.,295.+j*53.,fade(TINT,.16),1.4)
	plane_mark(355.,386.,.016)
	for i in range(19):
		var r=[.0,.0,.5,.33,.16][(i*7)%5]
		var dy=13.+r*32.
		var xx=i*15.-161.
		ln(xx,.0,xx+1.,dy,fade(INK2,.22+lo*.69),3.3 if i%4!=1 else 1.4)
		ln(xx+2.,.0,xx+3.,dy,fade(SNOW,.29+lo*.64),1.6)
	txt("洗印联    ·    北辰旧航段",-163.,-27.,21,fade(SEA,.32+lo*.68),"bold")
	ln(-177.,59.,340.,66.,fade(INK2,.34+lo*.55),1.85)
	ln(-177.,60.6,340.,67.6,fade(SNOW,.48+lo*.45),1.7)
	restore()
	plane_mark(599.,419.,-.094)
	txt("临河井口",-97.,48.,40,fade(Color("5e3741"),.38+hi*.58),"serif")
	ln(-98.,63.,63.,61.,fade(VERMILION,.3+hi*.4),1.87)
	txt("年      月",-25.,112.,22,fade(INK2,.29+hi*.36),"serif")
	restore()
	if x<.0:gradient(112,231,495,310,fade(SUN,.21*lo),fade(SUN,.0),true)
	else:gradient(451,228,448,310,fade(SNOW,.0),fade(SNOW,.29*hi),true)
func plane_mark(x,y,a):g.draw_set_transform(Vector2(x,y),a)
func slider(v):
	var x=tween_to("lens",v.lens)
	if pressed in KD or pressed=="slider":x=clampf((from.x+dragged.x-507.)/301.,-1.,1.)
	edge(156.,571.,701.,65.,9.,NAVY,BRONZE)
	ln(200.,604.,814.,604.,fade(SNOW,.51),2.)
	for i in 41:
		var u=207.+i*15.
		ln(u,588.,u,594. if i%5 else 599.,fade(BONE_TIP,.57),1.5)
	area("slider",Vector2(508.,604.),688.,66.)
	for j in 2:
		var xx=STOPS[j].x
		var got=(v.seen_back&(1<<j))!=0
		area(KD[j],Vector2(xx,605),89.,59.)
		dia(xx,605.,9.,MINT if got else LIT if clicked(KD[j]) else SUN)
	place(Vector2(507.+x*301.,605.),.0)
	edge(-34,-24,68,47,10,BRONZE,BONE_TIP)
	for j in range(-2,3):ln(j*8.,-14.,j*8.,13.,EDGE,2.4)
	restore()
	center("侧光   /   相纸号",1110,271,371,24,WARM,"heading")
	if (v.seen_back&1)!=0:
		txt("原袋登记",1128,339,19,MINT,"bold")
		para("洗印处在北辰旧航段，编号能独立核回。",1128,378,321,21,31,PALE,"ui",3)
	else:center("往左移    /    核相纸号",1100,385,386,20,PALE)
	if (v.seen_back&2)!=0:
		txt("后写的墨迹",1128,488,19,MINT,"bold")
		para("“临河井口”越过旧印。地名添在后面，日期残缺。",1128,528,326,21,31,PALE,"ui",3)
	else:center("往右移    /    看笔迹",1100,538,385,20,PALE)
func front(_v):
	draw_tex("wellman20",FACE.position.x,FACE.position.y,FACE.size.x,FACE.size.y)
func turn(v):
	var flip=old.has("side") and old.side!=v.side and change<1. and g.cfg.motion
	var k=cos(PI*change) if flip else -1.
	var visible_side=v.side if k<0. else not v.side
	var u=maxf(.01,absf(k))
	g.draw_set_transform(Vector2(510.*(1.-u),.0),.0,Vector2(u,1.))
	rect(105,215,809,464,PARCH)
	if visible_side:
		var x=tween_to("lens",v.lens)
		if pressed in KD or pressed=="slider":x=clampf((from.x+dragged.x-507.)/301.,-1.,1.)
		if flip:
			for i in 6:ln(127.,302.+i*37.,864.,302.+i*37.,fade(INK2,.34),1.66)
		else:reverse_piece(v,x)
	else:front(v)
	restore()
func outline_port(p,r,c):
	circle(p.x,p.y,r,c,2.)
	circle(p.x,p.y,r*.84,fade(c,.84),1.5)
	var q=p+Vector2(.68,.74)*r
	ln(q.x,q.y,q.x+r*.57,q.y+r*.63,c,3.6)
	for i in 4:
		var a=PI*.5*i+.2
		var m=p+Vector2.from_angle(a)*r*.37
		g.draw_arc(m,r*.45,a+1.51,a+3.2,21,c,2.,true)
func manifest(v):
	if v.compare:
		center("实收联    /    侧口",1102,263,380,24,WARM,"heading")
		image_part("wellprint20",Rect2(1459,239,334,222),Rect2(1175,278,242,161))
		para("北辰厂造    /    安置处签收",1132,467,342,18,28,MINT,"bold",2)
		over_text("rename","给工务照补上祖父的名字",1117,524,354,false,not v.bound)
		over_text("separate","只核实货物，保留人名空栏",1117,581,354,v.bound,not v.bound)
		over_text("migrate","确认祖父已抵达另一颗星",1117,637,354,false,not v.bound)
		outline_port(to_screen(POS[2]),60.,LIT)
		return
	ticket(1110,247,372,373,"转运签    /    侧口",NAVY)
	var panel=Rect2(1131,309,331,218)
	image_part("wellprint20",Rect2(1459,236,334,220),panel)
	center("北辰工厂   ›   安置地",1101,567,388,21,SEA,"bold")
	center("按住轮廓拖到照片上",1101,655,388,19,SNOW)
	var p=Vector2(1296.,423.)
	area("template",p,306.,177.)
	var pos=p+delta("template")
	if pressed=="template" and dragged.length()>9.:tie(p,pos,WARM,31.)
	outline_port(pos,62.,WARM if pressed!="template" else LIT)
func letter():
	shim(1118.,240.,357.,314.,PARCH)
	ln(1298,250,1295,542,fade(EDGE,.17),2.)
	ln(1127,400,1468,398,fade(EDGE,.25),1.6)
	ln(1127,402,1468,400,fade(SNOW,.71),1.6)
	center("寄回家的纸条    ·    摘记",1122,285,345,20,SEA,"bold")
	for i in 3:
		var y=340.+66.*i
		txt(["自称   北仓工务","差事   人工修井","近况   轮班，学诗"][i],1157.,y,23,NAVY,"serif")
		ln(1141,y+16.,1442.,y+14.,fade(EDGE,.36),1.36)
func draw_state(v):
	env("wellreader20",.08)
	turn(v)
	route_tag("flipwell","翻回正面" if v.side else "看照片背面",Vector2(506.,727.),215.,not v.bound)
	if v.side:
		slider(v)
		return
	if not v.bound:opening(v)
	if v.crate:
		manifest(v)
		if not v.bound:route_tag("wellletter","回看家信",Vector2(1302,724),192.)
	elif v.detail==3:
		letter()
		route_tag("wellcrate","取转运签",Vector2(1296.,617.),221.)
	else:
		center("照读框    /    正面",1106,273,377,25,WARM,"heading")
		image_part("wellman20",lens_frame(locator(v)),Rect2(1126,322,334,209))
		corner(1126,322,334,209,SNOW,17.,1.6)
		for i in 3:
			var c=MINT if v.found&(1<<i) else PALE
			optic_mark(Vector2(1147.+i*116.,570.),9.,c,c==MINT)
			txt(["人","木鞋" if legacy else "护膝","侧口"][i],1167.+i*116.,577.,17,c)
		if v.found==7 and v.seen_back==3:
			route_tag("wellletter","抽出家信",Vector2(1296.,629.),186.)
			if v.read:route_tag("wellcrate","取转运签",Vector2(1302,724),192.)
		else:center("拖动取景框，或点照片上的小角标",1107,632,376,18,SNOW)
