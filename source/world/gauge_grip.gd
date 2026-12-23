extends "res://ui/ink.gd"
# The forearm and the tool rotate about the contact chord, independent of
# camera magnification. The sprite's two fingertip pads are our constraints.
const REST=[Vector2(141.,1556.),Vector2(752.,1558.)]
const PINCH=[Vector2(143.,1508.),Vector2(690.,1535.)]
const HOLD=.245
const DOCK=1.405
const OUT=1.71
const LATE=1.485
const OFFSET=157.
const Bed=preload("res://world/seat_photo.gd")
const SHADOW=Color("342248")
const SKIN=Color("f9f1ff")
var last_a=Vector2.ZERO
var last_b=Vector2.ZERO
var pose_error=0.
var samples=0
static func pad(side):
	return Vector2(float(side)*OFFSET,-4.)

func grasp(center,scale=1.,angle=.0,lit=true,retreat=.0,wide=1.,sight=false,partner=false,mirror=false):
	# No continuous squash or stretch of individual fingers. The change in
	# projection during the move to the drawer applies to the whole shot.
	var half_width=OFFSET*scale*wide
	var contacts=REST if sight else PINCH
	var thumb=contacts[0]
	var finger=contacts[1]
	if mirror:
		# Palm facing up belongs to the left hand. The other hand reaches
		# across it with the thumb on the opposite side of the grip.
		var left_index=Vector2(-finger.x,finger.y)
		finger=Vector2(-thumb.x,thumb.y)
		thumb=left_index
	var align=angle-(finger-thumb).angle()
	var s=2.*half_width/thumb.distance_to(finger)
	var axis=Vector2.RIGHT.rotated(angle)
	var contact=center+Vector2(0.,-4.*scale*wide).rotated(angle)
	var p=contact+Vector2(48.,-462.)*retreat*scale
	var pivot=p-((thumb+finger)*.5).rotated(align)*s
	var tex=g.tex("grip20" if sight else ("holdj21" if partner else "pinch20"))
	if tex==null:return
	var actual=pivot+thumb.rotated(align)*s
	var other=pivot+finger.rotated(align)*s
	if retreat<.0001 and g.is_replay:
		pose_error=maxf(pose_error,maxf(actual.distance_to(contact-axis*half_width),other.distance_to(contact+axis*half_width)))
		last_a=actual
		last_b=other
		samples+=1
	if retreat<.064:
		for hand in [actual,other]:
			g.draw_set_transform(hand+Vector2(1.,7.)*scale,angle,Vector2(1.,.28)*scale*wide)
			disc(.0,.0,22.,fade(SHADOW,.38*(1.-retreat/.064)))
	g.draw_set_transform(pivot,align,Vector2(-s if mirror else s,s))
	g.draw_texture(tex,Vector2.ZERO,SKIN if lit else Color("e0dafa"))
	g.draw_set_transform(Vector2.ZERO)
func carry(pos,t,opening,closing):
	var rising=1.-smoothstep(.0,HOLD,opening) if opening>=0. else smoothstep(DOCK,OUT,closing)
	var wide=Bed.chord(t)/OFFSET
	grasp(pos,1.,Bed.angle(t),true,rising,wide)

func badge(pos,label,tone,size):
	# Keep the reading legible even when a dark nail shadow crosses it.
	var w=measure(label,size,"bold")+36.
	var x=pos.x-w*.5
	var y=pos.y-32.
	var pts=PackedVector2Array([Vector2(x+7,y),Vector2(x+w,y),Vector2(x+w,y+35),Vector2(x+w-7,y+42),Vector2(x,y+42),Vector2(x,y+7)])
	g.draw_colored_polygon(pts,Color("0a143def"))
	ln(x-1,y+9,x-1,y+38,tone,2.)
	center(label,x,pos.y,w,size,tone,"bold")

