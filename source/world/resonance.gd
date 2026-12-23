extends "res://ui/ink.gd"
# Three readings: impulse, side-light and support. On-screen instruments take
# input in their own coordinates, with a full discrete path for keys and controllers.
const PIVOT=Vector2(591.,402.)
const GOAL=.40
const TABLE=Vector2(761.,413.)
const LAMP=Vector2(239,195)
const BONE=Color("ffefca")
const WARM=Color("faad61")
const SHARP=Color("b0eff6")
const PINK=Color("f49884")
const SHADE=Color("0f1a2b")
const DESCS={
	1:[["窄槽","深槽","干叩。地梁先回短促的一声，随后是更轻的第二声。","气流掠过，手下没有第二拍。"],["上口","下口","刷毛随风倒向里侧，桌脚上没有读数。","松手后木舌回弹。听，两拍。"],["铁沿","软毡","一滴碰到铁边，单响。","毡外没有同拍回振。沿边留着空隙。"]],
	2:[["正视","斜举","半透的灰釉。这个角度看不到全貌。","玻陶里面出现半弧，圆弧末端还留了一截短线。"],["正面","反面","整张布满平行线，间距相等。","光从背面穿过，依旧全是直线。"],["朝门","朝外","在浅金框里有一道哑边。","侧光抵住哑边，一截弧尾下方还带着竖线。"]],
	3:[["双耳","底缘","开口朝同一边。空夹由这头托得起。","底面一路磨亮，两端都可以把东西送过去。"],["两唇","背面","向台前探出两道平唇。","光带沿底托向后延伸，穿过后面的遮板。"],["两耳","底桥","正面看很像试夹。","硬桥闭合成孔，底部哑灰，没有侧向的连续磨痕。"]]}
const AIMS={
	1:["点两道槽边，听地板的回声。","分别触动两处开口，留意手指下的动静。","点铁沿和托底的软毡，看回振传到了哪里。"],
	2:["拖动薄片朝向侧光，把两面都看清。","翻转框里的工务校光片，看看光从哪一面透过来。","把门柱里的合片朝外翻，比较两种角度。"],
	3:["翻转空夹，察看双耳下方的细长磨面。","从前缘沿托唇顺过去，试着翻看台背。","翻开试摆位的护扣。观察能不能从侧边滑过。"]}
const SOUND_AT=[[Vector2(499,436),Vector2(686,436)],[Vector2(585,336),Vector2(585,475)],[Vector2(546,379),Vector2(610,523)]]
const STAMP=["","听声","斜照","承托"]
var age=.0
var pulse=8.
var tilt=0.
var rise=0.
var tension=.0
var turning=false
var mouse_id=""
var slide=false
var at=Vector2.ZERO
var initial=0.
var last_tap=""
var fx_delay=-1.
var tap_spot=Vector2.ZERO
var preview=""
var settle=.0
var display=.0
var thread=0.

func reset():
	age=0.
	turning=false
	mouse_id=""
	slide=false
	pulse=8.
	tension=.0
	rise=0.
	fx_delay=-1.
	thread=.0
	settle=.0
	if g.s.has("annex"):
		tilt=g.s.annex.angle
		display=g.s.annex.inset

func update(dt):
	age+=dt
	pulse+=dt
	thread+=dt
	if fx_delay>=0.:
		fx_delay-=dt
		if fx_delay<=0.: g.sound.fx("echo_return",.64)
	var a=g.s.annex
	if not turning:
		tilt=lerpf(tilt,a.angle,1.-exp(-dt*15.))
		display=lerpf(display,a.inset,1.-exp(-dt*18.))
	if a.stage=="door" and a.id==2 and a.east and absf(tilt-GOAL)<.047:
		settle=minf(.6,settle+dt)
	else: settle=0.

func acoustic(i,k):
	pulse=.0
	last_tap=str(i)+str(k)
	tap_spot=SOUND_AT[i][k]
	fx_delay=-1.
	match last_tap:
		"00","11":
			g.sound.fx("echo_short" if i==0 else "echo_wood",.94)
			fx_delay=.182
		"10","01": g.sound.fx("echo_breath",.76)
		"20": g.sound.fx("echo_basin",.73)
		"21": g.sound.fx("echo_felt",.77)
	if not g.cfg.motion: pulse=1.4

