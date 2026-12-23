extends "res://ui/ink.gd"
# All cuts use the dialogue clock. No audio or side effects in the renderer.
const START=11.65
const STEEL=Color("091532")
const CELL={"doorcg":["civic23",0],"lucg":["civic23",2],"fishcg":["memory23",0],"valvecg":["memory23",1],"echocg1":["memory23",2],"predawncg":["memory23",3],"meetcg":["near23",0],"cg_home":["satchel23",3],"halflinen":["quiet23",3],"echocg2":["sidelight24",1],"echocg3":["quiet23",0],"wakeclosed":["dawn23",0],"wakecg":["dawn23",1],"risecg":["dawn23",3],"cufflight22":["redwork23",0],"landing22":["redwork23",1],"lastcall22":["redwork23",2],"cg_lastmeal":["redwork23",3],"coauthor20":["satchel23",2],"hookcouple":["satchel23",3]}
var pickups
var ticked=0.
var shot_clock=.0

static func frame_at(base,i):
	var t=AtlasTexture.new()
	t.atlas=base
	var w=floorf(base.get_width()/2.)
	var h=floorf(base.get_height()/2.)
	t.region=Rect2(w*(i%2)+3,h*floori(i/2.)+3,w-6,h-6)
	t.filter_clip=true
	return t

func advance(t,dt):
	if not g.cfg.motion:return
	for p in [[.24,"signal",.32],[3.23,"train",.50],[6.86,"water",.56],[9.35,"water",.92],[10.34,"paper",.33]]:
		if t-dt<p[0] and t>=p[0]:g.sound.fx(p[1],p[2])

func cut(name,i,z=1.,bx=.5,by=.48):
	var t=g.tex(name)
	var f=Vector2(t.get_width()*.5,floorf(t.get_height()*.5))
	var base=Vector2(f.x*(i%2),f.y*floori(i/2.))
	var size=(f-Vector2(6.,6.))/z
	var source=Rect2(base+Vector2(3.,3.)+(f-Vector2(6.,6.)-size)*Vector2(bx,by),size)
	image_part(name,source,Rect2(0,0,W,H))
	if name=="redwork23":g.stage.acting.insert_face(name,source,Rect2(0,0,W,H))

func railcar(p,theta,index,t):
	# Articulated cabins are rigid bodies registered to both bogies. The
	# small difference between the chord and track radius is deliberate.
	g.draw_set_transform(p,theta)
	var shell=Color("e2e5f2")
	var shade=Color("58658f")
	var hull=Color("0b1230")
	var nose=index==0
	for x in [-55,55]:
		rect(x-14,8,28,13,hull)
		rect(x-9,14,18,4,Color("56689e"))
		ln(x-9,20,x+9,20,TEAL,1.6)
	rect(-86,-10,170,20,hull)
	poly([Vector2(-84,-14),Vector2(-73,-25),Vector2(44 if nose else 72,-25),Vector2(94 if nose else 84,-1),Vector2(79,12),Vector2(-79,12)],shell)
	poly([Vector2(-82,3),Vector2(90 if nose else 80,3),Vector2(75,14),Vector2(-78,14)],shade)
	rect(-80,-14,141,13,hull)
	for j in range(9):
		var x=-77+j*15
		rect(x,-13,10,8,Color("f5bc79") if (j+index)%4==0 else Color("43638f"))
		rect(x,-13,10,2,Color("fff3c7") if (j+index)%4==0 else Color("8fe8fe"))
	for x in [-48,33]:
		rect(x,-19,11,26,Color("7c91b2"))
		rect(x+2,-15,7,12,hull)
	if nose:
		poly([Vector2(35,-23),Vector2(48,-23),Vector2(83,-5),Vector2(60,-5)],Color("102657"))
		ln(63,-3,85,-3,TEAL,2.)
		ln(89,4,96,3,Color("ffe5ae"),3.)
		for i in 4:disc(95,3,5.+i*2.,fade(SUN,.07))
	else:
		ln(66,-14,66,8,Color("bf5d44"),6.)
		rect(70,-13,6,10,hull)
		if index==3:disc(-82,0,3.,Color("ff7752"))
	var flash=clampf(.5+.5*sin(theta*7.+t),.0,1.)
	ln(-76,-24,45 if nose else 71,-24,fade(PAPER,.52+.48*flash),3.)
	ln(-80,2,81,2,Color("0e3e6c"),2.2)
	ln(-66,8,16,8,Color("99d2df"),1.5)
	g.draw_set_transform(Vector2.ZERO)

