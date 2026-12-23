extends "res://world/binder.gd"
# Single visual vocabulary across the cabinet, scene, work surface and evidence file.
const KIT=[Rect2(52,33,680,654),Rect2(746,21,556,675),Rect2(1314,177,845,418)]
const HELPERS=[Rect2(6,23,644,668),Rect2(672,258,824,235),Rect2(1514,159,658,375)]
const PORTS={"clock":0,"med":1,"cut":2}
const SITE=[2.2,3.1,4.2]
const REF=[2.1,3.0,4.2]
const END_BLUE=Color("303e78")
const VIOLET=Color("daaaff")
const OPAL=Color("d2e9ff")
const CHALK=Color("ffeacb")
const DARK_BLUE=Color("092347")
const COPPER=Color("c27a47")
const PETROL=Color("205471")
const SHIFT=Color("69d5ff")
const VELLUM=Color("f9eed6")
const CELL=Color("715133")
const CARDINAL=Color("a84535")

func token(n,p,span,rotate=.0,lum=Color.WHITE,tool=false):
	var src=(HELPERS if tool else KIT)[n]
	var out=src.size*(span/maxf(src.size.x,src.size.y))
	place(p,rotate)
	image_part("assaylens" if tool else "assaykit",src,Rect2(-out*.5,out),lum)
	restore()

func three_marks(p,scale_,active=-1,print_mark=false):
	for i in 3:
		var q=p+Vector2(-177.+181.*i,-3.)*scale_
		g.draw_set_transform(q,.0,Vector2(scale_,scale_))
		var h=23.+float(i)*6.
		g.draw_arc(Vector2.ZERO,h+2.3,0.32,2.91,22,Color("c38359"),6.,true)
		g.draw_arc(Vector2.ZERO,h,.4,2.84,22,Color("210f20"),SITE[i]*1.8,true)
		g.draw_arc(Vector2.ZERO,h-3.,.58,1.56,17,Color("65352f"),2.,true)
		if print_mark:disc(-h,7.,3.,CHALK)
		if active==i:corner(-h-8.,-6.,2.*h+17.,h+17.,MINT,9.)
		restore()

func field(r,seen,sec):
	var f=r.size.x/1859.
	var k=g.cfg.motion
	var q=r.position+Vector2(306.,431.)*f
	var theta=sin(.61*sec)*.055 if k else .0
	var blue=Color("b6cdf2")
	var active=not seen.has("clock")
	token(0,q,143.*f,theta if active else PI*.5,Color.WHITE if active else blue)
	if active:
		var spot=q+Vector2(0.,-67.*f).rotated(theta)
		disc(spot.x,spot.y,3.2*f,LIT)
	var base=r.position+Vector2(748.,432.)*f
	disc(base.x,base.y,6.*f,END_BLUE)
	token(1,base-Vector2(.0,60.*f),135.*f,.0,Color.WHITE if not seen.has("med") else blue)
	var sp=r.position+Vector2(1384.,441.)*f
	var slide=posmod(int(sec*4.),28) if k else 0
	var off=23.*f if seen.has("cut") else .0
	sp.y-=off
	token(2,sp,239.*f,.0,blue if seen.has("cut") else Color.WHITE)
	three_marks(sp,f*239./845.)
	if k and slide>0 and slide<13 and not seen.has("cut"):
		var x=sp.x+f*(-116.+slide*16.)
		ln(x,sp.y-29.*f,x-10.*f,sp.y+28.*f,fade(SNOW,.45),2.6*f)
	for i in range(3):
		var axis=r.position+Vector2(1424.+i*172.,172.)*f
		var end=axis+Vector2(159.,122.)*f
		if k:
			var roll=sin(sec*.48+i)*.5+.5
			var rays=[axis,axis+Vector2(16,0)*f,end+Vector2(22+22.*roll,0)*f,end]
			poly(rays,fade(OPAL,.043+.059*roll))
	if k:
		var boat=r.position+Vector2(400.+fposmod(sec*13.,191.),142.-19.*sin(sec*.142))*f
		path([boat,boat+Vector2(-3.,4.)*f,boat+Vector2(-13.,5.)*f,boat+Vector2(-17.,.0)*f,boat],END_BLUE,1.8*f)
		ln(boat.x-24.*f,boat.y+1*f,boat.x-78*f,boat.y+2.*f,fade(PAPER,.46),1.16)

func backdrop():
	env("assaytable")
	gradient(1019,115,210,635,fade(DARK_BLUE,0.),fade(DEEP,.9),true)
	rect(1229,115,W-1229,635,fade(DEEP,.9))
	gradient(1111,79,489,36,fade(DEEP,.0),fade(DEEP,.75))
	gradient(1111,750,489,39,fade(DEEP,.75),fade(DEEP,.0))
	rect(0,75,W,84,fade(DEEP,.63))
	gradient(0,159,W,36,fade(DEEP,.63),fade(DEEP,.0))
	gradient(0,674,W,131,fade(DEEP,.0),fade(DEEP,.77))

func inspection_mark(name_,p,rad,tone=SUN,point=true):
	var lit=hit(name_,p.x-rad,p.y-rad,2.*rad,2.*rad)
	if not lit and not g.cfg.help:return lit
	var a=9.*sin(g.time*2.86) if g.cfg.motion else .0
	var hue=MINT if lit else tone
	for j in 2:
		var ang=(1. if j==0 else -1.)*PI*.5
		g.draw_arc(p,rad*.81+2.1,ang-.47+a*.011,ang+.47+a*.011,21,fade(BACK,.67),6.,true)
		g.draw_arc(p,rad*.81,ang-.47+a*.011,ang+.47+a*.011,21,hue,2.2,true)
	if point:dia(p.x,p.y,5.4,hue,lit)
	return lit

func sweep_arrow(a,b,c=SUN):
	var axis=b-a
	var tip=a+axis*(.78+.16*sin(3.2*g.time)) if g.cfg.motion else b
	var off=axis.normalized()
	var q=off.orthogonal()
	g.draw_dashed_line(a,tip,c,2.,7.)
	path([tip-9.*off+q*6.,tip,tip-9.*off-q*6.],c,2.4)

func stamp_oval(p,words,ink_=SEA):
	place(p,-.125)
	flake(0,0,34.,ink_)
	center(words,-33,7,66,18,ink_,"bold")
	restore()

