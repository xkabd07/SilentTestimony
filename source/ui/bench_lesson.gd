extends "res://ui/ink.gd"
# The archive shares the actual hinges, feet, probe and glass of the casework
# gauge. Its blank / grooved / broken coupons are for practice only.
const CENTER=598.
const SEAT=551.
const LIFT=79.
const MAG=1.77
const PITCH=200.*MAG
const SLOPE=112.*200./208.5*MAG
const STEEL=Color("373456")
const CORAL=Color("ff936d")
const SILVER=Color("f6e8d0")
const DUSK=Color("0a1832")
const TILES=["平校片","窄槽片","断边片"]
var running=false
var position=.0
var target=.0
var shutter=.0
var cover=false
var material=0
var waiting=-1
var slide=.0
var held=false
var source=Vector2.ZERO
var start=.0
var scrubbed=false
var light_drag=false
var saw={}
var elapsed=.0
var sound_index=-1
var press_limit=0.
var new_observation=.0
var notes=false
func begin():
	running=true
	position=.0
	target=.0
	shutter=.0
	cover=false
	material=0
	waiting=-1
	slide=.0
	held=false
	scrubbed=false
	saw={}
	elapsed=.0
	press_limit=.0
	sound_index=-1
	new_observation=.0
	notes=false
	g.sound.fx("paper",.7,.86)
	g.reset_focus()

func close():
	running=false
	held=false
	g.reset_focus()

func state():
	if waiting>=0 or slide>0.: return "moving"
	if position<.01: return "folded"
	if position<.996: return "opening"
	if position<1.999:return "lift"
	if material==2:return "broken"
	if shutter>.01:return "shade"
	return "zero" if material==0 else "two"

func steady():
	return is_equal_approx(target,position) and (shutter<=.001 or shutter>=.999) and waiting==-1 and slide<=.001 and not held

func remember():
	var result=state()
	if result in ["zero","two","broken","shade"] and not saw.has(result):
		saw[result]=true
		new_observation=1.1
		g.sound.fx("clue" if saw.size()==4 else "tick",.52,1.12+float(saw.size())*.06)

func step(dt):
	elapsed+=dt
	press_limit=maxf(.0,press_limit-dt)
	new_observation=maxf(.0,new_observation-dt)
	if held and not g.down in ["ga_grip","ga_light"]: held=false
	var fast=not g.cfg.motion
	if not held or not light_drag: shutter=move_toward(shutter,float(cover),1. if fast else dt*2.7)
	if not held or light_drag:
		position=move_toward(position,target,3. if fast else dt*(2.63 if position>1. or (position>=1. and target>1.) else 1.18))
	if waiting!=-1 and position<=1.001:
		slide=minf(1.,slide+(.51 if fast else 2.1*dt))
		if slide>=.5 and material!=waiting:
			material=waiting
			g.sound.fx("paper",.51,.86)
		if slide>=1.:
			waiting=-1
			slide=.0
	var idx=0 if position<.56 else 1 if position<.93 else 2 if position<1.95 else 3
	if sound_index!=-1 and idx!=sound_index:
		if idx==3:g.sound.fx("fault" if material==2 else "ink",.48,.94 if material==2 else 1.18)
		else:g.sound.fx("tick" if idx!=1 else "paper",.44,[.9,.85,1.19,.97][idx])
	sound_index=idx
	if steady():remember()

func change(next):
	if waiting>=0 or slide>.0:return
	if next==material:return
	target=minf(1.,target)
	waiting=next
	slide=.0
	held=false

func scroll(dir):
	if notes:return
	change(posmod(material+dir,3))

func key(code):
	if code==KEY_ESCAPE or code==KEY_I:
		if notes:notes=false;g.reset_focus()
		else:close()
		return true
	if notes:
		if code in [KEY_SPACE,KEY_H,KEY_F1]:notes=false;g.reset_focus();return true
		return code not in [KEY_ENTER,KEY_KP_ENTER,KEY_TAB]
	match code:
		KEY_1,KEY_2,KEY_3:change(int(code-KEY_1))
		KEY_DOWN,KEY_S:click("ga_down",Vector2.ZERO)
		KEY_UP,KEY_W:click("ga_up",Vector2.ZERO)
		KEY_A,KEY_LEFT:scroll(-1)
		KEY_D,KEY_RIGHT:scroll(1)
		KEY_SPACE:click("ga_latch",Vector2.ZERO)
		KEY_L:click("ga_shade",Vector2.ZERO)
		KEY_H,KEY_F1:click("ga_notes",Vector2.ZERO)
		_:return false
	return true

