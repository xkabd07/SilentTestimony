extends "res://ui/ink.gd"
# The two feet establish a local datum. The contact stresses and scales are qualitative.
# Wings share the shoulder pins. The previous measurement has its own friction stop.
const LEFT=364.
const RIGHT=895.
const BASE=567.
const Bed=preload("res://world/seat_photo.gd")
const HOLSTER=Bed.CENTRE
const IMAGE_CLOSED=Bed.IMAGE
const DEEP_NOTCH=Vector2(65.,60.)
const SMALL_NOTCH=Vector2(37.,34.)
const ARM=200.
const STEPS=["取出折叠比对尺","把陶足放上平校片","借窗光校准零位","抬尺后再次落脚","对照旧页，寻找原来的落脚点","离开旧点，再做一次独立读数","保留两次读数"]
const HELP=[
	"按下铜色握片，展开两侧弧翼。",
	"向下拖，让两只白陶足和中间的触针一起碰到平校片。三处齐平，才能校零。",
	"横拖蓝窗。两层细栅叠出亮线，让它对准中间的白线。下沿的金挡片只记旧数，不用拨。",
	"把尺重新落在平校片上，检查亮线还能不能回到零位。",
	"接头上有两道凹口。按住铜片横移，让两只脚对准旧页所记的那对圆印，再把尺落下。",
	"重新对准两处旧压痕。看两次的数值能差多少。",
	"保留估读误差，不把第二位小数当作修复依据。"]
var grip
var signs
var slip_time=.0
var slipped=false
var carrier
var supply
var underside
var saddle
var fringe
var sidelight
var script_lines={}
var clock=0.
var elapsed=0.
var settle=0.
var grabbed=false
var start=Vector2.ZERO
var live=Vector2.ZERO
var old=0.
var down_id=""
var lifting_grip=false
var grip_local=Vector2.ZERO
var shown_x=618.
var fall=0.
var drop_mark=0
var failed_foot=0
var flash=0.
var just_read=-1.
# The caster shell conceals two independent rigid wings. Coordinates are in the
# console artwork's local plane (805,256 is the middle of the optical window).
# A matching pair of reference planes is needed to support a depth comparison.
const DRAWING_WIDTH=1610.
const TOE=208.5
const TOLERANCE=26.
const SAPPHIRE=Color("212039")
const BRIGHT=Color("ffefdd")
const FOOT=Color("b5b2ca")
var meshes={}
var unfolding=-1.
var closing=-1.
var swung=false
var latched=false
var near_stop=false

func progress(x):
	return smoothstep(.0,1.,clampf(x,.0,1.))

func busy():
	return unfolding>=0. or closing>=0.

func finish_contact():
	if busy():return
	if g.s.bag.get("joint",false):
		speak("checked")
	else:
		stow()

func stow():
	g.s.mode="bench"
	g.s.bag.stowing=true
	if g.cfg.motion:
		closing=.0
		latched=false
		swung=false
		grabbed=false
		down_id=""
		g.sound.fx("finsafe22",.54,.91)
	else: g.bench.solve()

func fold_time(dt):
	if unfolding>=.0:
		unfolding+=dt
		if unfolding>.49+grip.HOLD and not swung:
			swung=true
			g.sound.fx("finhinge22",.56,1.02)
		if unfolding>.99+grip.HOLD and not latched:
			latched=true
			g.sound.fx("finsafe22",.57,1.17)
		if unfolding>=grip.LATE or not g.cfg.motion:
			unfolding=-1.
			reveal()
	elif closing>=.0:
		closing+=dt
		if closing>.32 and not swung:
			swung=true
			g.sound.fx("finhinge22",.54,.94)
		if closing>1.35 and not latched:
			latched=true
			g.sound.fx("tick",.68,.89)
		if closing>=grip.OUT or not g.cfg.motion:
			closing=-1.
			g.bench.solve()

func make_piece(name2,pts):
	var vertices=PackedVector2Array()
	var texcoords=PackedVector2Array()
	var swatch=g.tex("gauge")
	var scl=swatch.get_width()/DRAWING_WIDTH
	for xy in pts:
		var v=Vector2(xy[0],xy[1])
		vertices.append(v-Vector2(805.,256.))
		texcoords.append(v*scl/swatch.get_size())
	meshes[name2]=[vertices,PackedColorArray([Color.WHITE]),texcoords,swatch]

func form():
	if not meshes.is_empty():return
	# Follow the ceramic silhouette a pixel inside the old transparent fringe.
	# The two recessed collars continue underneath the lower rim. Cutting the
	# teeth off at the colour boundary exposes the pipe through both pivots.
	make_piece("core",[[620,251],[638,234],[657,221],[680,210],[711,199],[743,191],[775,187],[806,185],[835,187],[869,191],[899,199],[930,210],[953,222],[975,236],[990,251],[984,257],[966,265],[945,273],[931,277],[933,284],[915,291],[880,302],[840,311],[821,316],[809,314],[807,310],[802,310],[799,314],[780,315],[750,309],[710,297],[676,287],[677,279],[662,272],[643,265],[626,256]])
	make_piece("L",[[580,358],[580,289],[632,255],[657,261],[686,271],[677,284],[627,325],[620,353],[602,358]])
	make_piece("R",[[1005,357],[994,333],[960,301],[934,285],[926,271],[963,261],[981,255],[1037,285],[1037,357]])
	make_piece("toe",[[579,358],[610,358],[610,374],[579,374]])

func surface(k):
	var d=meshes[k]
	g.draw_polygon(d[0],d[1],d[2],d[3])

func hinge(c,z,sign2,openness,rot=.0,tilt=.0):
	var which="L" if sign2<0 else "R"
	var pivot=Vector2(sign2*136.,7.)
	var pin=Vector2(sign2*TOE,106.5)
	var a=sign2*1.87*(1.-openness)
	var sc=Vector2.ONE*z
	var m=c+(pivot-pivot.rotated(a)).rotated(rot)*z
	g.draw_set_transform(m,a+rot,sc)
	surface(which)
	g.draw_set_transform(Vector2.ZERO)
	var at=c+(pivot+(pin-pivot).rotated(a)).rotated(rot)*z
	# The narrow porcelain foot stays parallel to the datum at the end of travel.
	var swivel=a*.65+rot+sign2*tilt*openness
	var foot_origin=Vector2(-208.5,107.)
	g.draw_set_transform(at-foot_origin.rotated(swivel)*z,swivel,sc)
	surface("toe")
	g.draw_set_transform(Vector2.ZERO)

