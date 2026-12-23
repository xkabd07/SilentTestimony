extends "res://world/reader_parts.gd"
# Non-contact lighting and two-sided enclosures. The metal strip carrying
# the catches stays still when the observation leaf is turned.
func light(d,e,v):
	small_label(e,224.)
	match v.way:
		"fold":fold(d,e,false)
		"flip":fold(d,e,true)
		"foil":transmission(d,e)
		"stamp":seal_mask(d,e)
		"shadow":shadow_box(d,e)
		"polar":polarizer(d,e)

func fold(d,e,face):
	var key1="corners" if face else "sidepin"
	var key2="turnover" if face else "foldleaf"
	var unlock=d.blend(key1)
	var a=d.blend(key2)
	var patina=Color("256071") if face else INDIGO
	var cover_left=255.
	var corner=Vector2(810.,329.)
	var x_end=838.
	var grey=Color("dfd8b8")
	var hinge=Vector2(534.,454.)
	edge(204.,264.,664.,401.,27.,BACK,BRONZE)
	edge(206.,263.,660.,390.,27.,patina,OPAL)
	for i in [288.,634.]:seam(Vector2(237.,i),Vector2(837.,i))
	track_guide(Vector2(229.,307.),Vector2(229.,608.),11.,.0)
	edge(cover_left,294.,x_end-cover_left,328.,15.,grey,STONE)
	# Vertically fixed spine. The exposed side is a different surface.
	for i in 5:nail(Vector2(533.,315.+71.*i),7.,GOLD)
	var ca=cos(a*PI)
	if face:
		var l=hinge.x-283.*absf(ca)
		var w=566.*absf(ca)
		edge(l,279.,w+2.,355.,10.,VELLUM if ca<0. else Color("d1e4e3"),GOLD)
		for side in [-1.,1.]:
			var pos=Vector2(hinge.x+245.*ca,hinge.y+side*131.)
			nail(pos,8.,BRONZE)
			ln(pos.x,pos.y-8.,pos.x,pos.y+8.,CELL)
		if ca>.44:
			piece(e,hinge,258.*ca)
			if ca>.84:
				if e.id=="ad":
					center("有谁见过七区修灯人",415.,495.,238.,20,Color("371c29"),"bold")
				center("正面   /   护套",279.,606.,516.,18,SEA,"bold")
		elif ca<-.63:
			if ca<-.95:
				piece(e,Vector2(718.,347.),107.,.11)
				fit("背检   /   "+e.name,l+68.,355.,295.,22,NIB,"bold")
				ln(l+67.,404.,l+w-48.,404.,CELL,1.65)
				para(e.note,l+68.,444.,w-114.,20,32,INK2,"ui",5)
	else:
		origin_note(e,567.,356.,232.)
		if ca<.23:
			para(e.note,569.,412.,226.,18,28,INK2,"ui",7)
		if ca<-.4:piece(e,Vector2(394.,454.),178.*absf(ca))
		elif ca>=.0:piece(e,Vector2(391.,451.),182.)
		var x0=534.+ca*295.
		var leaf=[Vector2(534.,282.),Vector2(x0,282.-35.*sin(a*PI)),Vector2(x0,635.+26.*sin(a*PI)),Vector2(534.,635.)]
		if absf(ca)>.008:
			poly(leaf,Color("38557d") if ca>.0 else VELLUM)
			outline(leaf,BRONZE,2.3)
		if ca>.46:
			seam(Vector2(561.,304.),Vector2(x0-25.,304.))
			seam(Vector2(561.,603.),Vector2(x0-25.,603.))
			kit(2,Vector2(x0-53.,577.),92.,-PI*.5)
			if ca>.85:center("折托    /    封边",547.,456.,262.,20,CHALK,"bold")
		if ca<-.58:piece(e,Vector2(534.+ca*143.,451.),176.*absf(ca))
		for i in 6:steel(Vector2(517.,317.+53.*i),Vector2(550.,317.+53.*i),8.4)
	if face:
		var corner_p=corner+Vector2(100.,-66.)*unlock
		kit(2,corner_p,137.,PI)
		d.grip(key1,corner_p)
		var rest=Vector2(hinge.x+282.*ca,475.)
		edge(rest.x-19.,rest.y-49.,38.,99.,12.,BRONZE,INDIGO)
		for i in 5:ln(rest.x-11.,rest.y-23.+11.*i,rest.x+10.,rest.y-23.+11.*i,BONE,1.8)
		d.grip(key2,rest)
	else:
		var pos=Vector2(229.,491.-93.*unlock)
		steel(pos,pos+Vector2(65.-49.*unlock,.0),15.)
		nail(pos,13.)
		kit(2,pos+Vector2(-24.,0.),112.,PI*.75)
		d.grip(key1,pos)
		d.grip(key2,Vector2(534.+ca*250.,582.))
	center("护套铆点随原件翻到对边" if face else "只开外托    /    原页封边不动",163.,727.,740.,20,LIT,"bold")

