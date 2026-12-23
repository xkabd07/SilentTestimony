extends "res://world/binder.gd"

# Local coords are 1860 x 846, before any crop, camera drift or walk.
# All operation animations follow the current gesture. They do not set facts.
const ICE=Color("c6f9ff")
const BONE=Color("ffebbc")
const PINE=Color("145768")
const SHADOW=Color("132140")
const RUST=Color("e85743")
const CLR=Color("72d7cb")
const WARM=Color("ffcd89")
var surface_rect
var norm
var seconds=.0

func react(id):
	if g.s.is_empty():return .0
	var phase=g.s.get("temp",{})
	if id in phase.get("seen",[]) or id==phase.get("pending",""):return 1.
	if g.s.get("mode","")!="field":return .0
	var p=g.stage.puppet
	if not p or not p.inspection or p.intent!="inspect_"+id:return .0
	return smoothstep(.28,.83,clampf(p.action/maxf(p.span,.01),.0,1.))

func plane(x=.0,y=.0,theta=.0,horizontal=1.,vertical=1.):
	g.draw_set_transform(surface_rect.position+Vector2(x,y)*norm,theta,Vector2(horizontal,vertical)*norm)

func wash(x,y,w,h,phase,light=ICE):
	# Oblong reflection on the glazing. Stops moving when reduced motion is on.
	var v=fposmod(phase,1.)
	var z=x+w*v
	var r=minf(w*.12,26.)
	var a=.55*sin(PI*v)
	poly([Vector2(z,y),Vector2(z+r,y),Vector2(z+r-h*.16,y+h),Vector2(z-h*.16,y+h)],fade(light,a*.48))
	ln(z+r+5.,y,z+r+5.-h*.16,y+h,fade(light,a),1.7)

func slip(x,y,w,count,dist,angle2=.0,c=INK2,skew=0.):
	# Page ruling, no invented letters or dates. Leave room for the seal.
	plane(x,y,angle2)
	for row in count:
		var top=row*dist
		var end=w*(.64+.066*(row*7%6))
		var sh=top*skew
		ln(sh,top,end+sh,top,fade(c,.48 if row else .67),1.4 if row else 2.4)
	plane()

func clip(x,y,angle2,w,key,col=CLR):
	# A sliding witness indicates which face was viewed. It never signs or
	# opens the original.
	plane(x,y,angle2)
	edge(-3,-5,w+6,10,4,SHADOW,BRONZE)
	ln(2,0,w-2.,0,fade(ICE,.27),1.4)
	var right=react(key)
	var px=lerpf(6.,w-6.,right)
	edge(px-6.,-3.,12.,6.,2.,BONE if right<.93 else col)
	if right>.93:ln(4,-1,w-14,-1,fade(col,.83),1.6)
	plane()

func sector(cx,cy,rad,angle2,range2,col,w=2.3):
	g.draw_arc(Vector2(cx,cy),rad,angle2,angle2+range2,38,col,w,true)

func booth():
	# Rainwater falls through three fold-out, letter-shaped buckets. The
	# clipping drawer stays closed until Lu actually pulls it out.
	var q=g.s.get("quote","")
	var near=g.s.get("chapter","")=="009"
	var seen=near or "拉开抽屉" in q or g.s.get("line",0)>7
	var u=1. if seen else .0
	if "拉开抽屉" in q and g.cfg.motion:u=smoothstep(.0,.68,g.flow.char_time)
	if u<.995:
		plane(1089.,583.,.0,1.,1.-u)
		poly([Vector2(-109.,.0),Vector2(138.,.0),Vector2(114.,76.),Vector2(-151.,76.)],Color("222241"))
		edge(-125,2,229,24,4,Color("9b5342"),Color("49203c"))
		edge(-38,7,52,12,5,BRONZE,BONE)
		plane()
	for i in 3:
		var z=[Vector2(1772.,126.),Vector2(1775.,243.),Vector2(1726.,342.)][i]
		var v=fposmod(1.383*seconds+.31*i,1.)
		var y=z.y+v*v*[53.,49.,55.][i]
		ln(z.x-1,y,z.x,y+3.+v*3.,fade(ICE,.83),2.)
		disc(z.x-1,y+5.,2.+v,fade(ICE,.72))
	var intensity=1. if near else .38
	gradient(975,249,383,236,fade(WARM,.21*intensity),fade(WARM,.0))
	if near:ln(1109,246,1225,246,BONE,3.)
	wash(909,423,431.,113.,.073*seconds+.23)

