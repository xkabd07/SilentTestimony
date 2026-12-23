extends "res://world/assay_shared.gd"
# Geometry and unmodified ceramic parts, in the same coordinate space as the light box.
const PARTS=[Rect2(46,45,642,630),Rect2(694,125,864,456),Rect2(1580,54,574,548),Rect2(50,115,614,490),Rect2(688,103,806,512),Rect2(1549,68,571,575)]
const BONE=Color("fff2dc")
const PLUM=Color("241b3a")
const MARINE=Color("113a56")
const STONE=Color("647789")
const AZURE=Color("375996")
const LAGOON=Color("167169")
const BEIGE=Color("ecc996")
const GOLD=Color("e7a654")
const INDIGO=Color("1f3263")
const CURRENT=Color("8df0e5")
const BREAK=Color("d05a3a")
const SKYBLUE=Color("9ce5fb")
const CABLE=Color("412b3c")
const ASH=Color("8c8ea3")

func kit(n,pt,side,rot=.0,modulate=Color.WHITE):
	var a=PARTS[n]
	var sz=a.size*side/maxf(a.size.x,a.size.y)
	var pivot=(Vector2(359.,358.)-a.position)*side/642. if n==0 else sz*.5
	place(pt,rot)
	image_part("mirrorwings" if n<3 else "dualspool",a,Rect2(-pivot,sz),modulate)
	restore()

func nail(p,r=8.,c=BRONZE):
	peg(p.x,p.y,r,c)

func steel(a,b,width,from_c=GOLD,to_c=BONE):
	var v=(b-a).normalized().orthogonal()
	g.draw_line(a+v*2.,b+v*2.,BACK,width+4.,true)
	g.draw_line(a,b,from_c,width,true)
	g.draw_line(a+v*width*.24,b+v*width*.24,to_c,width*.2,true)

func seam(a,b):
	g.draw_dashed_line(a,b,fade(BEIGE,.47),1.8,5.)

func track_guide(a,b,w,t):
	steel(a,b,w,STONE,EMBOSS)
	g.draw_line(a,b,INDIGO,w*.46,true)
	g.draw_line(a,a.lerp(b,t),CURRENT,w*.25,true)
	for loc in [a,b]:
		disc(loc.x,loc.y,w*.6,INDIGO)
		nail(loc,w*.4)
		
func piece(e,p,sz,rot=.0):
	place(p,rot)
	g.exhibits.stamp(e,Vector2(4.,8.),sz,1.,Color(.02,.04,.12,.60),p,rot)
	g.exhibits.stamp(e,Vector2.ZERO,sz,1.,Color.WHITE,p,rot)
	restore()

func support(id,c,ratio=1.):
	place(c,.0,ratio)
	for s in [-1.,1.]:
		var x=s*140.
		var slit=[Vector2(x,-77.),Vector2(x+32.*s,-39.),Vector2(x+32.*s,48.),Vector2(x,77.)]
		path(slit,PLUM,22.)
		path(slit,BRONZE,15.)
		path(slit,BONE,5.)
		nail(Vector2(x+32.*s,-19.),6.)
	restore()

func small_label(e,where_y,c=OPAL):
	center(e.name,109.,where_y,854.,21,c,"bold")
	ln(285.,where_y-8.,340.,where_y-8.,fade(c,.55),1.4)
	ln(725.,where_y-8.,780.,where_y-8.,fade(c,.55),1.4)

func origin_note(e,x,y,w):
	# The original label is typeset, never guessed text from an illustration.
	fit(e.source,x,y,w,20,NIB,"bold")
	ln(x,y+12.,x+w,y+12.,fade(CELL,.56),1.4)

func bar(p,n,c):
	for j in n:
		var line_=p+Vector2(j*8.,0.)
		ln(line_.x,line_.y,line_.x,line_.y+14.,c,2.3)

