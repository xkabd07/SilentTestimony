extends "res://world/binder.gd"
# The dry travel key is isolated from both the zero adjustment and the
# friction stop. This rehearsal never writes to the joint measurements.
const FLAG="001.return_spring"
const SPRING=Rect2(1052,157,531,440)
const KEY=Rect2(1615,116,523,511)
const BED=Rect2(12,193,1014,381)
const PROFILES=[Rect2(77,260,539,191),Rect2(761,222,652,268),Rect2(49,222,639,275),Rect2(1450,213,720,336)]
const CAPTIONS=["翻过梭腹","辨认收针口","松开检视盖","试一下空行程","哪一处留下了旧数？","停在原先那一格"]
const TIPS=[
	"捏住右侧梭尖，向上翻。留意红色菱记和两边的铰点。也可以轻点梭尖。",
	"左右各一片陶足，合拢时贴进腹槽。针比两片足更怕碰。找到针收回去的小孔。",
	"旧挡在背后。贴着铜簧的凹面向下推，透过检视口看两道指示。不要拨动旧挡。",
	"向下拉试压片，再松手。看白线经过铜簧的位置，松手后分别停在哪儿。只试空行程。",
	"对照上月那一页，点出手松开后还留在 1.5 毫米的部件。想看清可以再试压。",
	"触针带动的白线已经退回。铜簧独自扣着上次的位置。校零前先把这两件事分清。"]
const MID=Vector2(552.,442.)
const LIVE=Vector2(336.,453.)
const OLD=Vector2(558.,453.)
const PRESS=Vector2(886.,473.)
const BRIGHT=Color("9cf1ec")
var held=""
var from=Vector2.ZERO
var traveled=.0
var fraction=.0
var idle=.0
var fall=.0
var rebound=.0
var spring_at=.0
var backlash=.0
var animate=.0
var anchor=.0
var message=""
var hint_time=.0

func active():
	return g.s.get("bag",{}).has("shuttle")

func current():
	return int(g.s.bag.shuttle)

func valid(s):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if not b.has("shuttle"):return true
	if s.chapter!="001" or s.mode!="bench" or b.get("tool","")!="gauge" or b.get("step",-1)!=0:return false
	if not b.shuttle is int or b.shuttle<0 or b.shuttle>5 or b.get("stowing",false) or b.get("lifting",false):return false
	if b.shuttle==5 and not s.flags.get(FLAG,false):return false
	return b.get("reads",[])==[] and typeof(b.get("old")) in [TYPE_INT,TYPE_FLOAT] and is_equal_approx(float(b.old),1.5) and b.get("n",-1)==4

func reset():
	held=""
	idle=.0
	fraction=.0
	traveled=.0
	rebound=.0
	fall=.0
	animate=.0
	backlash=.0
	message=""
	hint_time=.0

func busy():
	return (animate>.0 or rebound>.0) and g.cfg.motion

func fail(msg):
	message=msg
	hint_time=4.4
	g.sound.fx("tick",.46,.68)

func advance(k,start_at=.0):
	reset()
	g.s.bag.shuttle=k
	animate=.56 if g.cfg.motion and k in [1,2,3] and start_at<.99 else .0
	anchor=start_at
	if k==5:
		g.s.flags[FLAG]=true
		g.files.earn("leaves")
		g.files.mark_cg("restlens")
		g.sound.fx("pocketseam",.59)
		g.fade_cut(.42)
	else:
		g.sound.fx(["paper","sightplate","tick","feeclip","rackfit"][k],.58,1. if k!=2 else 1.36)
	g.reset_focus()
	g.checkpoint()

func close():
	if not active():return false
	g.s.bag.erase("shuttle")
	reset()
	g.reset_focus()
	g.sound.fx("paper",.47,.84)
	g.checkpoint()
	return true

func click(id):
	if id=="sh:view" and not active() and g.s.bag.step==0:advance(0);return
	if not active():return
	if id=="sh:leave":close();return
	if busy():return
	var k=current()
	if k==0 and id=="sh:turn":advance(1)
	elif k==1:
		if id=="sh:probe":advance(2)
		elif id.begins_with("sh:toe"):fail("这是弯回来的陶足。找两只足之间留下的圆口。")
	elif k==2 and id=="sh:cut":advance(3)
	elif k in [3,4]:
		if id=="sh:travel":bounce(1.,true)
		elif k==4 and id=="sh:stop":advance(5)
		elif id=="sh:live":fail("白线跟着测针走。松手，它就退回行程起点。")
		elif id=="sh:stop":fail("先试一次空行程，观察白线和铜片。")
	elif k==5 and id=="sh:deploy":
		close()
		g.gauge.click("g_down_label",Vector2.ZERO)

