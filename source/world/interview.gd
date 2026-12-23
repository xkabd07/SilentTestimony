extends "res://world/binder.gd"
# The admission test opens only on an admissible challenge. Evidence remains
# in escrow while the player indicates exactly which part they can rely on.
const STRIP=Rect2(643,138,544,581)
const Clinic=preload("res://world/clinic_stock.gd")
const PHOTO=Rect2(92,188,884,497)
const DICTUM=["预约表上没有人登记","之后一直没有人使用台子"]
const SPINE=Color("262640")
const TAN=Color("c3ae91")
const GRAY=Color("655964")
const AZURE=Color("054769")
const MILK=Color("fff9eb")
const EXAM=Color("863938")
const SLOPE=-.019
var down_id=""
var point=Vector2.ZERO
var pull=Vector2.ZERO
var lifted=false
var stage_age=.0
var side=1.
var cx=.0
var released=.0
var last=""
var follow=.0
var pulse=.0
var last_plane=""
var old_slide=.5
var old_col=-1
var old_index=-1
var frame_shift=.0
var last_tilt=-1
var read_age=.0
func active():
	return g.s.get("chapter","")=="001" and g.s.get("mode","")=="cross"
func reset():
	down_id=""
	lifted=false
	stage_age=.0
	cx=.0
	pulse=.0
	last=""
	last_plane=""
	side=1.
	if g.s.get("temp",{}).get("testimony",{}).get("verso",false):side=-1.
func update(dt):
	if not active():return
	var t=g.s.temp
	if g.down=="": lifted=false
	stage_age+=dt
	read_age+=dt
	pulse=maxf(.0,pulse-dt)
	var current=t.proof+"+"+str(t.selected)+"+"+str(t.get("testimony",{}).get("edit",false))
	if current!=last:
		last=current
		stage_age=.0
	var q=t.get("testimony",{})
	if down_id!=g.down:
		down_id=""
	if not q.is_empty() and down_id!="iw_fold":
		var target=-1. if q.verso else 1.
		side=move_toward(side,target,dt*4.1) if g.cfg.motion else target
	if not q.is_empty() and down_id!="iw_bar" and q.keep>=0:
		var goal=1. if q.keep==0 else .0
		cx=lerpf(cx,goal,1.-exp(-dt*17.)) if g.cfg.motion else goal
func begin(b):
	if not active() or b.who not in ["w","l","何盛然"]: return false
	var t=g.s.temp
	if t.selected!=b.index or t.proof!=b.proof:return false
	if not t.has("testimony"):
		t.testimony={"case":b.who,"verso":false,"keep":-1,"marked":-1,"errors":[],"note":"","edit":true}
	else:
		t.testimony.edit=true
		t.testimony.note=""
	t.memo=""
	reset()
	g.sound.fx("paper")
	g.reset_focus()
	g.checkpoint()
	return true
func valid(s,b):
	var t=s.temp
	if not t.has("testimony"): return true
	var d=t.testimony
	if s.chapter!="001" or b.type!="cross" or not d is Dictionary or b.who not in ["w","l","何盛然"] or d.get("case")!=b.who:return false
	for k in ["edit","verso"]:
		if typeof(d.get(k))!=TYPE_BOOL:return false
	if d.edit and (t.get("selected")!=b.index or t.get("proof")!=b.proof or s.mode!="cross"):return false
	if not d.get("errors") is Array or typeof(d.get("note"))!=TYPE_STRING: return false
	for key in ["keep","marked"]:
		if typeof(d.get(key))!=TYPE_INT or d[key] not in [-1,0,1]:return false
	return true
func editing():
	return active() and g.s.temp.get("testimony",{}).get("edit",false)
func fold(d,v):
	d.verso=v
	d.marked=-1
	d.note=""
	read_age=.0
	g.sound.fx("paper",.74,.98 if v else 1.14)
	g.reset_focus()
