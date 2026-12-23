extends "res://ui/ink.gd"
# Local coordinates measured along the two axes of a miniature building's floor.
# Every landmark stands on the same shallow projection as the route line beneath.
var root=Vector2.ZERO
var accent=MINT
var light=PAPER
var side=DARK
var shade=DEEP
var night=Color("0f2439")
var glass=Color("224354")

func p(x,y,z):
	return root+Vector2(x-y,.405*(x+y)-z)

func facet(points,c,outline=true):
	poly(points,c)
	if outline:
		var loop=PackedVector2Array(points)
		loop.append(loop[0])
		g.draw_polyline(loop,night,1.2,true)

func block(x,y,z,w,d,h,c,trim=false):
	var a=p(x,y,z+h)
	var b=p(x+w,y,z+h)
	var f=p(x+w,y+d,z+h)
	var l=p(x,y+d,z+h)
	var u=Vector2(0,h)
	facet([b,f,f+u,b+u],tint(c,.43))
	facet([l,f,f+u,l+u],tint(c,.71))
	facet([a,b,f,l],c)
	if trim:
		g.draw_line(l,f,light,1.8,true)
		g.draw_line(f,b,accent,1.6,true)

func pipe(x,y,h,c):
	g.draw_line(p(x,y,0),p(x,y,h),night,5.,true)
	g.draw_line(p(x,y,0),p(x,y,h),c,2.6,true)

func pane(x,y,z,w,h,c):
	facet([p(x,y,z),p(x+w,y,z),p(x+w,y,z+h),p(x,y,z+h)],c,false)

func rib(x,y,z,w,d,h):
	var a=p(x,y,z)
	var b=p(x+w,y,z)
	var c=p(x+w*.51,y,z+h)
	var e=p(x+w*.51,y+d,z+h)
	var f=p(x+w,y+d,z)
	var q=p(x,y+d,z)
	facet([q,f,e],glass)
	facet([a,c,e,q],accent)
	facet([b,c,e,f],side)
	g.draw_line(c,e,light,2.,true)

func shelter(t):
	block(-22,-14,0,44,28,4,shade)
	for x in [-18,18]:
		for y in [-10,10]:pipe(x,y,31,light if y>0 else side)
	if t=="awning":
		rib(-24,-17,30,48,34,12)
		for x in [0,1,2]:
			g.draw_line(p(-23,-12+x*10,31),p(0,-12+x*10,43),light,1.35,true)
	elif t=="porch":
		for y in range(-13,17,7):block(-24,y,30,48,5,3,accent)
		block(-19,-8,4,38,6,7,light)
	else:
		block(-23,-16,29,46,32,4,accent,true)
		block(-14,-8,33,28,16,4,shade)
		if t=="gate":
			for y in [-11,6]:block(-4,y,3,8,7,12,light,true)
			block(-17,-12,32,6,25,4,light)
		elif t=="curtain" or t=="stage":
			for x in [-17,-12,9,14]:block(x,-2,3,5,5,26,Color("ee8066") if x in [-12,14] else Color("963f58"))
			if t=="stage":block(-20,4,2,40,14,5,light)
			else:g.draw_line(p(2,0,28),p(2,0,9),SUN,2.3,true)
		else:
			block(-18,-6,4,36,14,10,light,true)
			block(-12,-8,15,15,4,9,glass)
			if t=="ticket":
				block(-4,-4,36,18,6,12,SUN)
				pane(-1,2,40,12,3,night)
			if t=="press":
				for k in 3:block(3+k*4,2,14,5,7,8+k*2,SUN if k==1 else PAPER)
			if t=="tea":
				for x in [-7,7]:block(x,1,14,5,6,5,SUN)
			if t=="window":pane(-12,10,16,24,10,LIT)

func greenhouse(t):
	if t in ["garden","flower"]:
		block(-23,-16,0,46,32,4,side)
		for y in [-14,-4,6]:
			block(-22,y,4,44,10,16,glass)
			rib(-23,y,20,46,11,17)
			g.draw_line(p(0,y,38),p(22,y,20),light,1.5,true)
			g.draw_line(p(0,y,38),p(-22,y,20),light,1.5,true)
		g.draw_line(p(0,17,4),p(0,17,36),light,2.,true)
		g.draw_line(p(-22,17,20),p(22,17,20),light,1.5,true)
	else:
		for k in 3:
			block(-22,-18+k*13,0,44,11,8,side if k%2 else accent)
			block(-20,-17+k*13,8,40,9,2,shade)
	for i in range(3 if t!="flower" else 5):
		var x=-14+i*(7 if t=="flower" else 14)
		var y=17 if t=="flower" else (4 if i%2 else -5)
		if t=="garden":continue
		var z=(17.+(1-i%2)*8.) if t=="flower" else (32.+i%2*11.)
		pipe(x,y,z-4,SUN)
		for j in range(3):
			var c=Color("ffbe96") if t=="flower" else Color("73db96") if j!=1 else Color("b8ed92")
			var base=p(x,y,z-6+j*2)
			var a=Vector2.from_angle(-.36-j*1.12)
			facet([base,base+a*6.+a.orthogonal()*3.8,base+a*11.,base+a*6.-a.orthogonal()*3.8],c)

