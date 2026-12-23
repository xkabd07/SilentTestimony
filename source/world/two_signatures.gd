extends "res://world/binder.gd"
# Both parties have an independent return field. The plate stays unsigned:
# the actual decision happens only after the checks on the two adjacent desks.
const WATCH=Color("984142")
const PEN=Color("354061")
const BOUNDS=Vector2(1672.,941.)
const ACTORS={
 "b":[
	[Rect2(512,355,140,57),Rect2(680,334,54,58),Rect2(654,480,73,49)],
	[Rect2(510,380,144,52),Rect2(675,359,57,56),Rect2(646,500,73,49)]],
 "j":[
	[Rect2(1005,234,73,67),Rect2(1086,148,129,91),Rect2(1121,314,107,69)],
	[Rect2(1009,248,73,58),Rect2(1092,169,129,85),Rect2(1117,324,107,69)]]}
var turn=.0
var at_rest=false
var gaze=""
var voice=""
var fingerprint=""
func cel(source,uv,spot,placement):
	var ratio=placement.size/BOUNDS
	var screen=Rect2(placement.position+spot.position*ratio,spot.size*ratio)
	g.stage.acting.composite(g.tex(source),uv,screen,Color.WHITE,false)

func face(d,n,t,album):
	# The two key poses include a slight, separately inked tilt of each head.
	var low=(n==3 and t<.54) or (n==4 and t>=3.17) or n>4
	var down=1 if low else 0
	var pic="cospeak20" if low else "coauthor20"
	var pull=smoothstep(.0,4.51,d.now) if g.cfg.motion else 1.
	var lens=1.067-.038*pull if n<=4 else 1.006
	d.draw_cel(pic,.49+.015*pull,.437,lens,.449)
	gaze="on_page" if low else "to_partner"
	voice=""
	var count=0
	for actor in ACTORS:
		var blinking=g.cfg.motion and g.stage.acting.blink_at(actor)
		if g.cfg.motion and album:blinking=absf(t-1.34-1.81*count)<.074
		var speak=g.cfg.motion and not album and g.stage.acting.utter(actor)
		if speak:voice=actor
		var cells=ACTORS[actor]
		if blinking:
			for j in 2:cel("coquiet20",cells[0][j],cells[down][j],d.loc)
		if not speak:
			# An answering half-smile lasts one beat, then work resumes.
			if not (actor=="j" and n==4 and not low and t<.56):
				cel("coquiet20",cells[0][2],cells[down][2],d.loc)
		elif not low:cel("cospeak20",cells[1][2],cells[0][2],d.loc)
		count+=1
	if g.cfg.motion and not low:
		d.shine(.278,.353,LIT,.18)
		d.shine(.817,.286,SUN,.16)
	if n==3 and g.cfg.motion and absf(t-.54)<.145:
		var closing=1.-absf(t-.54)/.145
		gradient(0,0,W,H,fade(BACK,.045*closing),fade(BACK,.065*closing))

func print_footer():
	var split=Color("ad956f")
	txt("望 津    /    重 建 附 件",181.,244.,37,PEN,"heading")
	right("B-114     ·     11842.10.14",771.,247.,713.,31,PEN,"mono")
	ln(174.,279.,1490.,279.,split,3.)
	for i in 2:
		var x=178.+688.*i
		txt(["检材号","到场自述"][i],x,357,32,PEN,"bold")
		if not i:txt("B-114",x+235.,357,33,PEN,"mono")
		ln(x,383.,x+602.,383.,split,1.6)
		txt(["重建意见","程序意见"][i],x,473,32,PEN,"bold")
		ln(x,499.,x+602.,499.,split,1.6)
		txt("签 名",x,627,32,PEN,"serif")
		ln(x+110.,627.,x+401.,627.,PEN,2.8)
		frame(x+452.,564.,144.,79.,WATCH,3.8)
		center("退 回",x+456.,616.,136.,31,WATCH,"bold")
		for j in 3:
			var pos=x+(j*18.)
			ln(pos,677.,pos+12.,688.,split,3.)
	txt("未签署",178.,726.,27,PEN,"serif")
	right("01  /  01",1241.,729.,242.,27,PEN,"mono")

func footer(d,t):
	d.draw_cel("quietfile20")
	var grip=smoothstep(.03,.46,t)
	turn=smoothstep(.47,1.69,t)
	var release=smoothstep(1.85,2.88,t)
	var rebound=.011*sin((t-1.69)*19.)*exp(-maxf(.0,t-1.69)*8.) if t>=1.69 else .0
	var angle=lerpf(-.351,.003,turn)+rebound
	var center_sheet=Vector2(840.,393.).lerp(Vector2(799.,387.),turn)
	var scale=.758
	var origin=center_sheet-(BOUNDS*.5).rotated(angle)*scale
	place(origin+Vector2(8.,12.),angle,scale)
	draw_tex("courtcounter20",0,0,BOUNDS.x,BOUNDS.y,Color(.055,.066,.143,.73))
	place(origin,angle,scale)
	draw_tex("courtcounter20",0,0,BOUNDS.x,BOUNDS.y)
	print_footer()
	restore()
	# Index contact remains fixed in local sheet coordinates up to release.
	# The wrist takes a longer arc than the index. It cannot cross the spring.
	var touch=origin+Vector2(1350.,386.).rotated(angle)*scale
	var fly=(1.-grip)+release
	var wrist=angle*.76+.027+.135*fly
	touch+=Vector2(397.,-44.)*fly
	var hand_scale=.417+.012*fly
	at_rest=release>=.998
	if not at_rest:
		place(touch+Vector2(5.,8.)+Vector2(12.,28.)*fly,wrist,hand_scale)
		draw_tex("pagetouch20",-83,-573,BOUNDS.x,BOUNDS.y,Color(.071,.063,.22,.39-.18*fly))
		place(touch,wrist,hand_scale)
		draw_tex("pagetouch20",-83,-573,BOUNDS.x,BOUNDS.y)
		restore()

func shot(d,n,t,album):
	if n==5:footer(d,t if g.cfg.motion else 3.)
	else:face(d,n,t,album)
	d.cel_key="coauthor20"