func fail(d,tag2,why):
	d.note=why
	if not d.errors.has(tag2):
		d.errors.append(tag2)
		g.s.bad+=1
		g.s.director.errors+=1
		g.s.temp.tries+=1
	pulse=.55
	g.sound.fx("fault",.46)
func apply(b,d):
	if d.case=="何盛然":
		if d.keep!=0:
			fail(d,"issuer","付款没有争议。先找经手人实际办理的那件事，留下能作证的部分。")
			return
		if d.marked!=1:
			fail(d,"family","家属原先签过两天保管。若多收检修费，哪一件手续还缺落款？")
			return
	elif d.case=="w":
		if d.keep==-1: d.note="把铜挡移向没有依据的半句，留下能核对的半句。";return
		if d.keep==1:
			fail(d,"over","巡更时看过预约册。要证明这段时间没人开过机，还缺设备的独立记录。")
			return
	else:
		if not d.verso:
			fail(d,"side","结算联正面只写了牙位、项目和付费方式。翻到背面看看。")
			return
		if d.marked!=1:
			fail(d,"ordinary","参照旧病历是常事。哪几个字要求连修复面的形状也保持一致？")
			return
	var detail="预约簿上的空白处 · 台子是否使用待查" if d.case=="w" else "背面右下角 · 边缘角度照原样"
	if d.case=="何盛然":detail="检修备页 · 经手只证另发通知，家属重签位空白"
	g.s.log.append(["依据",detail,g.s.loc])
	g.s.flags["001.testimony."+d.case]={"note":detail,"returns":d.errors.size()}
	g.s.temp.erase("testimony")
	g.sound.fx("ink")
	g.reset_focus()
	g.cases.submit(b,true)
func back():
	if not editing():return false
	g.s.temp.testimony.edit=false
	g.s.temp.testimony.note=""
	g.sound.fx("return")
	g.reset_focus()
	g.checkpoint()
	return true
func key(code):
	if not editing():return false
	var d=g.s.temp.testimony
	if d.case=="何盛然" and code in [KEY_1,KEY_2]:
		click(("iw_issue:" if d.keep!=0 else "iw_right:")+str(code-KEY_1))
	elif d.case=="何盛然" and code in [KEY_LEFT,KEY_RIGHT]:
		return false
	elif code in [KEY_LEFT,KEY_RIGHT]:
		if d.case=="w": choose(d,1 if code==KEY_LEFT else 0)
		else:fold(d,code==KEY_RIGHT)
	elif code in [KEY_1,KEY_2]:
		if d.case=="w":choose(d,code-KEY_1)
		elif d.verso:click("iw_ink:"+str(code-KEY_1))
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and not g.keyboard: click("iw_apply")
	else:return false
	g.checkpoint()
	return true
func choose(d,i):
	d.keep=i
	d.note=""
	cx=1. if i==0 else 0.
	g.sound.fx("tick")
func click(id):
	var t=g.s.temp
	var b=g.flow.active()
	if id=="iw_personal":
		t.detail=not t.get("detail",false)
		g.sound.fx("paper",.55)
		g.checkpoint()
		return true
	if id=="iw_review":
		g.shell.open("log")
		return true
	if not editing():return false
	var k=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	var d=t.testimony
	match k:
		"iw_back":back()
		"iw_apply":apply(b,d)
		"iw_issue":
			if d.case=="何盛然" and i in [0,1]:
				choose(d,i)
				if i==1:d.marked=-1
		"iw_right":
			if d.case=="何盛然" and d.keep==0 and i in [0,1]:
				d.marked=i
				d.note=""
				g.sound.fx("pencil",.7)
		"iw_keep":
			if i in [0,1] and d.case=="w":choose(d,i)
		"iw_bar":
			if d.case=="w":choose(d,0 if d.keep!=0 else 1)
		"iw_fold","iw_turn":
			if d.case=="l":fold(d,not d.verso)
		"iw_ink":
			if d.case=="l" and d.verso and i in [0,1]:
				d.marked=i
				d.note=""
				g.sound.fx("pencil")
	g.checkpoint()
	return true