func shell(x,y,r,b,depth,k,magnify=1.,rot=.0,tilt=.0,locked=false):
	form()
	var z=ARM/TOE*magnify
	var c=Vector2(x,y)
	# The inset backing never turns with the legs.
	g.draw_set_transform(c,rot,Vector2.ONE*z)
	for side in [-1.,1.]:
		poly([Vector2(side*97.,17.),Vector2(side*154.,5.),Vector2(side*134.,26.),Vector2(side*91.,37.)],Color("25243c"))
	g.draw_set_transform(Vector2.ZERO)
	var pin_out=.0 if locked else progress((k-.59)/.30)
	var travel=[]
	for sign2 in [-1,1]:
		var a=progress((k-(.11 if sign2==-1 else .19))/.55)
		travel.append(a)
		hinge(c,z,sign2,a,rot,tilt)
	# A returning probe must clear the lower jaw before either pivot can move.
	var amount=pin_out*lerpf(29.*magnify,112.*z-46.*magnify+depth,r)
	if amount>.2:
		var tip=46.*magnify+amount
		g.draw_set_transform(c,rot)
		ln(0,34.*magnify,0,tip-2.*magnify,SAPPHIRE,10.*magnify)
		ln(0,35.*magnify,0,tip-3.*magnify,FOOT,6.*magnify)
		ln(magnify,35.*magnify,magnify,tip-3.*magnify,BRIGHT,1.6*magnify)
		disc(0,tip-3.*magnify,4.*magnify,SAPPHIRE)
		disc(-.6*magnify,tip-3.5*magnify,2.8*magnify,PAPER)
	g.draw_set_transform(c,rot,Vector2.ONE*z)
	surface("core")
	for side in [-1.,1.]:
		Bed.grooves(g,side,side*157.*TOE/ARM,.566,Color("ffde9c"))
	g.draw_set_transform(Vector2.ZERO)
	if k<.35:
		# Only the lower rim closes. Never paint the pointer twice.
		var u=1.-progress((k-.025)/.305)
		if u>.0:
			for side in [-1.,1.]:
				var lip=PackedVector2Array()
				var shine=PackedVector2Array()
				for j in 29:
					var a=j/28.
					var p=c+Vector2(side*a*169.,6.+61.*(1.-a*a)).rotated(rot)*z
					lip.append(p)
					shine.append(p+Vector2(0.,-3.-7.*sin(PI*a)))
				g.draw_polyline(lip,fade(SAPPHIRE,u),6.,true)
				g.draw_polyline(shine,fade(Color("e2dce7"),u),5.,true)
	if k>.15:
		for v in [-1,1]:
			# A stationary hinge pin and a separate outboard pressure pad.
			# Both follow the same axis as the rigid wing and the real grasp.
			var h=c+Vector2(v*136.,7.).rotated(rot)*z
			var rad=(6.+progress((k-.38)*2.)*1.4)*magnify
			disc(h.x,h.y,rad,SAPPHIRE)
			disc(h.x,h.y,rad-1.,Color("bc8a56"))
			disc(h.x-.8,h.y-.8,rad-2.5,Color("f6d18d"))
			var vec=Vector2(3.7*magnify,0).rotated(rot+v*1.87*(1.-travel[0 if v<0 else 1]))
			g.draw_line(h-vec,h+vec,Color("684536"),1.9,true)
	if k>.83 and r>.88 and magnify==1. and is_zero_approx(tilt):
		for v in [-1,1]:
			var off=x+v*ARM
			g.draw_set_transform(Vector2(off,BASE+2.),.0,Vector2(1.,.11))
			disc(0,0,19.,fade(SAPPHIRE,.28))
			g.draw_set_transform(Vector2.ZERO)



func setup():
	signs=preload("res://world/seat_signs.gd").new(g)
	supply=preload("res://world/water_loop.gd").new(g)
	grip=preload("res://world/gauge_grip.gd").new(g)
	carrier=preload("res://world/datum_lift.gd").new(g)
	saddle=preload("res://world/pipe_datum.gd").new(g)
	fringe=preload("res://world/fringe.gd").new(g)
	sidelight=preload("res://world/shoe_light.gd").new(g)
	underside=preload("res://world/shuttle_case.gd").new(g)
	script_lines=g.files.read_json("res://data/reference_gauge.json")

func restore():
	slip_time=.0
	slipped=false
	supply.reset()
	carrier.reset()
	fringe.reset()
	underside.reset()
	unfolding=-1.
	closing=-1.
	near_stop=false
	failed_foot=0
	flash=0.
	swung=false
	latched=false
	grabbed=false
	down_id=""
	clock=0.
	elapsed=0.
	settle=0.
	just_read=-1.
	if g.s.get("bag",{}).get("tool","")=="gauge":
		var b=g.s.bag
		b.step=int(b.step)
		b.n=int(b.n)
		# Old saves retain the observations they already made.
		if not b.has("curve"):
			b.curve=new_curve()
			b.curve.erase("sights")
			b.curve.legacy=not b.reads.is_empty()
			b.curve.ref=not b.reads.is_empty()
			for value in b.reads:
				b.curve.ticks.append(fringe.phase(roundi(value*100.)))
		shown_x=b.gx
		fall=1. if b.step in [2,6] else 0.
		if g.s.mode=="bench" and b.get("stowing",false):closing=.0
		if g.s.mode=="bench" and b.get("lifting",false):unfolding=.0
		sidelight.reset(b)

func new_curve():
	return {"ref":false,"ticks":[],"misses":0,"pick":-1,"legacy":false,"ref_pos":-1.,"sights":[]}

