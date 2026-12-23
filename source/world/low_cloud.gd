extends "res://ui/ink.gd"
# The two continuous window bays and the eye-level detail sample one exterior.
# Glass on the flank, interior lamp, rain and moving foreground stay separate.
const PORT="rainsound22"
const GLINT=Color("ff665e")
const PERIOD=12.55
const CABLES=[[[680.,170.],[729.,170.],[678.,333.],[732.,333.],[669.,486.],[739.,486.]],[[947.,170.],[992.,170.],[943.,333.],[998.,333.],[937.,487.],[1008.,487.]]]
const MACRO=Vector2(1672.,941.)
const OUTLINE=[
	[[738,0],[1717,0],[1661,124],[1450,196],[1246,270],[947,372]],
	[[611,0],[1821,0],[1624,426],[823,426],[794,391],[984,391],[996,378],[786,374]]]
const OBLIQUE=[
	[[[548,0],[709,0],[931,375],[884,389],[854,384]],[[1718,0],[1777,0],[1664,121]]],
	[[[472,9],[576,2],[769,368],[662,366],[612,292],[573,256]],[[1823,0],[1859,0],[1859,162],[1686,414],[1635,426]]]]
var age=.0

func update(dt):
	age=fposmod(age+dt,PERIOD)

func pulse_value(when=-1.):
	if not g.cfg.motion:return .48
	var t=fposmod((age if when<.0 else when)+1.32,PERIOD)
	return smoothstep(.0,.24,t)*(1.-smoothstep(.35,1.23,t))

func lamps(p,wh,alpha=1.,clip=PackedVector2Array(),when=-1.):
	var u=pulse_value(when)
	var z=clampf(wh.x/1600.,.23,1.16)
	for c in 2:
		for i in 6:
			var v=CABLES[c][i]
			var pt=p+Vector2(v[0],v[1])/MACRO*wh
			if not clip.is_empty() and not Geometry2D.is_point_in_polygon(pt,clip):continue
			var x=pt.x
			var y=pt.y
			disc(x,y,2.7*z,fade(Color("9b4348"),.84*alpha))
			if u<.001:continue
			var f=u*alpha
			for j in range(5):
				disc(x,y,(7.+j*5.)*z,fade(GLINT,.103*f))
			ln(x-25.*z,y,x+25.*z,y,fade(GLINT,.43*f),1.15)
			disc(x,y,5.9*z,fade(GLINT,.68*f))
			disc(x,y,3.1*z,fade(Color("ffedd7"),f))

func pane(r,i,mod=Color.WHITE):
	var side=i==0
	var dims=Vector2(1860 if side else 1859,846)
	var origin=Vector2(.665 if side else .638,-.225 if side else -.218)
	var wh=Vector2(.606 if side else .687,0.)*r.size
	wh.y=wh.x*941./1672.
	var corner_uv=r.position+origin*r.size-Vector2(wh.x*.5,0.)
	var pts=PackedVector2Array()
	var rel=PackedVector2Array()
	for pair in OUTLINE[i]:
		var p=r.position+Vector2(pair[0],pair[1])/dims*r.size
		pts.append(p)
		rel.append((p-corner_uv)/wh)
	g.draw_polygon(pts,PackedColorArray([mod]),rel,g.tex(PORT))
	g.draw_colored_polygon(pts,fade(Color("90b6d4"),.109))
	lamps(corner_uv,wh,.89,pts)
	for polygon in OBLIQUE[i]:
		var points=PackedVector2Array()
		for pair in polygon:points.append(r.position+Vector2(pair[0],pair[1])/dims*r.size)
		g.draw_colored_polygon(points,fade(Color("315f91"),.44))