func down(id,p):
	lifted=false
	down_id=id
	point=p
	pull=p
	if not editing() and id.begins_with("proof:"):
		old_index=int(id.get_slice(":",1))
		g.s.temp.proof=g.s.temp.pool[old_index]
	if id=="iw_bar":
		old_col=g.s.temp.testimony.keep
		old_slide=cx if old_col>=0 else .5
func move(id,p):
	if id!=down_id:return
	pull=p
	var delta=p-point
	if delta.length()<7.:return
	lifted=true
	if id=="iw_fold":
		var from_side=-1. if g.s.temp.testimony.verso else 1.
		side=clampf(from_side+delta.x/240.,-1.,1.) if g.cfg.motion else from_side
	if id=="iw_bar":cx=clampf(old_slide+delta.x/433.,.0,1.)
func release(id,dest,p):
	if not active():return false
	move(id,p)
	down_id=""
	var far=lifted
	lifted=false
	var t=g.s.temp
	if id=="iw_bar" and far:
		choose(t.testimony,0 if cx>.50 else 1)
	elif id=="iw_fold" and far:
		var d=t.testimony
		var travel=(p.x-point.x)*(1. if d.verso else -1.)
		if travel>=116.:fold(d,not d.verso)
		else:d.note="从左边缺口往右翻，或轻点纸角。" if d.verso else "从右边缺口往左翻，或轻点纸角。"
	elif id.begins_with("proof:") and dest.begins_with("statement:") and far:
		t.selected=int(dest.get_slice(":",1))
		t.proof=t.pool[int(id.get_slice(":",1))]
		t.memo=""
		g.cases.submit(g.flow.active())
	elif id==dest: g.activate(id,p)
	g.checkpoint()
	return true
func handling_hint(advanced):
	var d=g.s.temp.testimony
	if d.case=="何盛然":
		return "先指出经手人发通知，再找检修费下的家属重签栏。" if advanced else "把通知发出和家属同意分开。两件事谁该签字？"
	if d.case=="w":
		if advanced:return "移动铜挡盖住右半句。老廖可以为自己读过的预约表作证。"
		return "右边的深色压痕能给开机定时吗？保留左页上能从预约表直接读出的一段。"
	if advanced:return "翻到纸背，圈出右下角的后半句「边缘角度照原样」。"
	return "这笔钱只证明有人结过账。背面的附加要求指向了另一次准备。"