func transmission(d,e):
	var a=d.blend("glide")
	var b=d.blend("grain")
	var off=128.*b
	edge(174.,256.,723.,390.,41.,BACK,BEIGE)
	edge(219.,282.,628.,337.,28.,PARCHMENT,EMBOSS)
	origin_note(e,265.,349.,517.)
	var left=264.
	var y=395.
	for i in 6:
		var wg=510.-i%2*35.
		ln(left,y,left+wg,y,fade(CELL,.24),1.2)
		y+=32.
	var color_=Color("a1c6d1")
	edge(225.,366.,(46.+568.*a),231.,12.,fade(color_,.78),STONE)
	if a>.28:
		piece(e,Vector2(539.,488.),190.*a,.02)
		if a>.95 and e.id=="sleeve" and b>.75:
			txt("47",558.,471.,19,INDIGO,"mono")
			txt("0047",510.,533.,18,INDIGO,"mono")
	for x in [204.,864.]:
		track_guide(Vector2(x,278.),Vector2(x,603.),15.,.0)
		nail(Vector2(x,517.),6.)
	var tab=Vector2(403.+226.*a,652.)
	track_guide(Vector2(361.,653.),Vector2(695.,653.),14.,a)
	kit(1,tab,214.)
	d.grip("glide",tab,53.)
	var rail=Vector2(531.,271.+off)
	steel(Vector2(204.,rail.y),Vector2(864.,rail.y),13.,INDIGO,SKYBLUE)
	for side in [204.,864.]:nail(Vector2(side,rail.y),12.)
	if b>.003:
		edge(235.,rail.y-111.*b,606.,110.*b,9.,fade(SKYBLUE,.42),BONE)
		for i in 2:ln(254.,rail.y-57.*b+17.*i,812.,rail.y-57.*b+17.*i,fade(SEA,.35),1.)
	kit(2,rail,96.,PI*.25)
	d.grip("grain",rail)
	center("背衬就位" if a>=.99 else "放平读片    /    衬面尚未就位",155.,739.,755.,19,PALE,"bold")

const PARCHMENT=Color("f6edd6")

func seal_mask(d,e):
	var drawer=d.blend("underseal")
	var slide=d.blend("presspaper")
	edge(206.,272.,606.,385.,18.,PARCHMENT,STONE)
	for k in 8:
		var y=336.+35.*k
		ln(246.,y,774.,y,fade(EDGE,.30),1.2)
	origin_note(e,268.,313.,486.)
	steel(Vector2(226.,378.),Vector2(226.,603.),9.,EMBER,BONE)
	for i in 4:nail(Vector2(226.,382.+73.*i),5.)
	var carrier=Vector2(377.,462.)
	piece(e,carrier,178.)
	var origin_=Vector2(625.,467.)
	# The circular window is part of the viewer. It is deliberately free of
	# names, positions and seals that might be mistaken for a real signature.
	for x in [508.,738.]:
		var lower=origin_.y+99.-16.*slide
		ln(x,429.,x,lower,fade(SEA,.63),2.)
	var light=fade(CARDINAL,.10+.79*slide)
	circle(origin_.x,origin_.y,92.,light,2.2)
	for i in 9:
		var pin=origin_+Vector2.from_angle(TAU*i/9.)*92.
		disc(pin.x,pin.y,4.,light)
	ln(543.,467.,699.,467.,light,1.7)
	ln(625.,398.,625.,535.,light,1.7)
	kit(0,origin_,297.,-.26)
	var flap=Vector2(629.-206.*drawer,461.)
	if drawer<.99:
		var tone=fade(INDIGO,1.-smoothstep(.69,1.,drawer))
		edge(flap.x-140.,330.,278.,272.,18.,tone,fade(BRONZE,tone.a))
		for i in 6:ln(flap.x-75.,405.+21.*i,flap.x+82.,405.+21.*i,fade(SKYBLUE,tone.a*.58),1.3)
		kit(2,flap+Vector2(84.,83.),108.,-PI*.5,fade(SNOW,tone.a))
	d.grip("underseal",flap+Vector2(84.,83.))
	var crank=Vector2(871.,381.+161.*slide)
	track_guide(Vector2(871.,311.),Vector2(871.,615.),15.,slide)
	steel(Vector2(787.,466.),crank,15.,EMBER,CHALK)
	nail(Vector2(785.,466.),9.)
	kit(5,crank,106.,1.22*slide)
	d.grip("presspaper",crank)
	center("读取印位    /    对照环不接触纸面",160.,724.,735.,20,LIT,"bold")

const EMBER=Color("c88135")

