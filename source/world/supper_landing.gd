extends "res://ui/ink.gd"
# Close inserts share the exact 1672 by 941 camera gate. Use local coordinates
# for the switched pools of light so that wet highlights stay on the tread.
var bounds=Rect2()
var unit=1.
var treads
const GATE=Vector2(1672,941)

func open_gate(image,zoom,bias,tint=Color.WHITE):
	unit=maxf(W/GATE.x,H/GATE.y)*zoom
	bounds=Rect2((Vector2(W,H)-GATE*unit)*bias,GATE*unit)
	draw_tex(image,bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y,tint)
	g.draw_set_transform(bounds.position,.0,Vector2(unit,unit))

func line_glow(a,b,power,radius=1.):
	if power<=.0:return
	for i in [3,2,1,0]:
		var d=[2.,6.,17.,42.][i]*radius
		var c=fade([Color("fff0c3"),Color("ffc986"),Color("ffb562"),Color("ee863f")][i],power*[.97,.6,.21,.066][i])
		ln(a.x,a.y,b.x,b.y,c,d)

func cuff(age):
	var t=age if g.cfg.motion else 2.6
	var w=1.-smoothstep(.07,1.47,t)
	var heat=smoothstep(.16,.68,t)
	var low=Color("969fc4").lerp(Color.WHITE,heat)
	open_gate("cufflight22",1.082+.487*w,Vector2(.639-.567*w,.52+.42*w),low)
	var lamp=Color("ffab5f")
	if heat<1.:
		var edge=[Vector2(47,0),Vector2(469,0),Vector2(467,466),Vector2(472,588),Vector2(332,646),Vector2(246,636),Vector2(174,682),Vector2(158,705),Vector2(104,776),Vector2(48,690)]
		poly(edge,fade(Color("171f3c"),.54*(1.-heat)))
	var glow=smoothstep(.2,.43,t)*(1.-smoothstep(.57,1.89,t))*.63+.085*heat
	for p in [Vector2(145,0),Vector2(282,45),Vector2(369,78),Vector2(429,189),Vector2(423,342),Vector2(419,487)]:
		var d=(p-Vector2(133,692))
		line_glow(Vector2(137,681),Vector2(137,681)+d*.68,glow*.51,.94)
	for seg in [[388,758,449,709],[458,661,495,629],[532,600,641,529],[808,464,872,399],[923,524,953,515],[1064,478,1088,474]]:
		line_glow(Vector2(seg[0],seg[1]),Vector2(seg[2],seg[3]),glow,.56)
	var v=clampf((t-.37)/.56,0.,1.)
	var fold=Vector2(1062,458)+Vector2(16.,-4.)*v
	poly([Vector2(1051,480),fold,Vector2(1077,456),Vector2(1086,473)],fade(lamp,(.32+.47*sin(v*PI))*heat))
	g.draw_set_transform(Vector2.ZERO)
	g.stage.drizzle(Rect2(bounds.position+Vector2(706,14)*unit,Vector2(79,181)*unit),16,.86,.84)
	if g.cfg.motion:g.stage.dust(Rect2(112,25,721,546),SUN,14)

func pools(t):
	var warm=1.-smoothstep(1.878,1.968,t)
	if warm<.001:return
	var amber=Color("ffbf77")
	var core=Color("ffe7ad")
	var past=1.-smoothstep(.69,.83,t)
	line_glow(Vector2(1394,123),Vector2(1633,304),warm,1.67)
	poly([Vector2(1401,142),Vector2(1630,314),Vector2(1557,568),Vector2(1411,489),Vector2(1299,388)],fade(amber,.106*warm))
	poly([Vector2(840,434),Vector2(688,528),Vector2(441,701),Vector2(775,902),Vector2(885,856),Vector2(837,810),Vector2(898,735),Vector2(821,635)],fade(amber,.10*warm))
	poly([Vector2(1163,548),Vector2(1404,940),Vector2(1190,941),Vector2(1148,766)],fade(amber,.135*warm))
	for pts in [[706,401,555,633],[623,428,485,617],[548,451,425,577],[483,469,379,563],[414,485,320,557]]:
		var edge=clampf((pts[0]-380.)/300.,.0,1.)
		line_glow(Vector2(pts[0],pts[1]),Vector2(pts[2],pts[3]),warm*(.391*edge+.46*past),.65)
	for pts in [[1121,220,1189,239],[1243,320,1277,370],[1277,371,1284,409],[1412,473,1672,655],[872,438,909,459],[997,126,1083,174],[1086,94,1114,138]]:
		line_glow(Vector2(pts[0],pts[1]),Vector2(pts[2],pts[3]),warm*.533,.61)
	for j in range(38):
		var pos=Vector2(546.+fmod(92.65*j,250.),610.+fmod(65.37*j,125.))
		var len1=4.+fposmod(j*17.,41.)
		ln(pos.x-len1*.66,pos.y,pos.x+len1,pos.y-1.,fade(core,.22*warm*(1.1+sin(5.*j+t*13.))),.8+fmod(j,3.))
	gradient(1347,-37,376,391,fade(amber,.0),fade(amber,.115*warm),true)

