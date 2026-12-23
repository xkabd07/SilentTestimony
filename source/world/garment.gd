extends RefCounted
# Leg clothing is bound to a hip / knee / ankle chain. One strip of fabric
# carries the ink from belt to cuff. At a bend, the outer seam goes around
# the patella while the inseam tucks into the free space behind the knee.
# The two bones and the toes are never independently scaled to fit a pose.
const ROWS=[-1.094,-1.,-.80,-.57,-.42,-.312,-.214,-.142,-.071,.0,.071,.142,.214,.312,.42,.57,.80,.901,.955,1.]
const STATIONS=[-1.,-.692,-.34,.0,.44,.73,1.]
var dark=PackedColorArray()
var pos=PackedVector2Array()
var uv=PackedVector2Array()
var idx=PackedInt32Array()
var bare
var station=[]
var registry=[]
var profile=""
const RIB=109.
const PANEL=88.

func bind(key,atlas):
	if profile==key:return
	profile=key
	bare=key=="sleeprig"
	var count=ROWS.size()*STATIONS.size()
	pos.resize(count)
	uv.resize(count)
	dark.resize(count)
	idx.clear()
	station.clear()
	registry.clear()
	var tile=atlas.get_size()
	var half_width=RIB if bare else PANEL
	var side=1.015 if bare else 1.145
	for x in STATIONS:station.append(x*half_width*side)
	for r in ROWS.size():
		var u=ROWS[r]
		var row=r*STATIONS.size()
		var centre=(1481. if bare else 1456.)
		# The cuff settles just below the ankle bone. Bare feet are
		# painted first, the leggings cover the trimmed top of the ankle.
		var v=lerpf(34.,373.,1.+u) if u<0. else 373.+(352. if bare else 350.)*u
		if bare:centre+=2.*maxf(.0,-u)
		for c in STATIONS.size():
			var i=row+c
			uv[i]=Vector2(centre+half_width*STATIONS[c],v)/tile
			if r>0 and c>0:
				var j=i-STATIONS.size()
				idx.append_array(PackedInt32Array([j-1,j,i,j-1,i,i-1]))
		registry.append(smoothstep(.0,.36,absf(u)))

func leg(g,atlas,hip,knee,ankle,rotation,tint):
	var thigh=knee-hip
	var shin=ankle-knee
	var a=thigh.normalized()
	var b=shin.normalized()
	var e=a.orthogonal()
	var f=b.orthogonal()
	var mid=(e+f).normalized()
	var flex=clampf(e.angle_to(f),.0,2.68)
	var k=tan(flex*.5)
	var raise=smoothstep(.07,1.12,flex)
	var cuff=Vector2.RIGHT.rotated(rotation)
	var inside_cap=minf(thigh.length(),shin.length())*.72
	for row in ROWS.size():
		var t=ROWS[row]
		var off=row*STATIONS.size()
		var spin_axis=mid.lerp(e if t<.0 else f,registry[row]).normalized()
		var q=clampf(absf(t),.0,1.)
		var midline=knee+(thigh if t<.0 else shin)*t
		var rounded=midline
		# Give the outside of the knee a finite radius even as the
		# quadriceps shorten. This curve is tangent to each straight bone.
		var patch=.209 if bare else .154
		if q<patch:
			var v=.5+.5*t/patch
			rounded=knee+patch*(v*v*shin-(1.-v)*(1.-v)*thigh)
		var cuff_weight=.42*smoothstep(.78,1.,t)
		var outside=spin_axis.lerp(cuff,cuff_weight).normalized()
		var axis=e if t<.0 else f
		var direction=-a if t<.0 else b
		var fade=(1.-smoothstep(.0,.94,q))
		for col in STATIONS.size():
			var x=station[col]
			if x<.0:
				# Contract only the inner half of each cross-section.
				# Stop the fold before the cloth can meet the thigh socket.
				var tuck=minf(inside_cap,-x*k)*fade
				var align=line_blend(STATIONS[col])
				pos[off+col]=midline.lerp(rounded,align)+axis.lerp(cuff,cuff_weight).normalized()*x+direction*tuck
			else:
				pos[off+col]=rounded+outside*x
			var shadow=1.-maxf(.0,-STATIONS[col])*raise*(1.-smoothstep(.0,.26,q))*.32
			dark[off+col]=Color(tint.r*shadow,tint.g*shadow,tint.b*shadow,tint.a)
	RenderingServer.canvas_item_add_triangle_array(g.get_canvas_item(),idx,pos,dark,uv,PackedInt32Array(),PackedFloat32Array(),atlas.get_rid())
	if bare and raise>.016:
		var ink=Color(.07,.059,.152,.34*raise)
		var fold=knee-mid*37.*raise
		var down=-mid.orthogonal()
		var rib=fold-mid*(41.+15.*raise)
		var corner=fold+mid*29.+down*5.
		g.draw_colored_polygon(PackedVector2Array([rib-down*8.,corner,rib+down*6.,rib+mid*4.]),ink)
		g.draw_colored_polygon(PackedVector2Array([rib+down*14.,fold+mid*3.+down*6.,rib+down*28.]),Color(ink,.20*raise))

