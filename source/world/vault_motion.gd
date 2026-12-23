extends "res://world/archive_motion.gd"
# Remote repositories. Marks are on the individual case, film or envelope.
# A hand moves only a guard, viewing strip or light. The seals stay closed.
func vapor(x,y,h,rate,offset):
	var v=fposmod(seconds*rate+offset,1.)
	var ds=pow(v,1.85)
	var end=y+h*ds
	var a=smoothstep(.0,.1,v)*(1.-smoothstep(.81,1.,v))
	ln(x,y,x,end,fade(ICE,a*.22),1.9)
	ln(x,end-3.,x,end+1.,fade(ICE,a*.81),2.)
	disc(x,end+2.,2.+ds,fade(SNOW,a*.68))

func orbit_shelf():
	var f=react("survey")
	plane(199.,399.)
	# Four offshoots stay on one physical draft.
	var tree=[Vector2(46,92),Vector2(101,92),Vector2(101,50),Vector2(136,50),Vector2(136,85),Vector2(175,85),Vector2(175,68),Vector2(208,68)]
	path(tree,INK2,2.1)
	for i in 4:
		var x=35.+i*65.
		ln(x,28,x,125,fade(INK2,.36),1.)
		ln(x,28,x+36.,28,SEA,1.4)
		circle(x,28,4.,NIB,1.6)
		ln(x,158,x+37.,158,SEA,3.)
		dia(x,147,5.,fade(VERMILION,.4+.53*f))
	ln(12,14+158.*f,278,14+158.*f,fade(SEA,.62),2.2)
	plane()
	var k=react("set")
	for n in 4:
		var x=719.+n*69.
		var y=508.+n*.7
		plane(x,y,.33)
		ticks(-5.,-18.,4+n,2.2,TINT,4.)
		plane()
		disc(723+n*47.,599,4.,fade(ICE,.38+.5*smoothstep(.2*n,.2*n+.28,k)))
	# Slides over, never through, the legal band.
	clip(1122.,371.,.0,99.,"change",BONE)
	for j in 2:
		slip(1438.+j*170.,425,126.,12,11.)
		var y=436.+(4.+2.*j)*11.
		ln(1446.+170.*j,y,1534.+170.*j,y,fade(VERMILION,react("proof")*.91),2.)
	var q=fposmod(seconds*.031,1.)
	ln(1266.+q*512.,154.-q*61.,1286.+q*512.,152.-q*61.,fade(ICE,sin(q*PI)),2.3)

func archive_origin():
	# The two signatures are physically separate from the borrowed sky card.
	slip(229.,470.,107.,9,10.,-.066,EDGE,.47)
	slip(373.,462.,93.,8,11.,-.05,EDGE,.46)
	var r=react("native")
	for j in 2:
		sector(346.+j*131.,539.-j*2.,11.,-.71,5.88,fade(VERMILION,.6+.26*r),2.)
	clip(270.,613.,-.055,72.,"native")
	var f=react("signal")
	plane(772.,449.)
	for j in 7:
		ln(-50.+j*16.,-50.,-50.+j*16.,55.,fade(ICE,.3),1.2)
		ln(-50.,-50.+j*16.,50.,-50.+j*16.,fade(ICE,.3),1.2)
	for p in [Vector2(-33,19),Vector2(21,-26),Vector2(39,21),Vector2(1,-8)]:
		disc(p.x,p.y,2.8,BONE)
		sector(p.x,p.y,6.,.0,.01+f*6.11,ICE)
	ln(-63.,-61.+121.*f,63.,-61.+121.*f,fade(LENS,.83),2.2)
	plane()
	var a=react("therapy")
	for j in range(4):
		sector(1170.,488.,50.+j*9.,-.29+j*.92+2.*a,.68+.15*j,fade(BONE,.42+.45*a),1.9)
	var q=react("return")
	slip(1576.,395.,82.,6,11.,.0,INK2,-.19)
	# Keep separate tracks even when one itinerary is withdrawn.
	for j in 2:
		var pt=Vector2(1530.+68.*j-52.*q,517.+70.*q)
		dia(pt.x,pt.y,5.,ICE if j==0 else BONE)
	# Warm reflection on the overhead dry carrier
	wash(944.,184.,145.,43.,seconds*.15)