func valid(s):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if not carrier.valid(s,b):return false
	if b.get("tool","")!="gauge":return true
	if s.get("chapter")!="001" or s.get("mode") not in ["bench","talk"]:return false
	if not b.get("step") is int or b.step<0 or b.step>6:return false
	if typeof(b.get("gx")) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(b.gx)) or b.gx<LEFT or b.gx>RIGHT:return false
	if not b.get("n") is int or absi(b.n)>7 or (b.step>=3 and b.n!=0):return false
	if not b.get("faults") is Array or not b.get("displaced") is bool:return false
	if typeof(b.get("old")) not in [TYPE_INT,TYPE_FLOAT] or not is_equal_approx(b.old,1.5):return false
	if not b.get("reads") is Array or b.reads.size()!=maxi(0,b.step-4):return false
	for j in b.reads.size():
		if typeof(b.reads[j]) not in [TYPE_INT,TYPE_FLOAT] or not is_equal_approx(float(b.reads[j]),1.98 if j==0 else 2.02):return false
	if not sidelight.valid(s,b):return false
	if not b.has("curve"):return true
	var q=b.curve
	if not q is Dictionary or not q.get("ticks") is Array or not q.get("ref") is bool:return false
	if not q.get("pick") is int or q.pick< -1 or q.pick>=5:return false
	if not q.get("legacy") is bool or not q.get("misses") is int or q.misses<0:return false
	if not q.ref and b.step>4 or q.ref and b.step<4:return false
	if typeof(q.get("ref_pos")) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(q.ref_pos):return false
	if q.legacy and (not q.ref or b.reads.is_empty() or q.ticks.is_empty() or q.ref_pos!=-1.):return false
	if not q.ref and q.ref_pos!=-1.:return false
	if q.ref and not q.legacy and (q.ref_pos<LEFT or q.ref_pos>RIGHT or not saddle.is_empty_area(q.ref_pos)):return false
	var pending=b.reads.size()-q.ticks.size()
	if pending<0 or pending>1 or (pending==0 and q.pick>=0):return false
	if not fringe.Sight.valid(q,b.reads,pending):return false
	if pending==1 and (s.mode!="bench" or b.get("stowing",false)):return false
	for i in q.ticks.size():
		if not q.ticks[i] is int or q.ticks[i]!=fringe.phase(roundi(b.reads[i]*100.)):return false
	return true

func ready():
	return g.s.bag.step==6 and not fringe.engaged(g.s.bag) and not sidelight.active(g.s.bag) and not busy()

func is_focus_drawn(id):
	if id in ["g_open","g_down_label","sh:view","hf:001"]:return true
	if id.begins_with("cc:"):return true
	if id in ["shoe:l","shoe:r","shoe:body"]:return true
	if id.begins_with("g_lane:") or id.begins_with("eye:"):return true
	if id in saddle.KEY:return true
	return id=="g_handle" and g.s.bag.step in [4,5]

func enter():
	if g.environs.active(): g.environs.exit_all()
	g.bench.begin("gauge")
	var b=g.s.bag
	b.gx=615.
	b.n=4
	b.displaced=false
	b.faults=[]
	b.reads=[]
	b.curve=new_curve()
	b.old=1.5
	b.area="closed"
	b.joint=true
	b.start_key="again" if g.s.ev.has("homebook") else "prior"
	restore()
	g.s.loc="旧港公寓  /  厨房 · 三号接头"
	g.s.other=""
	g.s.shot=""
	g.files.earn("home")
	supply.drain()
	speak(b.start_key)

func speak(key):
	g.s.key="gauge_"+key
	g.s.shot=""
	var lines=[]
	var follow="resume_bench"
	match key:
		"again","prior": lines=script_lines[key].slice(0,1)
		"deploy": lines=script_lines[g.s.bag.start_key].slice(1)
		"zero":
			g.flow.set_shot("datumcg")
			lines=script_lines.zero
		"checked":
			lines=script_lines.end.slice(0,2)
			follow="gauge_stow"
		"end":
			g.s.bag.stowing=false
			lines=script_lines.end.slice(2) if g.s.bag.get("joint",false) else script_lines.end
			follow="gauge"
		_: lines=script_lines[key]
	g.flow.talk(lines,follow)
	g.checkpoint()

func reveal():
	var b=g.s.bag
	if b.get("lifting",false):
		b.lifting=false
		if b.get("joint",false): speak("deploy")

func finish():
	if g.s.bag.has("curve"):
		var q=g.s.bag.curve
		if not q.legacy and q.ref and q.ticks.size()==2:
			g.s.flags["001.optical"]={"lines":q.ticks.duplicate(),"retries":q.misses,"reference":q.ref_pos}
			if q.get("sights",[])==[0,0]:
				g.s.flags["001.optical"]["sighted"]=true
				g.files.earn("redsight")
	g.s.flags["001.gauge"]=g.s.bag.reads.duplicate()
	g.s.flags["001.missed"]=not g.s.bag.faults.is_empty()
	g.flow.obtain({"id":"delta","name":"三号接头 · 同点复测","source":"厨房 · 白序的纸本","note":"上月约 1.5 毫米。本次两读 1.98 和 2.02 毫米，读差 0.04 毫米，按贴合误差约记为 2.0 ± 0.1 毫米。住区的压差只覆盖管段，不能代替这个点。"})
	preload("res://world/measurement_leaf.gd").journal(g.s,g.s.bag.old,g.s.bag.reads)
	if g.s.flags.get("001.footprint",false) and g.s.ev.has("delta"):
		g.s.ev.delta.study="左右借光时，两处圆印的暗边随之换向。足距吻合，复测取同一点。"
	if not g.s.bag.curve.legacy and g.s.bag.faults.is_empty() and not g.s.bag.get("rocked",false) and g.s.bag.curve.misses==0: g.files.earn("datum")
	g.s.bag={}
	g.flow.next()

func title():
	var b=g.s.bag
	if carrier.active():return carrier.TITLES[carrier.data().phase]
	if sidelight.active(b):return "借两面侧光，找回陶足旧印"
	if fringe.engaged(b):return fringe.title(b)
	if b.step==4 and not b.curve.ref:return "在同径的完好处落尺"
	if underside.active():return "随身物   /   折叠比对尺"
	return STEPS[int(g.s.bag.step)]

func hint():
	if carrier.active():return carrier.HINT[carrier.data().phase]
	if underside.active():return underside.TIPS[underside.current()]
	var b=g.s.bag
	if sidelight.active(b):return sidelight.hint(b)
	if fringe.engaged(b):return fringe.hint(b)
	if b.step==4 and not b.curve.ref:return "平面校零还不够。拖到两处凹口中间的未磨段，避开两侧缺口，让针和足都接触完好的弧面。"
	if b.step in [4,5]: return "右半段有一对圆印，一边一个。先对准，再把尺落下。"
	return HELP[int(b.step)]

func change(k):
	g.s.bag.step=k
	g.s.bag.note=""
	elapsed=0.
	g.reset_focus()
	g.sound.fx("focus",.52,1.08)
	g.checkpoint()

# The groove traced here is the groove used for contact. A pad straddling a
# notch can rock, so we require the whole 28 px sole to be supported.
func profile_at(x):
	return saddle.depth_at(x)

func overhang(x):
	return saddle.supported(x)

