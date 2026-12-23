extends "res://ui/ink.gd"
# The visible sole rides around a planted metatarsal. The shank pivots at
# a separate cuff joint. Never drag a planted shoe after the step is loaded.
const FIRST=.354
const SECOND=.796
const THIRD=1.242
const CUT=1.441
const LANDINGS=[Vector2(1206.,290.),Vector2(524.,549.),Vector2(94.,791.)]
const SEGMENTS=[Vector2(176.,1143.),Vector2(782.,1143.)]
const ANKLES=[Vector2(393.,857.),Vector2(1002.,857.)]
var cam=Vector2.ZERO
var k=1.

func local(p,rot=.0,scale1=Vector2.ONE):
	g.draw_set_transform(cam+p*k,rot,scale1*k)

func level(p,t):
	return smoothstep(p-.042,p+.044,t)

func stride(index,t):
	var q=LANDINGS[index]
	var then=[FIRST,SECOND,THIRD][index]
	var duration=[.39,.559,.526][index]
	var source=[Vector2(2080.,69.),Vector2(1815.,81.),LANDINGS[0]][index]
	var u=clampf(1.+(t-then)/duration,.0,1.)
	var loaded=level(then,t)
	var wp=source.lerp(q,smoothstep(.027,.844 if index==2 else .945,u))
	wp.y=lerpf(source.y,q.y,smoothstep(.296,1.055,u))-sin(u*PI)*121.
	if u>=1.:wp=q
	var toe=-.39*sin(PI*u)-.131*(1.-smoothstep(.969,1.12,1.+(t-then)/duration))
	var ankle=lerpf(-.35,.253,smoothstep(.36,.975,u))
	ankle-=smoothstep(.0,.31,t-then)*.456
	# A slight heel lift before the trailing leg swings past.
	if index==0:
		var low=smoothstep(.573,.716,t)
		toe-=.255*low
		ankle-=.18*low
	if index==1:
		toe-=.25*smoothstep(1.079,1.232,t)
		ankle-=.17*smoothstep(1.076,1.224,t)
		var u2=clampf((t-1.231)/.5,.0,1.)
		wp+=Vector2(-1189.*smoothstep(.06,.996,u2),-103.*sin(PI*u2)+387.*smoothstep(.4,1.,u2))
		toe-=.21*sin(u2*PI)
		ankle+=.39*smoothstep(.0,.56,u2)
	if index==2:
		toe-=.26*(1.-smoothstep(.0,.267,u))
		ankle-=.178*(1.-smoothstep(.0,.203,u))
	return [wp,toe,ankle,loaded]

func shadow(i,p,plane,weight):
	var altitude=maxf(0.,plane.y-p.y)
	var ink=Color("0b1025")
	var fade1=(1.-smoothstep(22.,193.,altitude))*(.64+.36*weight)
	if fade1<=.0:return
	var stretch=1.37 if i==1 else 1.28
	local(Vector2(p.x+stretch*114.,plane.y-4.),.001,Vector2(1.,.146))
	for d in range(5):
		disc(.0,.0,(206.+14.*d)*stretch,fade(ink,fade1*(.33-.051*d)))
	var off=0. if i!=1 else 627.
	var part=Rect2(off,1005.,627.,139.)
	local(Vector2(p.x,plane.y),.0,Vector2(stretch,-.36))
	image_part("couriershoes22",part,Rect2(part.position-SEGMENTS[i%2],part.size),fade(Color("8db4df"),.30*fade1))

func boot(index,data):
	var which=index%2
	var factor=1.29 if which==0 else 1.39
	var wp=data[0]
	var angle=data[1]
	var rotation=data[2]
	var fade1=Color("93b1e7") if which==0 else Color("e2eaff")
	var anchor=SEGMENTS[which]
	var joint=ANKLES[which]
	var p=wp+(joint-anchor).rotated(angle)*factor
	var off=627.*which
	var part=Rect2(off,849.,627.,405.)
	var calf=Rect2(off,0.,627.,864.)
	if wp.x>1870.:return
	local(p,rotation,Vector2.ONE*factor)
	disc(.0,-2.,59.,Color("11142b"))
	image_part("couriershoes22",calf,Rect2(calf.position-joint,calf.size),fade1)
	local(wp,angle,Vector2.ONE*factor)
	image_part("couriershoes22",part,Rect2(part.position-anchor,part.size),fade1)

func spray(index,t):
	var age=t-[FIRST,SECOND,THIRD][index]
	if age<0. or age>.416:return
	var plane=LANDINGS[index]
	for n in range(21):
		var h=age-fposmod(.091*n,.062)
		if h<=.0:continue
		var left=n%4<=2
		var p=plane+Vector2(-63. if left else 392. if index==1 else 373.,-6.)
		var v=Vector2((86.+fposmod(150.62*n,291.))*(-1. if left else 1.),-167.-fposmod(n*167.016,502.))
		if not left:h-=.095
		if h<.0:continue
		p+=v*h+Vector2(0.,1925.*h*h)
		if p.y>plane.y:continue
		local(p)
		var c=fade(Color("afd8ff"),clampf(.97-2.7*h,.0,.84))
		var b=(v+Vector2(0.,3850.*h))*.026
		ln(.0,.0,b.x,b.y,c,2.7 if n%2==0 else 1.5)
		disc(b.x,b.y,2.5,c)
	local(plane,.0,Vector2(1.,.215))
	var alpha=1.-age/.416
	for k1 in range(2):
		g.draw_arc(Vector2(-36.,-24.),43.+age*312.-k1*16.,1.18,4.29,26,fade(Color("89aedf"),alpha*.74),3.5,true)
		g.draw_arc(Vector2(373.,-5.),33.+age*223.-k1*15.,-.67,1.85,26,fade(Color("a3dafc"),alpha*.64),3.9,true)

func draw(t):
	var bias=Vector2(.934,.035).lerp(Vector2(.0,.996),smoothstep(.176,1.299,t))
	k=1.233*1600./1672.
	cam=(Vector2(W,H)-Vector2(1672.,941.)*k)*bias
	photo("wetflight22",Rect2(0.,0.,W,H),Color.WHITE,1.233,bias)
	for i in range(3):
		var qp=LANDINGS[i]
		local(qp)
		for j in range(11):
			var x=fposmod(j*.713+i*.045,1.)*310.-46.
			var y=fmod(j*1.378,1.)*31.-8.
			var w=11.*sin(t*7.+j*.24)
			ln(x-w,y,x+18.+w,y,fade(Color("fcce84"),.18+.087*sin(j*.32+t)),1.46)
	var far=0 if t<.716 else 2
	var a=stride(far,t)
	var b=stride(1,t)
	shadow(far,a[0],LANDINGS[far],a[3])
	shadow(1,b[0],LANDINGS[1],b[3])
	boot(far,a)
	spray(far,t)
	boot(1,b)
	spray(1,t)
	g.draw_set_transform(Vector2.ZERO)
	g.stage.drizzle(Rect2(0,0,W,H),112,1.48,1.97)
