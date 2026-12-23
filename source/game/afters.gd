extends "res://ui/ink.gd"
# The eight epilogues are a read-only view of independent, observed player actions.
# Cross-run unlocks have an explicit separate view and are never a substitute for missing flags.
var rows={}
var current={}
var archive=false
var focus_no=""
var preferred=""
var deck=[]
var played={}
var playing=false
var pos=0
var elapsed=0.
var time_shot=0.
var code=""
var caption=""
var speaker=""
var emotion=""
var speed_read=false
var auto=false
var log_view=false
var show_answer=false
var data={}
var settle=0.
var selected={}
var bookmark=0
var once={}
var collection_title="散场以后"
var award="dispatch"
var serial_width=3

func setup():
	rows=g.files.read_json("res://data/afters.json")
	for p in ["after_open","after_read","after_resume"]:
		if not g.files.profile.get(p) is Dictionary: g.files.profile[p]={}

func decode(state):
	var result={}
	if state.get("chapter","")!="100" or state.get("mode","")!="finish": return result
	var flags=state.get("flags",{})
	for vol in rows:
		var value=""
		for key in rows[vol].keys:
			if flags.get(key,-1) in [0,1]:
				value+=str(int(flags[key]))
		if value.length()==2 and value in rows[vol].variants: result[vol]=value
	return result

func seal():
	var profile=g.files.profile
	var known=decode(g.s)
	for vol in known:
		profile.after_open[vol+known[vol]]=true
	profile["after_latest"]=known
	profile["after_rank"]=g.routes.director.score(g.s).mass.duplicate()
	g.files.dirty=true

func available(vol):
	var a=[]
	if not archive:
		if current.has(vol): a.append(current[vol])
	else:
		for bit in ["00","01","10","11"]:
			if g.files.profile.after_open.get(vol+bit,false): a.append(bit)
	return a

func choice(vol):
	var a=available(vol)
	if a.is_empty(): return ""
	return selected[vol] if selected.get(vol,"") in a else a[0]

func reset(from_menu=false):
	current=decode(g.s)
	archive=from_menu
	selected=current.duplicate()
	focus_no=""
	playing=false
	preferred=""
	once={}
	reshuffle()
	if not preferred.is_empty(): focus_no=preferred
	else:
		for v in rows:
			if choice(v)!="":
				focus_no=v
				break
	if focus_no=="": focus_no="1"

func reshuffle():
	var seen=g.files.profile.after_read
	var score=g.files.profile.get("after_rank",[.25,.25,.25,.25]) if archive or current.is_empty() else g.routes.director.score(g.s).mass
	deck=[]
	for v in rows:
		var k=choice(v)
		if k=="": continue
		var policy=int(rows[v].variants[k].policy)
		var read=seen.has(v+k)
		var weight=float(score[policy])-(1.3 if read else .0)-(.5 if v in once else .0)
		deck.append([weight,v,policy])
	deck.sort_custom(func(a,b):return int(a[1])<int(b[1]) if is_equal_approx(a[0],b[0]) else a[0]>b[0])
	preferred=deck[0][1] if not deck.is_empty() else ""

func start(restart=false):
	var c=choice(focus_no)
	if c=="": return
	code=focus_no+c
	data=rows[focus_no].variants[c]
	playing=true
	pos=0 if restart else clampi(int(g.files.profile.after_resume.get(code,0)),0,data.lines.size()-1)
	time_shot=0.
	auto=false
	log_view=false
	show_answer=false
	once[focus_no]=true
	g.sound.music(data.music)
	g.sound.set_scene(data.bg)
	g.sound.fx("paper")
	next_line()
	g.reset_focus()

func next_line():
	elapsed=0.
	var line=data.lines[pos].split("|",true,2)
	speaker=g.flow.names_back.get(line[0],line[0])
	emotion=line[1]
	caption=line[2]
	g.files.profile.after_resume[code]=pos
	g.files.dirty=true
	g.sound.fx("type",.18)