func echo_room():
	var heard=react("mothercopy")
	var p=Vector2(879.,465.)
	for k in range(3):
		var f=fposmod(.28*seconds+.33*k,1.)
		sector(p.x,p.y,115.+94.*f,-1.41,2.64,fade(ICE,(.11+.55*heard)*sin(PI*f)),1.9)
	for i in 6:
		var x=251.+i*11.
		ln(x,548.,x,556.,fade(BONE if react("lease")<.9 else CLR,.92),4.)
	slip(1436,484,131,5,7,.0,INK2,-.43)
	clip(1471,522,.0,43,"permit")
	wash(806,406,138,112,.14*seconds)

func concord():
	# Two polarizing vanes ride on the round arm. They cross only for the
	# examination. No beam stays over the photo after the viewer steps away.
	var k=react("photo")
	var view=4.*k*(1.-k)
	plane(408,454,1.19*k)
	disc(0.,0.,47.,Color("413e66"))
	circle(.0,.0,47.,BRONZE,1.9)
	for i in 5:
		var y=(i-2.)*16.
		var x=sqrt(43.*43.-y*y)
		ln(-x,y,x,y,fade(ICE,.37+.45*view),2.)
		ln(-x,y+4,x,y+4,fade(CLR,.29),4.)
	sector(.0,.0,43.,.74,1.98,BONE,3.)
	dia(.0,-42.,4.,BONE)
	plane()
	if view>.001:poly([Vector2(388,493),Vector2(431,493),Vector2(470,553),Vector2(321,553)],fade(ICE,.42*view))
	slip(862,376,151,8,14)
	# The repeat strokes are visible in the dedicated examination only.
	ln(957,564,1010,564,fade(SHADOW,.46),1.)
	clip(1032,358,PI*.5,65,"grant")
	slip(1414,411,96,5,9.,.0,INK2,-.61)
	slip(1497,481,94,5,10.,.0,INK2,-.66)
	clip(1362,498,.0,49,"counter")

func folio():
	# The old binder in the story has six hinges. Three large rings are
	# painted, three more articulate between them. Lower middle is mis-seated.
	slip(272,463,84,6,10,-.033,INK2,-.42)
	slip(411,459,76,6,10,.016,INK2,-.38)
	for j in 3:
		var v=react("books")
		plane(381.-12.*j,452.+25.*j,-.015)
		for side in [-1.,1.]:
			var gap=(1.+4.*v) if j==1 else -.8
			var rim=Vector2(14.*side,2.)
			var mid=Vector2(11.*side,-2.5)
			var end=Vector2(gap*side,-4.2-(3.*v if side==1 and j==1 else .0))
			disc(rim.x,rim.y,4.7,Color("584032"))
			path([rim,mid,end],Color("271d39"),6.4)
			path([rim,mid,end],Color("aaa0ab"),3.55)
			path([rim-Vector2(.0,1.),mid-Vector2(.0,1.),end-Vector2(.0,1.)],PAPER,1.)
	plane()
	slip(834,465,107.,6,8,.0,INK2,-.416)
	slip(987,502,99.,4,7,.0,INK2,-.1)
	clip(931,491,.0,35,"short")
	var v=react("screen")
	plane(1577.,391.)
	dia(-3.,2.,6.,BONE if v<.5 else ICE)
	sector(0,0,34.,2.11+v*1.2,1.56,WARM,1.8)
	plane()
	wash(1516.,434.,82.,77.,.17*seconds+.59)