func draw(b,t):
	if editing():
		var d=t.testimony
		photo("nacre",Rect2(0,0,W,H))
		gradient(0,0,W,219,fade(BACK,.86),fade(BACK,0.))
		gradient(0,645,W,255,fade(BACK,0.),fade(BACK,.93))
		if d.case=="何盛然": g.slip.local_jobs.fee.hearing(d)
		elif d.case=="w": logbook(d)
		else: check_receipt(d)
		var info="原件不作更改。按住铜挡拖动，或直接点选要保留的话。" if d.case=="w" else "拖动折角或点击翻页。点按有用的字句，记录出处。"
		if d.case=="何盛然":info="在左边收条上指出窗口办过的事，再去右边找需要家属重新确认的那一栏。"
		pill("iw_back","收起比照",82,792,175,60)
		if d.note!="":
			var n=4.*sin(pulse*32.)*pulse if g.cfg.motion else 0.
			para(d.note,300+n,809,865,21,32,RED,"bold")
		else:fit(info,302,832,887,20,PALE)
		pill("iw_apply","据此发问    ›",1248,792,267,62,true,true,22)
		return
	var who=g.flow.names_back.get(b.who,b.who)
	var face={"w":"liaorecord","l":"lurecord","何盛然":"heshift"}.get(who,g.s.bg)
	var duration=clock()
	var z=1.+.009*(1.-cos(duration*.36)) if g.cfg.motion else 1.
	var pivot=Vector2(.24,.46 if who=="w" else .08)
	photo("lureno" if who=="l" else face,Rect2(0,0,W,H),Color.WHITE,z,pivot)
	g.stage.acting.in_shot(face,z,pivot,g.cases.age)
	gradient(463,0,501,H,fade(BACK,.0),fade(BACK,.78),true)
	rect(964,0,636,H,fade(BACK,.78))
	gradient(0,592,685,308,fade(BACK,.0),fade(BACK,.81 if who=="l" else .47))
	gradient(0,0,W,138,fade(BACK,.84),fade(BACK,.0))
	gradient(0,625,418,152,fade(BACK,.08),fade(BACK,.63))
	txt("询 问 笔 录     /     "+{"w":"01","l":"02","何盛然":"03"}.get(who,""),71,649,17,SUN,"bold")
	txt(g.flow.names.get(who,who),65,711,51,SNOW,"heading")
	txt(g.flow.roles.get(who,"收费复核窗 · 经办"),74,748,20,SNOW)
	if who=="w":
		var cx2=584.+3.*sin(duration)
		var hovered=hit("iw_personal",453,779,248,106)
		if hovered or t.get("detail",false):
			optic_mark(Vector2(cx2,826),17,SUN,true)
			edge(268,699,339,64,11,fade(BACK,.94),fade(SUN,.35))
			fit("巡更钥匙下，压着一张折软的车票。",289,738,303,18,PAPER)
		elif g.cfg.help:
			disc(590,806,9.,fade(MINT,.52+.17*sin(duration*3.)))
			circle(590,806,15.,fade(SUN,.84),1.3)
	elif who=="何盛然":
		gradient(0,792,485,108,fade(DEEP,.0),fade(DEEP,.62))
		txt("当班经手    /    收费复核窗",73,844,17,PALE)
		g.stage.drizzle(Rect2(430,3,142,338),18,.46,.56)
	else:
		gradient(0,792,485,108,fade(DEEP,.0),fade(DEEP,.37))
		if t.proof=="receipt":
			var hand=1. if not g.cfg.motion else smoothstep(0.,.36,stage_age)
			place(Vector2(425.+121.*(1.-hand),942.-98.*hand),-.103*hand)
			Clinic.sheet(self,Rect2(-103.,-60.,201.,122.),true)
			Clinic.write(self,Vector2(-29.,34.),.218)
			restore()
		txt("等候室    /    归并前",73,844,17,PALE)
	claims(b,t)
	evidence_fan(t)
	if t.memo!="":
		edge(500,754,717,113,9,fade(BACK,.94))
		para(t.memo,525,804,657,21,33,RED)
	else:
		para("点选一句证言。把右侧证物拖向这句话，或选好后出示。",698,809,502,19,30,PALE)
	pill("submit","出示证物    ›",1254,782,264,68,true,t.selected>=0 and t.proof!="",23)
	if lifted and down_id.begins_with("proof:"):
		var p=g.mouse
		var e=g.s.ev[t.pool[old_index]]
		place(Vector2(p.x+9,p.y-56.),-.071)
		ticket(-140,-56,280,100,"WJ   /   %02d"%(old_index+1),EXAM)
		fit(e.name,-117,18,230,22,TINT,"bold")
		restore()

