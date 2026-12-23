extends "res://ui/ink.gd"
# The two dark wells are large enough for a gloved finger. They carry the
# optional gestures. The tool and its registration marks are left visible.
const Bed=preload("res://world/seat_photo.gd")
const FLIP=Vector2(199.,248.)
const TOUCH=Vector2(610.,277.)
const STUD=Vector2(554.,660.)
const DARK_BLUE=Color("0e1430")
const TITLES=["取尺","翻面","试握","看底座"]
const LEAD=[
	"捏住两端的黄铜片，向外拖出。也可以轻点梭身。",
	"从左指窝托起弧背，翻到背面，看看哪一处还记着上月的数。",
	"从右指窝探到铜片下方。摸清两端的斜纹，再试一试回弹。",
	"沿侧轨抬起平校片。看看三只球脚怎样让它每次都落在同一处。"]

func glyph(k,p,z,c):
	g.draw_set_transform(p,.0,Vector2.ONE*z)
	match k:
		0:
			# two jaws of a hand and the lift
			for i in [-1.,1.]:
				g.draw_arc(Vector2(i*4.,3.),10.,-.89+PI*(1.-i)*.5,.89+PI*(1.-i)*.5,16,c,2.,true)
			ln(.0,12.,.0,-10.,c,2.)
			g.draw_polyline(PackedVector2Array([Vector2(-5.,-5.),Vector2(.0,-11.),Vector2(5.,-5.)]),c,2.,true)
		1:
			g.draw_arc(Vector2.ZERO,10.5,-2.62,2.39,30,c,2.1,true)
			ln(-11.,-11.,-9.,-4.,c,2.1)
			ln(-9.,-4.,-3.,-7.,c,2.1)
			ln(-14.,1.,13.,1.,c,1.8)
		2:
			for i in [-1.,1.]:
				var x=15.*i
				ln(x,0.,6.*i,0.,c,2.)
				ln(9.*i,-4.,5.*i,0.,c,2.)
				ln(9.*i,4.,5.*i,0.,c,2.)
			ln(2.,-11.,-2.,11.,c,2.3)
		3:
			for pt in [Vector2(-9.,-6.),Vector2(9.,-6.),Vector2(.0,8.)]:
				circle(pt.x,pt.y,3.,c,1.9)
			ln(-4.,-6.,4.,-6.,c,1.5)
			ln(-6.,-1.,-3.,4.,c,1.5)
			ln(6.,-1.,3.,4.,c,1.5)
	g.draw_set_transform(Vector2.ZERO)

func key(k,p,done,active):
	var col=LIT if active else MINT if done else SUN
	if active:
		for i in 2:
			g.draw_arc(p,29.,-.48+i*PI,.88+i*PI,22,Color("12172c"),4.5,true)
			g.draw_arc(p,29.,-.48+i*PI,.88+i*PI,22,col,2.3,true)
	if active or g.cfg.help:
		if k==3:disc(p.x,p.y,17.,fade(DARK_BLUE,.85))
		glyph(k,p,1.1 if active else .91,col)
	if done:
		disc(p.x+19.,p.y-11.,4.2,DARK_BLUE)
		disc(p.x+19.,p.y-11.,2.7,MINT)

func action(k,id,done=false):
	var ix=k
	if k>1 and not g.handling.ready_for("001"):ix-=1
	var x=846.+ix*167.
	var y=799.
	var hot=hit(id,x-13.,y-50.,151.,90.)
	if k==0:hot=hot or over("g_open")
	var hue=LIT if hot else PAPER if k==0 else PALE
	var tint_=MINT if done or k==0 else SUN
	var aim=Vector2(x+16.,y-2.)
	glyph(k,aim,1.14 if hot else 1.,tint_ if not hot else LIT)
	txt(TITLES[k],x+47.,y+6.,23,hue,"bold")
	if done:
		var pt=Vector2(x+60.+measure(TITLES[k],23,"bold"),y-6.)
		ln(pt.x,pt.y,pt.x+4.,pt.y+5.,MINT,2.)
		ln(pt.x+4.,pt.y+5.,pt.x+11.,pt.y-5.,MINT,2.)
	if hot:
		ln(x-2.,y+28.,x+133.,y+28.,MINT,2.4)
		dia(x-2.,y+28.,4.,MINT)
	else:
		ln(x-2.,y+28.,x+133.,y+28.,fade(PALE,.32),1.2)
	return hot

func show(dial):
	gradient(.0,.0,W,167.,fade(DEEP,.91),fade(DEEP,.0))
	gradient(.0,602.,W,160.,fade(DARK_BLUE,.0),fade(DEEP,.86))
	gradient(.0,762.,W,138.,fade(DEEP,.86),fade(DEEP,.995))
	var held=hit("g_open",169.,283.,452.,115.)
	# Leave the orientation diamond available for a simple touch.
	hit("g_open",291.,255.,208.,40.)
	held=action(0,"g_down_label") or held
	var active=0
	if dial.underside.invite():active=1
	if g.handling.drawer():active=2
	if dial.carrier.invite():active=3
	if held or g.cfg.help and active==0:
		var shade=1. if held or not g.cfg.motion else .72+.2*cos(g.time*3.)
		for side in [-1.,1.]:
			var p=Bed.CENTRE+Bed.pad(side)
			var phi=.55*PI if side<.0 else -.45*PI
			for n in 2:
				var t=phi+PI*n
				g.draw_arc(p,23.,t-.39,t+.39,14,fade(DARK_BLUE,shade),5.,true)
				g.draw_arc(p,23.,t-.39,t+.39,14,fade(LIT,shade),2.2,true)
			if held:arrow(p.x+side*38.,p.y,LIT,.8,side>0.)
	var label="随身物   /   01" if active==0 else "随身物   /   选看"
	txt(label,92.,731.,17,MINT,"bold")
	txt("折叠比对尺",88.,788.,43,PAPER,"heading")
	var note=LEAD[active] if dial.slip_time<=0. else "蓝窗承不住手指。松开，捏住两侧带斜纹的黄铜片再拖。"
	fit(note,92.,844.,734.,22,SUN if dial.slip_time>.0 else PAPER)