func after_fringe(b,n):
	fringe.reset()
	just_read=n*.01
	fall=1.
	g.fade_cut(.25)
	if b.step==5:
		b.displaced=false
		b.gx=saddle.ORIGIN
		settle=1.2 if g.cfg.motion else .22
		b.note="第一次  %.2f mm     ·     抬起，复核同一测点"%just_read
	else:b.note="两次相差 0.04 毫米。受落脚和贴合影响，归档只记到十分位。"
	g.reset_focus()
	g.checkpoint()

func drop_at(x):
	if fringe.engaged(g.s.bag):return
	var b=g.s.bag
	if b.step==1:
		g.sound.fx("ink")
		change(2)
	elif b.step==2:
		if b.n!=0:
			g.sound.fx("tick",.48)
			b.note="亮线偏离零位。把它拨回中间。"
		else:
			g.sound.fx("tick",.72)
			change(3)
	elif b.step==3:
		# Lift and reseat; the old stop remains mechanically independent.
		b.gx=LEFT
		shown_x=LEFT
		fall=0.
		change(4)
		speak("zero")
	elif b.step in [4,5]:
		failed_foot=overhang(x)
		if failed_foot!=0:
			b.rocked=true
			b.gx=x
			flash=1.68
			fall=.72
			just_read=-1.
			b.note=("左足" if failed_foot<0 else "右足")+"下方是凹口，尺架会晃。先抬起，让两足都落在完好的管壁上。"
			g.sound.fx("fault",.39,.87)
			g.checkpoint()
			return
		if not b.curve.ref:
			if not saddle.is_empty_area(x):
				b.curve.misses+=1
				b.note="针碰到的是凹口。移到同一圈没磨损的部分，先看圆管本身抬高了多少。"
				g.sound.fx("fault",.46)
				g.checkpoint()
				return
			b.curve.ref=true
			b.curve.ref_pos=x
			b.gx=x
			shown_x=x
			fall=1.
			settle=1.32 if g.cfg.motion else .2
			b.note="中针比两足先碰到管壁。这段弧面定为零。金色旧挡留在 1.5 毫米。"
			g.sound.fx("clue",.71,1.14)
			g.reset_focus()
			g.checkpoint()
			return
		if absf(x-RIGHT)<TOLERANCE:
			b.gx=RIGHT
			shown_x=RIGHT
			fall=1.
			g.sound.fx("clue",.68)
			# Nominal radius error cancels against the intact area on this band.
			var raw=profile_at(RIGHT)/saddle.UNIT-1.
			var reference=profile_at(b.curve.ref_pos)/saddle.UNIT-1. if b.curve.ref_pos>=LEFT else -1.
			var value=snappedf(raw-reference+(-.02 if b.step==4 else .02),.01)
			b.reads.append(value)
			if b.curve.has("sights"):b.curve.sights.append(-2 if b.step==4 else 2)
			fringe.reset()
			change(5 if b.step==4 else 6)
			g.fade_cut(.24)
		else:
			g.sound.fx("fault",.45)
			fall=0.
			just_read=-1.
			b.gx=x
			if b.faults.is_empty():
				b.faults.append(x)
				speak("bad")
			else:
				b.note="约 %.1f mm。能读出深度，但两足不在上月的压痕上。"%(profile_at(x)/17.)
				g.checkpoint()
	g.checkpoint()

func select(x):
	var b=g.s.bag
	b.gx=clampf(x,LEFT,RIGHT)
	b.note=""
	flash=0.
	b.displaced=absf(b.gx-RIGHT)>80.
	if b.step in [4,5] and settle>0.:
		settle=0.
		just_read=-1.
		fall=0.
	g.sound.fx("tick",.45)
	g.checkpoint()

func click(id,pt):
	if busy(): return
	if carrier.active() or id=="cc:open":carrier.click(id);return
	if underside.active() or id.begins_with("sh:"):underside.click(id);return
	var b=g.s.bag
	if fringe.engaged(b):fringe.click(id,pt);return
	if sidelight.active(b):sidelight.click(b,id);return
	if b.detail!="" and id!="g_detail":return
	if id in ["g_open","g_down_label"] and b.step==0:
		slip_time=.0
		g.sound.fx("paper")
		b.lifting=true
		change(1)
		if g.cfg.motion:
			unfolding=.0
			swung=false
			latched=false
		else: reveal()
	elif id in ["g_contact","g_down"]:
		if b.step in [4,5] and settle>0.:
			settle=0.
			just_read=-1.
			fall=0.
		else: drop_at(b.gx)
	elif id in ["g_prev","g_next"]:
		var sign2=-1 if id=="g_prev" else 1
		if b.step==2: tune(b.n+sign2)
		elif b.step in [4,5]:
			var rank=roundi((b.gx-saddle.ORIGIN)/saddle.HALF)
			select(saddle.ORIGIN+saddle.HALF*clampi(rank+sign2,-1,1))
	elif id in ["g_window","g_amplify"] and b.step==2: tune(roundi((pt.x-view_center(id=="g_amplify").x)/(27. if id=="g_amplify" else 12.)))
	elif id in ["g_a","g_ref","g_b"] and b.step in [4,5]: select(LEFT if id=="g_a" else (saddle.ORIGIN if id=="g_ref" else RIGHT))
	elif id=="g_handle" and b.step in [1,3,4,5]: drop_at(b.gx)
	elif id=="g_plate": drop_at(b.gx)
	elif id=="g_detail" and b.step>=4:
		sidelight.show_page(b)
		return
	g.checkpoint()

func tune(n):
	var b=g.s.bag
	var prev=b.n
	b.n=clampi(roundi(n),-7,7)
	if b.n!=prev:
		g.sound.fx("tick",.39,1.16 if b.n==0 else .93)
		if b.n==0: g.sound.fx("clue",.45,1.08)
		b.note=""

func press(id,pt):
	if carrier.active():carrier.begin(id,pt);return
	if sidelight.active(g.s.bag):sidelight.down(g.s.bag,id,pt);return
	if fringe.engaged(g.s.bag):fringe.begin(id,pt);return
	if underside.active():underside.begin(id,pt);return
	if busy(): return
	if id not in ["g_handle","g_window","g_amplify","g_open"]: return
	slipped=false
	slip_time=.0
	start=pt
	lifting_grip=g.s.bag.step in [4,5] and settle>0.
	if g.s.bag.step in [4,5]:
		grip_local=(pt-saddle.pivot(shown_x,fall)).rotated(-saddle.angle(shown_x))
	if lifting_grip:fall=.0
	live=Vector2(shown_x,fall)
	old=g.s.bag.n
	down_id=id
	grabbed=true
	if id=="g_handle" and g.s.bag.step in [4,5]:
		flash=0.
		g.s.bag.note=""
	if g.s.bag.step in [4,5]:
		just_read=-1.
		settle=0.
		fall=0.

