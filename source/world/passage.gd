extends "res://world/binder.gd"
# Section cuts at the partitions of three occupied spaces. Local origin is
# the expansion seam at the back of the floor. The lamp and floor inlay share
# perspective. The foreground contains only a header and a short sill.
const HULL=Color("11193c")
const RUST=Color("98463d")
const TIDE=Color("315673")
const AZURE=Color("8adfff")
const RICE=Color("f6eed7")
const SUNSET=Color("ffcb77")
const INLAY=Color("aa6843")
const JADE_2=Color("0e474a")
const ART=[[],[Color("898daa"),Color("484c74"),Color("ffe2ad")],[Color("536ea4"),Color("24417e"),Color("72deff")],[Color("f3dfbc"),Color("0c3f49"),Color("f6b46c")]]
const RAIL=[0.,.808,.777,.796]
const DEPTH=[0.,.011,.030,.005]

func cut_line(points,fill,rim=HULL):
	var v=PackedVector2Array()
	for q in points:v.append(Vector2(q[0],q[1]))
	poly(v,fill)
	if rim.a>.0:outline(v,rim,1.7)

func footing(id,n,axis,lit):
	var p=ART[id]
	var span=48. if id==2 else 27. if id==1 else 37.
	# The painted lip is behind the walking line. Its reflected colour ends
	# at the worn metal strips on either side of a flush joint.
	var q=Vector2(axis*74.,285.)
	var scrim=PackedColorArray([fade(HULL,.58),fade(HULL,.52),fade(HULL,.0),fade(HULL,.0)])
	g.draw_polygon(PackedVector2Array([Vector2(-span*1.1,0),Vector2(span,0),Vector2(span*2.,0)+q,Vector2(-span,0)+q]),scrim)
	var anchor=Vector2(0.,-10.)
	var tangent=q.normalized()
	var aim=Vector2(tangent.y,-tangent.x)
	for u in [-1.,1.]:
		var a=anchor+Vector2(6.*u,.0)
		var b=Vector2(5.*axis+7.*u,335.)
		g.draw_line(a,b,fade(Color("08172e"),.69),2.3,true)
		g.draw_line(a+Vector2(1.,.0),b+Vector2(1.,.0),fade(p[0],.54),.88,true)
	if id==2:
		# Cold and warm wings have opposite marks for moving sample trays.
		for i in range(4):
			var a=Vector2(12.*axis,3.+i*9.)
			g.draw_line(a,a+Vector2(18.*axis,-3.),fade(SUNSET,.72-i*.086),3.3,true)
	elif id==3:
		for u in [-1.,1.]:
			var a=Vector2(2.*u,.0)
			ln(0.,7.,13.*u,31.,INLAY,1.7)
			ln(13.*u,31.,3.*u,67.,p[2],1.5)
	var glow=AZURE if id==2 and n==1 else SUNSET if id==2 else p[2]
	var peak=fade(glow,(.18+.17*lit) if id==2 else .14)
	var fadeout=fade(glow,.0)
	var left=Vector2(-span*.68,1.)
	var right_=Vector2(span*.71,1.)
	g.draw_polygon(PackedVector2Array([left,right_,right_+q*.71+aim*9.,left+q*.66]),PackedColorArray([peak,peak,fadeout,fadeout]))
	for i in 9:
		var k=sin(float(n*168+i*71+id*3))
		var start=Vector2(k*32.+22.*axis,7.+float(i)*8.34)
		g.draw_line(start,start+Vector2(1.+k*8.,-.87),fade(p[0],.26),.87,true)

