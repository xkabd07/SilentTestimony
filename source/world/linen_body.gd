extends RefCounted
# Torso and skull are one complete hand-inked view per gaze. There is no
# head cut at the clavicle. The upper sleeve covers the full shoulder joint.
const BODY=[
	[Rect2(229,1,192,502),Vector2(330.,431.)],
	[Rect2(666,3,225,500),Vector2(764.,431.)],
	[Rect2(226,512,211,507),Vector2(320.,947.)],
	[Rect2(650,514,239,506),Vector2(781.,947.)]
]
var bowed=false
var terminal=Vector2.INF
func part(a,image,area,anchor,mount,angle,sc,shade):
	var local=Transform2D(angle,sc,0.,mount)
	a.g.draw_set_transform_matrix(a.model*local)
	a.g.draw_texture_rect_region(image,Rect2(area.position-anchor,area.size),area,shade,false,true)
	return local

func upper(a,hip,tilt,neck,observer,shade):
	var pitch=neck-tilt
	if not a.inspection or pitch<.104:bowed=false
	elif pitch>.213:bowed=true
	var x=2 if observer<0. else 0
	var piece=BODY[x+int(bowed)]
	# Raise the chin by extending the back slightly, never by breaking
	# the collar line. The primary sleeve remains attached to this axis.
	var cloth=Vector2(1.889*observer,1.889)
	part(a,a.g.tex("linen23"),piece[0],piece[1],hip,tilt,cloth,shade)

func arm(a,shoulder,elbow,wrist,first,next,palm,near,shade):
	var art=a.g.tex("linen23")
	var close=near and a.inspection and a.gesture=="touch" and a.touch.kind in ["lift","grip","page","guide"] and a.action>=a.span*.41
	var src=Rect2(1190.,860.,92.,141.) if close else Rect2(1193.,351.,93.,143.)
	var axis=Vector2(1231.,875.) if close else Vector2(1232.,368.)
	var pad=Vector2(1257.,984.) if close else Vector2(1240.,485.)
	var local=pad-axis
	var theta=palm+PI*.5-local.angle()
	var q=part(a,art,src,axis,wrist,theta,Vector2.ONE*(145./local.length()),shade)
	if near:terminal=a.model*(q*local)
	# The forearm emerges from under the rolled cuff. Outer and inner
	# sleeves share a single elbow cap, forearm and hand lengths are fixed.
	a.cap(elbow,46.,Color("aaaabd")*shade)
	part(a,art,Rect2(1180.,202.,110.,161.),Vector2(1231.,228.),elbow,next,Vector2(1.54,241./140.),shade)
	part(a,art,Rect2(1178.,18.,115.,232.),Vector2(1233.,68.),shoulder,first,Vector2(1.62,274./160.),shade)