func sampling(k):
	var a=g.s.annex
	var i=int(a.look if a.stage=="inspect" else 1)
	if k not in [0,1] or i<0: return
	if k not in a.test: a.test.append(k)
	a.hand=k
	if a.id==1:
		acoustic(i,k)
		a.note=DESCS[1][i][k+2]
	elif a.id==2:
		a.east=k==1
		a.angle=(-.072 if k==0 else .419)
		a.note=DESCS[2][i][k+2]
		pulse=.0
		g.sound.fx("foil",.62,.88 if k else 1.18)
	else:
		a.east=k==1
		a.angle=(PI*.14 if k else -.014)
		a.note=DESCS[3][i][k+2]
		pulse=.0
		g.sound.fx("slat",.59,.92 if k else 1.21)
	g.checkpoint()

func react(which):
	var a=g.s.annex
	pulse=.0
	if a.id==1:
		if a.test.size()!=2 or a.hand!=1:
			a.note="再依次试两个口，最后把手留在木舌上。"
			g.sound.fx("echo_breath",.56)
			return
		opening()
	elif a.id==2:
		if not a.east or absf(a.angle-GOAL)>.049:
			a.note="朝外翻合片，转动到断弧相接。留意末端的凹线。"
			g.sound.fx("foil",.6)
			return
		opening()
	else:
		match which:
			"prop":
				if a.step>0:
					a.note="托片仍平放着，左手不能先撤。"
					return
				a.step=1
				a.pick=0
				a.note="白序的手托在空夹下。沿亮带平移，保持贴合。"
				g.sound.fx("tile",.65)
			"carry":
				if a.step!=1:
					a.note="空夹底下要有承托。先托起左边。"
					return
				a.step=2
				a.inset=1.
				a.note="到了交接位置。另一只手还空着。"
				g.sound.fx("slat",.63)
			"receive":
				if a.step!=2:
					a.note="另一端还没托稳。空夹和回托要先送到亮带尽头。"
					return
				a.step=3
				a.note="两人同时托住。先松开哪边？"
				g.sound.fx("reed",.71)
			"release":
				if a.step!=3:
					a.note="对面还没托住。试件退回原处，可以重来。"
					a.step=0
					a.inset=0.
					g.sound.fx("latch",.57)
					return
				opening()
			"release_r":
				if a.step==3:
					a.step=2
					a.note="又回到白序手上。请对面接稳再试。"
					g.sound.fx("reed",.71)
	g.checkpoint()

func opening():
	if not g.environs.in_room():
		g.s.director.checks+=1
		g.sound.fx("latch",.84)
		g.environs.enter_room()

func fresh():
	var a=g.s.annex
	if a.stage=="inspect": g.environs.view("inspect")
	elif a.stage=="door": g.environs.view("door")
	else: a.pick=-1

func ready():
	var a=g.s.annex
	if a.stage=="door":
		if a.id==1: return a.test.size()==2 and a.hand==1
		if a.id==2: return a.east and absf(a.angle-GOAL)<=.049
		if a.id==3: return a.step==3
	if a.stage=="inspect": return a.look in a.seen or a.test.size()==2
	return false

func key(k):
	var a=g.s.annex
	if k==KEY_Q and a.stage!="decide": fresh(); return true
	if k in [KEY_LEFT,KEY_RIGHT]:
		if a.stage=="door" and a.id==2:
			click("a_inc" if k==KEY_RIGHT else "a_dec",Vector2.ZERO)
			return true
		if a.stage=="inspect" or a.stage=="door" and a.id==1:
			sampling(0 if k==KEY_LEFT else 1)
			return true
	return false

func click(id,p):
	var a=g.s.annex
	var which=id.get_slice(":",0)
	var n=int(id.get_slice(":",1))
	if which=="a_back" and a.stage!="decide":
		g.environs.resume()
		return
	if which=="a_again": fresh();return
	match a.stage:
		"inspect":
			if which=="a_touch": sampling(n)
			if id=="a_flip": sampling(0 if a.east else 1)
			if id=="a_record" and ready(): g.environs.record_observation()
		"join":
			if which=="a_item" and n in a.seen:
				if a.pick==-1 or a.pick==n:
					a.pick=n if a.pick<0 else -1
					a.note=""
					g.sound.fx("paper",.66)
				else: g.environs.link(int(a.pick),n)
			elif which=="a_return":
				g.environs.resume()
				g.environs.lane.input("spot:e_door",p)
		"door":
			if a.id==1:
				if which=="a_touch": sampling(n)
				elif id=="a_open": react("")
			elif a.id==2:
				if id=="a_reverse":
					a.east=not a.east
					g.sound.fx("foil",.72)
					a.note="内凹朝外，斜光落在帘边。" if a.east else "凹面还在里侧。"
					g.checkpoint()
				elif id=="a_open": react("")
				elif id in ["a_inc","a_dec","a_rotate"]:
					var delta=.10 if id=="a_inc" or (id=="a_rotate" and p.x>=PIVOT.x) else -.10
					a.angle=snappedf(clampf(a.angle+delta,-1.3,1.3),.01)
					a.note=""
					g.sound.fx("tick",.49)
					g.checkpoint()
			elif a.id==3 and which=="a_act": react(id.get_slice(":",1))
		"decide":
			if which=="a_choose": g.environs.decide(n)