func begin(id,p):
	if not active() or busy():return
	if id not in ["sh:turn","sh:cut","sh:travel"]:return
	held=id
	from=p
	fraction=.0
	traveled=.0
	hint_time=.0

func move(id,p):
	if id!=held or held=="":return
	var diff=p-from
	traveled=maxf(traveled,diff.length())
	var old=fraction
	fraction=clampf(-diff.y/174. if held=="sh:turn" else diff.y/(122. if held=="sh:cut" else 139.),.0,1.)
	if held=="sh:travel":
		fall=fraction
		if (old-.58)*(fraction-.58)<0.:g.sound.fx("tick",.54,1.4)
	elif floori(old*5.)!=floori(fraction*5.):g.sound.fx("tick",.21,1.+.21*fraction)

func release(id,p):
	if held=="" or id!=held:return false
	move(id,p)
	held=""
	var k=fraction
	fraction=.0
	if traveled<9.:click(id);return true
	if id=="sh:travel":
		bounce(k,false)
		if k<.86:fail("还没走到止口。顺着蓝片向下压，看到白线越过铜簧再松开。")
	elif k<.81:fail("还差一点。"+("向上翻过长边。" if id=="sh:turn" else "顺着凹面下推。"))
	elif id=="sh:turn":advance(1,k)
	else:advance(3,k)
	return true

func bounce(k,auto):
	var passed=k>=.86
	if passed and current()==3:advance(4)
	spring_at=k
	fall=k
	backlash=.44 if auto else .0
	rebound=.73+backlash if g.cfg.motion else .0
	if not g.cfg.motion:fall=.0
	if passed:g.sound.fx("sightplate",.58,.86)
	g.reset_focus()

func step(dt):
	idle+=dt
	hint_time=maxf(.0,hint_time-dt)
	if held!="" and g.down=="":held="";fall=.0;fraction=.0
	if not g.cfg.motion:rebound=.0;animate=.0
	if animate>.0:animate=maxf(.0,animate-dt)
	if rebound>.0:
		var old=rebound
		rebound=maxf(.0,rebound-dt)
		# Damped normal return. A physical shoulder prevents negative travel.
		if rebound>.73:fall=spring_at*smoothstep(.0,backlash,backlash+.73-rebound)
		else:
			var t=.73-rebound
			fall=spring_at*maxf(.0,exp(-7.6*t)*(cos(9.2*t)+.826*sin(9.2*t)))
			if old>.49 and rebound<=.49:g.sound.fx("feeclip",.59,1.13)
			if rebound==.0:fall=.0
	elif held!="sh:travel":fall=.0

func handle(id,c,r,shade=BRIGHT):
	if busy():return
	var lit=hit("sh:"+id,c.x-r,c.y-r,2*r,2*r)
	if held!="":return
	var v=.5+.5*sin(idle*4.) if g.cfg.motion else .47
	var bright=Color.WHITE if lit else shade
	for i in 2:
		g.draw_arc(c,r*(.82+.09*v),-.72+PI*i,.72+PI*i,24,fade(BACK,.73),5.,true)
		g.draw_arc(c,r*(.82+.09*v),-.72+PI*i,.72+PI*i,24,bright,2.6,true)
	if g.cfg.help or lit:
		g.draw_dashed_line(c+Vector2(.0,-r*1.19),c+Vector2(.0,-r*.78),bright,1.6,4.)

func stand(p,w,part,origin=0.,lift=.0):
	var region=PROFILES[part]
	var size=region.size*(w/region.size.x)
	var c=p-Vector2(.0,lift)
	var area=Rect2(-size*.5,size)
	place(p+Vector2(5.,16.-lift*.2),origin)
	image_part("gauge" if part==0 else "shuttleback",region,area,Color(.01,.015,.045,.75))
	place(c,origin)
	image_part("gauge" if part==0 else "shuttleback",region,area)
	restore()

func step_sprite(k,amt):
	# Three distinct, on-model views. A curved bevel joins them when seen edge-on.
	if k==0:stand(MID,797.,0,0.,amt);return
	if k==1:
		stand(MID,797.,1,.0,amt)
		return
	stand(MID,783.,2,.0,amt)