func high_orbit(t):
	photo("apogee24",Rect2(0,0,W,H),Color.WHITE,1.051,Vector2(.73-.14*t,.14+.19*t))
	var c=Vector2(457.-49.*t,-2622.+26.*t)
	var radius=2886.
	for j in range(2):
		g.draw_arc(c,radius+16.+j*20.,.98,1.87,162,Color("050c24"),12.,true)
		g.draw_arc(c,radius+13.+j*22.,.98,1.87,162,Color("647ca8"),2.3,true)
	for j in range(58):
		var phi=1.83-j*.015
		var p=c+Vector2.RIGHT.rotated(phi)*(radius+25.)
		if p.x< -124 or p.x>W+124:continue
		g.draw_set_transform(p,phi-PI*.5)
		ln(-22.,-10.,21.,10.,Color("0c1537"),6.)
		ln(-22.,-12.,21.,8.,Color("43577c"),1.4)
		rect(-4,-16,8,33,Color("101839"))
		rect(-4,15,8,2,SUN if j%4==1 else DIM)
		if j%9==0:
			rect(-38,-14,76,29,Color("0c1730"))
			rect(-28,-8,56,14,Color("273562"))
			for offset in range(5):rect(-24+offset*11,-8,4,14,STEEL)
			rect(-22,14,44,2,TEAL)
			ln(0,15,0,32,Color("758bb3"),2)
			disc(0,33,2.8,RED)
		g.draw_set_transform(Vector2.ZERO)
	for j in [3,2,1,0]:
		var phi=1.71-.246*t+j*173./radius
		var vehicle=c+Vector2.RIGHT.rotated(phi)*(radius-.5)
		railcar(vehicle,phi-PI*.5,j,t)
	# A nearer support briefly crosses the sight line at the cut.
	var x=1850.-smoothstep(2.87,3.61,t)*2060.
	if x<1740.:
		for k in [0,80,119]:ln(x+k,0,x+k-236,900,Color("071330"),65 if k==0 else 13)
		ln(x+35,0,x-201,900,Color("efb666"),3)
	gradient(0,575,W,325,fade(DEEP,0),fade(DEEP,.9))
	var a=smoothstep(.24,1.01,t)
	txt("望 津   /   旧 港 区",112,669,37,fade(PAPER,a),"heading")
	ln(114,700,114+322*a,700,fade(MINT,a),2)
	txt("11842.10.13     04:40",116,746,21,fade(LIT,a),"mono")

