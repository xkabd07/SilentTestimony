extends "res://world/binder.gd"
# Sealed drawer B-114. The transmitted image is an annotated forensic
# illustration. The actions find the features noted in the report, without
# diagnosing a person, identifying them, or deriving a time of death.
const R=preload("res://world/cold_record.gd")
const LAMP=Vector2(1308.,392.)
const PORT=Rect2(101.,232.,951.,441.)
const GUIDE=Rect2(177.,232.,787.,441.)
const CROP=[Rect2(156.,158.,788.,366.),Rect2(1083.,83.,302.,393.),Rect2(900.,471.,676.,313.)]
const ON=[PORT,Rect2(408.,234.,338.,439.),PORT]
const LAYERS=["受检者左上    /    磨牙","受检者左手    /    无名指","法医标注    /    低温接触"]
const INDEX=[["26    第一","27    第二","28    第三"],["近节","中节","末节"]]
const DESCRIPTION=[
	"将白圈移到银灰色的充填处，在侧镜看清边缘，再留下齿位。",
	"把照读缝对到旧伤的亮带。关节间隙和骨干上的骨痂要分开。",
	"拖动一处青色标注，连到另一处。也能按任一顺序点选两处。"]
const DULL=Color("8f9ac0")
const SHADOW=Color("061330")
const LASER=Color("e2fbfc")
const GUIDE_TONE=Color("91d5d8")
const JOINT=["左肘","右膝"]
const WIDTH=[106.,61.,73.]
var moving=false
var down_id=""
var local=Vector2.ZERO
var start=Vector2.ZERO
var shot=.0
var slide=.0
var last=-1
var last_cursor=-1
var lens_from=Vector2.ZERO
var lens_to=Vector2.ZERO
var eased=.0
var tray_last=-1
var joint_start=-1
var subject=-1
var quiet=.0
var rerun=false
var latch=.0
var deck_open=.0
func reset(b):
	moving=false
	down_id=""
	slide=.0
	shot=.0
	last=-1
	last_cursor=-1
	lens_from=Vector2.ZERO
	lens_to=Vector2.ZERO
	eased=.0
	tray_last=-1
	joint_start=-1
	subject=-1
	quiet=.0
	rerun=false
	latch=.0
	deck_open=.0
func step(dt,b):
	shot=maxf(.0,shot-dt)
	latch=maxf(.0,latch-dt)
	slide=maxf(.0,slide-dt*(1. if g.cfg.motion else 50.))
	eased=maxf(.0,eased-dt*(1. if g.cfg.motion and not moving else 50.))
	quiet+=dt
	deck_open=move_toward(deck_open,1.,dt*(2.76 if g.cfg.motion else 90.))
	if down_id!="" and g.down!=down_id:
		down_id=""
		moving=false
		joint_start=-1
func stable():
	return deck_open>=.999 and slide<.001
func hint(b,deep):
	var c=b.cold
	if b.tapped.size()==3:return "位置已经记下。收录这页后，凭齿位查原始签收。"
	if c.zone<0:
		return "三枚牙、单根手指和两处关节分三次查。点下原图中的部位即可抽出分片。" if deep else "封存图按受检者自己的左右标记。先查其中一个部位。"
	if not deep:return DESCRIPTION[c.zone]
	return ["三枚牙按 26、27、28 排列。看灰色填料落在哪一枚的中心。","从手掌到指尖依次是近节、中节和末节。把缝移到指骨上斜着的一道白线。","分别点左肘后面和右膝前面的青色标记。这里只合记两处低温接触。"][c.zone]
func change(b,zone):
	if zone in b.tapped:
		last=zone
		shot=4.2
		g.sound.fx("focus",.51)
		return
	var c=b.cold
	tray_last=c.zone
	c.zone=zone
	c.pair=[]
	c.slot=0
	lens_from=Vector2.ZERO
	lens_to=Vector2.ZERO
	eased=.0
	shot=.0
	slide=.39 if g.cfg.motion else .0
	quiet=.0
	moving=false
	down_id=""
	joint_start=-1
	subject=-1
	b.note=""
	b.wrong=.0
	g.reset_focus()
	g.sound.fx("slide22",.58,1.01 if zone>=0 else .88)
	g.checkpoint()
