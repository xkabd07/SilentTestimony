extends "res://world/binder.gd"
# Examine a pair of impressions with the feet hovering, probe retracted.
# A tilted porcelain bevel reflects the kitchen work light across the rim.
# This optional observation never changes the stored reading or zero.
const LAST=8
const LOCK=10.5
const UNDER=Color("211831")
const RIM=Color("ffdaa3")
const COOL=Color("aff6ed")
const ZOOM=1.52
const DRAG_SPAN=770.
const CTR=Vector2(770.,343.)
var held=false
var start=Vector2.ZERO
var origin=.0
var preview=.0
var shown=.0
var light=.0
var flash=.0
var cached_step=0
var correct=false
var note=""

func active(b):
	return b.get("tool","")=="gauge" and b.get("detail","")=="paper" and b.get("step",0)>=4

func valid(s,b):
	var visible=active(b)
	if b.get("detail","") not in ["","paper"]:return false
	if b.get("detail","")!="" and (not visible or s.mode!="bench" or b.get("stowing",false) or b.get("lifting",false)):return false
	if visible and b.has("curve") and b.curve is Dictionary and b.curve.get("ticks") is Array and b.curve.ticks.size()!=b.reads.size():return false
	# Allow an earlier save of the old static photograph to open at rest.
	if not b.has("graze"):return true
	var q=b.graze
	if b.step<4 or not q is Dictionary or q.size()!=3:return false
	for k in ["slot","side","seen"]:
		if not q.get(k) is int:return false
	if q.slot<0 or q.slot>LAST or abs(q.side)>1 or q.seen<0 or q.seen>3:return false
	if q.seen and (q.slot!=LAST or q.side==0 or (q.seen & (1 if q.side<0 else 2))==0):return false
	if q.slot==LAST and q.side!=0 and q.seen==0:return false
	if q.seen==3 and not s.get("flags",{}).get("001.footprint",false):return false
	return true

func station(i):
	var gauge=g.gauge
	# At the third stop the right foot is exactly over the OLD LEFT print.
	# The other cannot match. This is a physical near miss, not a fake mark.
	if i==2:return gauge.RIGHT-2.*gauge.saddle.OFFSET/gauge.saddle.EXTENT
	return lerpf(gauge.LEFT,gauge.RIGHT,i/float(LAST))

func nearest(x):
	var choice=0
	for i in range(1,LAST+1):
		if absf(x-station(i))<absf(x-station(choice)):choice=i
	return choice

func overlaps(x):
	var a=g.gauge.saddle
	var marks=0
	for i in [-1,1]:
		for j in [-1,1]:
			var delta=a.footprint(x,i).distance_to(a.footprint(g.gauge.RIGHT,j))
			if delta<=LOCK:marks+=1
	return marks

func reset(b):
	held=false
	flash=.0
	note=""
	if not active(b):return
	if not b.has("graze"):b.graze={"slot":4,"side":0,"seen":0}
	shown=station(b.graze.slot)
	preview=shown
	cached_step=b.graze.slot
	light=float(b.graze.side)
	correct=b.graze.seen==3

func show_page(b):
	var open=not active(b)
	b.detail="paper" if open else ""
	reset(b)
	g.reset_focus()
	g.sound.fx("paper",.61,1.12 if open else .94)
	g.fade_cut(.19 if g.cfg.motion else .0)
	g.checkpoint()
	return true

func place_at(b,i):
	var q=b.graze
	i=clampi(i,0,LAST)
	if i!=q.slot:
		q.slot=i
		q.side=0
		q.seen=0
		flash=.0
		correct=false
		note=""
		g.sound.fx("tick",.46,1.09)
	elif i==LAST and q.seen!=3:note="两足下都有旧印。按左右握片，各借一次侧光。"
	else:note=""
	preview=station(q.slot)
	g.checkpoint()

func inspect(b,side):
	var q=b.graze
	q.side=side
	var x=station(q.slot)
	var count=overlaps(x)
	flash=.84 if g.cfg.motion else .0
	if count<2:
		note="只有右足下有印。另一只脚也要对上。" if count else ("一只脚悬在凹口上方，换个位置。" if g.gauge.saddle.supported(x) else "这里没找到成对的压痕。沿着管壁再找找。")
		g.sound.fx("tick",.48,.84)
	else:
		q.seen|=1 if side<0 else 2
		correct=q.seen==3
		note="光从另一边来，暗边也换了方向。两处都是凹下去的旧印。" if correct else ("右侧还没照过。按右边铜片，留意圆印里的暗边。" if side<0 else "左侧还没照过。按左边铜片，留意圆印里的暗边。")
		if correct and not g.s.flags.get("001.footprint",false):
			g.s.flags["001.footprint"]=true
			g.s.log.append(["比对尺 · 陶足旧印","两道旧印的间距和陶足相同。换边照，圆印里的阴影也换边。只记位置，凹深要重新量。",g.s.loc])
			g.files.earn("grazing")
			g.sound.fx("clue",.67)
		else:g.sound.fx("sightplate",.46,.96 if side<0 else 1.1)
	g.checkpoint()