func fabric(dt,lit):
	# Two lengths of thermal lining concertina into a small triangular recess.
	# A foot above the floor a woven keeper tensions them together.
	cut_line([[-81,-979],[74,-979],[46,-659],[20,-61],[19,0],[-24,0],[-35,-550]],Color("5a5e88"))
	cut_line([[-51,-831],[59,-831],[32,-640],[20,-209],[-21,-86],[-25,-455]],Color("181b44"))
	cut_line([[-97,-778],[68,-778],[68,-710],[-66,-700],[-97,-718]],Color("6f7599"))
	ln(-74,-718,58,-725,Color("d9bfa0"),5.)
	ln(-75,-713,58,-720,Color("3b3155"),2.)
	var t=-355.
	var tip=-63.
	for j in range(4):
		var xx=-39.+22.*j
		var s=-19.+j*10.
		var d=-33.+j*17.+1.67*sin(.65*dt+float(j))
		var a=Color(["313967","414976","1d234d","353b70"][j])
		cut_line([[xx,-711-j*1.],[xx+19.,-712-j*1.],[s+7.,t+12.],[d+17.,tip-8*j],[d,tip-6*j],[s-2,t]],a)
		ln(xx+16.,-689.,s+3,t-9.,fade(Color("c8c7ec"),.46),1.)
		ln(d+2.,tip-22.-6*j,d+14.,tip-24.-8*j,Color("dfb892"),2.)
		ln(d+2.,tip-28.-6*j,d+14.,tip-30.-8*j,Color("d6d6ee"),3.)
		edge(xx+2.,-737.,12.,46.,5.,Color("2c335e"),Color("84879e"))
		peg(xx+9.,-721.,3.6)
	cut_line([[-26,t-18],[24,t-24],[22,t+18],[-23,t+23]],Color("7c5954"))
	ln(-24,t-13,23,t-19,Color("d8a48a"),1.6)
	ln(-22,t+17,21,t+11,Color("dba283"),1.5)
	edge(5.,t-15.,21.,30.,4.,Color("e3b97b"),HULL)
	edge(9.,t-11.,13.,22.,3.,RUST)
	ln(9.,t,21.,t-1,Color("ffe3ae"),1.8)
	# A short loop, held taut, won't slap against the skirting.
	path([Vector2(-14.,-72.),Vector2(-9.,-18.),Vector2(11.,-16.),Vector2(15.,-88.)],HULL,3.)
	peg(2.,-16.,5.5)
	ln(-19.,-3.,17.,-3.,Color("b8b3c7"),2.5)

func gutter(t,lit):
	# Condensation returns to a channel beneath the sill. Its meniscus is
	# isolated from the leaking union on the far side of the kitchen.
	cut_line([[-84,-971],[61,-971],[32,-680],[18,-123],[31,-25],[18,0],[-29,0],[-35,-643]],Color("545879"))
	cut_line([[-53,-820],[46,-820],[25,-629],[14,-171],[-11,-150],[-22,-620]],Color("a3a0b6"))
	cut_line([[-28,-678],[-13,-712],[17,-704],[18,-671],[6,-203],[-22,-175]],Color("394e76"))
	cut_line([[-22,-667],[-10,-698],[8,-692],[8,-630],[-2,-215],[-16,-209]],Color("417396"))
	ln(-9,-687,-16,-211,Color("a1c5d6"),2.7)
	ln(7,-658,-3,-208,fade(AZURE,.76),1.7)
	cut_line([[-46,-781],[129,-781],[61,-731],[34,-672],[18,-677],[26,-722],[-45,-725]],Color("777797"))
	ln(-37,-727,26,-724,Color("ffd79e"),3.4)
	ln(23,-669,42,-715,Color("c3c2d5"),2.)
	for j in 4:
		var u=fposmod(t*(.118+j*.016)+j*.26,1.)
		var p=Vector2(-4.-4.*u,-650.+430.*u)
		ln(p.x,p.y-12.,p.x,p.y,fade(AZURE,.49),2.)
		disc(p.x,p.y,2.45,AZURE)
		disc(p.x-.47,p.y-1.,1.2,PAPER)
	cut_line([[-31,-199],[12,-216],[14,-164],[5,-144],[-29,-158]],Color("273860"))
	ln(-26,-187,12,-201,Color("b6b4c5"),2.1)
	ln(-24,-182,12,-195,fade(SUNSET,.46+.32*lit),1.83)
	cut_line([[-29,-162],[7,-152],[17,-23],[-23,-23]],Color("747599"))
	for j in 4:ln(-16,-107+j*9,4,-104+j*9,Color("3b456a"),3.1)
	ln(-24,-22,18,-22,HULL,4.)
	ln(-27,-17,19,-17,Color("bda7a1"),2.)