func down(id,p):
	if not g.s.has("annex"): return
	mouse_id=id
	slide=false
	at=p
	var a=g.s.annex
	turning=id in ["a_rotate","a_flip","a_act:carry","a_touch:1","a_touch:0"]
	initial=a.angle
	if id.begins_with("a_item"): thread=0.

func move(id,p):
	if id!=mouse_id: return
	var a=g.s.annex
	if at.distance_to(p)>10.: slide=true
	if not slide: return
	if id=="a_rotate":
		var u=wrapf((p-PIVOT).angle()-(at-PIVOT).angle(),-PI,PI)
		if (at-PIVOT).length()<92.: u=(p.x-at.x)/185.
		tilt=clampf(initial+u,-1.3,1.3)
		if absf(tilt-GOAL)<.045: tilt=GOAL
		a.angle=tilt
	elif a.stage=="inspect" and a.id!=1 and (id=="a_flip" or id.begins_with("a_touch")):
		tilt=clampf(initial+(p.x-at.x)/400.,-.18,.57)
	elif a.stage=="door" and a.id==1 and id=="a_touch:1":
		rise=clampf((at.y-p.y)/94.,0.,1.)
	elif a.stage=="door" and id=="a_act:carry" and a.step==1:
		display=clampf((p.x-at.x)/528.,0.,1.)

func up(id,target,p):
	turning=false
	mouse_id=""
	var a=g.s.annex
	if not slide: return false
	slide=false
	if id.begins_with("a_item") and target.begins_with("a_item"):
		g.environs.link(int(id.get_slice(":",1)),int(target.get_slice(":",1)))
		return true
	if a.stage=="inspect" and a.id!=1 and (id.begins_with("a_touch") or id=="a_flip"):
		sampling(int(tilt>.168))
		return true
	if a.stage=="door":
		if id=="a_rotate":
			a.angle=tilt
			g.sound.fx("foil",.59)
			a.note="两处接上了，跟着亮线过去。" if ready() else ""
			g.checkpoint()
			return true
		if id=="a_touch:1":
			sampling(1)
			var meet=rise>=.75
			rise=0.
			if meet: react("")
			return true
		if id=="a_act:carry":
			if display>.86 and absf(at.y-p.y)<162.: react("carry")
			else:
				a.inset=0.
				a.note="再往右一点。空夹要沿平面送过去。"
			return true
	return false

func sprite(key,i,p,w,h,mod=Color.WHITE,angle=.0,flip=false):
	g.environs.lane.part(key,i,p,w,h,mod,angle,flip)

func shelf(a):
	# Render perpendicular to the field, keeping the same material, perspective
	# light and actual sprite silhouettes between view and observation.
	var zone=a.look if a.stage=="inspect" else g.environs.cur().secret.door
	var id="annex"+str(a.id)+("d" if a.inside else "abc"[zone])
	var bias=Vector2(.60,.74) if a.stage!="decide" else Vector2(.60,.42)
	photo(id,Rect2(0,0,W,H),Color("52607d"),1.79,bias)
	gradient(0,0,W,H,fade(DEEP,.75),fade(DEEP,.38))
	gradient(0,0,W,H,fade(DEEP,.14),fade(DEEP,.48),true)
	var shade=Color("0d1928") if a.id==1 else Color("0e1931") if a.id==2 else Color("0c2227")
	if a.stage in ["join","decide"]: return
	var rr=Vector2(558,464)
	g.draw_set_transform(rr,-.07,Vector2(1.,.637))
	for j in range(7):
		disc(0,0,653.-32.*j,fade(shade,.24))
	g.draw_set_transform(Vector2.ZERO)
	gradient(928.,100.,672.,750.,fade(shade,.0),fade(shade,.945),true)