const TEAL=Color("94f0ff")
func spill(t):
	draw_tex("pulse23",0,0,W,H)
	# A 23.4cm fall, free surface at y=753. Radius increases with
	# accumulated volume, then a neck, ballistic flight, impact and capillary rings.
	var fall=.218
	var release=1.48
	var u=t-release
	var x=796.
	var r=13.8*pow(clampf(.05+t/release,0.,1.),.333)
	if u<fall:
		var y=497.+r+236.*pow(maxf(u,.0)/fall,2.)
		var top=489. if u<.026 else y-r
		var edge=[]
		var shape=1.+.56*smoothstep(-.21,0.,u)*(1.-smoothstep(.0,.079,u))
		for j in range(32):
			var a=TAU*j/32.
			edge.append(Vector2(x+r*cos(a)*(1.+.27*sin(a)),maxf(top,y+r*sin(a)*shape)))
		poly(edge,Color("63d6ef"))
		disc(x-4,y-5,r*.26,PAPER)
		if u<=.033:ln(x,490,x,y-r*.2,Color("84ebff"),maxf(2.,r*(1.-smoothstep(-.3,.015,u))))
	else:
		var q=u-fall
		for k in range(7):
			var v=Vector2(183.-k*59.,-218.-87.*sin(k*17.))
			var p=Vector2(x,753.)+v*q+Vector2.DOWN*920.*q*q
			if p.y<756.:disc(p.x,p.y,3.2,TEAL)
		g.draw_set_transform(Vector2(x,755),0.,Vector2(1.,.154))
		for k in range(4):
			var rr=q*315.-34.*k
			if rr>0. and rr<275.:circle(0,0,rr,fade(TEAL,.8*(1.-rr/275.)),5.)
		g.draw_set_transform(Vector2.ZERO)

func opening(t):
	if t<3.46:
		high_orbit(t)
		rect(0,0,W,H,fade(DEEP,1.-smoothstep(0.,.57,t)))
	elif t<6.23:
		photo("sling23",Rect2(0,0,W,H),Color.WHITE,1.81-.061*(t-3.46),Vector2(.72,.037))
		rect(0,0,W,H,fade(STEEL,.31-.064*(t-3.46)))
	elif t<7.67:
		cut("dawn23",0,1.06+.042*(t-6.23),.79,.61)
	elif t<10.11:
		spill(t-7.67)
	else:
		var awake=t>=10.34
		cut("dawn23",int(awake),1.29-.1*(t-10.11),.85,.55)
		rect(0,0,W,H,fade(DEEP,smoothstep(11.12,START,t)))
	rect(0,0,W,48,Color("030916"))
	rect(0,852,W,48,Color("030916"))
	ln(0,853,W*t/START,853,fade(MINT,.56),2)
	right("跳过片头   /   空格",1140,883,402,17,DIM)

func glass(t):
	if not g.cfg.motion:return
	var u=fposmod(t*.53,1.)
	var x=1920.-2471.*u
	for width in [102.,342.]:
		poly([Vector2(x,0),Vector2(x+width,0),Vector2(x+width-477,900),Vector2(x-477,900)],fade(Color("10365d"),.067))
	for k in range(6):
		var xx=fposmod(1941.-t*189.-k*73.,2000.)
		ln(xx,166,xx-48,170,fade(PAPER,.2),1.1)

func wake25(i,t):
	match i:
		0:photo("sling23",Rect2(0,0,W,H),Color.WHITE,1.64,Vector2(.81,.0))
		1:spill(minf(t+1.05,2.38))
		2:cut("dawn23",1,1.18,.83,.54)
		3:
			# The arm takes the weight before Bai sits up and frees his hand.
			if t<.88:
				cut("elbow25",int(t>=.20)+int(t>=.34)+int(t>=.55))
			else:
				cut("temple24",int(t>=1.03)+int(t>=1.21)+int(t>=1.59))
			rect(0,0,W,H,fade(Color("e8be82"),.068*(1.-smoothstep(.72,1.52,t))))
		4:cut("standby25",0)
		5:cut("standby25",0,1.6,.406,.0)

func floor25(i,t):
	match i:
		0:
			# The toe contacts before the heel. The second, quieter sound
			# follows the first by the same interval used by the listening tile.
			cut("floorlisten25",int(t>=.20)+int(t>=.31)+int(t>=.46))
		1:spill(minf(t+.92,2.42))
		2:cut("standby25",0)
		3:
			if t<.84:cut("standby25",int(t>=.07)+int(t>=.23)+int(t>=.42))
			else:cut("sleeveup25",int(t>=1.)+int(t>=1.11)+int(t>=1.29))