func cold(n,lit):
	var steel=Color("395c91")
	var alloy=Color("7890c5")
	var exposed=Color("bdcde6")
	var enamel=Color("1a376c")
	var deep=Color("091a3a")
	var accent=AZURE if n==1 else SUNSET
	# The retracting section runs in the side jamb. Pressure strips sit
	# behind glass, and the toe kick breaks the edge of the footlights.
	cut_line([[-88,-1000],[116,-1000],[57,-606],[37,-529],[37,-128],[60,-48],[57,-6],[44,4],[-56,4],[-62,-51],[-40,-150],[-40,-551],[-69,-643]],deep)
	cut_line([[-83,-842],[88,-842],[42,-595],[21,-540],[-38,-540],[-68,-622]],steel)
	cut_line([[-55,-764],[68,-724],[42,-593],[21,-540],[-15,-571]],enamel)
	cut_line([[-111,-611],[-44,-633],[51,-628],[96,-561],[36,-539],[-53,-553]],Color("27497e"))
	cut_line([[-42,-630],[3,-627],[35,-576],[22,-546],[-36,-549],[-68,-607]],alloy)
	cut_line([[-66,-601],[-34,-569],[-36,-548],[-56,-551],[-74,-582]],steel)
	ln(-45,-628,2,-625,exposed,1.6)
	ln(4,-625,33,-579,fade(SNOW,.76),1.8)
	ln(-92,-599,-66,-603,accent,3.4)
	ln(32,-579,83,-569,accent,2.4)
	cut_line([[-35,-571],[14,-557],[26,-536],[26,-113],[6,-81],[-37,-126]],steel)
	cut_line([[-36,-557],[-19,-551],[-19,-133],[-34,-144]],alloy)
	ln(-36,-552,-36,-153,exposed,1.6)
	cut_line([[-18,-538],[9,-530],[14,-520],[13,-151],[2,-130],[-17,-150]],deep)
	cut_line([[-12,-522],[4,-516],[4,-175],[-11,-158]],tint(accent,.56+.34*lit))
	cut_line([[-10,-519],[.0,-513],[.0,-174],[-11,-160]],fade(accent,.65+.28*lit),Color.TRANSPARENT)
	ln(-4,-514,-4,-190,fade(RICE,.38+.43*lit),1.3)
	for j in [0,1]:
		var y=-482.+j*254.
		cut_line([[-18,y],[12,y+6.],[12,y+38],[-18,y+34.]],enamel)
		ln(-17,y+4,11,y+10,alloy,1.45)
		for i in (2 if j==0 and n==2 else 1):
			ln(-12.,y+16.+8.*i,6.,y+20.+8.*i,accent,3.1)
	ln(23,-511,23,-145,fade(exposed,.53),1.1)
	cut_line([[-42,-151],[17,-139],[38,-115],[53,-51],[-61,-55]],alloy)
	cut_line([[-42,-152],[-23,-144],[-39,-54],[-61,-56]],steel)
	cut_line([[-19,-137],[13,-131],[22,-116],[30,-68],[-30,-71]],enamel)
	ln(-29,-73,31,-70,exposed,1.4)
	ln(-41,-47,41,-45,alloy,1.6)
	ln(-54,-27,49,-25,accent,6.3)
	ln(-54,-25,42,-23,fade(SNOW,.73),1.7)
	for i in 4:ln(-47.+i*12,-41,-41.+i*12,-47,Color("253354"),3.1)
	for j in 2:
		ln(-44.+j*6,-94-j*4,-36.+j*6,-78-j*4,fade(exposed,.51),1.1)
		ln(-43.+j*6,-93-j*4,-35.+j*6,-77-j*4,fade(HULL,.57),1.1)

func fillet(ctx,from,to,bow,thick,dark,lit):
	# Two edge colours follow the same elliptical wood strip.
	var rail=PackedVector2Array()
	for j in 21:
		var t=j*.05
		var v=from*(1.-t)*(1.-t)+2.*(1.-t)*t*bow+to*t*t
		rail.append(v)
	g.draw_polyline(rail,dark,thick+3.,true)
	g.draw_polyline(rail,lit,thick,true)
	g.draw_polyline(rail,ctx,maxf(1.,thick*.20),true)