func choose(b,slot):
	var c=b.cold
	if c.zone not in [0,1] or slot==c.slot:return
	lens_from=where(c)
	c.slot=slot
	lens_to=R.AXES[c.zone][slot]
	eased=.145 if not moving and g.cfg.motion else .0
	if latch<=.0:
		g.sound.fx("tick",.49,.91+.06*slot)
		latch=.11
	b.note=""
	b.wrong=.0
	quiet=.0
func attach(b,i):
	var c=b.cold
	if c.zone!=2 or i not in [0,1]:return
	if i not in c.pair:
		c.pair.append(i)
		g.sound.fx("chalk022" if c.pair.size()==1 else "chalk122",.61)
	else:
		c.pair.erase(i)
		g.sound.fx("paper",.48)
	quiet=.0
	subject=i
	b.note=""
	b.wrong=.0
func take(b):
	var c=b.cold
	var i=c.zone
	if i<0 or i in b.tapped:return
	if i==2 and c.pair.size()!=2:
		g.bench.wrong("两处关节各有一块青色记录。只记一处，另一处的位置就丢了。")
		return
	if i<2 and c.slot!=1:
		var response=[
			["26 的沟里没有银色边缘。看靠后那一颗。","28 的牙尖完整，再往前找一颗。"],
			["近节在掌侧。这一截边缘平滑，亮带还在上面。","末节在指尖。白线在下一个关节的另一边。"]]
		g.bench.wrong(response[i][0 if c.slot==0 else 1])
		return
	var row=[i,c.slot,i] if i<2 else [2,c.pair[0],c.pair[1]]
	if not R.record(b,row):return
	tray_last=i
	c.zone=-1
	c.slot=0
	c.pair=[]
	last=i
	shot=5.4
	slide=.39 if g.cfg.motion else .0
	quiet=.0
	g.sound.fx("packet22",.69)
	g.reset_focus()
	g.checkpoint()
func go_back(b):
	if b.cold.zone<0:return false
	change(b,-1)
	return true
static func mapped(pt,z):
	if z==-1:return GUIDE.position+pt/R.SIZE*GUIDE.size
	return ON[z].position+(pt-CROP[z].position)/CROP[z].size*ON[z].size
static func flag_at(i):
	return mapped(R.ANCHORS[2+i],2)
static func nearest_joint(where_):
	for i in 2:
		if where_.distance_to(flag_at(i))<=72.:return i
	return -1
func where(c):
	if c.zone==2:
		var i=subject if subject>=0 else (c.pair.back() if not c.pair.is_empty() else 0)
		return R.ANCHORS[2+i]
	if c.zone<0:return R.ANCHORS[0]
	if eased>.0:return lens_to.lerp(lens_from,smoothstep(.0,.145,eased))
	return R.AXES[c.zone][c.slot]
func set_by(b,p):
	var c=b.cold
	if c.zone not in [0,1]:return
	var d=1.0e10
	var n=0
	for i in 3:
		var spot=mapped(R.AXES[c.zone][i],c.zone)
		var dist=absf(spot.x-p.x) if c.zone==0 else absf(spot.y-p.y)
		if dist<d:
			d=dist
			n=i
	choose(b,n)
func press(id,p,b):
	down_id=id if id in ["bx:rail","bx:field"] or id.begins_with("bx:slot:") or id.begins_with("bx:joint:") else ""
	start=p
	moving=false
	joint_start=nearest_joint(p) if b.cold.zone==2 else -1
func motion(id,p,b):
	if down_id=="" or down_id!=id:return
	if not moving and p.distance_to(start)<4.:return
	moving=true
	local=p.clamp(PORT.position+Vector2.ONE*9.,PORT.end-Vector2.ONE*9.)
	var c=b.cold
	if c.zone==2:
		var i=nearest_joint(p)
		if i!=-1:subject=i
	elif id=="bx:rail":
		choose(b,clampi(roundi((p.x-468.)/256.),0,2))
	else:set_by(b,p)
