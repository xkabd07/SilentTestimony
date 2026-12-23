extends "res://ui/ink.gd"
# Ordinary paperwork has physical layers. Sliding only moves the recorded overlay.
# The signed original is never rewritten by the player.
const RIBBONS={
	"rkmanifest":["发货台","随货附件    /    原始发站称量","整组重量","33 kg","附件    /    已编号轮架随行","整组包含什么？",["只有封盒","封盒和底座"],1,"原表附件把编号轮架列在同一计重组。"],
	"rklocal":["交接台","入库双联    /    两人经手","入库净重","25 kg","另册    /    空轮架留在黄线内","入库时计入什么？",["仅封盒","封盒与底座"],0,"留在黄线内的轮架没有随盒进库。"]}
var local_jobs
var rail
var start_y=.0
var start_read=.0
var moving=false
var panned=false
const SLIDE=278.

func _init(owner_game):
	super(owner_game)
	local_jobs=preload("res://world/neighbors.gd").new(g)
	rail=preload("res://world/rail_weigh.gd").new(g)

func reset():
	moving=false
	panned=false
	rail.reset()
	local_jobs.reset()

func can_lock():
	var b=g.s.bag
	if local_jobs.on():return local_jobs.ready()
	if b.tool=="weigh":return rail.ready()
	return b.step==2

func begin(id,at):
	if local_jobs.on():local_jobs.begin(id,at);return
	if g.s.bag.tool=="weigh":rail.begin(id,at);return
	if id=="slip":
		moving=true
		start_y=at.y
		start_read=g.s.bag.align
		panned=false

func move(id,at):
	if local_jobs.on():local_jobs.move(id,at);return
	if g.s.bag.tool=="weigh":rail.move(id,at);return
	if id=="slip" and moving:
		panned=panned or absf(at.y-start_y)>5.
		var old=g.s.bag.align
		g.s.bag.align=clampf(start_read+(at.y-start_y)/SLIDE,0.,1.)
		if int(old*7.)!=int(g.s.bag.align*7.):g.sound.fx("paper",.19,1.27)

func drop(id,at):
	if g.s.bag.tool=="weigh":rail.drop(id,at);return
	if id=="slip" and moving:
		move(id,at)
		if not panned:g.s.bag.align=1.
		moving=false
		if g.s.bag.align>.88:
			g.s.bag.align=1.
			g.s.bag.step=1
			g.sound.fx("ink")
		else:g.s.bag.step=0
		g.checkpoint()

func click(id,where):
	if local_jobs.on():local_jobs.click(id);return
	var b=g.s.bag
	if b.tool=="weigh":rail.click(id,where);return
	var index=int(id.get_slice(":",1))
	if id=="slip":
		b.align=1.
		b.step=1
		g.sound.fx("ink")
	elif id.begins_with("extract:") and b.step==1:
		var info=RIBBONS[g.s.temp.pending]
		if index==info[7]:
			b.step=2
			b.note=info[6][index]
			g.sound.fx("link")
		else:g.bench.wrong(info[8])
	g.checkpoint()

func step(dt):
	if local_jobs.on():local_jobs.update(dt);return
	if g.s.bag.tool=="weigh":rail.step(dt)
	if g.down=="" and moving:moving=false

func draw():
	if g.s.bag.tool=="weigh":rail.draw()
	elif g.s.temp.pending in ["rkmanifest","rklocal"]:draw_port()
	elif local_jobs.on():local_jobs.draw()