func sample_carriers():
	# Rotate the paper within its closed cylinder. The two collections never
	# share a container. No sample enters the archive.
	var k=react("sample")
	plane(280.,319.,-.28)
	for i in range(8):
		ln(-34.,i*8.,27.-float(i%3)*6.,i*8.,fade(INK2,.41),1.8)
	plane()
	wash(261,297,48,216,.24+k*.63)
	slip(820,370,122,6,10,.0,INK2,-.52)
	slip(971,398,90,6,9,.0,INK2,-.55)
	clip(816,342,-1.05,30.,"retake")
	clip(955,382,-1.05,30.,"retake")
	for j in 3:slip(1441.+j*77.,387.-(14 if j==1 else 0),50.,6,8.,(j-1)*.195)
	clip(1504,465,.0,65.,"intake")
	for i in 9:
		var h=fposmod(.089*seconds+.28*i,1.)
		var at_x=1036.+41.*sin(i*5.4)+i*31.
		var at_y=213.+.18*(at_x-1036.)-159.*h
		circle(at_x,at_y,1.54+(i%3)*1.2,fade(ICE,.53*sin(PI*h)),1.)

func port_flight():
	slip(366,461.,103.,6,11.,-.017,INK2,.31)
	clip(398,549,-.019,51,"ship")
	# The line ends where the independent source ends.
	var v=react("split")
	for j in 7:
		var y=332.+j*12.
		ln(765.,y,829.-(j%3)*14.,y,fade(ICE,.6),1.7)
		if j in [0,3]:ln(928.,y,994.,y,fade(ICE,.65),1.7)
		ln(755.,y,758.,y,fade(CLR,.79),2.1)
	if v>0.:ln(759.,328.+v*93.,848.,328.+v*93.,fade(ICE,v),2.3)
	clip(1292.,535.,0.,55.,"route")
	wash(771,303,66,108,.09*seconds)
	wash(946,306,68,100,.09*seconds+.19)

func register_room():
	var seen=react("seal")
	# Twin pressure impressions in a hinged witness cover, never an open lock.
	plane(1155.,496.)
	edge(-34.,-28.,68.,58.,14.,SHADOW,BRONZE)
	edge(-30.,-24.,60.,48.,12.,Color("775445"),BONE)
	for i in [-1.,1.]:
		disc(i*14.,.0,12.,Color("521d34"))
		disc(i*14.,-1.,10.,Color("b33338"))
		sector(i*14.,-1.,7.,-2.,4.,BONE,1.2)
		dia(i*14.,-1.,4.,BONE,false)
	ln(-17.,18.,17.,18.,BONE,1.6)
	# Read-only light vane runs over the two intact seals.
	if seen>0.:ln(-22.,-18.+seen*35.,22.,-18.+seen*35.,ICE,1.78)
	plane()
	for j in 5:
		var x=638.+j*31.
		var k=react("mirror")
		ln(x,532.-94.*k,x+19.,502.-94.*k,fade(ICE,.49),1.75)
		slip(x,495.,21,5,7.,0,ICE,-.45)
	slip(1477.,422.,78.,8,10.,.0,INK2,-.28)
	slip(1618.,419.,72.,8,10.,.0,INK2,-.25)
	clip(1499,520,.0,62,"paper")
	for i in range(5):ln(202.+i*13.,491.,202.+i*13.,517.,fade(INK2,.52),1.9)
	clip(231,513.,.0,37.,"roll")