func shadow_box(d,e):
	var f=d.blend("flush")
	var a=d.blend("rake")
	var fold=Vector2(514.-128.*f,277.)
	var h=Vector2(313.+443.*a,639.)
	edge(177.,289.,710.,308.,38.,Color("0f233b"),BRONZE)
	edge(197.,306.,671.,270.,31.,Color("526275"),STONE)
	var dir_=Vector2(4.8-8.35*a,-4.5)
	var source_=e.id
	if source_=="grain" and g.s.chapter=="083":
		paper_depth25(a,f)
	elif source_=="bench":
		# A 3:2 rectangle with the outer right corner more polished than the others.
		var arms=[Vector2(384.,346.),Vector2(678.,346.),Vector2(678.,542.),Vector2(384.,542.)]
		for j in 4:
			var pin=arms[j]
			var bright=j==2
			var across=clampf(1.-absf(pin.x-h.x)/235.,.0,1.)*f
			var sheen=(.34+.64*across) if bright else (.05+.20*across)
			edge(pin.x-39.,pin.y-22.,78.,46.,9.,Color("253248"),Color("90a6b5"))
			edge(pin.x-31.,pin.y-17.,62.,35.,8.,Color("3f5269").lerp(Color("d7e6f1"),sheen),INDIGO)
			for k in 4:
				var q=pin+Vector2(-24.+12.*k,-8.+2.*cos(k))
				ln(q.x,q.y,q.x+10.+dir_.x,q.y+16.,fade(CHALK,sheen),2.6)
			if bright:
				g.draw_arc(pin+Vector2(12.,-4.),18.,.12,1.71,12,fade(SNOW,.4+.6*across),3.5,true)
		g.draw_dashed_line(Vector2(388.,381.),Vector2(674.,381.),fade(PALE,.5),1.4,7.)
		g.draw_dashed_line(Vector2(320.,346.),Vector2(320.,545.),fade(PALE,.5),1.4,7.)
		center("约 60 cm",393.,410.,267.,20,CHALK,"bold")
		right("约 40 cm",199.,452.,108.,18,CHALK,"bold")
		center("内侧",232.,491.,90.,18,OPAL,"bold")
		center("外侧",732.,456.,90.,18,OPAL,"bold")
		ln(691.,449.,738.,449.,OPAL,1.7)
		path([Vector2(729.,443.),Vector2(738.,449.),Vector2(729.,455.)],OPAL,1.7)
	else:
		var pos=Vector2(481.,441.)
		var item_width=257.
		var scan=h.x
		piece(e,pos,item_width)
		# This small calibration strip sits beside the exhibit, never on top of it.
		for i in 8:
			var hold=Vector2(695.+float(i)*11.,424.+1.8*sin(i*3.))
			var glint=clampf(.88-absf(scan-hold.x)/285.,.05,.84)
			ln(hold.x,hold.y,hold.x,hold.y+45.,BACK,3.4)
			ln(hold.x+dir_.x,hold.y+dir_.y,hold.x+dir_.x,hold.y+43.,fade(CHALK,glint),2.1)
		center("校光纹",662.,507.,142.,18,PALE,"ui")
		sidelight(e,pos,scan,f)
	var peak=fade(CHALK,.16*f)
	poly([Vector2(h.x-163.,320.),Vector2(h.x+112.,320.),Vector2(h.x+32.,575.),Vector2(h.x-58.,575.)],peak)
	if f<.99:
		var glare=fade(CHALK,.71*(1.-f))
		poly([Vector2(303.,306.),Vector2(504.,306.),Vector2(728.,575.),Vector2(491.,575.)],glare)
		poly([Vector2(522.,306.),Vector2(589.,306.),Vector2(813.,575.),Vector2(746.,575.)],glare)
	track_guide(Vector2(353.,276.),Vector2(581.,276.),13.,f)
	kit(2,fold,98.,PI*.23)
	d.grip("flush",fold)
	track_guide(Vector2(243.,637.),Vector2(825.,637.),19.,a)
	kit(1,h,245.)
	d.grip("rake",h)
	var caption="光路检查    /    不擦原物" if source_!="bench" else "工位现场    /    右侧朝外"
	if source_=="grain" and g.s.chapter=="083":caption="扫过两道凹槽，留意墨迹在槽底有没有断开。"
	center(caption,155.,735.,752.,20,LIT,"bold")