# The shared original stays under the glass. Moving the reader moves only the copy.
func draw_port():
	var b=g.s.bag
	var local=g.s.temp.pending=="rklocal"
	var info=RIBBONS[g.s.temp.pending]
	var y=309.+SLIDE*b.align
	var dark=Color("152846")
	var navy=Color("173867")
	var accent=Color("8a4536") if local else Color("286a7b")
	var white=Color("fff3dc") if local else Color("eef1ed")
	var slip=Color("bdd8eb") if local else Color("bedddb")
	photo("carbonport",Rect2(0,0,1600,900))
	gradient(0,0,W,162,DEEP,fade(DEEP,.7))
	gradient(0,716,W,148,fade(DEEP,.02),fade(DEEP,.91))
	rect(0,864,W,36,fade(DEEP,.94))
	gradient(1048,146,550,646,fade(DEEP,.69),fade(DEEP,.92))
	g.bench.kicker("ARCHIVE    /    "+("02" if local else "01"),"向下拉动照读片，露出原联的栏头。纸带和签印留在玻璃下。")
	rect(208,194,731,557,fade(DEEP,.49))
	var pts=[Vector2(194,175),Vector2(878,175),Vector2(930,227),Vector2(930,736),Vector2(242,736),Vector2(194,688)]
	poly(pts,white)
	poly([Vector2(878,175),Vector2(930,227),Vector2(878,227)],slip)
	for i in range(8):
		var mid=231+i*14
		ln(mid,197,mid-7,212,accent,4. if i%3 else 8.)
	txt("望津     /     锚检站",360,215,19,navy,"bold")
	right("到站留件    •    双签" if local else "发站留件    •    随货",600,215,239,18,accent,"bold")
	ln(228,240,889,240,accent,1.5)
	txt("入库交接联" if local else "发货计重联",235,287,29,dark,"heading")
	right("争议件    /    翼 71",579,284,306,23,navy,"bold")
	rect(229,326,144,45,accent)
	center(info[2],230,357,143,22,white,"bold")
	txt(info[3],401,387,64,navy,"mono")
	if local:
		for j in [0,1]:
			var x=723+113*j
			circle(x,359,39,accent,2.5)
			circle(x,359,32,accent,1.)
			center("接" if j==0 else "收",x-30,369,60,25,accent,"heading")
	else:
		txt("附    /    专用轮架",656,361,22,accent,"bold")
	ln(228,421,891,421,fade(accent,.64))
	txt("纸封",235,463,21,accent,"bold")
	txt("翼 71    左角" if not local else "翼 71    入库时在左角",336,463,23,dark,"bold")
	right("同批另件    /    翼 17",610,463,277,20,navy)
	txt("附记",235,525,21,accent,"bold")
	fit("轮架留在黄线内，已另行登记。" if local else "封盒与有编号的轮架一同计重。",336,526,553,23,dark,"bold")
	ln(228,553,891,553,accent,1.5)
	gradient(173,y-21,795,33,fade(DEEP,0.),fade(DEEP,.49))
	poly([Vector2(170,y+22),Vector2(197,y),Vector2(924,y),Vector2(953,y+22),Vector2(953,725),Vector2(170,725)],slip)
	ln(197,y+1,924,y+1,navy,4.)
	for x in [185,907]:
		rect(x,y+24,32,94,navy)
		rect(x+3,y+31,26,51,Color("f4bc83"))
		ln(x+5,y+33,x+25,y+33,white,3.)
	for j in range(3):
		var yy=y+151+j*61.
		if yy>700:break
		ln(258,yy,858,yy,fade(navy,.18))
	rect(455,y+26,183,6,navy)
	rect(491,y+40,111,2,navy)
	if b.step==0:
		var hot=hit("slip",168,y,786,minf(246,728-y))
		txt("照读片    /    副联",264,y+98,24,dark,"heading")
		right("向下拉开    ↓",608,y+98,256,23,navy,"bold")
		if hot:corner(168,y-2,786,141,white,14,3.)
		if y<458:
			var tick=fposmod(g.time,.92) if g.cfg.motion else .42
			var yy=y+191+57*tick
			ln(536,yy-13,557,yy,navy,4.)
			ln(557,yy,578,yy-13,navy,4.)
	else:
		txt("照读片    /    副联已拉开",261,y+95,23,navy,"heading")
		right("原联留存",631,y+96,224,21,accent,"bold")
	# A moving slit of light across the reader's inlaid rails.
	for x in [114,1046]:
		disc(x,y,15,fade(MINT,.24))
		disc(x,y,6,LIT)
	txt("锚 检 站     /     照 读 口",1132,260,19,MINT,"bold")
	fit("库端的交接" if local else "发站的附件",1130,330,392,35,PAPER,"heading")
	ln(1131,364,1514,364,fade(PALE,.49),1.5)
	if b.step==0:
		para("两联留在不同的人手里。把副本移开，看原联写的是哪些东西放在一起称。",1134,427,362,23,38,PALE,"ui",5)
		pill("slip","拉开照读片",1132,629,383,62,true)
	else:
		para(info[5],1135,429,385,25,36,PAPER,"bold",2)
		for j in range(2):
			pill("extract:"+str(j),info[6][j],1132,510+j*92,379,68,b.step==2 and j==info[7],b.step==1 or j==info[7],21)
	if b.note=="":fit("看清左角的翼 71。两只盒子的外形一样，封号却不同。",241,844,950,20,PALE)