func rinse():
	# Closed water circuits. The coats are clipped to the warm wall at
	# both ends and the return tubes carry water rather than light.
	for i in 3:
		var y=227.+i*142.
		if i==2:y=505.
		for j in 13:
			var t=fposmod(seconds*.26+j*.173,1.)
			var px=202.+78.*sin(j*5.55)+sin(t*3.)*6.
			var py=y+7.-44.*t
			circle(px,py,1.45+(j%3),fade(ICE,.79*sin(PI*t)),1.03)
	for i in 3:
		ln(387.+i*12.,554.,387.+i*12.,561.-14.*sin(seconds*1.89+i),fade(ICE,.8),3.1)
	var first=g.s.get("chapter","")=="011" and g.s.get("beat",0)==4
	var step=g.s.get("line",0) if first else 0
	var k=.0 if step<3 else 1.
	if step>=8:k=1.-smoothstep(.12,.92,g.flow.char_time) if g.cfg.motion else .0
	# Remove the open lid on the static background from the action area.
	# The neighbouring dry shelf has precisely the same depth.
	image_part("rinsearc20",Rect2(712,500,200,113),Rect2(508,500,200,113))
	plane(618,583)
	g.draw_set_transform(surface_rect.position+Vector2(617.,583.)*norm,0.,Vector2(1.,.20)*norm)
	disc(-11.,.0,68.,fade(BACK,.42))
	plane(615,563)
	edge(-55,-5,111,34,11,Color("413955"),NIB)
	edge(-53,-5,108,32,11,Color("ae8590"),BRONZE)
	rect(-51,4,32,17,Color("735675"))
	rect(2,3,42,21,Color("e5c8a6"))
	edge(-55,-14,111,26,9,Color("e7d2b6"),NIB)
	edge(-48,-11,96,19,8,Color("19254f"))
	peg(.0,17,4.)
	var a=k*2.09
	if a<=PI*.5:
		plane(615,551-sin(a)*7.,.0,1.,maxf(.085,cos(a)))
		edge(-56,-2,113,33,11,Color("977381"),NIB)
		edge(-55,-4,111,28,9,Color("ebc297"),SNOW)
		ln(-40.,.0,36.,.0,SNOW,1.93)
	else:
		plane(615,551-sin(a)*7.,.0,1.,-maxf(.08,absf(cos(a))*2.2))
		edge(-55,-2,111,44,12,Color("dfa87e"),NIB)
		edge(-49,.0,97,39,10,Color("2c3054"),BRONZE)
		ln(-42.,31.,12.,33.,Color("545079"),2.3)
	plane()
func meeting():
	# Seven tactile beads under the glass mark packets already received.
	# Do not count time to the far station or predict when it will answer.
	var n=clampi(int(g.s.get("line",0)),0,6)
	for j in range(n):
		var x=1081.+j*73.5
		ln(x-13,604,x+9,607,fade(ICE,.83),1.98)
	for j in range(16):
		var t=fposmod(seconds*.24+j*.357,1.)
		ln(537.+t*19.,173.+j*9.,550.+t*19.,171.+j*9.,fade(BONE,.38*sin(PI*t)),1.4)

func roving_press():
	# Archival roll on left stays sealed. Only the isolated bench in the
	# middle may turn and emboss a comparison strip.
	var k=react("blank")
	for j in 7:
		var x=362.+j*9.
		ln(x,650.,x+1.,661.-8.*k,fade(INK2,.19+.6*k),1.6)
	wash(306.,565.,113.,99.,.14+.63*k)
	var turn=react("trail")
	for y in [425.,495.]:
		for j in 3:
			var ph=fposmod(.085+turn*1.45+j/3.,1.)
			var yy=y-15.+ph*30.
			var a=.83*sin(PI*ph)
			ln(748.,yy,853.,yy,fade(PAPER,a),2.4)
			ln(950.,yy,999.,yy,fade(PAPER,a),2.4)
	var p=Vector2(875.,502.)
	for j in 16:
		var d=j+turn*4.
		var x=p.x+5.9*d
		var y=p.y+5.*d
		if turn>0:ln(x,y,x+28.,y-.6,fade(INK2,smoothstep(.0,2.,d)*turn*.39),1.52)
	clip(1115.,614.,.0,74.,"trail")
	slip(1260.,462.,91.,4,7.)
	slip(1463.,365.,96.,5,8.)
	clip(1291.,516.,.0,68.,"job")
	clip(1499.,429.,.0,68.,"job")
func delegate():
	var k=react("retired")
	for j in 2:
		slip(293.,386.+j*110.-20.*k,59.,3,6.,-.01,INK2)
	clip(261.,445.,-PI*.52,49.,"retired")
	slip(560.,426.,40,5,8,.0,INK2,.254)
	clip(509.,512.,.0,51.,"succession")
	# The same diagonal emboss passes over the authorization and the
	# separate delivery register. Three work lamps, one receipt.
	for j in 2:
		var label=["statement","steward"][j]
		var t=react(label)
		var x=837.+j*328.
		plane(x,455.,-.022)
		for p in range(7):
			var w=2.5 if p in [1,3,4] else 1.5
			ln(p*5.-20.,-11.,p*5.-26.,1.,fade(BONE if not j else SHADOW,.37+.57*t),w)
		plane()
		clip(x-38.,513.,0.,63.,label)
	for j in 3:
		var x=1163.+j*44.
		disc(x,347.,11.,fade(WARM,.06+.18*react("steward")))
		sector(x,348.,16.,1.04,1.27,fade(BONE,.55),1.4)
	slip(1354.,406.,46,7,8.,.0,INK2,-.4)
	clip(1361.,510.,0.,40.,"case")