func home_sounds25(s,before,now):
	var cues=[]
	if s.key=="wake" and s.line==1:cues=[[.648,"water",.73,.97]]
	if s.key=="wake" and s.line==3 and g.cfg.motion:
		cues=[[.18,"cloth21",.23,.87],[1.21,"tick",.21,1.23],[1.33,"tick",.16,1.31]]
	if s.key=="room_entry":
		if s.line==0:cues=[[.55,"echo_short",.78,1.],[.732,"echo_return",.51,1.]]
		if s.line==1:cues=[[.778,"echo_basin",.77,1.]]
		if s.line==3 and g.cfg.motion:cues=[[.185,"cloth21",.23,.98],[.93,"cloth22",.34,1.09]]
	for cue in cues:
		if before<cue[0] and now>=cue[0]:g.sound.fx(cue[1],cue[2],cue[3])

func scene(s):
	var t=g.flow.char_time if g.cfg.motion else 2.7
	var i=int(s.line)
	if g.stage.directing.uses(s.shot) and not g.stage.directing.available(s.shot):return false
	if not pickups:pickups=preload("res://world/pickups24.gd").new(g)
	if pickups.render(self,s,i,t):return true
	if s.chapter=="001":
		match s.key:
			"wake":
				wake25(i,t)
				return true
			"room_entry":
				if g.environs.number()!=1 or i>3:return false
				floor25(i,t)
				return true
			"valve":
				if i<2:
					draw_tex("pulse23",0,0,W,H)
					if i==1:
						gradient(0,422,W,283,fade(STEEL,.0),fade(STEEL,.75))
						txt("09.13    1.5 mm     /     10.13    2.0 mm",105,666,23,LIT,"mono")
					return true
			"rail":
				if i>2:return false
				if i==0:
					g.stage.acting.insert_full("rail23",1.016+.041*smoothstep(.32,2.26,t),Vector2(.49,.67))
				elif i==1 and t<1.32:
					cut("cooperate23",0 if t<.46 else 1)
				elif i==1:
					g.stage.acting.insert_full("rail23",1.372+.029*smoothstep(1.32,3.1,t),Vector2(.84,.15))
				elif t<1.94:
					g.stage.acting.insert_full("rail23",1.217-.109*smoothstep(.0,1.94,t),Vector2(.19,.24))
				else:cut("cooperate23",3)
				glass(g.time)
				return true
			"soup":
				if i<=3:
					g.stage.acting.insert_full("arrival23",1.17 if i==1 else 1.,Vector2(.64,.19))
					if g.cfg.motion:g.stage.drizzle(Rect2(0,0,369,502),43,.46,.67)
					return true
				if i==9:
					cut("redwork23",0)
					disc(161,708,30,fade(SUN,.24*smoothstep(.0,.62,t)))
					return true
			"salt":
				if i<=1:
					cut("redwork23",1+i)
					if g.cfg.motion:g.stage.drizzle(Rect2(0,0,W,749),66,.42,.71)
					return true
	if s.shot in ["doorcg","lucg","meetcg","predawncg","halflinen","fishcg","echocg1","valvecg"]:
		var cell=CELL[s.shot]
		var j=cell[1]
		if s.shot=="doorcg" and i>=4:j=1
		if s.shot=="lucg" and i>=2:j=3
		if s.shot=="meetcg" and i>=4:j=1
		cut(cell[0],j)
		if s.shot=="doorcg" and j==0:g.stage.steam(Vector2(411,414))
		return true
	if s.shot=="caseheart":
		photo("pocket23",Rect2(0,0,W,H))
		return true
	if s.shot=="draftiron":
		photo("draftiron",Rect2(0,0,W,H),Color.WHITE,1.63,Vector2(.69,0.))
		return true
	if s.shot=="coauthor20":
		cut("satchel23",2)
		return true
	if s.shot=="hookcouple":
		cut("satchel23",3)
		return true
	return false