func claims(b,t):
	var x=610.
	var side_color=Color("6094a3")
	shim(x-7,135,534,582,TAN)
	shim(x,124,527,589,PULP)
	for k in range(9):
		var y=170.+k*60.
		peg(x+6,y,6.)
		ln(x-8,y-1,x+6,y-1,TINT,3.)
		ln(x-8,y-1,x+4,y-1,BRONZE,1.25)
	txt("抄录  /  "+{"w":"巡更","l":"归并","何盛然":"收费"}.get(b.who,"复核"),x+39,175,23,AZURE,"heading")
	right(g.s.date,x+264,176,216,18,GRAY,"mono")
	ln(x+38,198,x+480,198,TINT,1.7)
	ln(x+38,203,x+480,203,INK2,.9)
	for i in b.statements.size():
		var y=214.+i*116.
		var on=hit("statement:"+str(i),x+23,y,481,107)
		var selected=i==t.selected
		if on or selected:
			var fresh=clampf(stage_age*4.6,.0,1.) if g.cfg.motion and selected else 1.
			gradient(x+29,y+5,458,94,fade(SEA,.14 if selected else .08),fade(SEA,.004),true)
			path([Vector2(x+32,y+14),Vector2(x+34+430*fresh,y+11)],SEA,1.5)
			path([Vector2(x+40,y+99),Vector2(x+37+427*fresh,y+96)],SEA,1.52)
		var color=SEA if selected else NIB
		txt("%02d"%(i+1),x+41,y+51,18,EXAM,"mono")
		para(b.statements[i].claim,x+91,y+47,378,23,33,color,"serif")
		ln(x+38,y+108,x+483,y+108,EMBOSS)
		if i in t.pressed:
			path([Vector2(x+42,y+73),Vector2(x+49,y+83),Vector2(x+67,y+65)],EXAM,2.4)
		if on and lifted: seal_brand(x+460,y+32,32,"附",EXAM)
		if selected:
			poly([Vector2(x-30,y+32),Vector2(x+24,y+32),Vector2(x+18,y+57),Vector2(x+24,y+82),Vector2(x-30,y+82)],SEA)
			dia(x-5.,y+57.,5.,PAPER,false)
	var selected=t.selected>=0
	if selected:
		fit("已追问    /    可重听这段问答" if int(t.selected) in t.pressed else "尚未追问    /    先听证人说清来处",x+39,605,438,18,GRAY)
	else:fit("落在纸上的话，哪一句需要复核？",x+39,605,445,19,GRAY)
	pill("press","再问一次" if t.selected in t.pressed else "追问这一句",x+39,629,218,55,false,selected)
	pill("log","回看证言",x+270,629,212,55)
func evidence_fan(t):
	var first=int(t.page)*5
	var x=1174.
	var width=350.
	txt("随案取样",x,159,28,LETTER_IVORY,"heading")
	ln(x,178,x+350,178,fade(MINT,.46))
	for i in range(first,mini(t.pool.size(),first+5)):
		var id=t.pool[i]
		var e=g.s.ev[id]
		var y=203.+(i-first)*54.
		var on=hit("proof:"+str(i),x-16,y-19,width+21,53)
		var sel=id==t.proof
		var delta=-13. if on or sel else .0
		var col=SUN if on or sel else PALE
		if sel or on: gradient(x-22.,y-21,371,48,fade(MINT,.21),fade(MINT,.0),true)
		if sel: poly([Vector2(x+322.,y-18.),Vector2(x+338.,y-18.),Vector2(x+338.,y+14.),Vector2(x+330.,y+8.),Vector2(x+322.,y+14.)],SUN)
		txt("%02d"%(i+1),x+delta,y+14,17,col,"mono")
		fit(e.name,x+delta+51.,y+14,275,21,col,"bold")
		ln(x,y+30,x+348,y+30,fade(PALE,.27))
	pill("prevpage","‹",x-4,471,71,42,false,first>0,22)
	pill("nextpage","›",x+281,471,71,42,false,t.pool.size()>first+5,22)
	center("%02d   /   %02d"%[t.page+1,ceili(t.pool.size()/5.)],x+74,498,204,17,PALE,"mono")
	var key=t.proof
	if key=="":
		fit("按滚轮翻查更早的记录。",x,583,width,21,DIM)
		return
	var selected=g.s.ev[key]
	var offy=5.*pow(maxf(.0,1.-stage_age*5.),2.) if g.cfg.motion else 0.
	var art=g.cabinet.CLUE_ART.get(key,"")
	if art!="" and g.has_tex(art):
		var a=Rect2(x,538+offy,99.,78.)
		photo(art,a)
		corner(a.position.x,a.position.y,99,78,SUN,9.,1.2)
		fit(selected.source,x+120,573+offy,224,17,SUN)
		fit("取自   "+selected.date,x+120,604+offy,228,15,PALE)
	else:
		fit(selected.source,x,572+offy,341,17,SUN)
		fit(selected.date,x,604+offy,342,17,DIM)
	para(selected.note,x,653+offy,347,18,27,PAPER,"ui",4)