func wet(x,y,age,flow,scale1):
	if not g.cfg.motion:return
	var u=fposmod(age*flow+x*.067+y*.591,1.)
	var p=bounds.position+Vector2(x,y)*unit
	var r=(3.+37.*sqrt(u))*unit*scale1
	g.draw_set_transform(p,.0,Vector2(1.,.345))
	var d=fade(Color("bed5fc"),.51*pow(1.-u,1.73))
	g.draw_arc(Vector2.ZERO,r,.38,4.7,32,d,1.79*scale1,true)
	g.draw_arc(Vector2.ZERO,r*.64,-.82,1.74,26,d,1.2*scale1,true)
	if u<.13:
		var h=sin(PI*u/.13)
		disc(.0,-h*38.,1.26*scale1,fade(PAPER,h*.74))
	g.draw_set_transform(Vector2.ZERO)

func landing(age):
	var t=age if g.cfg.motion else 3.
	if not treads:treads=preload("res://world/wet_stair.gd").new(g)
	if t<treads.CUT:
		treads.draw(t)
		return
	var near1=1.-smoothstep(1.45,3.87,t)
	var bias=Vector2(.585,.432)
	var z=1.+.087*near1
	open_gate("landing22",z,bias)
	pools(t)
	g.draw_set_transform(Vector2.ZERO)
	if not g.cfg.motion:return
	g.stage.layer.wavelets(bounds,t,Vector2(.025,.25),Vector2(.172,.067),Color("efaa6f"),33)
	g.stage.layer.wavelets(bounds,t,Vector2(.331,.158),Vector2(.128,.053),Color("b3baf0"),16)
	for i in range(22):
		var p=Vector2(602.+fmod(i*69.61,201.),527.+fmod(i*51.7,222.)) if i<12 else Vector2(1165.+fmod(i*23.,118.),814.+fmod(i*94.71,113.))
		wet(p.x,p.y,t,.66+fmod(i*7.937,.75),.44+fmod(i*2.271,.56))
	g.stage.drizzle(Rect2(0,0,W,H),197,1.25,1.66)
	g.stage.drizzle(Rect2(46,16,576,474),75,1.01,1.41)

func at_stair_turn(age,album):
	var t=age if g.cfg.motion else 1.14
	var settle=1.-smoothstep(.014,.84,t)
	open_gate("lastcall22",1.+.046*settle,Vector2(.562,.37))
	g.draw_set_transform(Vector2.ZERO)
	var v=g.tex("lastcall22speech")
	var closed=g.cfg.motion and ((t>.814 and t<.951) or (t>3.79 and g.stage.acting.blink_at("x")))
	var vocal=g.vocals.current!="" and not album and not g.s.is_empty()
	var talking=g.stage.acting.utter("x") if vocal else (t>.08 and t<2.11 and fmod(t*.944+.023*sin(t*7.),.207)<.13 and (t<.42 or t>.57))
	if v and g.cfg.motion:
		for patch in [Rect2(788,176,90,76),Rect2(945,247,156,98),Rect2(780,376,135,95)]:
			if (patch.position.y>355. and not talking) or (patch.position.y<355. and closed):
				g.stage.acting.composite(v,patch,Rect2(bounds.position+patch.position*unit,patch.size*unit),Color.WHITE,false)
	if not g.cfg.motion:return
	g.stage.layer.wavelets(bounds,t,Vector2(.036,.047),Vector2(.212,.235),Color("ffc182"),21)
	g.stage.drizzle(Rect2(0,0,637,881),111,.99,1.63)
	g.stage.drizzle(Rect2(0,0,W,H),38,1.48,2.)
	for seed in [Vector2(586,258),Vector2(1450,441),Vector2(964,506),Vector2(508,701),Vector2(330,598)]:
		var f=fposmod(t*.51+seed.x*.015,1.)
		if f>.36:continue
		var p=bounds.position+(seed+Vector2(-f*7.,f*f*1910.))*unit
		var alpha=.5+.33*sin(PI*f/.36)
		ln(p.x,p.y-5.-f*16.,p.x,p.y,fade(Color("ddf4ff"),alpha*.65),1.61)
		disc(p.x,p.y,2.37,fade(LIT,alpha))
		disc(p.x-.55,p.y+.45,.96,PAPER)
