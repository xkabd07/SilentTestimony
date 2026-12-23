extends "res://world/reader_parts.gd"
# Preserve provenance. Teeth on this device are guide teeth; they do not
# purport to be original signal amplitude, dates or countable events.
const IVORY=Color("fff0cd")
const LIGHT=Color("a5e2ed")
const GRAPE=Color("573859")
const LAPIS=Color("254486")

func show_item(d,e,v):
	small_label(e,225.,CHALK)
	match v.way:
		"echo":listen(d,e)
		"record":recorded(d,e)
		"strip":strip(d,e)
		"split":double(d,e)
		"frame":frame_holder(d,e)

func hinges(y):
	for j in [154.,913.]:
		edge(j-12.,y-55.,24.,110.,9.,GRAPE,BEIGE)
		for i in [-1.,1.]:nail(Vector2(j,y+36.*i),6.)

func listen(d,e):
	var a=d.blend("armhead")
	var k=d.blend("track")
	var wing=Vector2(299.+493.*k,327.+132.*a)
	edge(139.,289.,779.,318.,66.,PLUM,COPPER)
	edge(166.,302.,724.,288.,47.,DARK_BLUE,PALE)
	hinges(453.)
	piece(e,Vector2(550.,350.),88.,-.08)
	kit(3,Vector2(737.,347.),176.,-.07)
	steel(Vector2(313.,395.),Vector2(810.,395.),12.,GRAPE,BEIGE)
	track_guide(Vector2(293.,432.),Vector2(809.,432.),13.,k)
	track_guide(Vector2(293.,503.),Vector2(810.,503.),13.,k)
	for i in 41:
		var x=299.+i*12.32
		var shade=CURRENT if x<=wing.x and a>.99 else ASH
		var deep=21. if i%4 else 35.
		ln(x,458.-deep*.5,x,458.+deep*.5,shade,3.4)
	track_guide(Vector2(237.,304.),Vector2(237.,459.),12.,a)
	track_guide(Vector2(361.,304.),Vector2(361.,459.),12.,a)
	kit(4,wing,242.)
	if a>.99:d.grip("track",wing,53.)
	else:d.grip("armhead",wing,49.)
	for i in 2:
		var slide=Vector2(292.+507.*i,544.)
		kit(5,slide,71.,a*.5+3.1*k)
	center("头",345.,552.,50.,19,LIT,"bold")
	center("尾",691.,552.,50.,19,LIT,"bold")
	center("封存听记    /    齿声只表示读头位置",139.,690.,772.,20,CHALK,"bold")
	ln(353.,720.,686.,720.,DARK_BLUE,4.)
	ln(353.,720.,353.+333.*k,720.,MINT,3.)

func recorded(d,e):
	var a=d.blend("slideout")
	var b=d.blend("dualtab")
	var plate=Vector2(645.+191.*a,357.)
	edge(157.,298.,674.,351.,29.,INK2,BRONZE)
	edge(190.,323.,608.,297.,23.,Color("181d43"),STONE)
	for j in range(3):
		var x=232.+j*137.
		edge(x,352.,91.,210.,12.,GRAPE,LIGHT)
		ln(x+13.,374.,x+14.,526.,fade(LIGHT,.4),2.45)
		for i in 6:
			ln(x+27.,381.+29.*i,x+65.,381.+29.*i,BEIGE,1.45)
	piece(e,Vector2(346.,441.),193.,.03)
	edge(plate.x-232.,308.,255.,307.,19.,LAPIS,COPPER)
	track_guide(Vector2(plate.x-185.,356.),Vector2(plate.x-185.,565.),10.,b)
	track_guide(Vector2(plate.x-38.,356.),Vector2(plate.x-38.,565.),10.,b)
	edge(plate.x-145.,372.,70.,223.,15.,BACK,LIGHT)
	for i in 3:
		var y=407.+47.*i
		ln(plate.x-134.,y,plate.x-85.,y,MINT if b*3.>i else ASH,4.)
	var head=plate+Vector2(-114.,151.*b)
	kit(4,head,218.)
	kit(2,plate+Vector2(10.,0.),114.,PI)
	d.grip("slideout",plate+Vector2(10.,0.))
	d.grip("dualtab",head)
	center("事件",257.,601.,193.,19,CHALK,"bold")
	center("附注",plate.x-222.,601.,220.,19,CHALK,"bold")
	center("原记录与说明联保持配对",152.,715.,740.,20,OPAL,"bold")

func strip(d,e):
	var latch=d.blend("edgepin")
	var f=d.blend("pullfeed")
	var head=Vector2(291.+111.*latch,347.)
	var end=Vector2(533.,390.+268.*f)
	edge(182.,259.,700.,202.,43.,Color("233973"),BRONZE)
	edge(231.,289.,611.,120.,35.,BACK,PALE)
	track_guide(Vector2(266.,344.),Vector2(433.,344.),13.,latch)
	steel(head,head+Vector2(81.,.0),11.,BEIGE,SNOW)
	kit(1,head,172.,.0)
	for j in [331.,742.]:nail(Vector2(j,432.),9.)
	kit(5,Vector2(773.,341.),142.,f*TAU*1.38)
	if f>.0:
		edge(370.,382.,329.,end.y-366.,9.,VELLUM,BEIGE)
		for j in range(1+int((end.y-377.)/21.)):
			var line_=end.y-21.*j
			for x in [388.,680.]:disc(x,line_,4.6,PLUM)
			if j%3==1:ln(407.,line_,661.,line_,fade(SEA,.45),1.25)
		if f>.61:
			center("观察副带",397.,439.,276.,20,SEA,"bold")
			if f>.8:piece(e,Vector2(531.,526.),120.)
	steel(Vector2(351.,382.),Vector2(715.,382.),14.,STONE,BONE)
	steel(end+Vector2(-158.,.0),end+Vector2(161.,.0),10.)
	kit(2,end,123.,PI*.245)
	d.grip("edgepin",head,49.)
	d.grip("pullfeed",end,54.)
	center("沿两侧导孔匀速送带",158.,737.,739.,20,LIT,"bold")