const LETTER_IVORY=Color("f5efe5")

func logbook(d):
	shim(98,135,496,314,PULP)
	txt("预约摘要",137,194,32,AZURE,"heading")
	txt("第三殡仪馆     /     核验台",139,237,19,INK2)
	ln(138,256,548,256,EMBOSS)
	var labels=["上周三","此后"]
	for i in 2:
		var y=303+66*i
		txt(labels[i],141,y,21,GRAY)
		txt("遗产核验     40 分钟" if i==0 else "—",264,y,24,TINT,"serif")
		ln(140,y+21,547,y+21,EMBOSS)
	ln(233,258,233,402,TAN)
	place(Vector2(578,175),.03)
	edge(-19,-68,38,143,12,INK2,BRONZE)
	peg(.0,36.,11.)
	restore()
	shim(580,155,462,302,SNOW)
	var area=Rect2(593,165,435,245)
	photo("clamp",area)
	for k in 3:
		var p=area.position+area.size*g.bench.Cold.LOCUS[k]/g.bench.Cold.SIZE
		corner(p.x-21,p.y-24,42,48,MINT,9.,1.9)
		var recorded=g.s.ev.get("chair",{}).get("contact_file",{}).get("frames",[])
		for frame_ in recorded:
			if frame_[0]!=k:continue
			var arrow_=Vector2.from_angle(deg_to_rad(frame_[2]))
			var a=p+arrow_*31.
			disc(a.x,a.y,4.,NIB)
			dia(a.x,a.y,3.5,SUN)
	txt("软垫近照   /   三处收缩，形成时间待查",604,442,18,INK2,"bold")
	shim(92,509,952,202,PULP)
	txt("问话草稿",123,550,21,SEA,"bold")
	txt("只留有依据的部分",403,550,18,GRAY)
	ln(119,568,1003,568,TAN)
	for i in 2:
		var x=125.+i*433.
		var on=hit("iw_keep:"+str(i),x,575,417,116)
		var col=SEA if d.keep==i else GRAY if d.keep!=-1 else NIB
		center(DICTUM[i],x,634,414,26,col,"serif")
		if d.keep==i or on:ln(x+26,661,x+390,658,SEA,2.3)
		if d.keep==i:center("保 留",x,688,414,15,SEA,"bold")
	ln(122,478,998,478,BRONZE,6)
	ln(122,477,998,477,SNOW)
	for x in [122,998]:peg(x,478,7)
	var chosen=d.keep>=0 or (down_id=="iw_bar" and lifted)
	var u=cx if chosen else .5
	var bx=330.+u*433.
	edge(bx-82,450,164,56,14,UMBER,BRONZE)
	edge(bx-77,451,154,50,11,BRONZE,SNOW)
	ticks(bx-34.,465,12,6.,UMBER,13.)
	hit("iw_bar",bx-102,440,204,76)
	if chosen:
		ln(bx,498,bx,576,EDGE,7.)
		ln(bx-1.5,498,bx-1.5,576,BRONZE,3.)
		edge(bx-198,579,396,85,12,fade(Color("673934"),.20),EDGE)
		path([Vector2(bx-189,650),Vector2(bx+182,604)],VERMILION,3.)
		center("待 查",bx-93,688,186,15,VERMILION,"bold")
		edge(bx-13,567,26,28,6,BRONZE,EDGE)
		peg(bx,581,7,TAN)
	summary("老廖","上周三之后，没人用过这台子。","他说这句话的依据，够不够支持整句话？","把铜挡滑到还不能证明的一边。也可以直接点要保留的那半句。")