func note_panel(title,sub,extra,prompt,help,ready_label):
	var a=g.s.annex
	var x=1051
	txt(sub,x,191,16,MINT,"bold")
	fit(title,x,257,470,42,PAPER,"heading")
	ln(x,288,x+51,288,SUN,3.)
	para(prompt,x,341,453,23,38,PALE,"ui",3)
	var info=a.note
	if a.stage=="inspect" and a.look in a.seen: info=g.environs.cur().rooms[a.look].note
	if info!="":
		ln(x,468,x+420,468,fade(MINT,.25))
		para(info,x,521,449,22,34,LIT,"serif",4)
	elif extra!="":
		para(extra,x,500,449,19,32,DIM,"ui",4)
	if help!="": para(help,x,688,455,17,28,DIM,"ui",2)
	if ready_label!="":
		pill("a_record" if a.stage=="inspect" else "a_open",ready_label,x,766,442,66,true,ready(),22)

func base_buttons():
	var a=g.s.annex
	gradient(0,775,1000,130,fade(DEEP,0.),fade(DEEP,.8))
	pill("a_back","‹    回到现场",80,806,191,54,false,true,19)
	if a.stage!="join": tag("a_again","Q   复位",300,815,125,40,false,17)

func lead(id,p,tip,offset,col,selected,done):
	var dest=p+offset
	var left=offset.x<0
	var radius=19.
	var hot=over(id)
	var c=LIT if hot else col
	var labelw=measure(tip,19,"bold")+23.
	var xx=dest.x-labelw if left else dest.x
	var yy=dest.y
	ln(p.x,p.y,dest.x,dest.y,fade(c,.64),1.25)
	ln(dest.x,yy,xx if left else xx+labelw,yy,c,1.6)
	disc(p.x,p.y,radius+1.,fade(DEEP,.88))
	circle(p.x,p.y,radius,c,1.5)
	if selected: circle(p.x,p.y,25.,fade(c,.85),1.2)
	if done: dia(p.x,p.y,7.,c)
	else: disc(p.x,p.y,3.6,c)
	hit(id,xx-5.,yy-39,labelw+10.,49.)
	rect(xx,yy-33,labelw,32,fade(DEEP,.87))
	center(tip,xx,yy-9,labelw,19,c,"bold")

func impulse(a,i):
	var running=last_tap in ["00","11","20","21","10","01"] and a.hand>=0
	var label=""
	var color=LIT
	var count=0
	if running:
		if last_tap in ["00","11"]: count=2
		elif last_tap=="20": count=1
		if count==1: color=SUN
		if last_tap in ["10","01"]: label="只有气流"
		elif last_tap=="21": label="毡外安静"
		else: label="两次触振" if count==2 else "一次撞击"
	var pts=PackedVector2Array()
	for j in range(280):
		var off=j/280.
		var h=.0
		if count>0:
			for n in count:
				var start=.20+.31*n
				var z=off-start
				var decay=19. if count>1 else 10.
				if z>=0. and (pulse>.182*n or not g.cfg.motion):
					h+=sin(z*283.)*exp(-z*decay)*(53.-19.*n)
		if running and count==0: h=sin(off*150.+age*3.)*sin(off*27.)*(1. if last_tap=="21" else 2.8)
		var x=310.+j*1.978
		if pulse<.586 and off>pulse/.586+.195: h=.0
		pts.append(Vector2(x,708.+h))
	if count>0:
		for j in count:
			var x=420.+j*172.
			if pulse>.182*j or not g.cfg.motion:
				ln(x,680,x,735,fade(color,.34))
	g.draw_polyline(pts,fade(color,.88 if running else .34),2.,true)
	center(label if running else "等待触动",294.,769.,590.,17,color if running else DIM)
	if pulse<.65 and running and g.cfg.motion and count>0:
		for k in count:
			var u=(pulse-.182*k)*2.22
			if u<.0 or u>1.: continue
			var p=tap_spot
			if i==2: g.environs.lane.ripple(p,u,107.)
			else: circle(p.x,p.y,30.+u*79.,fade(color,.6*(1.-u)),1.7)