func gateway(t):
	if t=="ramp" or t=="stair":
		for k in 7:
			block(-23+k*6,-13,0,6,26,4+4*k,light if k%2==0 else accent)
		if t=="ramp":facet([p(-24,-14,4),p(19,-14,30),p(19,14,30),p(-24,14,4)],accent)
		for y in [-14,14]:g.draw_line(p(-24,y,12),p(19,y,38),light,2.2,true)
	elif t=="bridge":
		for x in [-16,17]:block(x-2,-9,0,5,18,14,side)
		block(-27,-12,14,54,24,4,light,true)
		for y in [-10,10]:
			for x in [-25,0,25]:pipe(x,y,26,accent)
			g.draw_line(p(-26,y,26),p(26,y,26),accent,2.2,true)
	else:
		block(-21,-14,0,42,28,4,side)
		for x in [-15,15]:
			block(x-2,-11,2,4,23,39,accent)
			g.draw_line(p(x,12,4),p(x,12,39),light,1.7,true)
		block(-18,-12,41,36,24,3,light)
		block(-15,-12,13,30,24,6,accent,true)
		g.draw_line(p(0,3,22),p(0,3,36),SUN,2.,true)
		g.draw_line(p(-6,3,30),p(0,3,36),SUN,2.,true)
		g.draw_line(p(6,3,30),p(0,3,36),SUN,2.,true)

func unit(t):
	block(-20,-14,0,40,28,6,shade)
	if t=="lamp":
		pipe(0,0,35,light)
		block(-10,-8,28,20,16,14,SUN)
		block(-13,-11,42,26,22,4,accent,true)
	elif t=="heat":
		for i in range(3):
			var x=-14+i*10
			block(x,-7,6,8,14,27-i*4,side,true)
			block(x,-7,25-i*4,8,14,4,ROSE)
	elif t=="console" or t=="scale":
		block(-17,-10,6,34,20,7,light)
		block(-16,-11,12,32,5,20,glass)
		for i in 3:pane(-11,-6,15+i*6,10+i*4,2,LIT)
		if t=="scale":block(-8,-2,13,16,11,10,SUN)
	elif t in ["dock","ice"]:
		block(-20,-12,6,40,5,30,accent)
		for i in range(3):block(-16+i*11,-6,6,10,16,17,BLUE if t=="ice" else SUN)
		block(-23,-12,36,46,11,4,light,true)
	else:
		block(-17,-12,6,34,24,21,light)
		pane(-16,12,17,32,6,glass)
		block(-19,-14,27,38,28,4,accent,true)
		if t=="clinic":
			block(-11,-3,32,22,6,2,LIT)
			block(-3,-11,32,6,22,2,LIT)
			pane(-3,12,8,6,17,Color("32afab"))
			pane(-9,12,13,18,6,Color("32afab"))
		if t=="forge":
			block(-12,-8,31,10,9,12,side)
			block(-12,-8,43,10,9,3,SUN,true)

const ROSE=Color("ff965d")
const BLUE=Color("87daff")

func draw_site(t,pos,c,selected):
	root=pos
	accent=c
	light=c.lerp(PAPER,.76)
	shadow(c)
	if t in ["garden","flower","sapling"]:greenhouse(t)
	elif t in ["awning","porch","window","tea","ticket","stage","gate","press","curtain"]:shelter(t)
	elif t in ["lift","stair","ramp","bridge"]:gateway(t)
	elif t=="train":
		block(-33,-11,0,66,22,5,shade)
		block(-32,-9,5,64,18,19,light)
		block(-30,-9,24,60,18,5,accent,true)
		block(-12,-6,29,20,12,4,glass)
		for k in 6:pane(-30+k*10,9,13,8,8,SUN if k==5 else glass)
		pane(-31,9,8,62,3,c)
		g.draw_line(p(32,8,14),p(32,-6,14),LIT,3.,true)
	elif t in ["depot","house","yard"]:
		var h=16 if t=="yard" else 24
		block(-21,-16,0,42,32,h,side)
		rib(-24,-18,h,48,36,10 if t=="depot" else 16)
		for x in [-14,-5,4,13]:pane(x,16,7,6,h-10,SUN if t!="depot" else light)
		if t=="yard":block(-14,16,0,28,6,6,light)
	else:unit(t)
	if selected:
		var y=pos.y-65
		var x=pos.x
		poly([Vector2(x-8,y),Vector2(x+8,y),Vector2(x,y+8)],PAPER)

func shadow(c):
	side=c.lerp(Color("253552"),.4)
	shade=c.lerp(Color("17243e"),.73)
	var shadow_color=Color(.018,.055,.11,.76)
	facet([p(-31,-26,-3),p(29,-26,-3),p(29,23,-3),p(-31,23,-3)],shadow_color,false)
	block(-26,-21,-5,52,42,4,shade,true)