func release(id,p,b):
	if down_id=="" or down_id!=id:return false
	motion(id,p,b)
	down_id=""
	if not moving:return false
	moving=false
	if b.cold.zone==2:
		var to=nearest_joint(p)
		if joint_start<0:
			b.note="从肘或膝的青色标注开始。"
		elif to==joint_start or to==-1:
			b.note="细线要收在另一处青色标注上。"
		else:
			b.cold.pair=[joint_start,to]
			subject=to
			b.note=""
			g.sound.fx("chalk122",.67)
		joint_start=-1
	g.checkpoint()
	return true
func click(id,p,b):
	var c=b.cold
	var op=id.get_slice(":",1)
	var a=id.get_slice(":",2).to_int()
	match op:
		"part":
			if c.zone==-1 and a in [0,1,2,3]:change(b,mini(2,a))
			return
		"field":
			if c.zone==2:b.note="找关节边沿两团浅青色的记录。"
			else:set_by(b,p)
		"slot":choose(b,a)
		"rail":choose(b,clampi(roundi((p.x-468.)/256.),0,2))
		"joint":attach(b,a)
		"view":change(b,-1);return
		"take":take(b);return
		"undo":
			if c.zone==2:
				c.pair.clear()
				g.sound.fx("paper",.55)
		_:return
	g.checkpoint()
func key(code,b):
	if not stable() and code in [KEY_F,KEY_LEFT,KEY_RIGHT,KEY_Q,KEY_E,KEY_PAGEUP,KEY_PAGEDOWN]:
		return true
	var c=b.cold
	if c.zone<0:return false
	if code==KEY_F:
		take(b)
		return true
	if c.zone<2 and code in [KEY_LEFT,KEY_RIGHT,KEY_Q,KEY_E,KEY_PAGEUP,KEY_PAGEDOWN]:
		choose(b,clampi(c.slot+(1 if code in [KEY_RIGHT,KEY_E,KEY_PAGEDOWN] else -1),0,2))
		g.checkpoint()
		return true
	return false

# Near-view: each open plate uses the same UVs as the envelope view, cuts,
# marker, fixed lens and stored image. Plates slide UNDER the retaining clips.
func mount(z,drop=.0):
	var texture=g.tex("bodycg")
	if not texture:return
	var dst=GUIDE if z<0 else ON[z]
	var sample=Rect2(Vector2.ZERO,R.SIZE) if z<0 else CROP[z]
	var shift=drop*PORT.size.y
	var show=Rect2(dst.position+Vector2(.0,shift),dst.size).intersection(PORT)
	if show.size.y<2.:return
	var t=(show.position-dst.position-Vector2(.0,shift))/dst.size
	var src=Rect2(sample.position+t*sample.size,sample.size*show.size/dst.size)
	var pts=cut(show.position.x,show.position.y,show.size.x,show.size.y,minf(31.,show.size.y*.41))
	var uv=PackedVector2Array()
	for pt in pts:
		uv.append((src.position+(pt-show.position)/show.size*src.size)/R.SIZE)
	g.draw_polygon(PackedVector2Array(pts),PackedColorArray([Color.WHITE]),uv,texture)
	outline(pts,fade(GUIDE_TONE,.41),1.5)
	if z<0 and is_zero_approx(drop):
		var p=mapped(Vector2(528,763),-1)
		center("B - 114",p.x-74.,p.y+7.,148.,20,INK2,"mono")
func prism(eyepoint,zone,ready=false):
	var width=WIDTH[maxi(0,zone)]
	var pos=eyepoint
	var art="bodycg"
	if zone==0 and pos.distance_to(R.AXES[0][1])<1.5:
		# The separate macro view is the sealed closeup later seen on the
		# medical tray. The central wear line must match the 27 record.
		width=364.
		pos=Vector2(837.,391.)
		art="crown"
	var rim=MINT if ready else LASER
	g.bench.cradle.crop(LAMP,137.,pos,width,art)
	circle(LAMP.x,LAMP.y,137.,fade(SHADOW,.93),4.8)
	g.draw_arc(LAMP,130.,5.07,5.94,31,fade(PULP,.56),2.3,true)
	for j in 4:
		var a=j*PI*.5
		var axis=Vector2.from_angle(a)
		g.draw_line(LAMP+axis*115.,LAMP+axis*135.,SHADOW,4.6,true)
		g.draw_line(LAMP+axis*115.,LAMP+axis*135.,rim,2.4,true)
	if ready:
		g.draw_arc(LAMP,152.,1.07,2.06,27,rim,4.5,true)
		g.draw_arc(LAMP,152.,4.21,5.2,27,rim,4.5,true)