func line_blend(q):return smoothstep(-.59,.0,q)

# A short chain of coat panels shares the rigid chest root. Fabric below
# the pockets falls under gravity and trails the pelvis' acceleration.
const SEAMS=[5.,489.,561.,614.,671.,736.,808.,886.]
var hem_angle=.0
var hem_rate=.0
var tail_index=PackedInt32Array()
var tail_uv=PackedVector2Array()
var tail_tint=PackedColorArray()
var fabric=PackedVector2Array()
func clear():
	hem_angle=.0
	hem_rate=.0

func follow(dt,phase,travel,enabled):
	if not enabled:
		clear()
		return
	var time=clampf(dt,.0,.09)
	var impulse=clampf(travel,.0,1.35)
	var swing=impulse*(.127+.052*sin(TAU*phase-.54)+.028*cos(2.*TAU*phase))
	# Use substeps for 15 Hz replay as well as 60 Hz movement.
	for n in 6:
		hem_rate+=((swing-hem_angle)*161.-hem_rate*13.6)*time/6.
		hem_angle+=hem_rate*time/6.
	hem_angle=clampf(hem_angle,-.044,.26)

func coat(g,atlas,hip,angle,shade,bend):
	if tail_uv.is_empty():
		fabric.resize(SEAMS.size()*2)
		tail_tint.resize(SEAMS.size()*2)
		var size=atlas.get_size()
		for i in SEAMS.size():
			var y=SEAMS[i]
			tail_uv.append(Vector2(475.,y)/size)
			tail_uv.append(Vector2(968.,y)/size)
			var n=i*2
			if i>0:tail_index.append_array(PackedInt32Array([n-2,n-1,n,n,n-1,n+1]))
	var last_y=SEAMS[0]
	var spine=hip+Vector2(.0,(last_y-611.)*1.02).rotated(angle)
	for i in SEAMS.size():
		var y=SEAMS[i]
		var u=smoothstep(510.,858.,y)
		var theta=angle+u*(hem_angle-angle*.64+bend*.046)
		var step=Vector2.DOWN.rotated(theta)*(y-last_y)*1.02
		spine+=step
		last_y=y
		# Each horizontal seam rotates less than its carrier bone. The
		# leading and trailing corners stay continuous at the waist.
		var rail=Vector2.RIGHT.rotated(lerpf(angle,theta,.66))*1.09
		fabric[i*2]=spine-rail*320.
		fabric[i*2+1]=spine+rail*173.
		tail_tint[i*2]=shade
		tail_tint[i*2+1]=shade
	RenderingServer.canvas_item_add_triangle_array(g.get_canvas_item(),tail_index,fabric,tail_tint,tail_uv,PackedInt32Array(),PackedFloat32Array(),atlas.get_rid())