var spindle
func edge_angle(t,a,b):
	if t<.055 or t>.945:
		step_sprite(a if t<.5 else b,49.*sin(t*PI))
		return
	if not spindle:spindle=preload("res://world/turning_shuttle.gd").new(g)
	spindle.display(MID-Vector2(0.,49.*sin(t*PI)),777.,(a+t)*PI*.5)

func annotation(pts,label,x,y,w=260.,tone=BRIGHT):
	path(pts,fade(BACK,.8),4.8)
	path(pts,tone,1.45)
	var p=pts[0]
	disc(p.x,p.y,5.,BACK)
	disc(p.x,p.y,3.,tone)
	center(label,x,y,w,21,tone,"bold")

func turn(k):
	var anim=1.-animate/.56
	var u=lerpf(anchor,1.,smoothstep(.0,1.,anim))
	if held=="sh:turn":edge_angle(fraction,0,1);return
	if k in [1,2] and animate>.0:edge_angle(u,k-1,k);return
	if k==2 and held=="sh:cut":
		cutaway(fraction)
		return
	step_sprite(k,.0)
	match k:
		0:
			annotation([Vector2(553.,376.),Vector2(482.,288.),Vector2(292.,288.)],"红菱朝上   /   正面",258.,272.,246.,SUN)
			path([Vector2(899.,380.),Vector2(899.,268.),Vector2(887.,284.)],BRIGHT,2.4)
			path([Vector2(899.,268.),Vector2(911.,284.)],BRIGHT,2.4)
			handle("turn",Vector2(899.,442.),57.)
		1:
			for sign_ in [-1.,1.]:
				var pin=MID+Vector2(230.*sign_,.0)
				handle("toe"+str(int(sign_)),pin,58.,BRIGHT)
			handle("probe",MID,42.)
			annotation([Vector2(254.,417.),Vector2(322.,313.),Vector2(460.,313.)],"折足槽",295.,294.,154.,SUN)
			annotation([Vector2(853.,472.),Vector2(766.,589.),Vector2(657.,589.)],"折足槽",652.,621.,146.,SUN)
		2:
			annotation([Vector2(552.,534.),Vector2(607.,613.),Vector2(816.,613.)],"红菱朝下   /   背面",605.,650.,243.,SUN)
			annotation([Vector2(462.,441.),Vector2(397.,309.),Vector2(257.,309.)],"弹片压口",255.,291.,152.)
			handle("cut",MID,62.)
			path([Vector2(552.,504.),Vector2(552.,577.),Vector2(540.,562.)],BRIGHT,2.2)
			path([Vector2(552.,577.),Vector2(564.,562.)],BRIGHT,2.2)

func part(src,pt,size):
	var sz=src.size*(size/src.size.x)
	image_part("shuttledetail",src,Rect2(pt-sz*.5+Vector2(3.,6.),sz),Color(.025,.016,.082,.57))
	image_part("shuttledetail",src,Rect2(pt-sz*.5,sz))

func cutaway(t):
	if t<.95:
		stand(MID+Vector2(0.,t*115.),783.,2)
		if t<.20:return
		var d=Vector2(548.,219.+t*151.)
		part(BED,d,815.*smoothstep(.1,.81,t))
		return
	var bar=Vector2(548.,450.)
	part(BED,bar,921.)
	var x=LIVE.x+384.*fall
	var press_loc=PRESS+Vector2(.0,139.*fall)
	var c=Color("80dce1")
	var moving=Vector2(x,464.)
	# The white pointer is below a second channel carrying the spring. Its
	# drawing overlaps the stop transiently, without moving the stop itself.
	for j in 25:
		var m=LIVE.x+18.5*j
		var h=9. if j%4==0 else 4.
		ln(m,479.,m,479.-h,fade(SNOW,.58),1.75)
	ln(OLD.x,417.,OLD.x,483.,SUN,2.2)
	dia(OLD.x,424.,4.5,SUN)
	ln(x,445.,x,485.,Color("0d2046"),10.)
	ln(x,445.,x,485.,SNOW,4.5)
	poly([moving+Vector2(-11.,25.),moving+Vector2(.0,11.),moving+Vector2(11.,25.)],SNOW)
	part(SPRING,OLD+Vector2(.0,-13.),91.)
	# The isolated push key acts on a cam. Its movement is reversible.
	var pivot=Vector2(851.,464.)
	path([pivot,press_loc],BACK,16.)
	path([pivot,press_loc],BRONZE,10.)
	peg(pivot.x,pivot.y,8.)
	part(KEY,press_loc,95.)
	if current()==3 or held=="sh:travel":
		path([Vector2(959.,478.),Vector2(959.,609.),Vector2(946.,595.)],c,2.6)
		path([Vector2(959.,609.),Vector2(973.,595.)],c,2.6)
		if held=="" and not busy():center("试压",886.,669.,142.,20,LIT,"bold")
	elif current()==4 and not busy():
		fit("再试",842.,589.,121.,19,BRIGHT,"bold")
	annotation([Vector2(x,484.),Vector2(x-49.,609.),Vector2(x-104.,609.)],"白线",x-152.,649.,146.,PAPER)
	annotation([Vector2(558.,400.),Vector2(618.,298.),Vector2(778.,298.)],"铜簧",562.,278.,314.,SUN)
	if current()!=4 or not busy():
		handle("travel",press_loc,60.)
		if current()==4:
			handle("live",moving,48.,PAPER)
			handle("stop",OLD+Vector2(.0,-8.),60.,SUN)