func statutes():
	var first=react("succ")
	slip(359,466,71,7,8,.0,INK2,-.34)
	slip(477,461,59,6,8,.0,INK2,.38)
	# Readers advance markers on the mount, never write on an official copy.
	for i in 3:
		plane(404.+42.*i,534.,.12-.08*i)
		edge(-4.,.0,11.,20.+8.*first,3.,Color("ac383f"),NIB)
		ln(-1.,4.,-1.,16.+8.*first,fade(BONE,.56),1.65)
	plane()
	clip(301.,515.,.0,49.,"succ")
	slip(766.,480.,67.,6,5.7,.0,INK2,.32)
	clip(799.,538.,0.,56.,"hold")
	slip(1101,493,61,6,6,.0,INK2,-.39)
	slip(1273,483,38,4,6,.0,INK2,.25)
	clip(1175,535,.0,41,"remove")
	for j in 2:
		slip(1526.+j*77.,453.,43,7,7.,.0,SEA,-.51)
		clip(1511.+j*78.,524.,0.,34.,"care")
	wash(1145.,239.,221.,112.,.08*seconds)
func stores():
	var k=react("rack")
	slip(257,515,104,3,10,-.027)
	clip(344.,528.,-.025,40.,"rack")
	for x in [98.,207.,454.,517.]:
		# A reading comes from the four supports; no signal emits from the
		# retired observation module even when all four have been checked.
		ln(x-6.,682.,x+6.,682.,fade(ICE,.23+.77*k),2.75)
	var f=react("body")
	for i in 2:
		plane(746.+121.*i,517.,.0)
		g.draw_arc(Vector2.ZERO,48.,.6+f,1.8+f,31,fade(ICE,.11+.26*f),1.48,true)
	plane()
	clip(773.,618.,0.,66.,"body")
	for i in 2:
		var q=react("meter")
		var x=1144.+i*58.
		for j in 9:
			var y=466.+j*10.
			ln(x-11.,y,x+(7. if j%3==0 else 1.),y,fade(SHADOW,.57),2.3)
		var y=482.+q*(29.+i*31.)
		dia(x+10.,y,4.,BONE)
	for i in 3:
		slip(1553.+i*76.,471.,38,8,11,.0,INK2,-.274)
		plane(1521.+i*80.,574.,.08)
		ln(0,0,31,-2,fade(RUST,.62),2.2)
	plane()
	clip(1602.,418.,.0,90.,"press")
	# Linear transfer gantry behind the sealed glass.
	var track=fposmod(seconds*.036,1.)
	var px=694.+track*530.
	edge(px,311.,61.,14.,5.,Color("55628a"),WARM)
	ln(px,315.,px+54.,315.,ICE,1.4)