func close(completed):
	if not playing: return
	playing=false
	auto=false
	if completed:
		g.files.profile.after_read[code]=true
		g.files.profile.after_resume.erase(code)
		var vols=[]
		for z in g.files.profile.after_read:
			if z.length()==serial_width and z.left(1) not in vols: vols.append(z.left(1))
		if vols.size()==8: g.files.earn(award)
		g.files.dirty=true
		if archive:
			for c in available(focus_no):
				if not g.files.profile.after_read.has(focus_no+c):
					selected[focus_no]=c
					break
	g.files.flush()
	g.sound.music("theme" if g.screen=="title" else g.s.music)
	g.sound.set_scene("title" if g.screen=="title" else g.s.bg)
	g.sound.fx("return",.53)
	g.reset_focus()
	reshuffle()
	if completed and preferred!="" and once.size()<deck.size(): focus_no=preferred

func reveal():
	if g.cfg.instant: return caption.length()
	return mini(caption.length(),floori(elapsed*g.cfg.speed))

func advance():
	if not playing: return
	if show_answer:
		close(true)
		return
	if reveal()<caption.length():
		elapsed=caption.length()/float(g.cfg.speed)+.01
		return
	if pos+1>=data.lines.size():
		show_answer=true
		auto=false
		g.sound.fx("stamp")
		return
	pos+=1
	next_line()

func step(dt):
	if not playing or log_view: return
	elapsed+=dt
	time_shot+=dt
	if auto and not show_answer and elapsed>g.cfg.delay+caption.length()*(.065+(0. if g.cfg.instant else 1./g.cfg.speed)):
		advance()

func click(id):
	if id=="after_next": advance()
	elif id=="after_rewind" and pos>0:
		show_answer=false
		pos-=1
		next_line()
	elif id=="after_auto": auto=not auto
	elif id=="after_leave": close(show_answer)
	elif id=="after_all": reset(not archive)
	elif id=="after_read": start()
	elif id=="after_start": start(true)
	elif id=="after_suggest" and preferred!="":
		focus_no=preferred
		start()
	elif id.begins_with("afcard:"):
		var v=id.get_slice(":",1)
		if v in rows:
			focus_no=v
			g.sound.fx("paper",.5)
	elif id.begins_with("afedition:"):
		var c=id.get_slice(":",1)
		if c in available(focus_no):
			selected[focus_no]=c
			reshuffle()

func draw_index():
	if rows.is_empty(): return
	var prof=g.files.profile
	var can_swap=g.screen!="title" and g.s.get("chapter","")=="100" and g.s.get("mode","")=="finish"
	txt("按本机已抵达的版本查看。" if archive else "本次历程的选择决定各地的后续。",74,171,20,PALE)
	if can_swap: pill("after_all","仅本次行程" if archive else "查看全部记录",1290,140,232,46)
	var remain=0
	for i in range(8):
		var v=str(i+1)
		var a=rows[v]
		var c=choice(v)
		var open=c!=""
		var x=73+i*183
		var y=210
		var lit=hit("afcard:"+v,x,y,170,333)
		var focus=focus_no==v
		var lift=12 if lit or focus else 0
		var box=Rect2(x,y-lift,170,333)
		var col=MINT if focus or lit else PAPER if open else DIM
		if open:
			var which=a.variants[c]
			photo(which.bg,box,Color.WHITE if focus or lit else Color("becad1"),1.03,Vector2(.22+.14*(i%5),.5))
			if not prof.after_read.has(v+c): remain+=1
		else: rect(x,y-lift,170,333,DARK)
		gradient(x,y-lift,170,129,fade(DEEP,.96),fade(DEEP,0))
		gradient(x,y+152-lift,170,181,fade(DEEP,0),fade(DEEP,.97))
		txt("0"+v,x+16,y+46-lift,28,col,"mono")
		if focus: corner(x-3,y-3-lift,176,339,MINT,16,2.)
		fit(a.title if open else "待归档",x+12,y+284-lift,149,20,col,"heading")
		txt(("读过" if prof.after_read.has(v+c) else "未读") if open else "缺少记录",x+12,y+314-lift,16,LIT if open else DIM)
		ln(x,y+333-lift,x+170,y+333-lift,col,2.)
	var info=rows[focus_no]
	var pick=choice(focus_no)
	if pick=="":
		txt("卷 0"+focus_no+"    尚无对应回访",79,626,29,DIM,"heading")
		para("这段回访取决于第 "+info.causes[0].ch+" 章和第 "+info.causes[1].ch+" 章的选择。用保留这两次选择的行程通关后再来。",80,696,1080,22,38,PALE,"ui",3)
	else:
		var item=info.variants[pick]
		txt("卷 0"+focus_no,79,614,19,MINT,"bold")
		fit(item.title,77,667,654,35,PAPER,"heading")
		fit(item.place+"   ·   "+item.date,79,712,750,19,DIM)
		for j in range(2):
			var e=info.causes[j]
			fit(e.ch+"   /   "+e.options[int(pick[j])],830,629+j*53,677,21,PALE,"bold")
		var from=int(prof.after_resume.get(focus_no+pick,0))
		pill("after_read","继续回访    ›" if from>0 else "开始回访    ›",80,775,223,61,true)
		if from>0: pill("after_start","从头看",322,775,141,61)
		var vs=available(focus_no)
		if vs.size()>1:
			for j in range(vs.size()): tag("afedition:"+vs[j],"记录 0"+str(j+1),489+125*j,780,115,51,pick==vs[j],17)
	if preferred!="" and remain>0:
		fit("依据本次选择推荐" if not archive else "依据上次通关推荐",1036,812,207,17,DIM,"ui",1)
		pill("after_suggest","先看卷 0"+preferred,1265,774,250,62)
	elif deck.size()>0: right("本页已读完",1140,812,378,18,MINT)