func move(id,p):
	if carrier.active():carrier.move(id,p);return
	if sidelight.active(g.s.bag):sidelight.move(p);return
	if fringe.engaged(g.s.bag):fringe.move(p);return
	if underside.active():underside.move(id,p);return
	if not grabbed or id!=down_id: return
	var b=g.s.bag
	if id=="g_open":
		if slipped:return
		if p.distance_to(start)>13. and not on_pad(start):
			slipped=true
			slip_time=3.7
			g.sound.fx("tick",.37,.71)
			return
		if p.distance_to(start)>13. and b.step==0 and g.cfg.motion:
			unfolding=clampf(grip.HOLD+(p.distance_to(start)-13.)/299.,.0,1.16)
		return
	if id in ["g_window","g_amplify"]:
		tune(old+roundi((p.x-start.x)/(27. if id=="g_amplify" else 12.)))
	else:
		var delta=p-start
		if b.step in [4,5]:
			var origin=saddle.pivot(live.x,.0)+grip_local.rotated(saddle.angle(live.x))
			var aim=saddle.slide_for_x(origin.x+delta.x,grip_local)
			var magnet=saddle.fit_on(aim)
			var caught=magnet in [LEFT,saddle.ORIGIN,RIGHT]
			if caught and not near_stop:g.sound.fx("tick",.35,1.39)
			near_stop=caught
			b.gx=magnet if delta.y>41. else aim
			shown_x=b.gx
		fall=clampf(live.y+delta.y/125.,0.,1.)

func up(id,p):
	if carrier.active():return carrier.release(id,p)
	if sidelight.active(g.s.bag):return sidelight.release(g.s.bag,id,p)
	if fringe.engaged(g.s.bag):return fringe.release(p)
	if underside.active():return underside.release(id,p)
	if not grabbed or id!=down_id: return false
	move(id,p)
	grabbed=false
	down_id=""
	if id=="g_open":
		if slipped:
			slipped=false
			return true
		if unfolding<0.:
			click(id,p)
		else:
			g.s.bag.lifting=true
			change(1)
			g.sound.fx("tick",.42)
		return true
	if p.distance_to(start)<5. or (id in ["g_window","g_amplify"] and absf(p.x-start.x)<4.):
		if lifting_grip and id=="g_handle":
			# This gesture only lifts the feet. A fresh downstroke is required.
			lifting_grip=false
			fall=.0
			g.s.bag.gx=live.x
			g.s.bag.note="已抬起。挪动尺架，让两只白陶足分别回到两处圆印。"
			g.sound.fx("tick",.32,.93)
		else:click(id,p)
	elif id=="g_handle":
		var b=g.s.bag
		if fall>=.63 or p.y>BASE-42.: drop_at(b.gx)
		elif b.step in [4,5]:
			if absf(b.gx-RIGHT)<TOLERANCE: b.gx=RIGHT
			if absf(b.gx-LEFT)<TOLERANCE: b.gx=LEFT
	g.checkpoint()
	return true

func on_pad(p):
	var xy=(p-HOLSTER).rotated(-Bed.ROT)
	return absf(absf(xy.x)-Bed.chord(.0))<56. and absf(xy.y)<42.

func step(dt):
	slip_time=maxf(.0,slip_time-dt)
	if carrier.active():carrier.update(dt);return
	if sidelight.active(g.s.bag):sidelight.update(g.s.bag,dt);return
	if underside.active():underside.step(dt);return
	if fringe.engaged(g.s.bag):fringe.update(dt);return
	var b=g.s.bag
	clock+=dt
	flash=maxf(.0,flash-dt)
	if busy():
		if b.step==0:
			if g.down=="g_open":return
			unfolding=-1.
			grabbed=false
			down_id=""
			return
		fold_time(dt)
		return
	elapsed+=dt
	if settle>0.:
		settle-=dt
		if settle<=0.: just_read=-1.
	if not grabbed and settle<=0.:
		shown_x=lerpf(shown_x,b.gx,1.-exp(-dt*15.)) if g.cfg.motion else b.gx
		fall=move_toward(fall,1. if b.step in [2,6] else 0.,dt*6.8 if g.cfg.motion else 1.)

func valve():
	supply.draw()