func seal_check():
	for j in 4:
		vapor([135.,298.,568.,670.][j],235.,[72.,16.,100.,59.][j],.21+float(j)*.012,j*.38)
	var e=react("fuel")
	for j in 6:
		ln(264.,318.+j*32.,279.,318.+j*32.,fade(BONE,.68),1.6)
	ln(261.,405.,327.,405.,ICE,2.)
	slip(273.,591.,43.,4,8.)
	dia(327.,400.,5.,fade(ICE,.15+.8*e))
	var r=react("catalog")
	for j in 3:
		slip(640.+81.*j,402.,45.,5+j,7.,.0,INK2,-.4)
		disc(659.+83.*j,371.,4.,fade(ICE,.15+.81*r))
	# Narrow transmitted beam follows the intact join. No unlocking animation.
	for j in range(13):
		ln(1547.+j*6.,351.,1547.+j*6.,357.+(j%3)*3.,fade(TINT,.66),1.6)
	wash(1543.,350.,194.,34.,.1+.72*react("seal"),SNOW)
	sector(1652.,366.,33.,-1.,.12+6.*react("seal"),fade(WARM,.89),2.)
	vapor(751.,657.,27.,.54,.16)

func wick():
	for i in 4:vapor([130.,202.,301.,608.][i],260.,[73.,66.,13.,130.][i],.32,i*.12)
	for i in 3:vapor(270.+i*25.,554.,122.,.49,i*.25)
	var f=react("temps")
	# History recorded in two strips. One climbs from four to nine,
	# the exterior dry cabinet holds steady at five. No interpolated evidence.
	for j in 2:
		plane(307.+48.*j,421.+14.*j,.255)
		for n in 9:
			ln(-15.,62.-n*15.,-6.,62.-n*15.,NIB if j else PULP,1.6)
		if j==0:
			path([Vector2(11,32),Vector2(11,4),Vector2(2,0),Vector2(2,-42)],ICE,2.7)
		else:ln(5.,28.,5.,-33.,TINT,2.7)
		var py=32.-f*74. if j==0 else 17.
		ln(-14.,py,13.,py,NIB if j else ICE,3.)
		disc(10.,py,3.,NIB if j else ICE)
	plane()
	for j in 2:
		slip(659.+72.*j,441.,41.,7,9.,.0,INK2,-.1)
		# Two empty spaces at the bottom of the handover bill.
		ln(652.+j*69.,522.,682.+j*69.,522.,fade(VERMILION,.4+.43*react("fuel")),2.)
	var k=react("shelf")
	for j in 3:
		var y=501.-j*62.
		ln(1245.,y,1270.,y,fade(ICE,.25+.7*k),2.4)
	clip(1054.,549.,.0,122.,"shelf")
	for i in 4:
		var x=1547.-i*17.
		var y=536.+i*23.
		ln(x,y,x+41.,y+1.5,INK2,1.4)
		ln(x-1.,y+4.,x+22.,y+5.,INK2,1.4)
	var j=react("fail")
	ln(1520.-j*61.,548.+j*78.,1567.-j*61.,550.+j*78.,VERMILION,2.1)
	# The dead reader has no power: no moving UI or false signature check.

func counting():
	var q=react("grain")
	# Three shallow parallel drag marks are outside the imported text.
	slip(236.,484.,81.,8,10.,-.015,INK2,.66)
	for j in 3:
		var p=Vector2(303.+j*7.,484.)
		var to=p+Vector2(74.,82.)
		g.draw_line(p,to,fade(EDGE,.31+.52*q),1.8,true)
		g.draw_line(p+Vector2(3.,0.),to+Vector2(3.,0.),fade(PULP,.43+.52*q),1.6,true)
	wash(177.,486.,232.,86.,.13+.78*q,BONE)
	var x=react("search")
	for j in 3:
		var y=443.+j*43.
		var w=15.+108.*smoothstep(j*.24,j*.24+.38,x)
		edge(839.-w,y-10.,w+8.,19.,5.,Color("d3c8b4"),NIB)
		for i in range(0,int(w)-7,9):ln(832.-i,y-3.,832.-i,y+3.,EDGE,1.56)
	var f=react("stamp")
	slip(1178.,383.,55.,3,8.,.0,EDGE)
	slip(1177.,457.,69.,3,7.,.0,EDGE)
	# The number becomes legible only after inspection. No name or motive.
	if f>.02:
		txt("S-01",1174.,441.,25,fade(TINT,f),"mono")
		ln(1170.,447.,1239.,447.,fade(VERMILION,f),1.8)
	wash(1147.,357.,136.,141.,.2+.65*f)
	slip(1545.,465.,75.,4,8.,.0,EDGE,-.42)
	clip(1516.,524.,.0,81.,"status",WARM)