func folio(n,lit):
	var dark=Color("063440")
	var gold=Color("ffcc81")
	var shadow=Color("a76236")
	var pearl=Color("ffedd7")
	var worn=Color("d8bab0")
	cut_line([[-63,-929],[74,-929],[55,-702],[20,-569],[14,-154],[48,-64],[66,-24],[56,1],[-63,1],[-59,-45],[-26,-153],[-26,-605]],dark)
	cut_line([[-38,-867],[44,-871],[28,-655],[-26,-549]],Color("20655f"))
	# The material samples of the reading room are tensioned into a fan.
	# The observer's position drives the single bright strip on the glass.
	var axis=Vector2(-3.,-472.)
	for j in range(8):
		var dir=Vector2.UP.rotated((j-3.5)*.156)
		var left=axis+dir.rotated(-.078)*261.
		var right_=axis+dir.rotated(.078)*261.
		var tip=axis+dir*281.
		var hi=pearl if (n+j)%2==1 else worn
		poly([axis,left,tip,right_],hi)
		poly([axis,tip,right_],tint(hi,.79))
		path([axis,left,tip,right_,axis],Color("493138"),1.6)
		path([left,tip,right_],shadow,4.)
		path([left,tip,right_],gold,1.8)
	for d in [-1.,1.]:
		fillet(pearl,axis+Vector2(13.*d,-7.),axis+Vector2(238.*d,-297.),axis+Vector2(50.*d,-194.),19.,HULL,worn if d<0. else pearl)
		fillet(gold,axis+Vector2(8.*d,-4.),axis+Vector2(226.*d,-302.),axis+Vector2(51.*d,-199.),4.8,HULL,shadow)
		fillet(pearl,Vector2(9.*d,-148.),Vector2(83.*d,-21.),Vector2(21.*d,-80.),22.,HULL,worn)
		fillet(gold,Vector2(7.*d,-148.),Vector2(76.*d,-18.),Vector2(17.*d,-76.),5.,HULL,shadow)
	cut_line([[-18,-493],[17,-487],[12,-154],[23,-53],[-21,-56],[-14,-150]],pearl)
	cut_line([[-7,-485],[7,-485],[3,-154],[-5,-154]],Color("604836"))
	ln(1,-465,-1,-171,gold,1.+lit*2.)
	for j in [0,1]:
		var v=Vector2(-.5,-466.+j*303.)
		dia(v.x,v.y,29.,HULL)
		dia(v.x,v.y,26.,shadow)
		dia(v.x,v.y,22.,gold)
		dia(v.x,v.y,19.,JADE_2)
		dia(v.x,v.y,15.,dark)
		peg(v.x,v.y,6.,Color("d69b5a"))
	cut_line([[-68,-43],[-43,-51],[42,-51],[68,-43],[68,-12],[-68,-12]],dark)
	ln(-64,-39,62,-39,gold,2.)
	ln(-32,-31,32,-31,worn,1.3)
	ln(-17,-25,16,-25,shadow,3.4)
	ln(-67,-7,64,-7,shadow,7.)
	ln(-67,-11,63,-11,gold,1.4)

func draw_back(r,x,n,id,locals_):
	var axis=-1. if n==1 else 1.
	var z=r.size.y/952.
	var y=r.position.y+r.size.y*RAIL[id]
	var dist=9999.
	for a in locals_:dist=minf(dist,absf(x-r.position.x-r.size.x*a))
	var lit=1.-smoothstep(98.,461.,dist/z)
	var w=[0.,107.,148.,102.][id]*z
	gradient(x-w,-1,w,y+5.,fade(HULL,.0),fade(HULL,.41),true)
	gradient(x,-1,w,y+5.,fade(HULL,.41),fade(HULL,.0),true)
	# A joint in the floor replaces the hard edge where floor colours change.
	gradient(x-32.*z,y-37.*z,32.*z,405.*z,fade(ART[id][1],.0),fade(ART[id][1],.58),true)
	gradient(x,y-37.*z,32.*z,405.*z,fade(ART[id][1],.58),fade(ART[id][1],.0),true)
	place(Vector2(x,y),.0,z)
	footing(id,n,(x-800.)/855.,lit)
	g.draw_set_transform(Vector2(x,y),.0,Vector2(z*(-axis if id!=1 else 1.),z))
	if id==1:
		if n==1:fabric(clock(),lit)
		else:gutter(clock(),lit)
	elif id==2:cold(n,lit)
	else:folio(n,lit)
	restore()

func draw_front(x,z,id,n,u):
	# A passing header, never an opaque post between the camera and a person.
	if u<.01:return
	var brass=ART[id][2]
	var dark=ART[id][1]
	g.draw_set_transform(Vector2(x,.0),.0,Vector2(z*(1. if n==1 else -1.),z))
	poly([Vector2(-143,-8),Vector2(176,-8),Vector2(47,84),Vector2(-61,84)],fade(HULL,u*.91))
	poly([Vector2(-102,-9),Vector2(157,-9),Vector2(51,72),Vector2(-49,72)],fade(dark,u))
	ln(-36,73,43,73,fade(brass,u*.6),3.7)
	if id==1:
		path([Vector2(-104,0),Vector2(-81,27),Vector2(-61,74),Vector2(-77,88),Vector2(-96,57),Vector2(-104,0)],fade(dark,u),8.)
	elif id==2:
		for i in range(4):
			ln(-46.+i*21.,43.,-35.+i*21.,28.,fade(SUNSET,u*.7),6.)
	else:
		for i in [-1.,1.]:
			var v=Vector2(35.*i,.0)
			path([v,Vector2(27.*i,69.),Vector2(.0,111.),-v],fade(brass,u*.46),2.4)
	restore()
