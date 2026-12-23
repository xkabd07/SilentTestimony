extends "res://ui/ink.gd"
# The illuminated read surface is part of the ceramic service wall.
# Coordinates are registered to the original plate, including on a pan.
const SIZE=Vector2(1859.,846.)
const TOUCH=Vector2(956.,565.)/SIZE
const ORIFICE=Vector2(1503.,504.)/SIZE
const TRAY=Vector2(1503.,594.)/SIZE

func surface(r,progress,known,shade=Color.WHITE):
	var u=clampf(progress,.0,1.)
	var grain=g.time if g.cfg.motion else .0
	var c=Color("8cebe6")*shade
	var b=Color("ffce80")*shade
	g.draw_set_transform(r.position,.0,r.size/SIZE)
	var strength=(.73 if known else .26)+.07*sin(grain*2.)
	var opacity=lerpf(strength,1.,smoothstep(.0,.2,u))
	var finger=TOUCH*SIZE
	if u>.001:
		g.draw_arc(finger,24.,-PI*.5,TAU*u-PI*.5,42,b,2.8,true)
	if known or u>.001:
		ln(1004.,579.,1210.,579.,fade(c,.29*opacity),1.3)
		for j in 11:
			var px=1005.+j*20.
			ln(px,572.,px,576.,fade(c,opacity*.65),1.)
	# Only the cached frame is visible before the new scan is confirmed.
	var tail=1. if known else lerpf(.14,1.,smoothstep(.02,.84,u))
	var base=Vector2(1005.,582.)
	for j in 52:
		var q=(j+1)/52.
		if q>tail:break
		var p=Vector2(1005.+200.*q,582.+16.*exp(-pow((q-.58)*8.,2.)))
		g.draw_line(base,p,fade(c,opacity),2.2,true)
		base=p
	if u>.01 and u<.84:disc(base.x,base.y,2.8,b)
	if known or u>.5:
		txt("09.13",1004.,619.,17,fade(c,opacity),"mono")
		txt("1.5 mm",1128.,619.,17,fade(b,opacity),"mono")
	else:
		for n in 3:ln(1006.+n*9.,609.,1011.+n*9.,609.,fade(c,strength*2.),2.5)
	g.draw_set_transform(Vector2.ZERO)