const ASTROMETRY=preload("res://world/star_positions.gd")
func atlas_station(public):
	for j in 8:
		var p=ASTROMETRY.pin(j,249,407,237,183,48) if public else ASTROMETRY.pin(j,62,330,215,206)
		var move=react("coord" if public else "fourth")
		if public:
			disc(p.x,p.y+2.,5.5,BACK)
			peg(p.x,p.y-1.-move*3.,4.5,WARM)
		else:
			disc(p.x,p.y,2.5,ICE)
			sector(p.x,p.y,7.,.2+j,.8+move*4.,BONE,1.2)
			ln(p.x-5.,p.y,p.x+5.,p.y,fade(ICE,.85),1.5)
	if public:
		slip(858.,426.,43.,7,11.)
		slip(944.,426.,44.,8,12.)
		clip(925.,550.,0.,35.,"office")
		slip(1393.,478.,101.,9,10.,-.018,INK2,-.21)
		slip(1544.,467.,89.,10,11.,.012,INK2,.13)
		clip(1441.,613.,.0,44.,"rep")
		wash(271.,426.,148.,153.,.17*seconds)
	else:
		var p=ASTROMETRY.lift(ASTROMETRY.BEACON,62,330,215,206)
		dia(p.x,p.y,6.,WARM,false)
		# The right hand hole is inherited at a different margin. It is
		# visible just before the pale service arm crosses the plate.
		disc(718.,433.,6.7,SHADOW)
		circle(718.,433.,6.9,BONE,1.7)
		var q=ASTROMETRY.lift(ASTROMETRY.FILE,420.,439.,329.,110.)
		edge(q.x-9.,q.y-6.,18.,12.,2.,fade(BRONZE,.14),BONE)
		wash(429.,424.,317.,142.,.14+.67*react("sixth"))
		slip(950.,510.,41.,5,9.)
		clip(1054.,549.,.0,33.,"eleven")
		clip(1327.,512.,.0,48.,"mail")
		clip(1580.,614.,.0,111.,"pencil")
		for i in 5:
			var u=.5+.5*sin(1.4*seconds-.6*i)
			sector(1123.,189.,60.+i*4.,-.84,.78,fade(ICE,.112*u),1.75)
func tare():
	var read=react("casebox")
	slip(638.,487.,39.,3,10.,.02,INK2,.27)
	slip(385.,597.,31.,7,10.,.04,INK2,.47)
	for x in [227.,453.]:
		ln(x-13.,465.,x+7.,451.,fade(ICE,.41*read),1.45)
	clip(323.,560.,.0,41.,"casebox")
	slip(1088,418,28,3,7,-.02,INK2,-.44)
	clip(909.,543.,.0,64.,"wet")
	for i in 2:
		var x=1400.+i*170.
		var y=369.+130.*react("pin")
		ln(x,y,x+120.,y,fade(LENS,.71),1.75)
		dia(x+12.,y,3.,BONE,false)
		ln(x+44.,489.,x+49.,486.,BONE,1.5)
	wash(1399.,357.,132.,161.,seconds*.08)

func two_originals():
	# The weight pad has a local low rail that the administrative event
	# never touches. The two seals are physically on two separate straps.
	slip(357.,277.,97.,9,13.,-.04,INK2,.115)
	clip(392.,424.,-.024,50.,"thermal")
	slip(709.,498.,111.,5,9.,.0,INK2,-.48)
	for i in 5:
		var x=671.+i*46.
		var k=react("receipt")
		ln(x,622.,x+14.,622.,fade(BONE,.25+.6*k),3.)
		if i==2:ln(x,622.,x,617.-13.*k,ICE,2.2)
	wash(601.,467.,305.,77.,.21+.61*react("receipt"))
	for j in 2:
		var x=1267.+j*40.
		var y=525.+react("raw")*11.
		circle(x,y,10.,fade(SHADOW,.76),4.)
		sector(x,y,9.,-1.57,5.86,ICE if j else BONE,1.8)
		dia(x,y,4.,SHADOW,false)
	slip(1569.,423.,110.,7,12.,.0,INK2,.21)
	clip(1576.,544.,.0,69.,"extension")

func redress():
	var k=react("rev")
	slip(466.,433.,110.,4,11.)
	sector(501.,554.,26.,-1.64,1.5+4.68*k,BONE,3.2)
	# Printed lines move together, but there is no impression on the
	# witness line, even when the glass reads to the far end.
	for j in 2:
		var x=819.+j*106.
		slip(x,491.,64.,8,13.,-.011,INK2,-.32)
		var h=react("wrap")
		var y=497.+113.*h
		ln(x-8.-j*1.,y,x+43.,y,fade(SEA,.58*h),2.4)
	clip(859.,453.,.0,63.,"wrap")
	for i in 3:
		var x=1344.+i*118.
		slip(x,296.,81.,8+i,14.)
		ln(x,447.,x+68.,447.,fade(TINT,.58),1.3)
		var h=react("role")
		dia(x+37.,476.,6.,TINT if h<.9 else SEA,false)
	for i in 4:
		var u=fposmod(i*.27+seconds*.14,1.)
		ln(346.,378.-u*73.,352.,376.-u*73.,fade(ICE,.7*sin(u*PI)),2.)

