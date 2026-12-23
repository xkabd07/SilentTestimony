extends "res://ui/ink.gd"
# Two independently drawn forearms. Place both inside the contact ellipse;
# the thumb passes over the fired rim and the bent fingers go underneath.
const ORIGIN=Vector2(707.,540.)
const THUMBS=[
	[Vector2(184,3),Vector2(566,3),Vector2(544,138),Vector2(442,206),Vector2(384,285),Vector2(396,382),Vector2(176,473)],
	[Vector2(1126,17),Vector2(1491,17),Vector2(1508,483),Vector2(1300,424),Vector2(1285,295),Vector2(1225,212),Vector2(1127,142)]
]
const CONTACT=[Vector2(423.,141.),Vector2(1246.,138.)]
var center_now=Vector2.ZERO
var palm_now=Vector2.ZERO

func reenact(e):
	if not g.cfg.motion:e=2.19
	return {"lift":clampf(e/1.18,0.,1.),"reach":smoothstep(1.53,2.22,e),"release":clampf((e-2.22)/1.26,0.,1.),"take":e>1.55,"phase":e,"shake":maxf(.0,e-(3.04 if e>=3.04 else 2.22 if e>=2.22 else .8 if e>.8 else -2.))}

func hand(i,at,angle,k,front=false,cast=false):
	var tx=g.tex("cuphold22")
	if not tx:return
	var tint=Color("ebddde") if i==0 else Color("fff0e6")
	var q=Vector2(838.*i,0.)
	var size=Vector2(838. if i==0 else 834.,941.)
	if cast:tint=Color(.018,.036,.082,.42)
	g.draw_set_transform(at,angle,Vector2(k,k))
	if not front:
		image_part("cuphold22",Rect2(q,size),Rect2(q-CONTACT[i],size),tint)
	else:
		var pts=PackedVector2Array()
		var uv=PackedVector2Array()
		for a in THUMBS[i]:
			pts.append(a-CONTACT[i])
			uv.append(a/tx.get_size())
		g.draw_polygon(pts,PackedColorArray([tint]),uv,tx)
	g.draw_set_transform(Vector2.ZERO)

func mist(pos,k,t):
	if not g.cfg.motion:return
	for j in range(3):
		var strip=PackedVector2Array()
		var fringe=PackedVector2Array()
		var base=pos+Vector2(-101.+j*94.,-123.+j%2*37.)*k
		for h in range(32):
			var u=h/31.
			var a=t*2.28+j*3-u*9.
			var q=Vector2(sin(a)*(5.+22.*u)+u*(29.+4.*j+19.*sin(t*.94+j)),-u*(213.+35.*j))*k
			var point=base+q
			strip.append(point)
			fringe.append(point+Vector2((16.+12.*cos(a-.61))*sin(u*PI),1.5)*k)
		for h in range(1,30):
			var color=fade(Color("fff2de"),.106*sin(PI*h/31.))
			poly([strip[h],strip[h+1],fringe[h+1],fringe[h]],color)
			ln(strip[h].x,strip[h].y,strip[h+1].x,strip[h+1].y,fade(PAPER,color.a*1.38),1.16)

func surface(pos,k,tilt,age):
	var wave=exp(-age*2.93)
	var roll=wave*sin(age*18.54)*18.
	g.draw_set_transform(pos,tilt,Vector2(k,k))
	var origin=Vector2(4.,-109.+roll*.74)
	for i in range(4):
		var center1=origin+Vector2((i%2-.5)*256.,-60.+i*48.)
		var a=.57+sin(i*.42+g.time*2.)*.18 if g.cfg.motion else .55
		var span=(.07+wave*.21)*(1. if i!=2 else .5)
		var curve=PackedVector2Array()
		for h in range(13):
			var phase=a+span*(1.-h/6.)
			curve.append(center1+Vector2(cos(phase)*282.*(1. if i%2 else -1.),sin(phase)*43.-i*roll*.56))
		g.draw_polyline(curve,fade(Color("fff5cf"),.264+.56*wave),2.9,true)
	if g.cfg.motion and wave>.016:
		for j in range(2):
			for n in range(2):
				var angle=2.345+3.153*j+.35*sin(age*16.+j)+.051*n
				var radius=1.-n*.029-.081*sin(age*13.)
				var curve=PackedVector2Array()
				for h in range(17):
					var v=angle+(h/16.-.5)*.866
					curve.append(origin+Vector2(419.*cos(v),164.*sin(v))*radius)
				g.draw_polyline(curve,fade(Color("fff2b7"),.86*wave),4.1 if n==0 else 1.72,true)
	g.draw_set_transform(Vector2.ZERO)