func summary(name,quote,issue,guide):
	gradient(1020,106,169,615,fade(BACK,0.),fade(BACK,.63),true)
	rect(1189,106,333,615,fade(BACK,.63))
	txt("询问     /     "+name,1111,196,22,MINT,"bold")
	para("“"+quote+"”",1108,270,377,30,46,MILK,"heading")
	ln(1111,418,1487,418,fade(SUN,.74),1.4)
	para(issue,1110,479,382,24,38,SUN,"bold")
	para(guide,1111,614,375,21,34,PALE)
func check_receipt(d):
	var factor=absf(side)
	var w=g.bench.specimens.SLIP.x
	var disp=maxf(.012,factor)
	var x=565.-w*disp*.5
	var y=146.
	rect(x+24,y+15,w*disp*.96,548,fade(INK,.53))
	var opening=(side>=0.)
	if disp<.99:
		g.bench.specimens.fullsheet(x,y,opening,disp,false)
		gradient(x,y,w*disp,561,fade(SEAL_SHADOW,.12),fade(TINT,.33*(1.-disp)),true)
	else:
		g.bench.specimens.fullsheet(x,y,opening,1.,false)
		if not opening:
			var hover=-1
			var origin=Vector2(x,y)
			for i in 2:
				var box=Clinic.BOX[i]
				var active=hit("iw_ink:"+str(i),x+box.position.x,y+box.position.y,box.size.x,box.size.y)
				var lob=Rect2(x+[100.,385.][i],y+85.,[285.,436.][i],128.)
				hit("iw_ink:"+str(i),lob.position.x,lob.position.y,lob.size.x,lob.size.y)
				if active:hover=i
				var highlighted=d.marked==i
				if highlighted or active:
					Clinic.under(self,origin,i,VERMILION if highlighted else SEA)
				var mark=origin+Clinic.CENTRES[i]+Vector2(.0,55.)
				if highlighted:
					disc(mark.x,mark.y,17.,VERMILION)
					path([mark+Vector2(-7,0),mark+Vector2(-2,6),mark+Vector2(9,-7)],SNOW,3.)
				else:optic_mark(mark,13.,SEA,false)
			var point=g.mouse-origin
			var px=Clinic.START.x+(point.x-106.)/1.34 if point.y<290. else point.x
			Clinic.detail(self,origin,px,hover,d.marked,hover>=0 and not g.keyboard and g.cfg.motion)
		else:
			for k in 2: path([Vector2(x+817+k*14.,y+423),Vector2(x+833+k*14.,y+450),Vector2(x+817+k*14.,y+477)],UMBER,2.1)
	var tip=x+(w*disp-44. if opening else 44.)
	var motion=clampf(abs(side),.0,1.)
	if motion>.1:
		var hot=hit("iw_fold",tip-79.,y+53,158,482)
		var v=-1 if opening else 1
		var h=y+449.
		poly([Vector2(tip-32*v,h+65),Vector2(tip-36*v,h-37),Vector2(tip+53*v,h+65)],Color("d7b987") if hot else TAN)
		ln(tip-36*v,h-37,tip+53*v,h+65,SNOW,2.)
		circle(tip,h+37,19,SEA,1.5)
		arrow(tip,h+37,SEA,.85,opening)
	pill("iw_turn","看正面  ←" if d.verso else "翻到背面  →",435,705,269,52)
	summary("陆原","他应该只等我回来办手续，没另外准备。","收据上，什么要求超出了照常补牙？","翻到纸背，点出相关的半句。原件和放大的字迹都能选。")
const SEAL_SHADOW=Color("4d2835")
