extends "res://ui/ink.gd"
# Two engravings on opposite faces of the same blue glass. The image covers
# 6.5 pitches. The displacement is magnified in the sighting reticle only.
# A click or a drag aligns the eye, never the two feet, needle or zero stop.
const BASE=Vector2(800.,322.)
const STEP=67.
const DARKBLUE=Color("0c1236")
const PEARL=Color("ffecd3")
const COOL=Color("92e6f2")
const FILL=Color("ad2848")
const SAPPHIRE=Color("251840")
const SKYWARD=Color("c2edff")
var holding=false
var origin=Vector2.ZERO
var start_slot=0
var aiming=.0
var focus=9.
var snap_time=.0
var miss=.0
var touched=false

static func valid(q,reads,pending):
	# Pre-sighting saves keep the procedure they began. Never award a new
	# sighting from the presence of a legacy number.
	if not q.has("sights"):return true
	if not q.sights is Array or q.sights.size()!=reads.size() or q.legacy:return false
	for i in q.sights.size():
		var p=q.sights[i]
		if typeof(p)!=TYPE_INT or absi(p)>3:return false
		if p!=0 and (i!=q.ticks.size() or pending!=1 or q.pick!=-1):return false
	return true

func slot(b):
	return int(b.curve.sights.back()) if b.curve.has("sights") and not b.curve.sights.is_empty() else 0

func reset():
	holding=false
	aiming=.0
	focus=9.
	snap_time=.0
	miss=.0
	touched=false

func eye(b):
	if holding:return aiming
	if not g.cfg.motion or focus>5.:return float(slot(b))
	return focus

func step(b,dt):
	var target=aiming if holding else float(slot(b))
	if holding or focus>5. or not g.cfg.motion:focus=target
	else:
		focus=lerpf(focus,target,1.-exp(-dt*28.))
		if absf(focus-target)<.011:focus=target
	miss=maxf(.0,miss-dt)
	snap_time=maxf(.0,snap_time-dt)

func tilt(b,delta):
	if slot(b)==0:return
	set_eye(b,slot(b)+delta)

func set_eye(b,n):
	var m=clampi(n,-3,3)
	var was=slot(b)
	if was==0 or was==m:return
	b.curve.sights[b.curve.sights.size()-1]=m
	if m==0:
		focus=.0
		miss=.0
		snap_time=.91
		g.sound.fx("glintset22",.56,1. if b.step==5 else 1.095)
		g.reset_focus()
	else:
		g.sound.fx("glassmark22",.38,.96-.049*absi(m))
	g.checkpoint()

func click(id,b):
	match id:
		"g_prev","eye:left":tilt(b,-1)
		"g_next","eye:right":tilt(b,1)
		"eye:half","eye:front":set_eye(b,0)
		"eye:lens","g_read","g_sweep","g_lane:0","g_lane:1","g_lane:2","g_lane:3","g_lane:4":
			miss=2.8
			g.sound.fx("glassmark22",.36,.61)
		_:return

func start(id,b,p):
	if id not in ["eye:half","eye:front","eye:lens"]:return
	start_slot=slot(b)
	aiming=float(start_slot)
	holding=true
	touched=false
	origin=p

func motion(p):
	if not holding:return
	var delta=(p.x-origin.x)/STEP
	if absf(p.x-origin.x)>4.:touched=true
	if not touched:return
	var target=clampf(start_slot+delta,-3.,3.)
	if roundi(target)!=roundi(aiming):
		g.sound.fx("glassmark22",.23,1.13-.07*absf(target))
	aiming=target

func release(b,p):
	if not holding:return false
	motion(p)
	holding=false
	if not touched:return false
	set_eye(b,roundi(aiming))
	if slot(b)!=0:
		miss=2.8
		g.sound.fx("glassmark22",.29,.64)
	return true

# The faceted half on the objective and its differently cut rear mate
# register by contour as well as colour. The joint is still legible when
# the two red tones are indistinguishable.
func jewel(x,y,side,alpha,weight=1.):
	var u=Vector2(x,y)
	var tx=Vector2(34.*weight,0.)
	var ty=Vector2(0.,side*43.*weight)
	var tip=u+ty
	var a=u-tx
	var z=u+tx
	var on=u+Vector2(-6.,side*8.)*weight
	poly([a,tip,z],fade(SAPPHIRE,alpha))
	poly([a+(u-a)*.08,tip-ty*.09,z+(u-z)*.08],fade(FILL,alpha))
	poly([a+tx*.08,tip-ty*.09,on],fade(Color("fa755e"),alpha))
	poly([u,tip-ty*.09,z-tx*.08],fade(Color("702045"),alpha))
	poly([on,a+tx*.08,z-tx*.08],fade(Color("ffc195"),alpha))
	g.draw_polyline(PackedVector2Array([a,u+ty,z]),fade(PEARL,alpha),1.94*weight,true)
	g.draw_line(a+tx*.12,u-tx*.18,fade(Color.WHITE,alpha),2.3*weight,true)
	g.draw_line(a,u-tx*.55,fade(Color.WHITE,alpha*.67),1.6*weight,true)
	g.draw_line(tip-ty*.09,on,fade(Color("ffbf87"),alpha*.68),1.2,true)