func cross_station():
	slip(199.,391.,114.,7,19.,.0,INK2,.12)
	plane(227.,505.,-.05)
	ln(-1.,6.,81.,6.,fade(VERMILION,.61),2.5)
	ln(3.,11.,85.,11.,fade(VERMILION,.72),1.25)
	plane()
	clip(266.,592.,.0,53.,"sendfix")
	# The node stays stopped; any new power would need a separate reply.
	var r=react("oldrole")
	for i in 6:
		var x=818.+i*20.
		ln(x,260.,x,275.-6.*r,fade(ICE,.73),2.3)
		ln(x,443.,x,454.,fade(BONE,.36),2.)
	plane(859.,353.,-.46)
	for j in 9:ln(-81.+j*20.,0.,-78.+j*20.,-7.,fade(BONE,.29+.61*r),2.)
	plane()
	for x in [1329.,1498.,1626.]:
		var y=512.-(x-1329.)*.439
		slip(x,y,88.,4,8.,-.005,INK2,-.63)
	clip(1293.,574.,0.,76.,"juris")

func river():
	var k=react("lesson")
	# Read the children's book through a guard; the spine stays shut.
	for j in range(4):
		ln(178.,446.+j*56.,193.+k*10.,446.+j*56.,fade(PAPER,.75),1.69)
	var a=react("wall")
	for i in range(7):
		var h=[82.,127.,161.,196.,161.,127.,82.][i]
		var x=578.+i*34.4
		var y=537.-h*.16
		var t=sin(seconds*5.31+i)*.5+.5
		var d=h*a*(.15+.51*t)
		ln(x,y-d,x,y,fade(ICE,.48+.42*a),3.35)
		disc(x,y-d,2.97,BONE)
	slip(681.,598.,53.,3,8.)
	# The same notch on three differently dated treaty laminates.
	for i in range(3):
		var x=1062.+i*113.
		var y=505.-i*32.
		plane(x,y,-.02)
		ln(-22.,-7.,14.,-7.,fade(SHADOW,.53),2.)
		ln(-22.,-13.,14.,-13.,fade(SHADOW,.53),1.)
		for n in 4:ln(-22.+n*6.,0.,-19.+n*6.,-4.,BONE,2.)
		plane()
		if react("map")>0.:sector(x,y,27.,-.9,.9+5.*react("map"),BONE,2.)
	# An index terminates at a filing tag; no imaginary destination is drawn.
	var c=react("cargo")
	for p in [Vector2(1463.,361.),Vector2(1528.,340.),Vector2(1577.,298.),Vector2(1651.,271.)]:
		ln(p.x-11.,p.y,p.x+12.,p.y,fade(NIB,.42),1.98)
		sector(p.x,p.y,19.,-.5,5.9,fade(BONE,.69*c),1.8)

func print_bag():
	# Same exposure as the full-screen scene, the loupe and the photograph
	# back. The engineer is part of the emulsion, never a speaking sprite.
	var t=g.tex("wellman20")
	if t:
		var quad=PackedVector2Array([Vector2(177,424),Vector2(438,398),Vector2(455,548),Vector2(193,572)])
		var uv=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
		g.draw_polygon(quad,PackedColorArray([Color("fff1df")]),uv,t)
		outline(quad,Color("a26546"),1.5)
	clip(284.,606.,-.054,55.,"dates")
	slip(763.,405.,135.,9,18.,-.015,INK2,.014)
	var f=react("words")
	ln(714.,330.+f*267.,726.,327.+f*267.,fade(ICE,.83),3.)
	ln(717.,356.,717.,548.,fade(ICE,.61),1.65)
	slip(1321.,596.,31.,5,7.,-.019,INK2)
	var p=react("ship")
	sector(1341.,492.,40.,-1.,1.08+5.19*p,ICE,2.15)
	sector(1625.,356.,93.,-1.,1.08+5.19*p,fade(BONE,.76*p),2.16)
	# Gutter condensate runs down behind the valve cage.
	for j in 4:
		var q=fposmod(.64*seconds+j*.23,1.)
		var x=1158.+j*11.
		ln(x,199.+q*311.,x,204.+q*311.,fade(ICE,.64*sin(PI*q)),1.2)