func bench_light(quiet=false):
	# Draw the calibrated surface at a generous visual exaggeration, independently
	# of the readout. Neither the depth nor the angle is inferred from sprite scale.
	var b=g.s.bag
	# At the same optical scale the datum plate measures 713 by 27 in
	# datumcg. One translucent ceramic lamina, two witness ports. The table
	# begins 25 units below the witness line in the wide composition.
	var x0=233.
	var x1=999.
	var bottom=BASE+33.
	var midnight=Color("30223c")
	var amber=Color("ffc694")
	var band=Color("956966")
	var v=BASE
	# The reflection stays on the counter. No other measuring marks can be
	# mistaken for the three real contact points on the top edge.
	poly([Vector2(x0-2,bottom),Vector2(x1+4,bottom),Vector2(x1+57,bottom+15),Vector2(x0-72,bottom+15)],Color("080e2ea1"))
	gradient(x0,bottom+1.,x1-x0,41.,Color("e6baa552"),Color("a36a9700"))
	for q in [Vector3(246.,313.,.18),Vector3(316.,332.,.32),Vector3(361.,420.,.08),Vector3(836.,960.,.09),Vector3(970.,990.,.16)]:
		gradient(q.x,bottom+2.,q.y-q.x,88.,fade(amber,q.z),fade(amber,.0))
	var top=PackedVector2Array([Vector2(x0,v),Vector2(x0+19,v-10),Vector2(x1-21,v-10),Vector2(x1,v)])
	g.draw_polygon(top,PackedColorArray([amber,Color("f8dcae"),Color("f2bc91"),Color("dfa58a")]))
	var wall=PackedVector2Array([Vector2(x0,v),Vector2(x1,v),Vector2(x1,bottom-4),Vector2(x1-4,bottom),Vector2(x0+4,bottom),Vector2(x0,bottom-4)])
	g.draw_polygon(wall,PackedColorArray([Color("e7b18d"),Color("b58476"),Color("986f73"),Color("bc8a7a"),Color("dda584"),Color("efb98e")]))
	gradient(x0+1,v+1,331.,29.,Color("ffddb696"),Color("ffc69811"),true)
	gradient(565.,v+1,431.,29.,Color("ffc69811"),Color("cec4ed4f"),true)
	for q in [Vector2(315.,94.),Vector2(423.,13.),Vector2(460.,5.),Vector2(711.,30.)]:
		poly([Vector2(q.x,v+1),Vector2(q.x+q.y,v+1),Vector2(q.x+q.y-37,v+28),Vector2(q.x-37,v+28)],Color("fff5d838"))
	for line in [top,wall]:
		line.append(line[0])
		g.draw_polyline(line,midnight,2.12,true)
	ln(x0+3,v+1.,x1-3,v+1.,Color("ffedc4"),2.25)
	ln(x0+4,bottom-5.,x1-4,bottom-5.,band,1.48)
	ln(x0+3,bottom-3.,x1-3,bottom-3.,Color("ffe6b9"),1.14)
	ln(370.,v-8.,756.,v-8.,Color("fff6cd"),1.4)
	for x in [x0+20,x1-20]:
		disc(x,v+16.,5.34,Color("fce0aa"))
		disc(x,v+15.,4.82,midnight)
		disc(x+.5,v+15.,2.63,Color("131333"))
		disc(x-1.,v+13.,1.17,Color("eefbfd"))
	# Three shadows on the plane converge as the pads descend. The highlights
	# are oblique light from the kitchen, not an electronic pass indicator.
	for q in [-1.,0.,1.]:
		var t=fall if not quiet else .0
		var x=615.+q*ARM
		var width=(22.+13.*(1.-t))*(.4 if q==.0 else 1.)
		gradient(x-width,v-6,width,6.,fade(midnight,.0),fade(midnight,.12+.47*t),true)
		gradient(x,v-6,width,6.,fade(midnight,.12+.47*t),fade(midnight,.0),true)
	if b.step!=2 and not quiet:
		hit("g_plate",x0-4,BASE-12,x1-x0+8,61)
		for q in [-1,0,1]:
			var xx=shown_x+ARM*q
			ln(xx,BASE-48,xx,BASE-11,MINT,1.)
			dia(xx,BASE-7,6,MINT,false)
	if quiet:return
	center("平校片   /   同一平面",190,bottom+79,855,19,LIT,"bold")
	return

# A transmitted-light vernier. The rear foil has a slightly different pitch.
# At the beat maximum the slots coincide. The gold memory index never travels
# with the foil, even when contact is lost or the zero is adjusted.
const READER=Vector2(1139.,524.)
const BLUE_GLASS=Color("262449")
func dial(x,y,shift,color,sun,light=1.,fine=false):
	var w=103.
	var pitch=6.
	var rear=6.18
	var sft=clampf(shift,-100.,100.)
	for i in range(-17,18):
		var z=i*pitch
		var second=i*rear-sft*(rear-pitch)/pitch
		var amp=(17. if fine else 16.)*maxf(.0,1.-(z/w)**2.)
		var power=maxf(0.,1.-absf(z-second)/2.25)
		if amp<.25:continue
		var slope=amp*.24
		ln(x+z-slope,y+amp*.64,x+z+slope,y-amp,fade(Color("070e2d"),.79),2.25)
		ln(x+second-slope,y+amp*.64,x+second+slope,y-amp,fade(LIT,(.08+.71*power*power*light)),1.35)
	var tick=12.
	for i in range(-7,8):
		var u=i*tick
		if absf(u)>94.:continue
		var h0=y+17.-.00059*u*u
		ln(x+u,h0,x+u,h0-(7 if i%2==0 else 4),fade(PAPER,.75),1.3)
	ln(x,y-25,x,y+23,PAPER,1.45)
	dia(x,y-27,3.3,PAPER)
	if light>0.:
		var h=19.-.00133*sft*sft
		ln(x+sft,y-h,x+sft,y+h,fade(color,light),3.25)
		for a in [5.,10.,14.]:
			rect(x+sft-a*.5,y-h,a,2*h,fade(color,.068*light))
	if sun:
		g.draw_arc(Vector2(x,y-151.),183.,1.14,2.,28,Color("0f152d"),5.,true)
		g.draw_arc(Vector2(x,y-151.),183.,1.14,2.,28,Color("9492a8"),1.3,true)
		for j in range(-5,6):
			var ax=12.*j
			var ay=y+sqrt(183.*183.-ax*ax)-151.
			ln(x+ax,ay+1.,x+ax,ay+5.,PAPER if j%2==0 else DIM,1.3)
		ln(x+36,y+20,x+36,y+33,Color("482533"),7.)
		ln(x+36,y+20,x+36,y+33,SUN,4.)
		dia(x+36,y+35,4.3,SUN)

func view_center(magnified=false):
	if magnified: return Vector2(view_center(false).x+109.,257.)
	return Vector2(W,H)*.5+(READER-g.tex("datumcg").get_size()*.5)*datum_scale()

func datum_scale():
	var size=g.tex("datumcg").get_size()
	return maxf(W/size.x,H/size.y)

func face_in_cel(base,k,t):
	var live_view=g.s.get("mode","")=="bench" and g.s.get("bag",{}).get("tool","")=="gauge" and g.s.bag.step==2 and g.shell.panel!="picture"
	var n=g.s.bag.n if live_view else 0.
	var pt=base+READER*k
	g.draw_set_transform(pt,.0,Vector2(k,k))
	dial(0,0,n*1.2,LIT if n==0 else SUN,true,.97,true)
	# Side-light passes the fixed brass stop and catches the glazing.
	var a=pow(maxf(.0,sin(t*1.87-.21)),6.)
	poly([Vector2(-69,13),Vector2(-45,-15),Vector2(-32,-19),Vector2(-58,15)],fade(Color("8dbfff"),a*.15))
	for s in [-1.,1.]:
		var v=Vector2(151*s,-2.)
		ln(v.x-8.,v.y-4.,v.x+6.,v.y-5.,fade(Color("fff9d6"),.27+a*.46),1.4)
	g.draw_set_transform(Vector2.ZERO)
	if g.cfg.motion:
		var p=base+Vector2(679.,445.)*k
		disc(p.x,p.y,1.8*k,fade(LIT,.16+.55*a))