func hearing(a,i):
	var name=[["窄槽","深槽"],["上口","下口"],["铁沿","软毡"]][i]
	var key="echoitem1"
	var p=PIVOT
	var v=.0
	if pulse<.43 and g.cfg.motion:
		var b=clampf(pulse/.42,.0,1.)
		v=sin(b*TAU*3.)*(1.-b)*3.
	g.environs.lane.shadow(Vector2(601.,[605.,622.,572.][i]),197.)
	sprite(key,i,p+Vector2(0.,v),664.,468.,Color.WHITE)
	if i==1:
		var alpha=maxf(0.,1.-pulse*2.2)
		var basey=480.-rise*47.
		var tongue=Vector2(583.,basey+v*3.)
		if rise>0. or last_tap=="11" and alpha>0.:
			var s=Vector2(583.,basey+v*2.1)
			g.draw_set_transform(s,-.095*rise)
			poly([Vector2(-134,-9),Vector2(128,-9),Vector2(132,13),Vector2(-139,13)],Color("e4c689"))
			ln(-129,-8,126,-8,Color("fff0c8"),2.)
			g.draw_set_transform(Vector2.ZERO)
		if last_tap=="10" and pulse<.52:
			for j in range(5):
				var y=350.-pulse*94.+j*4.
				var x=500.+j*42.
				ln(x,y,x+10,y-15,fade(LIT,(.52-pulse)*1.17),1.2)
	if i==2 and pulse<.53 and last_tap=="20":
		g.environs.lane.ripple(Vector2(711,416),pulse*1.75,119.)
	if i==0:
		sprite("echoextra1",2,Vector2(445.+243.*maxi(0,a.hand),609.-17*maxf(0.,1.-pulse*2.1)),145.,84.,Color("c3d7e9"))
	for k in range(2):
		var p1=SOUND_AT[i][k]
		var id="a_touch:"+str(k)
		var w=158. if i==0 else 349.
		hit(id,p1.x-w*.5,p1.y-50,w,100)
		var off=(Vector2(-138,-101) if k==0 else Vector2(147,-136)) if i==0 else (Vector2(-190.,-85.) if k==0 else Vector2(192.,67.))
		lead(id,p1,name[k],off,LIT if k==0 else SUN,a.hand==k,k in a.test)
	if i==2: pass
	impulse(a,i)

func side_light(a,i):
	var rear=a.east
	var m=clampf((tilt+.04)*2.18,0.,1.)
	var axis=PIVOT+Vector2(14.,-24.)
	var vector=Vector2(400.,103.)+Vector2(cos(tilt)*62.,sin(tilt)*62.)
	var dest=axis+Vector2(304,226)
	poly([LAMP,LAMP+Vector2(0,41),dest+Vector2(32,100),dest+Vector2(80,-10)],fade(SUN,.051+.082*m))
	ln(LAMP.x,LAMP.y,dest.x,dest.y,fade(BONE,.34*m),1.6)
	g.environs.lane.glow(LAMP,44.,SUN,.81)
	g.environs.lane.shadow(PIVOT+Vector2(3,229),151.)
	hit("a_flip",353,154,497,488)
	sprite("echoitem2",i,axis,577.,467.,Color.WHITE.lerp(Color("c0ddff"),.28*(1.-m)),tilt)
	if i!=1:
		var inkc=SHARP if i==0 else BONE
		var pivot=axis+Vector2(-67,-33).rotated(tilt)
		g.draw_arc(pivot,149.,-.86+tilt,.998+tilt,68,fade(inkc,.82*m),3.6,true)
		var v=pivot+Vector2(149.,0.).rotated((.998 if i==2 else -.86)+tilt)
		var delta=Vector2(0.,43.) if i==2 else Vector2(-41.,0.)
		ln(v.x,v.y,v.x+delta.x,v.y+delta.y,fade(inkc,.97*m),3.)
	else:
		var x=clampf(tilt*370.,-170.,195.)
		var p1=axis+Vector2(x,-93.).rotated(tilt)
		var p2=axis+Vector2(x,81.).rotated(tilt)
		ln(p1.x,p1.y,p2.x,p2.y,fade(LIT,.8),3.)
	if pulse<.53 and g.cfg.motion:
		var rad=268.+pulse*31.
		g.draw_arc(axis,rad,PI*.07,PI*.50,38,fade(LIT,.63-pulse),2.)
	probe_edges(a,i,Vector2(470.,510.),Vector2(699.,280.))
	center("拖动薄片翻光   /   或依次查看两面",281,704,632,19,PALE)