func click(b,id):
	if id=="g_detail":show_page(b);return
	if held:return
	match id:
		"g_prev","g_next":place_at(b,b.graze.slot+(-1 if id=="g_prev" else 1))
		"shoe:l","shoe:r":inspect(b,-1 if id=="shoe:l" else 1)
		"shoe:body":
			if b.graze.seen==3:show_page(b)
			else:inspect(b,1 if b.graze.side<0 else -1)

func down(b,id,p):
	if id!="shoe:body":return
	start=p
	held=true
	origin=station(b.graze.slot)
	cached_step=b.graze.slot
	preview=origin
	note=""

func move(p):
	if not held:return
	var v=p.x-start.x
	preview=clampf(origin+v*(g.gauge.RIGHT-g.gauge.LEFT)/DRAG_SPAN,g.gauge.LEFT,g.gauge.RIGHT)
	var k=nearest(preview)
	if k!=cached_step:g.sound.fx("tick",.24,.8+.055*k)
	cached_step=k
	shown=preview

func release(b,id,p):
	if not held:return false
	move(p)
	held=false
	if id!="shoe:body":return false
	if absf(p.x-start.x)<8.:
		click(b,"shoe:body")
	else:place_at(b,nearest(preview))
	return true

func update(b,dt):
	if held and g.down!="shoe:body":held=false
	if not held:shown=lerpf(shown,station(b.graze.slot),1.-exp(-21.*dt)) if g.cfg.motion else station(b.graze.slot)
	var desired=float(b.graze.side) if not held else .0
	light=move_toward(light,desired,dt*7.8) if g.cfg.motion else desired
	flash=maxf(.0,flash-dt)

func hint(b):
	if b.graze.seen==3:return "旧印已经核过。收起手记，回到管壁实际落尺。"
	return "握住蓝窗向右拖到最窄的凹口，等两足各罩住一枚圆印。分别压左、右两片铜翼，比一比暗边。可直接收起，回到正常测量。"

func spot_light(a,s,dir):
	var p=a.actual(s,6.)
	var theta=s/a.R
	var dx=light*1.9
	var p0=a.projected(p)
	g.draw_set_transform(p0,theta+a.cam_rotation,Vector2.ONE*ZOOM)
	# A recess shades the edge facing the source, the opposite inner rim
	# catches the reflection. Unequal scars stay fixed as the lamp turns.
	disc(0,0,10.8,UNDER)
	disc(dx,1.,9.,Color("934e35"))
	var energy=clampf(absf(light)*.86,.0,.9)
	for signum in [-1.,1.]:
		var start_angle=-.99 if signum>0 else PI-.99
		var tone=UNDER if light*signum>.0 else RIM
		g.draw_arc(Vector2.ZERO,9.,start_angle,start_angle+1.98,28,fade(tone,energy),3.2,true)
		g.draw_arc(Vector2.ZERO,11.6,start_angle+.2,start_angle+1.62,28,fade(tone,energy*.72),1.45,true)
	for j in 3:
		ln(dir*(5.+j*2.),16.+j*1.3,dir*(4.+j*2.),19.+j*2.6,UNDER,1.36)
	restore()

func bevel(a,pos,theta,i,seen):
	var p=pos+Vector2(145.*i,4.).rotated(theta)*ZOOM
	var id="shoe:l" if i<0 else "shoe:r"
	var checked=not held and (seen & (1 if i<0 else 2))!=0
	var hot=hit(id,p.x-51.,p.y-46.,102.,92.)
	var tone=COOL if checked else RIM
	var side=light*i
	var s=clampf(side,.0,1.)
	if hot or side>.2:
		circle(p.x,p.y,37.+8.*flash,fade(tone,.44+.47*s),1.6)
	circle(p.x,p.y,28.,tone,2.3)
	# The upper right is reserved for the book. Keep the legend over
	# empty space beside the forefinger even at the furthest station.
	var pt=p+Vector2(i*(128. if i>0 else 90.),-63.)
	if i>0:pt.y=413.
	var line_start=p+(pt-p).normalized()*29.
	g.draw_line(line_start,pt,fade(tone,.89),1.54,true)
	ln(pt.x,pt.y,pt.x+i*76.,pt.y,tone,1.9)
	var px=pt.x-57.+33.*i
	center(("左" if i<0 else "右")+("  ·  已照" if checked else "  ·  借光"),px,pt.y-13.,114.,18,tone,"bold")
	if s<.02:return
	# A fan of natural light is bounded by the curved brass lip below.
	var band=PackedVector2Array()
	var t=a.arc_coord(shown)
	for j in 42:
		var v=t+lerpf(-251.,251.,j/41.)
		band.append(a.projected(a.actual(v,a.depth_at(v/a.EXTENT+a.ORIGIN))))
	for j in 41:
		var peak=s*(.6+.4*cos((j-20)*.092))
		var cl=fade(BONE_LIGHT,.12*peak)
		var tip=fade(BONE_LIGHT,.005)
		g.draw_polygon(PackedVector2Array([p,band[j],band[j+1]]),PackedColorArray([tip,cl,cl]))
	g.draw_polyline(band,fade(BONE_LIGHT,.65*s),2.4,true)