func glass_hood():
	var f=react("film")
	var x=292.+106.*f
	slip(304.,444.,88.,4,9.,.0,INK2)
	poly([Vector2(362.,314.),Vector2(468.,316.),Vector2(x+38.,546.),Vector2(x-24.,546.)],fade(ICE,.044+.09*f))
	ln(x,427.,x,544.,fade(ICE,.39+.42*f),1.8)
	var k=react("reading")
	# Test strip catches a double reflection until the inspection lens is set.
	for i in 2:
		var px=698.+(1.-k)*(-10. if i==0 else 10.)
		sector(px,446.,46.,-2.62,4.77,fade(ICE if i==0 else WARM,.82),2.3)
		ln(px-18.,446.,px+18.,446.,fade(PULP,.74),1.65)
	ticks(663.,592.,13,5.,INK2,2.)
	slip(664.,617.,55.,4,10.)
	# Gate numbers are on the rubbing, not on the reference print.
	var t=react("draw")
	var pts=[Vector2(1017.,447.),Vector2(1029.,472.),Vector2(1095.,476.),Vector2(1083.,526.)]
	path(pts,fade(VERMILION,.42+.52*t),2.6)
	sector(1083.,526.,12.,-1.57,.04+6.21*t,TINT,2.)
	var v=react("pair")
	# Relief from graphite on rough paper. Only the foreshortening is stylised.
	for j in 4:
		var p=Vector2(1533.+20.*j,478.)
		g.draw_line(p,p+Vector2(-2.+j,7.),fade(EDGE,.42),1.2,true)
	if v>.01:
		center("5",1491.,488.,77.,47,fade(TINT,.84*v),"mono")
	ln(1230.,138.,1250.,138.,fade(ICE,.53+.23*sin(seconds)),1.7)
	for j in 5:
		var t0=fposmod(seconds*.33+j*.16,1.)
		disc(1768.+j*10.,511.-t0*115.,1.9,fade(WARM,.85*sin(t0*PI)))

func shaft_gate():
	var t=react("wheel")
	for j in 2:
		var p=Vector2(303.+j*181.,635.)
		ln(p.x,603.,p.x,674.,fade(ICE,t*.73),1.76)
		dia(p.x,635.,5.,fade(ICE,t*.87))
		ln(393.,636.,lerpf(393.,p.x,t),636.,fade(ICE,.8*t),1.95)
	slip(382.,611.,30.,3,6.)
	if t>.03:center("42 cm",355.,664.,92.,17,fade(BONE,t),"mono")
	var h=react("transit")
	ln(667.,483.,746.+87.*h,483.,fade(MINT,.35+.42*h),1.6)
	ticks(671.,479.,17,8.,NIB,3.)
	ln(757.-h*59.,509.,815.,509.,fade(ICE,.29+.65*h),2.2)
	slip(1213.,491.,52.,9,10.,.29,INK2)
	plane(1225.,575.,.29)
	sector(.0,.0,11.,-.08,.12+6.*react("ttl"),VERMILION)
	plane()
	# Cover the fastening on the rail with an unnumbered brushed latch.
	edge(1591.,333.,57.,17.,3.,TINT,BRONZE)
	ticks(1595.,334.,11,4.,SNOW,3.)
	clip(1617.,439.,PI*.5,88.,"card")
	# Each lift keeps its own cadence. Stop the transport signal in low motion.
	for i in 6:
		var m=fposmod(seconds*.14+i*.1667,1.)
		var x=1190.+16.*i
		ln(x,318.-m*44.,x+7.,318.-m*44.,fade(ICE,sin(PI*m)*.45),1.9)