func resting_bowl(r,shade):
	# At the rear edge of the cloth, a handspan from the canister.
	var q=r.position+r.size*Vector2(.389,.513)
	var k=r.size.x*.0000505
	g.draw_set_transform(q+Vector2(-4.,350.*k),.0,Vector2(1.,.242))
	for i in range(5):disc(0.,0.,(279.+i*41.)*k,fade(Color("07081a"),.156-i*.021))
	g.draw_set_transform(Vector2.ZERO)
	draw_tex("soupfloat22",q.x-ORIGIN.x*k,q.y-ORIGIN.y*k,1448.*k,1086.*k,Color("eadfe3")*shade)
	mist(q,k*2.05,g.time*.65)

func paint(z,extra,t):
	var active=g.cfg.motion
	var lift=smoothstep(.05,.87,z.lift) if active else 1.
	var take=smoothstep(.0,1.,z.reach) if active else float(z.reach>.63)
	var carry=smoothstep(.06,.664,z.release) if active else float(z.release>=.4)
	var lay=smoothstep(.653,1.,z.release) if active else float(z.release>=.75)
	var age=z.shake if active else 9.
	var shiver=exp(-age*3.6)*sin(age*28.4)
	var shift=.04*sin(t*.63) if active else .0
	photo("serving22",Rect2(0,0,W,H),Color("f7f7fc"),1.+.036*(1.-carry),Vector2(.4+shift,.55))
	var origin=Vector2(439,654).lerp(Vector2(657,398),lift)+Vector2(9.,-36.)*sin(PI*lift)
	var pressed=smoothstep(.54,.97,z.lift)*(1.-take)
	origin+=Vector2(-8.-3.*shiver,31.+7.*shiver)*pressed
	origin+=Vector2(29.,-22.)*take
	origin=origin.lerp(Vector2(802.,309.),carry)+Vector2(7.,-39.)*sin(PI*carry)
	if active and z.release==0.:origin.y+=1.45*sin(2.4*t)
	center_now=origin
	var tilt=(-.035-.016*shiver)*pressed-.006*sin(PI*carry)
	var k=lerpf(.597,.557,lift)-.113*carry
	var scale_hand=.719-.056*carry
	var a=origin+Vector2(-501.,-111.).rotated(tilt)*k
	var b=origin+Vector2(496.,-107.).rotated(tilt)*k
	var leave=smoothstep(.024,.56,z.release) if active else float(carry>.0)
	a+=Vector2(-342.,500.)*leave+Vector2(-119.,269.)*smoothstep(.56,.968,z.release)
	var entry=Vector2(1339.,570.)+Vector2(119.,248.)*(1.-lift)
	b=entry.lerp(b,take)+extra+Vector2(327.,751.)*lay
	var lrot=tilt-.115-leave*.133
	var rrot=tilt+.142+(1.-take)*.138+lay*.14
	if active:
		a+=Vector2(shiver,shiver*3.)*pressed
		lrot-=.004*shiver
	palm_now=b+Vector2(5.,104.)
	var ground=origin+Vector2(-32.+30.*carry,417.*k+74.*(1.-carry))
	g.draw_set_transform(ground,-.044,Vector2(1.,.293))
	for i in range(8):
		disc(.0,.0,(149.+(i+1)*14.)*k*1.85,fade(Color("020818"),(.129-i*.011)*(.57+.65*carry)))
	g.draw_set_transform(Vector2.ZERO)
	hand(0,a+Vector2(-27.,51.),lrot,scale_hand,false,true)
	hand(1,b+Vector2(-27.,51.),rrot,scale_hand,false,true)
	hand(0,a,lrot,scale_hand)
	hand(1,b,rrot,scale_hand)
	g.draw_set_transform(origin+Vector2(-4.,13.),tilt,Vector2(k,k))
	draw_tex("soupfloat22",-ORIGIN.x,-ORIGIN.y,1448.,1086.,Color(.043,.038,.091,.53*(1.-lay)))
	g.draw_set_transform(origin,tilt,Vector2(k,k))
	draw_tex("soupfloat22",-ORIGIN.x,-ORIGIN.y,1448.,1086.,Color("fbe9e8"))
	g.draw_set_transform(Vector2.ZERO)
	surface(origin,k,tilt,age)
	hand(0,a,lrot,scale_hand,true)
	hand(1,b,rrot,scale_hand,true)
	mist(origin,k*1.61,t)