func bearing(a,i):
	var axis=PIVOT+Vector2(3,-52)
	var m=clampf((tilt+.01)*2.21,0.,1.)
	sprite("echoitem3",i,axis-Vector2(0,31.*m),611.,391.,Color.WHITE,tilt)
	hit("a_flip",303.,188.,581.,409.)
	var light=SUN if i!=2 else SHARP
	g.draw_set_transform(Vector2(587.,569.-14.*m),-.07,Vector2(1.,.65+.34*m))
	var beam=fade(light,.27+.66*m)
	if i!=2:
		# Shadow of the underside: a continuous path, open at both ends.
		for n in 2:
			var y=-24.+51.*n
			ln(-166,y,166,y,beam,3.6)
			ln(-166,y,-166,y+(1 if n else -1)*21.,beam,3.)
			ln(166,y,166,y+(1 if n else -1)*21.,beam,3.)
		var u=fposmod((age if g.cfg.motion else 1.)*.52,1.)
		ln(-192.+u*320.,0,-139.+u*320.,0,beam,6.)
	else:
		frame(-131.,-39.,266.,80.,beam,5.)
		for j in 6:
			ln(110.+j*3.,-36.,110.+j*3.,37.,fade(light,.19*m),1.9)
	g.draw_set_transform(Vector2.ZERO)
	probe_edges(a,i,Vector2(447.,293.),Vector2(721.,565.))
	center("隔开两份原件   /   正在使用空件",270,716,626,18,PALE)

func probe_edges(a,i,p,q):
	var box=DESCS[a.id][i]
	for e in range(2):
		var id="a_touch:"+str(e)
		var pt=q if e else p
		hit(id,pt.x-65,pt.y-54,130,108)
		lead(id,pt,box[e],Vector2(140,-74) if e else Vector2(-136,-30),SUN if e else LIT,a.hand==e,e in a.test)

func inspect(a,c):
	var i=a.look
	var r=c.rooms[i]
	match a.id:
		1: hearing(a,i)
		2: side_light(a,i)
		3: bearing(a,i)
	note_panel(r.item,STAMP[a.id]+"   /   "+g.environs.who(r.agent)+"    ·    "+r.name,"",AIMS[a.id][i],("收录后可按 C 与其他观察比对。" if i not in a.seen else "已经收录，可在证物手册回看。"),"回到现场" if i in a.seen else "记下差异    ›" if ready() else "对照两处    %d / 2"%a.test.size())

func join(a,c):
	gradient(0,0,W,515.,fade(DEEP,.19),fade(DEEP,.94))
	gradient(0,492,W,408.,fade(DEEP,.94),fade(DEEP,.84))
	txt("同一处，还是巧合？",111,195,39,PAPER,"heading")
	txt("拖到另一个物件上，或选择两件。",113,238,19,MINT)
	right("暂记     %02d   /   03"%a.seen.size(),1147,191,311,18,PALE,"mono")
	var at_list=[Vector2(333.,408.),Vector2(805.,408.),Vector2(1275.,408.)]
	for key in a.pairs:
		var p=at_list[int(key[0])]
		var q=at_list[int(key[1])]
		var hue=SUN if c.links[key].good else DIM
		var amp=156. if key=="02" else 105.
		var pts=PackedVector2Array()
		for k in range(41):
			var f=k/40.
			pts.append(p.lerp(q,f)-Vector2(0.,sin(f*PI)*amp))
		g.draw_polyline(pts,fade(hue,.45),2.1,true)
		if not c.links[key].good:
			var crossing=pts[20]
			ln(crossing.x-6,crossing.y-6,crossing.x+6,crossing.y+6,hue,2.)
			ln(crossing.x+6,crossing.y-6,crossing.x-6,crossing.y+6,hue,2.)
	if slide and mouse_id.begins_with("a_item:"):
		var p=at_list[int(mouse_id.get_slice(":",1))]
		ln(p.x,p.y,g.mouse.x,g.mouse.y,fade(LIT,.94),2.6)
		circle(g.mouse.x,g.mouse.y,16.,LIT,2.)
	elif a.pick!=-1:
		var off=at_list[int(a.pick)]
		ln(off.x,off.y,g.mouse.x,g.mouse.y,fade(LIT,.31),1.62)
	for i in range(3):
		var x=at_list[i].x
		var p=at_list[i]
		var room=c.rooms[i]
		if i not in a.seen:
			circle(x,p.y,66.,fade(DIM,.24),1.3)
			center("未查",x-135,p.y+6,270,21,DIM,"heading")
			center(room.name,x-166,p.y+125,333,22,DIM)
			continue
		var hot=hit("a_item:"+str(i),x-169,291,338,293)
		var selected=hot or a.pick==i
		g.environs.lane.shadow(p+Vector2(0.,85.),126.)
		sprite("echoitem"+str(a.id),i,p-Vector2(0.,10. if selected else 0.),312.,198.,Color.WHITE if selected else Color("c3d4de"))
		center(room.item,x-182,560,364,26,SUN if selected else PAPER,"heading")
		ln(x-63,581,x+63,581,fade(SUN if selected else MINT,.84),2.)
		para(room.note,x-188,623,376,19,29,PALE,"ui",4)
	if a.note!="":
		center(a.note,280,777,1040,19,LIT)
	if a.linked:
		pill("a_return","前往"+c.secret.device,1135,804,358,58,true,true,18)
	else:
		right("已比较    %d / 3"%a.pairs.size(),1170,842,317,19,DIM)