const NEG=preload("res://world/track_negative.gd")
func optical_reader():
	var t=react("outside")
	slip(253.,551.,62.,4,8.,.0,INK2,.34)
	plane(274.,590.)
	sector(.0,.0,10.,.98,.12+6.1*t,VERMILION,2.)
	plane()
	for j in 2:
		var f=react("extract" if j else "original")
		var x=1264. if j else 693.
		plane(x,420.,.0,.413,.406)
		NEG.negative(self,true,.0,NEG.AZURE,.64+.36*f)
		NEG.scale_mark(self,-80.,93.,j==1,NEG.RUSSET,1.)
		txt("10 cm",-56.,58.,36,INK2,"mono")
		plane()
		var u=fposmod(seconds*.12+j*.5,1.)
		wash(x-169.,359.,335.,120.,u)
		var beam=.04+f*.14
		poly([Vector2(x-27.,294.),Vector2(x+27.,294.),Vector2(x+154.,362.),Vector2(x-154.,362.)],fade(ICE,beam))
		sector(x,296.,23.,u*TAU,1.12,fade(SNOW,.8),2.)
	slip(1608.,419.,57.,7,11.,.0,INK2,-.34)
	slip(1701.,419.,63.,7,11.,.0,INK2,-.34)
	var w=react("second")
	sector(1640.,488.,10.,.04,.14+6.*w,VERMILION)
	sector(1730.,488.,10.,.04,.14+6.*w,VERMILION)
	for j in 8:
		var x=603.+fposmod(77.*j+seconds*7.,200.)+(541. if j>=4 else .0)
		ln(x,531.,x,548.,fade(ICE,.43),1.4)

func two_pledges():
	slip(250.,391.,117.,5,17.)
	slip(859.,399.,138.,7,14.)
	for j in 2:
		var u=react("rksign" if j else "rkready")
		var x=949. if j else 326.
		var y=521. if j else 496.
		path([Vector2(x-53.,y),Vector2(x-34.,y-5.),Vector2(x-51.,y+6.),Vector2(x-32.,y+4.),Vector2(x-21.,y-6.),Vector2(x-25.,y+2.),Vector2(x+7.,y)],fade(INK2,.72),2.)
		if j:
			sector(x+27.,y-1.,15.,.04,6.18,fade(VERMILION,.34+.6*u),1.9)
			wash(869.,381.,138.,145.,.09+.56*u)
		else:
			ln(243.,479.,242.+u*139.,479.,fade(RUST,u),1.7)
			sector(311.,452.,147.,-2.6,.15+3.4*u,fade(BONE,.8),2.4)
	# Reflection sweeps the relief without lifting or turning the medal.
	var m=react("rkwho")
	sector(1501.,451.,61.,-2.3,.04+m*5.32,fade(EDGE,.73),2.)
	wash(1453.,415.,99.,70.,.18+m*.62,BONE)
	for j in 9:
		var x=366.+float(j)*41.
		var v=fposmod(.4*seconds+float(j)/9.,1.)
		ln(x,181.+v*36.,x+6.,181.+v*36.,fade(WARM,.42*sin(v*PI)),1.5)

func returns_carousel():
	# Closed dry well; the liquid belongs to the external controller.
	for i in 4:
		var n=fposmod(seconds*.32+i*.23,1.)
		disc(73.+float(i)*8.,472.-n*55.,1.8,fade(ICE,sin(n*PI)*.74))
	var b=react("rpbk")
	for i in 3:ln(316.,465.+i*8.,382.-i*9.,466.+i*8.,fade(SNOW,.43+b*.31),2.)
	for j in 5:
		ln(294.+j*16.,508.,304.+j*16.,505.,fade(ICE,.42+.43*b),1.55)
	wash(288.,392.,119.,142.,.04+b*.79)
	for j in 2:
		slip(811.+j*152.,454.,95.,8,10.,.0,INK2,-.22)
	var k=react("rphas")
	for j in 3:
		sector(900.-j*4.,465.+j*26.,8.,-2.,.06+6.14*k,VERMILION,1.6)
	slip(1494.,277.,101.,10,18.,.0,INK2,-.047)
	var t=react("rpsale")
	for j in 10:
		var y=276.+j*18.
		disc(1590.-j,y,2.35,fade(VERMILION,.22+.73*clampf(10.*t-j,.0,1.)))
	wash(1486.,265.,116.,213.,.035+.76*t)
	for j in 8:
		var f=fposmod(seconds*.098+j*.12,1.)
		var x=395.+f*769.
		var y=275.-sin(f*2.+j)*4.
		ln(x,y,x+50.,y,fade(ICE,.49*sin(f*PI)),1.9)