func move(id,p):
	if notes or id not in ["ga_grip","ga_light"] or (waiting!=-1 and id=="ga_grip"):return
	if not held:
		source=p
		light_drag=id=="ga_light"
		start=shutter if light_drag else position
		held=true
		scrubbed=false
		return
	var v=p-source
	if v.length()<5. and not scrubbed:return
	scrubbed=true
	if light_drag:
		shutter=clampf(start+v.x/568.,0.,1.)
		if absf(v.x)>120.:cover=v.x>0.
		else:cover=shutter>=.5
	else:
		var delta=v.y/126.
		if start<.99 and abs(v.x)>absf(v.y):delta=absf(v.x)/254.
		position=clampf(start+delta,0.,2.)
		target=clampf(roundf(position),.0,2.)

func release(id,p):
	if not running or id not in ["ga_grip","ga_light"]:return false
	if held:move(id,p)
	held=false
	if not scrubbed: click(id,p)
	scrubbed=false
	return true

func click(id,_p):
	if not running:return
	if notes:
		if id=="ga_resume": notes=false;g.reset_focus()
		return
	match id:
		"ga_exit": close()
		"ga_notes":
			notes=true
			g.reset_focus()
		"ga_light","ga_shade":
			cover=not cover
			g.sound.fx("paper",.46,1.23 if cover else .87)
		"ga_latch","ga_grip","ga_down","ga_up","ga_stow":
			if waiting>=0:return
			if id=="ga_stow":target=.0
			elif id=="ga_up":target=maxf(.0,target-1.)
			elif id=="ga_down":target=minf(2.,target+1.)
			else:target=1. if target>=1.999 else (target+1.)
			press_limit=.42
		_:
			if id.begins_with("ga_chip:"):
				var i=int(id.get_slice(":",1))
				if i in range(3):change(i)

func optical():
	# A textile blind actually covers the aperture, independently of the probe.
	var x=202.
	var w=841.
	var sw=shutter
	var hot=hit("ga_light",166,54,910,86)
	hit("ga_shade",1117,61,215,81)
	if sw>.0001:
		var right=158.+925.*sw
		var endx=264.+733.*sw
		poly([Vector2(158,64),Vector2(right,64),Vector2(endx,134),Vector2(264,134)],Color("272845"))
		for i in range(1,ceili(47.*sw)):
			var p=i/47.
			var u=lerpf(158.,1083.,p)
			var v=264.+733.*p
			ln(u,65,v,132,Color("555675"),2.1)
		ln(right,64,endx,132,SUN,4.)
	var k=lerpf(x+8,x+w-80.,sw)
	ln(k-11,98,k+19,98,LIT if hot else SILVER,4.)
	disc(k+4,98,7,SUN)
	center(("向左借光" if cover else "向右遮光")+"   L",1141,107,167,19,LIT if hot else PAPER,"bold")
	if sw<1.:
		var wash=fade(Color("80e3fd"),.063*(1.-sw))
		poly([Vector2(331,150),Vector2(939,150),Vector2(833,328),Vector2(199,643)],wash)
		poly([Vector2(398,150),Vector2(437,150),Vector2(255,600),Vector2(207,600)],fade(Color("81cbff"),.055*(1.-sw)))

func notch(x):
	if material==0:return .0
	if material==2 and absf(x-(CENTER+PITCH))<74.:
		return minf(49.,(74.-absf(x-CENTER-PITCH))*1.77)
	var a=absf(x-CENTER)/56.
	return 53.*pow(maxf(.0,1.-a*a),1.8)