func door(a,c):
	var q=c.secret
	if a.id==1:
		hearing(a,1)
		note_panel(q.device,"窗边折桌   /   远端听砖","比较两个开口。找到连响的那处，按住木舌向上拖，也可以点按开启。",q.aim,"两次短振会在床尾留下同样的波形。","抬起木舌    ›")
	elif a.id==2:
		optical(a)
		note_panel(q.device,"换温廊   /   迎光试片","拖动琥珀片的外尖，也可点左右两侧的箭头。翻面看凹线是否朝向帘沿。",q.aim,"琥珀面朝外，两截亮弧应连成一笔。","沿亮线拉帘    ›")
	else:
		transfer(a)
		note_panel(q.device,"阅览台   /   仅操作空件","试件底下不能悬空，只有在对面接稳后才能放手。",q.aim,"两侧手势都可以点按。","")

func optical(a):
	# The drawn endpoint and the geometric test have the same angle and radius.
	var t=age if g.cfg.motion else 0.
	var shade=Color("141d2a")
	var p=PIVOT
	for j in range(3):
		circle(p.x,p.y,299.+j*6.,fade(SHARP,.11),1.4)
	disc(p.x,p.y,290.,fade(shade,.78))
	poly([Vector2(57,747),Vector2(93,778),p+Vector2(242,-194),p+Vector2(126,-234)],fade(SUN,.118))
	sprite("echoitem2",0,p-Vector2(140,20),291.,443.,Color("cadadb"),0.,true)
	sprite("echoitem2",2,p+Vector2(141,-20).rotated(tilt-GOAL),287.,443.,Color.WHITE,tilt-GOAL,not a.east)
	var v=tilt-GOAL
	var pivot=Vector2(605.,356.)
	var radius=163.
	var light=SHARP if not ready() else BONE
	var first=-PI*.5+.34
	var delta=PI*.80
	g.draw_arc(pivot,radius,first-delta,first,88,fade(DEEP,.63),10.,true)
	g.draw_arc(pivot,radius,first-delta,first,88,light,4.6,true)
	var root=pivot+Vector2(radius,0).rotated(first-delta)
	ln(root.x,root.y,root.x-53,root.y,light,4.)
	var second=first+v
	var offset=Vector2(0.,25.) if not a.east else Vector2.ZERO
	g.draw_arc(pivot+offset,radius,second,second+delta*.94,88,fade(DEEP,.67),10.,true)
	g.draw_arc(pivot+offset,radius,second,second+delta*.94,88,WARM,4.6,true)
	var end1=pivot+offset+Vector2(radius,0).rotated(second+delta*.94)
	var tab=end1+Vector2(0.,61. if a.east else -58.).rotated(v)
	ln(end1.x,end1.y,tab.x,tab.y,WARM,4.7)
	var peg=pivot+Vector2(radius+37.,0.).rotated(first)
	circle(peg.x,peg.y,5.,fade(LIT,.6),1.7)
	for j in range(27):
		var u=Vector2(1.,0.).rotated(-1.3+j*.1)
		var pt=p+u*270.
		var edge=pt+u*(14 if j%5==3 else 6)
		ln(pt.x,pt.y,edge.x,edge.y,fade(SUN,.8 if j==17 else .4),2.2)
	var h=p+Vector2(272.,0.).rotated(tilt)
	disc(h.x,h.y,16.,Color("273241"))
	circle(h.x,h.y,16.,SUN,2.)
	dia(h.x,h.y,6.,SUN)
	if ready():
		var b=clampf(settle/.33,0.,1.)
		g.environs.lane.glow(peg,40.,BONE,b)
		ln(tab.x,tab.y,tab.x,tab.y+69*b,SUN,2.)
	hit("a_rotate",363.,139.,558.,507.)
	hit("a_rotate",h.x-28.,h.y-28.,56.,56.)
	pill("a_dec","↶",305,720,68,56,false,true,29)
	pill("a_reverse","翻面   /   "+("外沿" if a.east else "里侧"),409,720,300,56,false,true,19)
	pill("a_inc","↷",740,720,68,56,false,true,29)