func shoreline():
	var a=react("rkplate")
	var b=react("rkmeas")
	sector(418.,488.,19.,-2.5,.1+a*5.21,fade(BONE,.84),2.3)
	wash(316.,437.,175.,90.,.13+a*.71)
	# A differing branch on the working sketch, not a change of date.
	path([Vector2(725.,474.),Vector2(786.,454.),Vector2(917.,454.),Vector2(1017.,401.)],fade(VERMILION,.33+b*.62),2.5)
	sector(917.,454.,17.,-.22,.01+5.98*b,fade(VERMILION,b),2.1)
	for j in 3:
		slip(1448.+j*55.,438.,33.,6,9.,.0,INK2,-.142)
	var k=react("rkglue")
	sector(1493.,494.,8.,.0,.1+5.8*k,VERMILION,2.)
	for i in 3:
		var p=[Vector2(526.,263.),Vector2(708.,269.),Vector2(1236.,282.)][i]
		var f=fposmod(seconds*.45+float(i)*.27,1.)
		plane(p.x,p.y,.0,1.,.144)
		circle(.0,.0,42.+f*55.,fade(SNOW,(1.-f)*.82),3.7)
		plane()

func loom_sample():
	var l=react("rlthread")
	var c=react("rlcloth")
	var r=react("rllamp")
	# Raking light follows the twist; twin knots reflect as separate loops.
	var q=lerpf(493.,552.,l)
	ln(454.,q,506.,q+3.,fade(ICE,.84*l),2.6)
	path([Vector2(406.,520.),Vector2(427.,527.),Vector2(448.,514.)],fade(SNOW,.66*l),1.45)
	for j in 2:
		sector(919.+j*8.,486.+j*2.,4.,1.22,.1+5.63*c,fade(ICE,.86),1.6)
	wash(868.,471.,54.,35.,.12+.67*c)
	slip(1466.,442.,40.,6,8.,-.134,INK2)
	slip(1544.,420.,42.,8,9.,.144,INK2)
	plane(1526.,552.,r*.45)
	ln(.0,.0,-29.,-39.,fade(BONE,.51+.34*r),2.3)
	plane()
	for i in 4:
		var x=177.+fposmod(seconds*33.+float(i)*130.,525.)
		var y=218.-sin((x-302.)*.013)*19.
		ln(x,y,x+8.,y-1.,fade(ICE,.61),1.9)

func berth_recall():
	var t=react("desk")
	slip(371.,428.,44.,3,7.,.1,INK2,-.15)
	center("42",364.,465.,51.,18,fade(TINT,t),"mono")
	sector(224.,501.,20.,-.55,4.61*t+.09,fade(BONE,.85),2.6)
	slip(951.,324.,92.,11,12.,.0,INK2,-.24)
	var b=react("attach")
	ln(931.,405.,932.+b*89.,405.,fade(VERMILION,b),2.)
	sector(939.,474.,13.,.0,6.1*b+.09,VERMILION)
	var d=react("dock")
	var x=1460.+189.*d
	ln(x,523.,x,554.,PINE,2.)
	sector(1530.,478.,113.,-.08,-.12-1.23*d,fade(SNOW,.55),2.7)
	# Berth beacon and wall label move independently of the model boat.
	for j in 4:
		var f=fposmod(seconds*.68+j*.26,1.)
		disc(1494.+37.*j,247.,3.4,fade(BONE,.79*sin(PI*f)))
	for j in 5:
		var f=fposmod(seconds*.29+j*.19,1.)
		disc(44.+7.*j,422.-58.*f,1.84,fade(SNOW,.75*sin(PI*f)))

func privacy_shell():
	var a=react("worksub")
	for j in 3:
		var f=clampf(3.*a-j,.0,1.)
		for k in 5:
			var x=258.+j*107.+k*9.
			var h=(14.+posmod(j*89+k*21,22))*f
			ln(x,552.,x,551.-h,fade(ICE,.23+.63*f),3.6)
	for k in 7:
		var x=255.+32.*k
		ticks(x+6.,477.,6,4.,INK2,3.)
	# Opaque during the entire check, including while the lens moves.
	var f=react("familyfile")
	plane(1040.,374.,-.34)
	for j in range(15):ln(j*5.,1.,j*5.,10.-j%3,fade(INK2,.83),1.4)
	plane()
	sector(942.,475.,35.,-PI*.5,.05+5.84*f,fade(WARM,.82),3.)
	var b=react("deliveryfile")
	for j in 2:
		var x=1430.+j*122.
		slip(x,394.+46.*j,57.,5-j*2,10.,.0,INK2,-.42)
		var y=523.+j*4.
		ln(x-46.,y,x-44.+65.*clampf(b*2.-j,.0,1.),y,fade(WARM,.93),3.6)
	var i=fposmod(seconds*.17,1.)
	ln(478.+i*826.,196.,500.+i*826.,196.,fade(ICE,.78*sin(PI*i)),2.3)