const BONE_LIGHT=Color("ffedbe")
func render(b):
	var a=g.gauge.saddle
	var q=b.graze
	var x=shown
	var s=a.arc_coord(x)
	var theta=a.angle(x)
	var f=s/(a.HALF*a.EXTENT)
	var c=CTR+Vector2(f*177.,4.*absf(f))
	var pivot=a.pivot(x,.56)
	var rot=-theta*.53
	var z=ZOOM
	a.set_camera(c-pivot.rotated(rot)*z,z,rot)
	a.film()
	a.ridge()
	restore()
	gradient(0,0,W,288,fade(DEEP,.89),fade(DEEP,.0))
	for i in [-1,1]:
		spot_light(a,a.HALF*a.EXTENT+i*a.OFFSET,i)
		var toe=a.projected(pivot+Vector2(a.ARM*i,112.*a.ARM/g.gauge.TOE).rotated(theta))
		var at_s=s+i*a.OFFSET
		var contact=a.projected(a.actual(at_s,a.depth_at(at_s/a.EXTENT+a.ORIGIN)))
		var dir=theta+rot+i*a.OFFSET/a.R
		var near=false
		for j in [-1,1]:
			if absf(at_s-(a.HALF*a.EXTENT+j*a.OFFSET))<LOCK:near=true
		var mark=COOL if near else PAPER
		g.draw_dashed_line(toe,contact,fade(mark,.72),1.9,9.)
		var p=contact+Vector2(0.,6.).rotated(dir)*z
		circle(p.x,p.y,25.,mark,2.2)
		g.draw_set_transform(p,dir)
		ln(-32.,-5.,-32.,5.,mark,2.)
		ln(32.,-5.,32.,5.,mark,2.)
		if near:dia(0.,-31.,5.5,mark)
		restore()
	# Live ceramic hinges from the main device. The needle stays locked IN.
	g.gauge.shell(c.x,c.y,.0,b,.0,1.,z,theta+rot,asin(a.ARM/a.R),true)
	g.gauge.grip.grasp(c,z,theta+rot,false,.0,1.,true)
	var body=hit("shoe:body",c.x-164.,c.y-80.,328.,164.)
	g.draw_set_transform(c,theta+rot)
	var tone=LIT if body or held else PAPER
	if not held:
		arrow(-94.,3.,tone,1.08,true)
		arrow(94.,3.,tone,1.08)
	center("沿弧滑动" if not held else "收针", -80.,11.,160.,22,tone,"bold")
	restore()
	for i in [-1,1]:bevel(a,c,theta+rot,i,q.seen)
	# Maintain contrast against the moving copper shoulder at either end.
	gradient(0,649,W,107,fade(DEEP,.0),fade(DEEP,.87))
	gradient(0,756,W,144,fade(DEEP,.87),fade(DEEP,.99))
	# The household sketch only tells us the spacing and position relative to
	# the notch. We never project a hand drawing as if it were a 1:1 scale.
	plane_page()
	txt("03     /     三号接头   ·   上月旧印",89.,148.,20,PALE,"bold")
	txt("对印",87.,208.,41,PAPER,"heading")
	txt("测针已收回",91.,247.,18,COOL,"bold")
	var num=overlaps(x)
	var label=["还没有对上","只对上一只脚","两足各对一印"][clampi(num,0,2)]
	if correct and not held:label="两处凹印已核"
	txt(label,85.,760.,26,COOL if num==2 else PAPER,"bold")
	var advice="沿管壁拖动蓝窗。让两只陶足分别罩住一处圆印，再依次按两侧铜片。"
	if num==2:advice="按左、右两片铜翼换向照明。注意印子里面哪一边暗。"
	if note!="":advice=note
	elif correct:advice="印距相同，换边借光时暗边互换。这里只核位置，深度另量。"
	fit(advice,87.,809.,862.,22,LIT if correct else PAPER,"ui")
	txt("左右键移尺   /   也可以只看纸本，随时返回",88.,851.,17,DIM)
	pill("g_prev","‹  左移",975.,762.,119.,64.,false,true,20)
	pill("g_next","右移  ›",1104.,762.,119.,64.,false,true,20)
	pill("g_detail","收起手记    ›",1241.,762.,274.,64.,true,true,22)

func plane_page():
	g.optics.sheets.inset(Vector2(1286.,111.),284.,shown,.028)