func invite():
	var done=g.s.flags.get(FLAG,false)
	var sign=g.gauge.signs
	var on=hit("sh:view",154.,198.,111.,81.)
	on=sign.action(1,"sh:view",done) or on
	sign.key(1,sign.FLIP,done,on)
	return on

func draw():
	var k=current()
	if k==5:
		var ratio=1.-smoothstep(.0,4.,idle) if g.cfg.motion else .0
		photo("restlens",Rect2(.0,.0,W,H),Color.WHITE,1.+ratio*.045,Vector2(.61,.40))
		gradient(0.,0.,W,132.,fade(BACK,.85),fade(BACK,.0))
		gradient(.0,614.,W,286.,fade(BACK,.0),fade(BACK,.96))
		txt("随身物   /   白序",103.,702.,19,MINT,"bold")
		txt(CAPTIONS[k],99.,759.,39,PAPER,"heading")
		fit(TIPS[k],102.,819.,1017.,22,CHALK_,"ui")
		pill("sh:leave","收回抽屉",1195.,677.,307.,61.,false,true,21)
		pill("sh:deploy","展开弧翼    ›",1195.,771.,307.,69.,true,true,23)
		return
	env("silkbed")
	gradient(1059.,80.,339.,700.,fade(BACK,.0),fade(BACK,.94),true)
	rect(1398.,80.,202.,700.,fade(BACK,.94))
	gradient(1080.,780.,520.,29.,fade(BACK,.95),fade(BACK,.0))
	txt("折叠比对尺     /     "+["正面","底面","背面","放大剖面","放大剖面"][k],93.,214.,22,CHALK_,"bold")
	right("0%d   /   05"%(k+1),799.,214.,206.,19,BRIGHT,"mono")
	if k<3:turn(k)
	else:cutaway(lerpf(anchor,1.,smoothstep(.0,.56,.56-animate)))
	if held=="" and hint_time>.0:
		fit(message,118.,721.,906.,21,SUN,"bold")
	else:
		var text_=["红菱在窗光一侧","两只陶足对折，触针收回","铜簧的压口藏在背面","仅作试压    /    不取接头上的数","只找松手后留在原处的部件"]
		center(text_[k],88.,728.,921.,21,PALE,"ui")
	var px=1152.
	fit("随身物    /     01",px,206.,348.,19,SUN,"bold")
	fit(CAPTIONS[k],px,272.,384.,31,PAPER,"heading")
	ln(px,302.,1506.,302.,fade(BRONZE,.66),1.75)
	para(TIPS[k],px,361.,368.,22,36,PAPER,"ui",5)
	if k>=3:
		txt("上月纸本",px,573.,20,PALE,"ui")
		txt("1.5",px,648.,57,SUN,"en")
		txt("mm",px+99.,648.,24,CHALK_,"mono")
	else:
		for i in 3:
			stand(Vector2(1209.+122.*i,606.),110.,i)
			if i==k:ln(1160.+122.*i,657.,1254.+122.*i,657.,BRIGHT,2.)
	pill("sh:leave","放回抽屉",1152.,710.,362.,60.,false,true,22)
	fit("点按可以代替拖动。离开检视不会改变旧挡。",92.,857.,901.,19,PAPER,"ui")
const CHALK_=Color("ffe2bb")