func caption(name,desc,extra="",col=PAPER):
	fit(name,1128.,636.,378.,24,col,"heading")
	para(desc,1129.,672.,358.,18,28,PALE,"ui",2)
	if extra!="":fit(extra,389.,785.,850.,20,SUN,"bold")
func locator(p,w,chosen,tint_):
	var c=MINT if chosen else tint_
	for i in range(4):
		var a=PI*.5*i
		g.draw_arc(p,w,a+.24,a+1.33,21,fade(SHADOW,.73),5.6,true)
		g.draw_arc(p,w,a+.24,a+1.33,21,c,2.2,true)
		var d=Vector2.from_angle(a)
		g.draw_line(p+d*(w-11.),p+d*(w+11.),fade(SHADOW,.8),4.2,true)
		g.draw_line(p+d*(w-11.),p+d*(w+11.),c,1.8,true)
func top(b,slot):
	var desk=Rect2(164.,103.,517.,71.)
	edge(137.,117.,565.,49.,11.,fade(SHADOW,.88))
	edge(1249.,117.,205.,49.,12.,fade(SHADOW,.88))
	fit("B - 114   /   "+("法医封存图" if slot<0 else LAYERS[slot]),desk.position.x,151.,desk.size.x,26,LASER,"heading")
	if slot>=0:tag("bx:view","合回总片   ‹",766.,115.,222.,53.,false,20)
	center("核对    %d / 3"%b.tapped.size(),1252.,150.,197.,20,LIT,"bold")
func overview(b):
	var choice=-1
	var detail=0
	for n in 4:
		var p=mapped(R.ANCHORS[n],-1)
		var key=mini(2,n)
		var d=[Vector2(168.,96.),Vector2(54.,78.),Vector2(85.,69.),Vector2(66.,65.)][n]
		var hot=hit("bx:part:"+str(n),p.x-d.x,p.y-d.y,d.x*2.,d.y*2.)
		var taken=key in b.tapped
		if hot:
			choice=key
			detail=n
		if taken or hot or (quiet>=3. and g.cfg.help) or g.hint_depth>0:
			var dst=p+[Vector2(-157.,-56.),Vector2(99.,-34.),Vector2(-101.,-29.),Vector2(66.,31.)][n]
			var col=MINT if taken else SUN
			g.draw_line(p.lerp(dst,.28),dst,fade(SHADOW,.9),4.,true)
			g.draw_line(p.lerp(dst,.28),dst,col,1.6,true)
			optic_mark(dst,10.,col,taken)
			if hot:locator(p,33.,taken,col)
	if shot>.0 and last!=-1 and choice<0:
		choice=last
		detail=last
	if choice==-1:
		# The sealed optical head is blank until the player looks at a plate.
		var iris=LAMP
		circle(iris.x,iris.y,109.,fade(DULL,.41),1.5)
		for j in 6:
			var u=TAU*j/6.
			var loc=iris+Vector2.from_angle(u)*122.
			g.draw_line(loc,loc-Vector2.from_angle(u)*12.,DULL,2.,true)
		emblem(iris.x,iris.y-31.,24.,BRONZE)
		center("B - 114",iris.x-116.,iris.y+23.,232.,25,PAPER,"mono")
		ln(iris.x-68.,iris.y+46.,iris.x+68.,iris.y+46.,DULL,1.3)
	else:prism(R.ANCHORS[detail],choice,choice in b.tapped)
	var all_=b.tapped.size()==3
	var title_="齿列、指骨、关节" if b.tapped.is_empty() else "三处观察已收齐" if all_ else "原图还在冷柜上"
	var line="逐一抽出分片，核对法医记录的部位。左右均从受检者看。"
	if choice in b.tapped:
		var one=g.bench.specimens.FINDING[choice]
		title_=one[0]+"   /   已核"
		line=["边缘清楚。修复时间仅可粗估，还要查接收凭证。","骨痂在中节。旧伤相似仍不足以确认身份。","标记在左肘和右膝。接触过冷面，死因待核。"][choice]
	var extra="点图中的牙、手指或关节，抽出各自的分片。"
	if all_:extra="位置与形态已核。冷痕还不能说明死因，修复日期另查凭据。"
	elif not b.tapped.is_empty():
		var todo=[]
		for n in 3:
			if n not in b.tapped:todo.append(R.SURVEY[n])
		extra="还要核对    /    "+"    ·    ".join(todo)
	caption(title_,line,extra,MINT if choice in b.tapped else PAPER)