const POST_BEATS=[0,1,2,5,6,7,8,9,12,13,18]
func late_post():
	var h=react("v6hole")
	var p=react("v6time")
	# Same three partial pulse trains with the silent leader intact.
	for i in POST_BEATS:
		var u=319.+float(i)*11.5
		var f=clampf(h*21.-i,.0,1.)
		ln(u,433.,u,456.,fade(WARM,.81*f),6.)
		disc(u,448. if i!=18 else 433.,3.6,SHADOW)
		disc(u,446. if i!=18 else 431.,1.5,fade(ICE,.22+.77*f))
	slip(764.,437.,67.,6,10.,-.236,INK2,.09)
	plane(772.,508.,-.23)
	ln(0.,.0,91.,.0,fade(TINT,.65),1.4)
	for i in POST_BEATS:
		var u=17.+3.88*float(i)
		ln(u,1.,u,-6. if i!=18 else -18.,fade(VERMILION,.42+.55*p),2.)
	ln(1.,-4.,14.,-4.,fade(SEA,p),2.)
	plane()
	var s=react("v6cap")
	for i in 3:
		var x=1304.+float(i)*128.+s*115.
		var y=475.+i%2
		var v=absf(sin(seconds*2.+i))
		ln(x,y,x+29.,y-2.,fade(ICE,.35+.37*v),3.)
	sector(1490.,475.,19.,-.71,.1+s*4.2,fade(SNOW,.8),2.2)
	for i in 4:
		var n=fposmod(seconds*.13+i*.23,1.)
		var x=419.-68.*n+26.*i
		ln(x,254.+n*130.,x+5.,246.+n*130.,fade(ICE,.78*sin(n*PI)),2.)

func corner_light():
	var c=react("v6corner")
	var t=react("v6stitch")
	var m=react("v6owner")
	var p=Vector2(345.,487.)
	for v in [Vector2(-6.,-19.),Vector2(12.,-16.),Vector2(-21.,-9.)]:
		g.draw_line(p,p+v,fade(SNOW,.48+.41*c),2.,true)
	wash(304.,442.,65.,53.,.14+.68*c,BONE)
	# Pull the secondary beam over two pale stitches and one dark one.
	for i in 9:
		var y=362.+i*10.3
		var x=1088.-cos(i*.74)*1.6
		ln(x-3.,y+1.,x+9.,y-1.,fade(SNOW if i%3!=2 else NIB,.75+.24*t),3.)
	sector(1092.,423.,27.,-.4,.11+5.94*t,fade(BONE,.88*t),2.)
	slip(1461.,451.,134.,6,12.,.0,INK2)
	sector(1583.,516.,15.,.12,5.96*m+.11,VERMILION,2.)
	for i in 4:
		var f=fposmod(seconds*.22+i*.24,1.)
		var x=1582.-f*85.+i*11.
		disc(x,214.+f*164.,1.35,fade(BONE,sin(PI*f)*.72))

func opera_booth():
	var u=react("v4slip")
	slip(361.,437.,51.,5,9.,.0,INK2,.15)
	for i in [0,1,4,6]:
		disc(378.+6.*i,492.-i*.32,2.23,fade(NIB,.54+.43*u))
	var v=react("v4mix")
	for j in 2:
		var x=923.+j*64.
		plane(x,470.,.12 if j else -.12)
		for i in 13:
			var k=sin((i*4.+j*1.3)*.89)*6.+2.4
			var y=i*5.-32.
			var c=PINE if not j else VERMILION
			ln(-9.,y,k+5.,y,fade(c,.46+v*.51),2.1)
		plane()
	sector(956.,544.,22.,-.6,.07+5.32*v,WARM,2.)
	var t=react("v4touch")
	for i in 3:
		var k=clampf(t*3.-i,.0,1.)
		sector(1402.+i*94.5,524.,18.,-2.,.05+k*5.73,fade(ICE,k),2.)
	# A sample file only lights the outer ports. No playback of private sound.
	for j in 3:
		var y=268.+sin(seconds*.7+j)*11.+j*18.
		ln(405.+j*24.,y,432.+j*31.,y,fade(WARM,.26),1.76)