func tile():
	var rise=sin(PI*slide)
	var base=SEAT+58.*rise
	var x0=114.
	var x1=1083.
	var edge=PackedVector2Array()
	for i in 361:
		var x=lerpf(x0,x1,i/360.)
		var dip=notch(x)+maxf(absf(x-CENTER)-462.,.0)*.8
		edge.append(Vector2(x,base+dip))
	var block=PackedVector2Array(edge)
	block.append(Vector2(x1,base+65.))
	block.append(Vector2(x1-27.,base+88.))
	block.append(Vector2(x0+26.,base+88.))
	block.append(Vector2(x0,base+63.))
	g.draw_colored_polygon(block,STEEL)
	var color=[Color("8f94ad"),Color("bb6b48"),Color("8b5c71")][material]
	for arr in [[33.,10.,Color("403143")],[20.,39.,color],[9.,14.,color.lightened(.24)],[.5,4.,SILVER]]:
		var ink=PackedVector2Array()
		for v in edge:ink.append(v+Vector2(0,arr[0]))
		g.draw_polyline(ink,arr[2],arr[1],true)
	for v in [151.,291.,782.,927.]:
		if material==2 and v>900.:continue
		poly([Vector2(v,base+4.),Vector2(v+33.,base+4.),Vector2(v+2.,base+39.),Vector2(v-31.,base+39.)],fade(SILVER,.25))
	for side in [-1,1]:
		var x=CENTER+side*PITCH
		var y=base+notch(x)
		var bad=side==1 and material==2
		var c=CORAL if bad else MINT
		if position>.4:
			dia(x,y+20,6.,c,false)
			if bad and position>1.85:
				g.draw_dashed_line(Vector2(x,base-2),Vector2(x,y-1),c,2.4,5.)
				g.draw_arc(Vector2(x,y-21),49,-1.14,PI+1.14,42,c,2.,true)
		for j in [-1,1]:
			disc(CENTER+side*(408.+j*13.),base+60.,4.,Color("b9b5cb"))
	ln(x0+48,base+79,x1-48,base+79,color,2.)
	if rise>.01: rect(91,SEAT-5,1016,198,fade(DUSK,.97*rise))

func gauge():
	var fit_open=smoothstep(.0,1.,minf(position,1.))
	var fit_down=smoothstep(1.,2.,position)
	var y=SEAT-SLOPE-(1.-fit_down)*LIFT
	var units=notch(CENTER)/26.5
	var x=CENTER
	var light=clampf((1.-shutter)*smoothstep(.93,1.,fit_down),.0,1.)
	var hot=hit("ga_grip",139,175,908,363,waiting<0)
	if fit_open<=.008:
		var sz=g.gauge.IMAGE_CLOSED.size*1.226
		image_part("gauge",g.gauge.IMAGE_CLOSED,Rect2(Vector2(CENTER,298)-sz*.5,sz))
		for sign2 in [-1,1]:
			var h=CENTER+sign2*244.
			circle(h,299.,22,fade(SUN,.9 if hot else .6),1.6)
			disc(h,299.,5,SUN)
		ln(CENTER+244,324,CENTER+299,390,SILVER,1.3)
		txt("握片",CENTER+332,400,19,SUN,"bold")
		return
	# The damaged right edge cannot bear the second foot. Stop short of
	# extending the spring into the void. No usable number exists here.
	var bad=material==2
	g.gauge.shell(x,y,fit_down if not bad else fit_down*.28,{},notch(CENTER) if not bad else .0,fit_open,MAG)
	if fit_open>.39:
		g.draw_set_transform(Vector2(x,y),0.,Vector2.ONE*MAG)
		g.gauge.dial(0,0,24.*units*fit_down,MINT,true,light if not bad else .0)
		g.draw_set_transform(Vector2.ZERO)
	if shutter>.0:
		var points=[]
		for j in 25:
			var u=j/12.-1.
			points.append(Vector2(x+u*183.,y-47.*(1.-u*u)))
		for j in range(24,-1,-1):
			var u=j/12.-1.
			points.append(Vector2(x+u*183.,y+37.*(1.-u*u)))
		poly(points,fade(Color("09122b"),shutter*.73))
	if bad and fit_down>.96:
		txt("缺口",928,674,18,CORAL,"bold")
	if hot or g.down=="ga_grip":
		for a in [-1,1]:
			var q=CENTER+a*254.
			circle(q,y+8.,19.,fade(SUN,.75),1.7)