func lower_scale(c):
	hit("bx:rail",407.,750.,647.,58.)
	var y=778.
	ln(467.,y,980.,y,fade(PALE,.73),2.)
	for i in 3:
		var p=Vector2(468.+i*256.,y)
		var selected=i==c.slot
		var hot=hit("bx:slot:"+str(i),p.x-55.,p.y-25.,110.,50.)
		if selected:
			edge(p.x-54.,p.y-26.,108.,52.,13.,BRONZE,SHADOW)
			edge(p.x-50.,p.y-23.,100.,39.,11.,PULP)
			for r in [-1,1]:
				ln(p.x+34*r,p.y-12.,p.x+34*r,p.y+9.,BRONZE,3.)
				ln(p.x+40*r,p.y-12.,p.x+40*r,p.y+9.,BRONZE,3.)
			center(str(26+i) if c.zone==0 else INDEX[1][i],p.x-31.,y+6.,62.,20,NIB,"bold")
		else:
			edge(p.x-41.,p.y-19.,82.,38.,10.,SHADOW,BRONZE if hot else DULL)
			center(str(26+i) if c.zone==0 else INDEX[1][i],p.x-36.,y+7.,72.,18,SUN if hot else PALE,"bold")
	fit("移位  ‹  ›",1103.,785.,156.,18,PULP,"bold")
func line_focus(b):
	var c=b.cold
	var z=c.zone
	var aim=where(c)
	var frame_=mapped(aim,z)
	var good=c.slot==1 and eased<=.01
	if z==0:
		for i in 3:
			var p=mapped(R.AXES[0][i],0)
			var hot=hit("bx:slot:"+str(i),p.x-94.,p.y-96.,188.,192.)
			var col=SUN if c.slot==i else PAPER if hot else PALE
			edge(p.x-46.,605.,92.,45.,12.,fade(SHADOW,.93),col if c.slot==i else Color.TRANSPARENT)
			center(str(26+i),p.x-43.,636.,86.,22,col,"mono")
			ln(p.x,599.,p.x,571.,fade(SHADOW,.86),4.5)
			ln(p.x,599.,p.x,571.,col,1.6)
		locator(frame_,89.,false,SUN)
		if good:
			g.draw_arc(frame_,84.,-.64,.7,29,fade(SNOW,.84),2.2,true)
		edge(139.,263.,185.,45.,9.,fade(SHADOW,.89))
		center("前牙侧   ‹",142.,293.,179.,18,PALE,"bold")
	else:
		for i in 3:
			var p=mapped(R.AXES[1][i],1)
			var hot=hit("bx:slot:"+str(i),p.x-109.,p.y-53.,305.,106.)
			var sel=i==c.slot
			var col=SUN if sel or hot else PALE
			ln(669.,p.y,793.,p.y,col,1.6)
			disc(791.,p.y,4.,col)
			txt(INDEX[1][i],813.,p.y+8.,23,col,"heading")
		for sign_ in [-1.,1.]:
			var y=frame_.y+sign_*33.
			ln(368.,y,729.,y,fade(SHADOW,.95),5.9)
			ln(368.,y,729.,y,SUN,1.9)
		ln(354.,frame_.y-33.,354.,frame_.y+33.,SUN,3.)
		edge(251.,frame_.y-24.,113.,48.,10.,BRONZE,SHADOW)
		for j in 5:ln(280.+j*11.,frame_.y-13.,280.+j*11.,frame_.y+13.,UMBER,4.2)
		txt("指尖",217.,308.,19,PALE,"bold")
		txt("掌侧",217.,607.,19,PALE,"bold")
	prism(aim,z)
	lower_scale(c)
	var headline=("牙位   /   " if z==0 else "指骨   /   ")+INDEX[z][c.slot]
	var message=DESCRIPTION[z]
	if good:message="银灰边缘仍清晰。磨耗只能粗估时间，另找签收记录。" if z==0 else "斜向的亮带在骨干上，关节在两头。旧伤位置可以核对。"
	caption(headline,message)