func pulp_bend():
	# The master carrier cannot tell us how many times a passport was sold.
	# Compare the two hooks by backlight, without spinning the retired die.
	var k=react("dam")
	for j in 2:
		plane(189.+j*95.,440.,-.02)
		path([Vector2(-2.,36.),Vector2(13.,21.),Vector2(19.,21.),Vector2(32.,6.),Vector2(47.,6.),Vector2(59.,-6.)],fade(INK2,.23+.35*k),1.98)
		path([Vector2(59.,-6.),Vector2(63.,-2.),Vector2(60.,3.),Vector2(57.,4.)],fade(INK2,(.25+.54*k)*(1. if not j else .21)),1.78)
		sector(60.,1.,9.3,.0,6.11,fade(SEA,k*.65),1.25)
	plane()
	var p=react("cal")
	slip(1202.,550.,50.,4,8.)
	ln(1200.,566.,1243.,566.,SHADOW,4.)
	wash(740.,433.,312.,135.,.1+.76*p)
	slip(1593.,361.,137,10,13.)
	clip(1614.,489.,0.,68.,"mass")
	# Water is flowing through a cooling jacket well behind the sample.
	for i in 16:
		var y=237.+fposmod(seconds*158.+53.*i,245.)
		var x=474.+i*4.66
		if y>315. and x>522.:continue
		if y>380. and x>485.:continue
		ln(x,y,x+1.,y+22.,fade(ICE,.44),1.36)

func packet_line():
	# Both images have the exact same hooked break on their right edge.
	var k=react("rkgrain")
	for j in 2:
		plane(346.+j*114.,489.-j*4.)
		path([Vector2(-7.,-4.),Vector2(.0,.0),Vector2(1.,7.),Vector2(6.,8.),Vector2(7.,13.)],fade(VERMILION,.98),1.89)
		path([Vector2(.0,.0),Vector2(8.,-5.),Vector2(10.,-3.)],fade(VERMILION,.98),1.9)
		sector(.0,.0,17.,-2.,maxf(.01,6.*k),SEA,1.6)
	plane()
	var q=react("rkclock")
	for j in 2:
		var x=890.+144.*j
		var y=437.-20.*j
		var r=54.+j*33.
		plane(x,y,.0,.81,1.)
		sector(.0,.0,r,-1.57,PI*.5,fade(BONE,.81))
		# Travel time minimum: nine minutes. The apparent receipt follows in two.
		for t in range(10):
			var a=-1.57+t*.1616
			var pt=Vector2.from_angle(a)
			ln(pt.x*(r-6.),pt.y*(r-6.),pt.x*r,pt.y*r,BONE,1.7)
		var f=.1616*(2.+7.*j)*q-1.57
		dia(cos(f)*r,sin(f)*r,5.,ICE)
		plane()
		slip(870.+j*150.,539.,30.+19.*j,8,8.,-.05,INK2,-.28)
	slip(1528.,596.,93.,5,8.)
	clip(1537.,644.,.0,55.,"rkprint")
	wash(1350.,87.,269.,37.,.15*seconds)

func render(id,r,t):
	surface_rect=r
	norm=r.size/Vector2(1860.,846.)
	seconds=t
	plane()
	var ok=true
	match id:
		"newsloop20":booth()
		"phonotheque20":echo_room()
		"concord20":concord()
		"folio20":folio()
		"suture20":sample_carriers()
		"portfilm20":port_flight()
		"register20":register_room()
		"rinsearc20":rinse()
		"signalbooth20":meeting()
		"rolltest20":roving_press()
		"deputy20":delegate()
		"charter20":statutes()
		"stores20":stores()
		"starstack20":atlas_station(false)
		"starplate20":atlas_station(true)
		"tare20":tare()
		"sourcepair20":two_originals()
		"redress20":redress()
		"crossdesk20":cross_station()
		"riveratlas20":river()
		"wellprint20":print_bag()
		"pulpbend20":pulp_bend()
		"packetline20":packet_line()
		_:ok=false
	restore()
	return ok