func transfer(a):
	var q=display
	var p=Vector2(295.+528.*q,367.)
	# Cross-section on the same rail the player must follow.
	var y=474.
	var color=Color("ccdbee")
	for i in range(2):
		var left=118.+395.*i
		var right=left+454.
		var b=y-23.*(1-i)
		poly([Vector2(left,b),Vector2(right-35,b),Vector2(right,b+19),Vector2(left+44,b+19)],Color("68989a") if i==0 else Color("a9bebe"))
		ln(left,b,right-35,b,color,3.)
		ln(left+44,b+19,right,b+19,SHADE,6.)
		var t=age if g.cfg.motion else 0.
		var f=clampf(fposmod(t*.54+i*.37,1.),0.,1.)
		ln(left+26+f*276.,b+4.,left+119+f*276.,b+4.,fade(SUN,.9),3.5)
	sprite("echoitem3",1,p+Vector2(0.,119.-26.*int(a.step>0)),350.,146.,Color("95bcbf"))
	sprite("echoitem3",0,p-Vector2(0.,26.*int(a.step>0)),331.,210.)
	var carried=a.step==1
	if carried:
		hit("a_act:carry",p.x-171.,p.y-126.,342.,239.)
		for i in range(5):
			arrow(526+i*37.,351.,fade(SUN,.41+.48*clampf(cos(4.*age-.97*i),0.,1.)),.73)
		center("向右平移",442,313,300,19,SUN)
	if a.step==0:
		hit("a_act:prop",157.,243.,272.,249.)
		lead("a_act:prop",p+Vector2(-62.,47.),"托平",Vector2(-43,-126),SUN,false,false)
	if a.step==2:
		hit("a_act:receive",705.,308.,231.,205.)
		lead("a_act:receive",p+Vector2(61.,13.),"接稳",Vector2(37.,-128.),SUN,false,false)
	for i in range(2):
		var left=i==0
		var active=(a.step>0) if left else (a.step==3)
		var x=339. if left else 810.
		var y1=618.
		var dest=Vector2(p.x+(-77. if left else 77.),477.)
		var enabled=left or a.step>=2
		var option=("release" if active else "prop") if left else ("release_r" if active else "receive")
		var label=("松开" if active else "托平") if left else ("放回" if active else "承接")
		if active:
			var h=x+(-12. if left else 12.)
			ln(h,y1,h,570.,fade(MINT,.65),1.7)
			ln(h,570.,dest.x,533.,fade(MINT,.65),1.7)
			ln(dest.x,533.,dest.x,dest.y,MINT,2.1)
			dia(dest.x,dest.y,5.,LIT)
		center("白序" if left else "纪行舟",x-137.,651.,274.,23,PAPER,"heading")
		pill("a_act:"+option,label,x-111.,679.,222.,61.,not active and enabled,enabled,20)

func decide(a,c):
	var q=c.secret
	gradient(0,398,1600,520,fade(DEEP,0.),fade(DEEP,.98))
	var key="echoextra"+str(a.id)
	var now=age if g.cfg.motion else 4.
	var ph=sin(now*1.1)*.035
	var shift=8.*sin(now*1.37)
	g.environs.lane.shadow(Vector2(793.,479.),271.)
	if a.id==1: sprite(key,1,Vector2(797.,338.+shift),406.,306.,Color.WHITE,ph-.16)
	elif a.id==2: sprite(key,1,Vector2(797.,331.+shift),481.,322.)
	else: sprite(key,0,Vector2(797.,340.+shift),588.,351.,Color.WHITE,ph)
	center(q.name,0,148,W,20,SUN,"bold")
	center(q.ask,0,603,W,34,PAPER,"heading")
	for i in range(2):
		var x=153+i*660
		var hot=hit("a_choose:"+str(i),x,683.,630.,100.)
		var col=SUN if hot else LIT
		ln(x+42.,775,x+558.,775,fade(col,.76 if hot else .32),2.1)
		if hot: gradient(x+42.,679.,516.,96.,fade(MINT,0.),fade(col,.174))
		dia(x+69.,733.,5.8,col,hot)
		center(q.options[i].label,x+61.,740.,515.,23,col,"bold")
	center("这次决定会留在案卷中   /   T   决策树",0,864.,W,16,DIM)

func draw():
	var a=g.s.annex
	var c=g.environs.cur()
	shelf(a)
	match a.stage:
		"inspect": inspect(a,c)
		"join": join(a,c)
		"door": door(a,c)
		"decide": decide(a,c)
	if a.stage!="decide": base_buttons()