func adjust():
	var b=g.s.bag
	var ctr=view_center()
	var ok=b.n==0
	var tone=LIT if ok else SUN
	photo("datumcg",Rect2(0.,0.,W,H))
	g.stage.acting.in_shot("datumcg",1.,Vector2(.5,.5),clock)
	gradient(0,0,W,206,fade(DEEP,.96),fade(DEEP,.0))
	gradient(0,623,W,277,fade(DEEP,0.),fade(DEEP,.99))
	var hot=hit("g_window",ctr.x-146,ctr.y-65,292,130)
	for i in [-1,1]:
		var offset=(13. if hot else 9.)
		var x=ctr.x+offset*i+1.2*b.n
		ln(x,ctr.y-27,x,ctr.y-45,tone,1.4)
		ln(x,ctr.y-45,x+10*i,ctr.y-45,tone,1.4)
	# A local loupe above the plate. It only enlarges a fringe that is already
	# visible on the object and moves by exactly the player's adjustment.
	var x=ctr.x+109.
	var y=257.
	var dx=27.*b.n
	ln(ctr.x+b.n*1.2,ctr.y-36,x+dx,y+61,fade(tone,.66),1.3)
	for c in [[1.025,Color("172039")],[1.,Color("826657")],[.994,Color("f3dbac")],[.976,Color("121632")],[.87,Color("242450")]]:
		g.draw_set_transform(Vector2(x,y),.0,Vector2(1.,.237))
		disc(0,0,263.*c[0],c[1])
	g.draw_set_transform(Vector2(x,y),.0,Vector2(2.25,2.03))
	dial(0.,-1.,b.n*12.,tone,false,1.,true)
	g.draw_set_transform(Vector2.ZERO)
	hit("g_amplify",x-239,y-55,478,110)
	center("零位重合" if ok else "%+.2f mm"%(b.n*.05),x-155,y-80,310,30,tone,"bold" if ok else "mono")
	for i in [-1,1]:
		arrow(x+i*202.,y+68,tone,1.14,i<0)
	center("零位细分  ×10     /     0.05 mm 一格",x-185,y+94,370,18,PAPER,"bold")
	if not ok:
		var aim=ctr.x+1.2*b.n
		dia(aim,ctr.y+19,4.,SUN)
	if b.note!="":fit(b.note,76,726,830,23,SUN,"bold")
	else: txt("平校片上，白陶足和触针应当齐平。",76,726,25,PAPER,"heading")
	fit("拨动蓝窗，让亮纹和正中的白线合在一起。",76,779,785,23,PAPER,"bold")
	fit("下沿金挡片记着上月的 1.5 毫米。校零不会改动它。",76,827,788,19,SUN)
	pill("g_prev","‹   左移",1022,716,136,54)
	pill("g_next","右移   ›",1174,716,136,54)
	pill("g_contact","锁定零位",1327,716,191,54,ok)
	right("蓝窗或放大处横拖    /    方向键、滚轮微调",913,829,605,18,PALE)

func dismiss():
	if carrier.active():return carrier.leave()
	if underside.active():return underside.close()
	var b=g.s.bag
	if sidelight.active(b):return sidelight.show_page(b)
	if b.get("detail","")!="":
		b.detail=""
		g.sound.fx("paper")
		return true
	return false

# The stowed prop, the moving shell and the recess all use a shared anchor.
# Lift off before spreading the linked wings. Reverse the order when packing.
func lift_progress():
	if unfolding>=0.: return progress((unfolding-grip.HOLD)/.46)
	if closing>=0.: return 1.-progress((closing-.86)/.54)
	return 1.

func socket(u):
	Bed.well(g,u)

func parked(pos,u):
	Bed.shut(g,g.tex("gauge"),pos,u)
	if busy():grip.carry(pos,u,unfolding,closing)

func tray():
	photo("nest",Rect2(0,0,W,H))
	g.optics.sheets.prior(g.optics.Print.has_leaf(g.s))

func drawer():
	tray()
	socket(.0)
	parked(HOLSTER,.0)

func device(x,r,b):
	var k=1.
	var z=ARM/TOE
	var carry=lift_progress()
	if unfolding>=0.:
		k=clampf((unfolding-grip.HOLD-.428)/.767,.0,1.)
	elif closing>=0.:
		k=1.-progress((closing-.2)/.81)
		r=1.-progress(closing/.38)
	var y=BASE-112.*z-129.*(1.-r)
	if carry<1.:
		var a=lerpf(HOLSTER.x,x,carry)
		y=lerpf(HOLSTER.y,y,carry)-sin(carry*PI)*72.
		if carry<.61:socket(carry)
		if carry<.999:
			parked(Vector2(a,y),carry)
			center("握住铜片" if unfolding>=.0 and carry==.0 else "从指槽提起" if unfolding>=.0 else "把弧背扣回衬槽",136,805,660,24,PAPER,"bold")
			return
	var dst=Rect2(x-223.,y-68.,446.,186.)
	shell(x,y,r,b,.0,k)
	if k>.5:dial(x,y,1.2*b.n,MINT,true,progress((r-.89)/.11))
	grip.grasp(Vector2(x,y))
	if busy():
		var st="提起，收回触针" if closing>=.0 else "按下握片"
		if closing>=.49: st="陶足归入弧背"
		if unfolding>.31+grip.HOLD: st="两侧弧翼沿销轴转开"
		if unfolding>.96+grip.HOLD: st="两足锁止，触针待落"
		center(st,172,807,846,21,PALE,"bold")
		if b.step==0:
			txt("握住铜片",1153,298,37,PAPER,"heading")
			para("继续拖动，观察弧翼如何带出陶足。松开，让触针落到两足之间。",1156,348,361,22,36,PAPER)
		return
	if b.step not in [0,6]:
		var hot=hit("g_handle",dst.position.x+8,dst.position.y+8,dst.size.x-16,dst.size.y-27)
		if not grabbed:
			var glow=(.78+.22*sin(g.time*5.)) if g.cfg.motion else 1.
			for index in [-1,1]:
				var at=grip.pad(index)
				circle(x+at.x,y+at.y,21,fade(LIT,glow if hot else .68),1.5)
				disc(x+at.x,y+at.y,3.7,LIT)
			if b.step in [1,3]:
				ln(x,y+96,x,y+149,LIT,2.)
				ln(x-8,y+140,x,y+148,LIT,2.)
				ln(x+8,y+140,x,y+148,LIT,2.)
			else:
				arrow(x-242,y,LIT,1.2,true)
				arrow(x+242,y,LIT,1.2)