func double(d,e):
	var a=d.blend("divide")
	var t=d.blend("hook")
	var column=Vector2(339.,484.)
	var second=Vector2(490.+228.*a,369.+115.*t)
	track_guide(Vector2(322.,475.),Vector2(859.,475.),22.,a)
	for i in 2:
		var at=column if i==0 else second
		var skin=Color("ebe1ca") if i==0 else Color("cce2eb")
		edge(at.x-179.,at.y-140.,366.,292.,22.,fade(BACK,.57))
		edge(at.x-181.,at.y-144.,363.,290.,21.,skin,GOLD)
		for j in 3:
			ln(at.x-146.,at.y-18.+58.*j,at.x+135.,at.y-18.+58.*j,fade(CELL,.38),1.75)
		for k in [-1.,1.]:nail(at+Vector2(k*145.,-116.),5.4)
		center("甲   /   对读" if i==0 else "乙   /   对读",at.x-117.,at.y-94.,234.,18,NIB,"bold")
		if i==0:piece(e,at+Vector2(.0,19.),165.)
		else:
			var rows=text_lines(e.note,277.,18)
			for n in mini(4,rows.size()):
				txt(rows[n],at.x-141.,at.y-34.+36.*n,18,INK2,"ui")
		var direction=1.-i*2.
		for j in 4:nail(at+Vector2(159.*direction,-61.+48.*j),5.)
	var grip=second+Vector2(200.,51.)
	kit(1,grip,116.,.0)
	steel(second+Vector2(-173.,-136.),second+Vector2(-173.,132.),9.,EMBER,BEIGE)
	var hook=second+Vector2(-177.,-91.)
	kit(2,hook,85.,.0)
	d.grip("divide",grip)
	d.grip("hook",hook)
	center("两张读片     /     一份观察",143.,715.,776.,20,LIT,"bold")

const EMBER=Color("c88135")
func frame_holder(d,e):
	var a=d.blend("occlude")
	var t=d.blend("carrier")
	var hood=Vector2(485.,281.+114.*a)
	edge(128.,294.,706.,321.,22.,BEIGE,BONE)
	edge(151.,312.,657.,287.,16.,INDIGO,ASH)
	track_guide(Vector2(178.,610.),Vector2(927.,610.),16.,t)
	track_guide(Vector2(178.,302.),Vector2(927.,302.),16.,t)
	for i in 2:
		var ctr=Vector2(254.+443.*i,547.)
		nail(ctr,11.)
		ln(ctr.x,565.,ctr.x,585.,GOLD,1.8)
	var x=172.*(1.-t)
	edge(175.+x,315.,607.,274.,18.,fade(SKYBLUE,.15),SKYBLUE)
	var show_at=Vector2(x+481.,467.)
	piece(e,show_at,221.)
	if e.id=="lamps":
		# All 121 guides are drawn with the same ink. No invented result or vote split.
		for k in 121:
			var angle=TAU*k/121.
			var slot=show_at+Vector2(84.*cos(angle),62.*sin(angle)-19.)
			disc(slot.x,slot.y,1.42,BEIGE)
		if a>.98:
			center("121 席",show_at.x-55.,show_at.y-11.,110.,20,CHALK,"bold")
	for i in 2:
		var ctr=Vector2(254.+443.*i+x,547.)
		circle(ctr.x,ctr.y,17.,LIGHT if t<.96 else MINT,2.8)
		circle(ctr.x,ctr.y,24.,fade(SKYBLUE,.47),1.2)
		ln(ctr.x,498.,ctr.x,528.,LIGHT,1.6)
	if a<.98:
		var sun_=fade(CHALK,.64*(1.-a))
		poly([Vector2(316.,315.),Vector2(465.,315.),Vector2(656.,592.),Vector2(497.,592.)],sun_)
		poly([Vector2(479.,315.),Vector2(519.,315.),Vector2(708.,592.),Vector2(669.,592.)],sun_)
	var arm=Vector2(772.+x,479.)
	kit(2,arm,121.,PI*.75)
	edge(204.,252.,567.,13.+114.*a,11.,Color("263661"),BRONZE)
	for j in 4:ln(235.,254.+25.*j*a,741.,254.+25.*j*a,fade(BACK,.69),2.)
	steel(Vector2(201.,hood.y-25.),Vector2(772.,hood.y-25.),9.)
	kit(1,hood-Vector2(.0,25.),182.)
	d.grip("occlude",hood-Vector2(.0,25.))
	d.grip("carrier",arm)
	center("铜点在读台上    /    片架带着两只空环",151.,710.,775.,20,LIT,"bold")