func paint(b,now):
	var q=eye(b)
	var shift=STEP*q
	var live=slot(b)!=0
	var light=1. if live else smoothstep(.0,.49,snap_time)
	var c=BASE
	if light<=0.:return
	# Front surface carries two fine vertical index strokes. The readout
	# underneath travels the much smaller actual parallax distance.
	var a=fade(SKYWARD,light)
	var axis=fade(PEARL,light)
	var center=BASE.x+shift
	# Light enters the upper inlay and splits at the curved edge. Project
	# only inside the blue window. Tie the two images to the same source.
	var crown=Vector2(800.,450.)+(Vector2(801.,166.)-Vector2(800.,450.))*(1.+(.038*(1.-smoothstep(0.,.43,now)) if g.cfg.motion else 0.))
	var lip=crown+Vector2(0.,55.)
	var ruby=fade(Color("ffbb97"),light*.84)
	g.draw_line(crown,lip,ruby,1.75,true)
	for s in [-1.,1.]:
		var glint=lip+Vector2(s*5.,2.)
		g.draw_line(crown+Vector2(5.*s,-8.),glint,fade(PEARL,.45*light),1.2,true)
		g.draw_line(glint,Vector2(c.x+9.*s,c.y-57.),fade(PEARL,light*.49),1.25,true)
	dia(lip.x,lip.y,5.2,ruby)
	if absf(shift)>5.:
		var off_lip=Vector2(lip.x+shift*.36,lip.y+1.)
		var cut=Vector2(center,c.y-5.)
		g.draw_line(lip,off_lip,fade(Color("ffbaa7"),.29*light),1.5,true)
		g.draw_line(off_lip,cut,fade(Color("ffbbaa"),.25*light),1.5,true)
		disc(off_lip.x,off_lip.y,2.6,ruby)
	for w in range(-3,4):
		var x=c.x+w*STEP
		if w!=0:
			ln(x,c.y-4.,x,c.y+3.,fade(COOL,.4*light),1.65)
			if absi(w)!=3:continue
			for n in [-1.,1.]:
				ln(x+signf(w)*21.,c.y+n*11.,x+signf(w)*31.,c.y+n*4.,axis,2.)
		else:
			ln(c.x,c.y-74.,c.x,c.y-50.,axis,1.8)
			ln(x,c.y+47.,x,c.y+56.,axis,1.8)
	ln(c.x-207.,c.y,c.x+207.,c.y,fade(SKYWARD,.4*light),1.2)
	for s in [-1.,1.]:
		var x=c.x+s*42.
		ln(x,c.y-9.,x,c.y+9.,a,2.)
		ln(x,c.y+s*3.,x+s*9.,c.y+s*3.,a,2.)
	if absf(shift)>52.:
		var end=c.x+signf(shift)*48.
		g.draw_dashed_line(Vector2(end,c.y+18.),Vector2(center,c.y+18.),fade(SUN,.68*light),1.65,6.)
	jewel(c.x,c.y-1.,-1.,light)
	jewel(center,c.y+1.,1.,light)
	hit("eye:lens",178.,238.,1244.,329.,live)
	var front=hit("eye:front",c.x-49.,c.y-76.,98.,77.,live)
	var half=hit("eye:half",center-50.,c.y,100.,70.,live)
	if half or holding or front:
		g.draw_arc(Vector2(center,c.y+9.),50.,.41,PI-.41,32,axis,2.6,true)
	if holding and absf(q)<.5:
		g.draw_arc(c,55.,0.,TAU,54,a,1.57,true)
	var where="松手，让两面合成一颗红菱" if holding and absf(q)<.5 else "下半枚向右" if q<0 else "下半枚向左"
	if not live:return
	if not holding and not g.keyboard and g.cfg.motion:
		var u=fmod(now,2.16)/2.16
		if u<.79:
			var f=smoothstep(.0,.79,u)
			disc(lerpf(center,c.x,f),c.y+20.,3.8,fade(PEARL,sin(f*PI)))
	for s in [-1.,1.]:
		var x=c.x+s*319.
		var hot=hit("eye:left" if s<0 else "eye:right",x-44.,c.y-32.,88.,76.)
		arrow(x,c.y+3.,SUN if hot else PALE,1.66,s<0)
	center_text(where,c.y+287.,holding and absf(q)<.5)
	var caption="两层还没重合。这时连成一线，也可能看错一格。" if miss>0. else "看红菱落在蓝窗里的倒影。两半合拢，视线才正对刻度。"
	fit(caption,92.,778.,1003.,25,SUN if miss>0. else PAPER,"bold")
	fit("左右拖动蓝窗，或点下半枚红菱。方向键和滚轮可微调。",92.,829.,996.,19,PALE)
	right("前层固定     /     后层随视线移动",993.,829.,517.,18,LIT,"bold")

func center_text(t,y,done):
	center(t,477.,y,646.,26,COOL if done else PEARL,"heading")