func pair_path(a,d,bright):
	var col=MINT if bright else BRIGHT_WHITE
	var pts=PackedVector2Array()
	for j in range(32):
		var t=j/31.
		pts.append(a.lerp(d,t)+Vector2(.0,-54.*sin(PI*t)))
	path(pts,fade(SHADOW,.75),6.1)
	path(pts,col,2.)
const BRIGHT_WHITE=Color("fbe4ac")
func joints(b):
	var c=b.cold
	var both=c.pair.size()==2
	var peek=where(c)
	if both:pair_path(flag_at(c.pair[0]),flag_at(c.pair[1]),true)
	elif moving and joint_start!=-1:pair_path(flag_at(joint_start),local,false)
	for i in 2:
		var p=flag_at(i)
		var chosen=i in c.pair
		var hot=hit("bx:joint:"+str(i),p.x-67.,p.y-66.,134.,132.)
		var target=[Vector2(318.,478.),Vector2(859.,519.)][i]
		if hot:peek=R.ANCHORS[2+i]
		if chosen or hot or g.hint_depth>0 or (g.cfg.help and quiet>5.):
			locator(p,48.,chosen,SUN)
		var pale=MINT if chosen else PULP
		g.draw_line(p.lerp(target,.32),target,SHADOW,4.,true)
		g.draw_line(p.lerp(target,.32),target,pale,1.8,true)
		edge(target.x-57.,target.y-24.,114.,48.,9.,fade(SHADOW,.94),pale)
		center(JOINT[i],target.x-53.,target.y+8.,106.,22,pale,"heading")
	prism(peek,2,both)
	caption("接触处     /    %d  ·  2"%c.pair.size(),"两处都接触过低温表面。两团标注不能告诉你是否同时接触。" if both else DESCRIPTION[2])
	fit("沿青色标记连起两处接触面。",399.,785.,616.,20,PULP,"bold")
	tag("bx:undo","重连",1091.,756.,138.,47.,false,18)
func draw(b):
	var c=b.cold
	var z=c.zone
	photo("lightdock22",Rect2(.0,.0,W,H))
	gradient(.0,.0,W,217.,SHADOW,fade(SHADOW,.0))
	gradient(.0,793.,W,107.,fade(SHADOW,.0),SHADOW)
	top(b,z)
	if not stable():
		if slide>.0:
			var u=1.-smoothstep(.0,.39,slide)
			mount(tray_last,-u)
			mount(z,1.-u)
		else:mount(z,1.-smoothstep(.0,1.,deck_open))
		return
	mount(z)
	if z<0:overview(b)
	else:
		hit("bx:field",PORT.position.x,PORT.position.y,PORT.size.x,PORT.size.y)
		if z==2:joints(b)
		else:line_focus(b)
		var prompt=("合记两处" if z==2 else "记下部位")+("   X" if g.pad_active else "   F")
		pill("bx:take",prompt,1332.,747.,209.,53.,true,true,20)
	if b.note=="":
		var help_="查验用的是封存图。原件留在第三殡仪馆。"
		if z>=0:help_="点选或拖动圈内的标记。按 Esc 合回总片。" if z==2 else "点图中部位，或移动下方铜扣。按 Esc 合回总片。"
		if g.pad_active:
			help_="十字键上下选分片，按 A 抽出。原件留在第三殡仪馆。"
			if z>=0:help_="上下选关节，按 A 标记。X 合记，B 合回总片。" if z==2 else "十字键左右移铜扣，X 记下部位，B 合回总片。"
		elif g.keyboard:
			help_="Tab 选分片，回车抽出。原件留在第三殡仪馆。"
			if z>=0:help_="Tab 选关节，回车标记。F 合记，Esc 合回总片。" if z==2 else "←  → 移铜扣，F 记下部位，Esc 合回总片。"
		fit(help_,247.,843.,924.,19,PALE)