# Raking light reverses the relief, ink stays on the actual paper.
func paper_depth25(pos,shield):
	var dark=Color("23324a")
	var lamp=313.+443.*pos
	for p in 3:
		var x=[218.,373.,528.][p]
		var w=134. if p<2 else 310.
		edge(x,317.,w,246.,4.,Color("ecdec1") if p<2 else Color("fbf5e9"),BRONZE)
		center(["旧表 甲","旧表 乙","补发用纸   /   局部"][p],x+6,349,w-12,18,dark,"bold")
		for j in 6:ln(x+13,380+29*j,x+w-14,380+29*j,fade(dark,.23),1.)
		for h in [.32,.68]:
			var px=x+w*h
			var delta=clampf((px-lamp)/87.,-1.,1.)
			var contrast=(.25+.73*shield)*(.83+.17*absf(delta))
			ln(px,369.,px,545.,fade(dark,.115+.112*shield),10.)
			ln(px+delta*4.,369.,px+delta*4.,545.,fade(Color("786248"),.69*contrast),2.8)
			ln(px-delta*4.,369.,px-delta*4.,545.,fade(SNOW,contrast),3.35)
		if p==2:
			center("许 可 补 发",x+20,422,w-40,35,dark,"serif")
			for q in [453.,478.]:
				ln(x+33.,q,x+279.,q,dark,3.)
				for h in [.32,.68]:
					var px=x+w*h
					for z in 11:
						disc(px-5.+z,q+sin(z*1.42+q)*1.8,1.45,dark)
			center("重 建 师",x,530.,w,22,INDIGO,"bold")
		else:
			for r in 7:
				var y=391.+r*21.
				ln(x+22.,y,x+39.+fposmod(32.*r+17.*p,69.),y,fade(dark,.53),2.)
		for xx in [x+6.,x+w-6.]:nail(Vector2(xx,324.),4.,GOLD)

# Geometry is local to the illustrations. Only reproduce things in the observation.
func sidelight(e,p,x,f):
	var ca=clampf(1.-absf(x-p.x)/300.,.0,1.)*f
	var glint=fade(SNOW,.10+ca*.88)
	var t=Vector2.ZERO
	match e.id:
		"chair":
			t=p+Vector2(70.,-43.)
			path([t,t+Vector2(-6.,23.),t+Vector2(1.,53.),t+Vector2(-3.,65.)],glint,1.9)
			path([t+Vector2(2.,2.),t+Vector2(-11.,16.),t+Vector2(-13.,29.)],glint,1.45)
		"wax":
			t=p+Vector2(-12.,19.)
			for dy in [0.,4.]:
				var v=t+Vector2(.0,dy)
				path([v,v+Vector2(11.,-10.),v+Vector2(24.,-14.),v+Vector2(34.,-24.)],fade(SKYBLUE,.18+.8*ca),1.55)
		"gauge":
			# Highlight the two existing arcs. The field angle itself comes from the record.
			for r in [58.,71.]:
				g.draw_arc(p+Vector2(.0,-7.),r,-.61,.53,32,glint,2.35,true)
		"sill":
			t=p+Vector2(-96.,13.)
			path([t,t+Vector2(24.,2.),t+Vector2(48.,-1.),t+Vector2(65.,-3.),t+Vector2(88.,-14.)],glint,2.)
		"oldmark":
			if ca>.4:fit("退到阴面",425.,382.,113.,17,fade(INDIGO,ca),"heading")

func polarizer(d,e):
	var f=d.blend("indexglass")
	var a=d.blend("turnring")
	var p=Vector2(512.,453.)
	disc(p.x,p.y,214.,BACK)
	circle(p.x,p.y,199.,BRONZE,3.7)
	disc(p.x,p.y,153.,Color("d3d5df"))
	var deck=p+Vector2(0.,-122.*(1.-f))
	for i in 3:
		var v=p+Vector2.from_angle(PI*.5+i*TAU/3.)*182.
		nail(v,11.,GOLD)
	piece(e,p,222.)
	for j in [0,1,2]:
		var off=p+Vector2(-70.+j*55.,0.)
		var clear=1.-smoothstep(.21,.93,a)
		var u=Vector2(-49.,-75.)
		var stroke=Vector2(22.,.0)
		poly([off+u,off+u+stroke,off-u+stroke,off-u],fade(SNOW,.8*clear))
	var rad=164.
	var angle=.69+PI*.5*a
	kit(0,deck,355.,angle)
	# The engraved needle follows the ring over the index point.
	var handle=deck+Vector2.from_angle(PI*.5*a)*rad
	var inside=deck+Vector2.from_angle(PI*.5*a)*125.
	steel(inside,handle,13.,LIGHT_CORAL,CHALK)
	nail(handle,9.,LIGHT_CORAL)
	for j in [-1.,1.]:
		var q=Vector2(p.x+j*241.,p.y-122.*(1.-f))
		track_guide(Vector2(q.x,269.),Vector2(q.x,522.),16.,f)
		steel(q,q-Vector2(55.*j,0.),11.)
		nail(q,11.)
	kit(2,Vector2(271.,deck.y),109.,.26)
	d.grip("indexglass",Vector2(271.,deck.y))
	d.grip("turnring",handle)
	center("交叉偏光     /     红线转到下沿铜点",165.,730.,745.,19,OPAL,"bold")

const LIGHT_CORAL=Color("ee6843")