func coolant_line():
	var u=.5+.5*sin(seconds*.64)
	slip(1021.,342.,66.,7,9.)
	vapor(478.,486.,86.,.27,.0)
	vapor(633.,457.,125.,.25,.29)
	vapor(805.,408.,146.,.197,.69)
	vapor(277.,354.,221.,.25,.77)
	wash(1022.,333.,57.,93.,u)
	ln(240.,668.,283.,668.,fade(ICE,.18+.58*u),1.9)
	ln(482.,668.,525.,668.,fade(ICE,.18+.58*u),1.9)
	# Sled stays empty; no implied handoff.
	sector(1052.,408.,38.,.07,2.11,fade(INK2,.48),4.)

func last_embarkation():
	var h=react("summary")
	for i in 3:
		var p=Vector2(307.+17.*i,483.+i*15.)
		g.draw_line(p,p+Vector2(53.,-61.),fade(ICE,.22+.55*clampf(h*3.-i,.0,1.)),1.85,true)
	ln(199.,460.,220.,460.,EDGE,1.5)
	if h>.09:txt("G7",262.,465.,18,fade(TINT,h),"mono")
	var u=react("unlock")
	slip(557.,426.,63.,9,9.)
	sector(599.,507.,12.,-2.86,.1+u*5.86,VERMILION,1.7)
	# The paper oscillograms differ by 48 seconds. Both strips continue
	# to record locally if the permission service goes offline.
	var f=react("cal")
	for j in 2:
		var x=889.+j*65.
		for i in 16:
			var d=5. if i%5 else 23.
			var y=501.+i*5.+j*2.
			ln(x,y,x+d,y,fade(INK2,.69),1.47)
		var pos=Vector2(875.+j*104.,415.)
		var a=seconds*TAU/60.+j*TAU*48./60.
		var p=pos+Vector2.from_angle(a)*29.
		g.draw_line(pos,p,fade(ICE,.43+.51*f),2.,true)
		disc(pos.x,pos.y,2.9,BONE)
	ln(887.,541.,915.,541.,fade(VERMILION,f),1.7)
	ln(950.,583.,979.,583.,fade(VERMILION,f),1.7)
	var t=react("prop")
	var k=fposmod(seconds/8.,1.) if g.cfg.motion else .5
	var v=Vector2(1249.,469.).lerp(Vector2(1396.,423.),k)+Vector2(0.,17.*sin(k*PI))
	disc(v.x,v.y,3.,fade(ICE,.29+.62*t))
	if t>.02:txt("8 s",1311.,447.,16,fade(SNOW,t),"mono")
	slip(1592.,369.,78.,9,13.,.0,INK2)
	ln(1592.,458.,1592.+71.*react("right"),458.,VERMILION,2.)
	var y=146.+sin(seconds*.3)*9.
	ln(1168.,y,1168.,y+10.,fade(ICE,.77),2.)

func render(id,r,t):
	surface_rect=r
	norm=r.size/Vector2(1860.,846.)
	seconds=t if g.cfg.motion else .0
	plane()
	match id:
		"coldcradle20":coolant_line()
		"deeplast20":last_embarkation()
		"postmark20":late_post()
		"stitchroom20":corner_light()
		"waxstage20":opera_booth()
		"arrival20":berth_recall()
		"twofold20":privacy_shell()
		"weft20":loom_sample()
		"bookkeep20":returns_carousel()
		"quayframe20":shoreline()
		"wheelproof20":optical_reader()
		"pledges20":two_pledges()
		"greytide20":counting()
		"emulsionglass20":glass_hood()
		"wellmouth20":shaft_gate()
		"oversize20":orbit_shelf()
		"origin20":archive_origin()
		"coldgate20":seal_check()
		"wick20":wick()
		_:
			restore()
			return super.render(id,r,seconds)
	restore()
	return true