func legend():
	var mode=state()
	var tone=CORAL if mode=="broken" else SUN if mode in ["shade","lift"] else MINT
	var title={"folded":"弧背合拢","moving":"正在换片","opening":"展开弧背","lift":"两足离面","broken":"右足悬空","shade":"遮片合上","zero":"零线重合","two":"约 2.0 mm"}[mode]
	var caption={
		"folded":"从铜色握片向下拖。弧翼藏在背面，口袋里没有外露的尖端。",
		"moving":"暂时提起比对尺，等试片滑入底座。",
		"opening":"两足先转出，触针最后伸出。往上拖可逆向收起。",
		"lift":"再往下拖，让两只白足靠稳，触针才有基准。",
		"broken":"右边少了支点。即使把遮片拉开，仍不能算深度。换回窄槽片试试。",
		"shade":"接触没有变。遮住了窗光，两层细栅的亮线就看不见了。按 L 借光。",
		"zero":"两足和针尖在同一面上。白线与亮线重合，金挡片还记着旧数。",
		"two":"亮线在金挡右边一格。拉动上方遮片，观察哪道线跟着消失。"
	}[mode]
	txt("折叠比对尺",1185,219,29,PAPER,"heading")
	txt("光与落脚点",1186,258,19,SUN,"bold")
	ln(1187,283,1501,283,fade(PALE,.51))
	fit(title,1184,345,319,35,tone,"heading")
	para(caption,1186,392,322,21,34,PALE)
	var tips=[["zero","平面"],["two","窄槽"],["shade","遮光"],["broken","悬空"]]
	for n in 4:
		var x=1189+(n%2)*149
		var y=553.+floori(n*.5)*44
		var ok=tips[n][0] in saw
		dia(x+6,y-6,6.4,SUN if ok else DIM,ok)
		txt(tips[n][1],x+26,y,19,PAPER if ok else DIM)
	pill("ga_notes","看懂亮线    H",1185,638,315,50,saw.size()==4)
	pill("ga_exit","返回图鉴    ESC",1185,710,315,50)
	var label="再次按下可抬起" if target>=2. else "拖动弧背向下落尺" if target>=1. else "按铜片，或向下拖开"
	fit(label+"     /     练习不入卷",135,189,636,19,PALE,"bold")
	if mode in ["two","zero","shade","broken"]:
		var hint={"two":"新读数比旧挡深约 0.5 mm","zero":"平面归零，旧挡不变","shade":"足与触针仍在原处","broken":"先检查两足，再看读数"}[mode]
		right(hint,655,189,414,18,tone,"bold")
func sheet():
	g.hots.clear()
	rect(0,0,W,H,fade(DEEP,.81))
	gradient(270,132,1060,629,Color("192c50"),Color("0f1734"),true)
	txt("光走一程，尺留两次读数",341,218,38,PAPER,"heading")
	txt("测深档    /    每格 0.5 毫米     ·     本图为窄槽示例",343,262,21,PALE)
	g.draw_set_transform(Vector2(797,423),0.,Vector2.ONE*3.45)
	g.gauge.dial(0,0,48.,MINT,true,1.)
	g.draw_set_transform(Vector2.ZERO)
	for arr in [[797.,335.,551.,314.,"白色   零位",PAPER],[963.,350.,1022.,313.,"青色   此次 2.0",MINT],[921.,551.,608.,574.,"金色   旧挡 1.5",SUN]]:
		var tx=arr[2]
		var ty=arr[3]
		ln(arr[0],arr[1],tx+74,ty+8,arr[5],1.6)
		txt(arr[4],tx,ty,20,arr[5],"bold")
	para("中针的位移带动一层细栅。两层细栅的间距略有差别，透过它们最亮的地方随针移动。校零时看放大的细分刻度。遮光只妨碍读线，少一只脚则失去了量深的基面。",345,613,907,21,34,PALE)
	pill("ga_resume","继续试尺",1018,692,220,49,true)

func draw():
	g.hots.clear()
	photo("transmission",Rect2(0,0,W,H))
	gradient(1118,144,205,632,fade(DUSK,.0),fade(DUSK,.93),true)
	rect(1323,144,213,632,fade(DUSK,.88))
	optical()
	tile()
	gauge()
	legend()
	for j in 3:
		var x=111.+j*189
		var id="ga_chip:"+str(j)
		var hot=hit(id,x,692,179,62,waiting<0)
		var on=material==j
		if hot or on:
			gradient(x,692,179,61,fade(MINT,.0),fade(MINT,.15))
			ln(x,753,x+179,753,MINT,1.72)
		var p=x+27.
		var q=723.
		ln(p-8,q,p,q,SILVER,3.1)
		ln(p,q,p+6,q+(6 if j>0 else 0),SILVER,3.)
		ln(p+6,q+(6 if j>0 else 0),p+12,q,SILVER,3.)
		if j!=2:ln(p+12,q,p+20,q,SILVER,3.)
		fit(str(j+1)+"  "+TILES[j],x+57,732,116,20,MINT if on else PAPER,"bold")
	pill("ga_latch","展开   空格" if target<1. else "落尺   空格" if target<1.99 else "提起   空格",722,696,189,57,true,waiting<0)
	pill("ga_stow","收尺",925,696,146,57,false,waiting<0 and target>.0)
	if notes:sheet()