func answer_strings():
	var text=[]
	for j in range(2):
		var e=rows[focus_no].causes[j]
		text.append(e.ch+"      "+e.q+"     /     "+e.options[int(code[1+j])])
	return text

func scene():
	var zoom=1.068+.009*sin(time_shot*.17) if g.cfg.motion else 1.06
	var centerline=speaker in ["n","s"]
	photo(data.bg,Rect2(0,0,W,H),Color.WHITE if centerline else Color("b3b8c4"),zoom)
	g.stage.dust(Rect2(211,186,1188,533),PAPER,31)
	if not centerline:
		if g.stage.portrait_info(speaker,emotion).is_empty():
			gradient(0,0,836,761,fade(DEEP,.84),fade(DEEP,0.),true)
			fit(g.flow.names.get(speaker,speaker),114,468,554,48,PAPER,"heading")
			ln(117,493,301,493,MINT,2.)
		else: g.stage.portrait(speaker,emotion,1023,true,1.03)
	gradient(0,0,W,195,fade(DEEP,.95),fade(DEEP,0))
	txt("卷 0"+focus_no+"    /    "+data.title,78,65,28,PAPER,"heading")
	txt(data.place+"   ·   "+data.date,78,102,17,LIT)
	hit("after_next",0,0,W,815)
	pill("after_leave","返回   ESC",1363,43,161,54)
	gradient(0,447,W,234,fade(DEEP,0),fade(DEEP,.94))
	rect(0,681,W,219,fade(DEEP,.94))
	if show_answer:
		txt("此前的选择",119,672,24,SUN,"heading")
		var answers=answer_strings()
		for j in range(answers.size()):
			fit(answers[j],119,728+48*j,1327,21,PAPER)
		pill("after_next","回到"+collection_title+"    ›",1196,804,267,57,true)
	else:
		txt(collection_title if speaker=="n" else g.flow.names.get(speaker,speaker),119,667,28,MINT,"heading")
		para(caption,121,724,1342,[25,29,34][int(g.cfg.size)],42,PAPER,"serif" if centerline else "ui",3,reveal())
		tag("after_rewind","上一句",920,830,159,48)
		tag("after_auto","自动",1092,830,159,48,auto)
		tag("after_next","继续    ›",1264,830,173,48)
		txt("%02d  /  %02d"%[pos+1,data.lines.size()],122,856,17,DIM,"mono")
	if g.cfg.motion: rect(0,0,W,H,fade(DEEP,clampf(1.-time_shot*2.8,0.,1.)))