func draw():
	if carrier.active():carrier.draw();return
	if underside.active():underside.draw();return
	var b=g.s.bag
	if sidelight.active(b):sidelight.render(b);return
	if fringe.engaged(b):fringe.render(b);return
	if b.step==2:
		adjust()
		return
	if b.step==0 and unfolding<0.:
		drawer()
		signs.show(self)
		return
	var carry=lift_progress()
	if b.step>=4:
		var closure=progress((closing-.16)/.68) if closing>=0. else .0
		var frame_x=lerpf(shown_x,saddle.ORIGIN,closure)
		var k=1.-progress((closing-.2)/.61) if closing>=0. else 1.
		var r=1.-progress(closing/.38) if closing>=0. else fall
		if carry>=1.:
			saddle.scene(frame_x,r,k,b,busy())
		elif carry>0.:
			saddle.film()
			saddle.set_camera(Vector2.ZERO,1.)
			saddle.ridge()
		gradient(1066,0,108,H,fade(DEEP,0.),fade(Color("081725"),.8),true)
		gradient(1174,0,426,H,fade(Color("081725"),.8),fade(Color("081725"),.98),true)
		gradient(0,745,W,155,fade(DEEP,.0),fade(DEEP,.89))
		if not busy():
			fit("主窗  /  0.5 mm 一格      ·      管壁剖面已放大",91,797,724,18,PALE)
	else:
		photo("metrology",Rect2(0,0,W,H),Color("e3e6f4"))
		gradient(0,0,W,193,fade(DEEP,.87),fade(DEEP,0.))
		gradient(0,308,W,589,fade(DEEP,.015),fade(DEEP,.61))
		gradient(952,0,648,H,fade(DEEP,0.),fade(Color("081725"),.99),true)
		txt("03   /   DATUM",103,171,17,MINT,"mono")
		txt("两足一针",100,225,36,PAPER,"heading")
		bench_light()
	if carry<1.:
		# With the ceramic tile still fixed to its elevating support, match
		# cut on the hand. Wipe the exposure, never dissolve the two objects.
		if carry<.61:
			tray()
			gradient(0,568,W,332,fade(DEEP,0.),fade(DEEP,.86))
			carrier.plunge(progress((carry-.06)/.58))
		var veil=1.-smoothstep(.0,.23,absf(.61-carry))
		if veil>.0:rect(.0,.0,W,H,fade(Color("071229"),veil*.68))
	if b.step<4:device(shown_x,fall,b)
	elif busy():
		if carry<1.:
			var xy=HOLSTER.lerp(saddle.pivot(saddle.ORIGIN,0.),carry)-Vector2(0.,sin(carry*PI)*55.)
			if carry<.61:socket(carry)
			parked(xy,carry)
		center("提起，收回触针" if closing<.40 else "陶足归入弧背" if carry>=1. else "弧背扣回衬槽",131,802,741,24,PAPER,"bold")
	if busy():
		g.hots.clear()
		return
	var rx=1166
	if b.step>=4:
		var marked=g.optics.Print.has_leaf(g.s)
		g.optics.sheets.inset(Vector2(rx,132. if marked else 169.),354.,shown_x)
		rect(rx,390,354,43,Color("192537"))
		center(("两侧铜翼    /    " if marked else "纸本    /    ")+("复看旧印" if g.s.flags.get("001.footprint",false) else "借光对印  ›"),rx,418,354,19,SUN,"bold")
		hit("g_detail",rx,132 if marked else 169,354,301 if marked else 265)
	else:
		txt("手记     /     11842.09",rx,242,17,SUN,"mono")
		ln(rx,265,1506,265,fade(PAPER,.54))
		txt("1.5",rx,348,75,PAPER,"en")
		txt("mm",rx+111,348,28,PALE,"mono")
		txt("金色挡片记着上次位置",rx,395,19,SUN)
	if b.step<6:
		var guide=HELP[int(b.step)]
		if b.step==4 and not b.curve.ref:
			guide="圆管中间高，两足落得低。先在同一圈完好的弧面上落尺，扣掉弧面高出的部分。"
		para(guide,rx,488,352,21,33,PAPER,"ui",4)
		if b.step in [4,5]:
			pill("g_prev","‹   左移",rx,641,163,51)
			pill("g_next","右移   ›",rx+185,641,163,51)
		if b.step==5: txt("I      1.98 mm",rx,738,21,MINT,"mono")
		var label="再落一次" if b.step==3 else ("记下弧差" if b.step==4 and not b.curve.ref else "落尺")
		pill("g_contact",label+"    ›",rx,782,348,67,true,true,22)
	else:
		txt("I        1.98 mm",rx,505,23,PALE,"mono")
		txt("II       2.02 mm",rx,549,23,PALE,"mono")
		txt("读差     0.04 mm",rx,597,19,SUN)
		ln(rx,622,1518,622,fade(PALE,.5))
		txt("2.0 ± 0.1 mm",rx,679,35,LIT,"mono")
		txt("按贴合误差估读，约多半毫米",rx,732,19,PALE)
		pill("confirm","记下并收尺    ›",rx,782,348,67,true,true,22)
	if b.note!="": fit(b.note,91,843,990,21,SUN,"bold")
	elif b.step<6: txt("按住铜片拖动  ·  松开落尺     /     也可点击位置后落尺",93,841,19,DIM)

func insert(tag):
	var b=g.s.bag
	var t=clampf(g.flow.char_time*1.35,0.,1.) if g.cfg.motion else 1.
	if tag in ["gauge_prior","gauge_again","gauge_end"]:
		if tag!="gauge_end" and supply.insert():return
		drawer()
		return
	var port=tag in ["gauge_checked","gauge_bad"]
	if port:
		saddle.insert(b.gx,b,tag=="gauge_bad",t)
		return
	else: photo("metrology",Rect2(0,0,W,H),Color("e3e6f4"))
	var x=615.
	var read=.0
	var raised=tag=="gauge_deploy"
	var r1=(0. if raised else 1.)
	var y=BASE-112.*ARM/TOE-129.*(1.-r1)
	var focus=Vector2(x,409.)
	var z=1.45+.06*progress(t)
	g.draw_set_transform(Vector2(794,367)-focus*z,.0,Vector2(z,z))
	# The insert must not expose the interactive hitboxes under the dialogue.
	bench_light(true)
	g.draw_set_transform(Vector2.ZERO)
	var at=Vector2(794.,367.+(y-focus.y)*z)
	shell(at.x,at.y,r1,b,read*z,1.,z)
	g.draw_set_transform(at,.0,Vector2(z,z))
	dial(0.,0.,.0,MINT,true,r1)
	g.draw_set_transform(Vector2.ZERO)
	grip.grasp(at,z)
