extends "res://world/binder.gd"
# A single object and its field notes fill the lens. No item in this menu
# can be turned back into evidence, a court decision or a model preference.
const ROWS=8
const PROPS=["rainsound22","dovetail22","behindear","sleeve","risecg","bag","twocalendars","pulse23","coldnumber","ticketbag","twinprint","mealtray"]
const SPOTS=[
	[Vector2(.421,.265),Vector2(.597,.354)],
	[Vector2(.352,.353),Vector2(.593,.681)],
	[Vector2(.468,.377),Vector2(.07,.615)],
	[Vector2(.492,.18),Vector2(.713,.666)],
	[Vector2(.472,.245),Vector2(.541,.401)],
	[Vector2(.295,.201),Vector2(.322,.637)],
	[Vector2(.826,.113),Vector2(.284,.666)],
	[Vector2(.149,.793),Vector2(.475,.472)],
	[Vector2(.189,.41),Vector2(.60,.725)],
	[Vector2(.172,.083),Vector2(.618,.406)],
	[Vector2(.09,.825),Vector2(.842,.797)],
	[Vector2(.164,.494),Vector2(.615,.439)]]
const ALBUM_BG=Color("08142b")
const ALBUM_MUTE=Color("acbfd4")
const HAIRLINE=Color("abc1d1")
const INKED=Color("162643")
const GOLD=Color("f7cf99")
const MARINE=Color("114f63")
const SEAL_NAMES=["星","港","浮","潮","汐","夜","针","泊","音","归"]
const LENS_BOX=Rect2(455,216,1033,484)
var db
var data=[]
var list=[]
var category=0
var idx=0
var marked_only=false
var by_actor=""
var unlocked_only=false
var age=.0
var flip_age=.0
var gesture=0
var zoom=false
var use_lens=false
var target=-1
var question=false
var answer=-1
var record={}
var status=""
var ink=.0
var section=0
var opened={}
var anchor
var got=[]
var latest=-1
var watch
var practice
var open_count=0
var last_touch=-10.
func _init(game):
	super(game)
	db=g.cabinet
	practice=preload("res://ui/bench_lesson.gd").new(g)
	watch=preload("res://ui/moment.gd").new(g)
func begin():
	practice.close()
	watch.close()
	age=.0
	category=0
	by_actor=""
	marked_only=false
	unlocked_only=false
	open_count+=1
	load_data()
	library(0)
func load_data():
	data=db.gather()
	got=[]
	for rows in data:
		got.append(rows.filter(func(e):return e.got).size())
func step(dt):
	if practice.running:practice.step(dt);return
	age+=dt
	flip_age+=dt
	ink+=dt
	if watch.running: watch.update(dt)
func library(n,actor=""):
	g.vocals.stop_preview()
	category=n
	by_actor=actor
	if n!=4: by_actor=""
	idx=0
	list=[]
	for r in data[category]:
		if marked_only and not r.key in db.memo.star: continue
		if unlocked_only and not r.got: continue
		if by_actor!="" and r.get("who")!=by_actor: continue
		list.append(r)
	show(0)
func show(n):
	if watch.running: return
	g.vocals.stop_preview()
	idx=clampi(n,0,maxi(0,list.size()-1))
	flip_age=.0
	zoom=false
	use_lens=false
	target=-1
	question=false
	answer=-1
	gesture=0
	section=0
	record=list[idx] if not list.is_empty() else {}
	if record.get("got",false): db.record("seen",record.key,true)
	g.reset_focus()
func scroll(dir):
	if practice.running:practice.scroll(dir);return
	if watch.running: watch.scroll(dir);return
	if question: return
	if zoom:
		show(posmod(idx+dir,maxi(1,list.size())))
		zoom=can_view()
		return
	var pages=ceili(list.size()/float(ROWS))
	if pages<=1: return
	show(ROWS*posmod(floori(idx/float(ROWS))+dir,pages))
	g.sound.fx("paper",.67)
func can_view():
	return record.get("got",false) and category in [1,2,3] and not record.has("who")
func back():
	if practice.running:
		practice.key(KEY_ESCAPE)
		return true
	if watch.running:
		if watch.back():
			load_data()
			g.reset_focus()
		return true
	if zoom or question:
		zoom=false
		question=false
		answer=-1
		target=-1
		g.reset_focus()
		return true
	if by_actor!="":
		library(4)
		return true
	g.vocals.stop_preview()
	return false
func key(code):
	if practice.running:return practice.key(code)
	if watch.running: return watch.key(code)
	if code==KEY_I:
		g.shell.back()
		return true
	if zoom and not question and category==1 and record.get("got",false) and record.page.has("close25"):
		if code==KEY_E:
			click("mi_focus25",Vector2.ZERO)
			return true
		if code in [KEY_W,KEY_S]:
			scroll(-1 if code==KEY_W else 1)
			return true
	if code in [KEY_A,KEY_D] and not (question or zoom):
		library(posmod(category+(1 if code==KEY_D else -1),6))
		return true
	if code in [KEY_W,KEY_S] and not (question or zoom) and not list.is_empty():
		show(posmod(idx+(1 if code==KEY_S else -1),list.size()))
		return true
	if code==KEY_F and record.get("got",false) and not question:
		click("mi_star",Vector2.ZERO)
		return true
	return false
func click(id,p):
	if practice.running:practice.click(id,p);return
	if watch.running:
		watch.click(id,p)
		return
	var k=id.get_slice(":",0)
	var n=int(id.get_slice(":",1))
	match k:
		"mi_cat": library(n)
		"mi_section": section=n
		"mi_pick":
			if n in range(list.size()): show(n)
		"mi_open": unlocked_only=not unlocked_only;library(category,by_actor)
		"mi_only": marked_only=not marked_only;library(category,by_actor)
		"mi_all","mi_reset":
			unlocked_only=false
			marked_only=false
			library(category)
		"mi_who":
			marked_only=false
			unlocked_only=true
			library(4,record.who)
		"mi_play":
			if category==4 and record.got: g.vocals.listen(record.id)
		"mi_pose":
			gesture=posmod(gesture+1,pose_count(record.who))
			flip_age=.0
		"mi_gauge":
			if category==1 and not question and record.get("got",false) and record.id=="L1_07":practice.begin()
		"mi_watch":
			if "watch" in db.memo.bonus: watch.start()
		"mi_star":
			if not record.get("got",false): return
			db.toggle(record.key)
			if marked_only: library(category,by_actor)
		"mi_prev","mi_next":
			if list.size()>0: show(posmod(idx+(1 if k=="mi_next" else -1),list.size()))
		"mi_zoom","mi_lens":
			if can_view():
				zoom=true
				g.reset_focus()
		"mi_focus25":
			if zoom and category==1 and record.get("got",false) and record.page.has("close25"):
				use_lens=not use_lens
				last_touch=age
				g.sound.fx("scan",.51)
		"mi_detail","mi_label":
			if n in range(2) and record.get("got",false) and category==1 and record.page.has("test"):
				target=n
				last_touch=age
				db.learn(record.id,n)
				if plot_number()==1:g.sound.fx("fin22" if n==0 else "cap22",.8)
				else:g.sound.fx("scan",.6,1.+.13*n)
				question=false
		"mi_quiz":
			if category==1 and record.got and record.page.has("test") and db.memo.study.get(record.id,[]).size()==2:
				question=true
				answer=-1
				g.reset_focus()
		"mi_answer":
			if not question or n not in [0,1]: return
			answer=n
			if answer==record.page.test.good:
				db.test_result(record.id)
				load_data()
				g.sound.fx("confirm")
			else: g.sound.fx("paper")
		"mi_review":
			target=-1
			answer=-1
			question=false
			g.reset_focus()
		"mi_end":
			zoom=false
			target=-1
			answer=-1
			question=false
			g.reset_focus()
func star(x,y,s,on):
	var points=[]
	for i in 10: points.append(Vector2(x,y)+Vector2.from_angle(i*PI/5.-PI*.5)*(s if i%2==0 else s*.59))
	if on: poly(points,GOLD)
	outline(points,GOLD if on else DIM,1.42)
func ribbon(id,label,x,y,w,active=false):
	var on=hit(id,x,y,w,48)
	var c=GOLD if active else LIT if on else PALE
	if on or active:
		gradient(x,y,w,48,fade(MARINE,.03),fade(MINT,.15))
		ln(x+4,y+47,x+w-4,y+47,c,1.45)
	fit(label,x+7,y+32,w-14,19,c,"bold",0)
func background():
	photo("memorywharf",Rect2(0,0,W,H))
	rect(0,0,W,H,fade(ALBUM_BG,.27))
	gradient(0,0,W,271,fade(BACK,.94),fade(BACK,.0))
	gradient(0,576,W,324,fade(BACK,.0),fade(BACK,.94))
	for i in 13:
		var x=546.+fposmod(i*471.21+clock()*2.17,920.)
		var y=420.+fposmod(i*37.08+clock()*1.82,214.)
		disc(x,y,.8+fposmod(i*5.51,1.4),fade(SUN,.19+.15*sin(i+clock())))
func navigation():
	draw_tex("refract",46,19,88,88)
	txt("随身图鉴",144,63,34,PAPER,"heading")
	txt("S I L E N T    /    A R C H I V E",146,91,13,GOLD,"mono")
	for k in 6:
		var x=401.+k*157.
		var hot=hit("mi_cat:"+str(k),x,24,145,81)
		var active=k==category
		var c=GOLD if active else LIT if hot else PAPER
		if active or hot:
			gradient(x,25,145,79,fade(MINT,.0),fade(MINT,.21))
			ln(x,104,x+145,104,c,2.4)
			dia(x+72,103,4.,c)
		center(db.SECTIONS[k],x,62,145,23,c,"heading")
		center(("%02d"%got[k]) if k==3 else ("%02d / %02d"%[got[k],data[k].size()]),x,89,145,15,c,"mono")
	pill("back","返回    ESC",1380,39,154,51)
	ln(66,113,1531,113,fade(HAIRLINE,.43))
	gradient(0,114,547,786,fade(DEEP,.94),fade(DEEP,.0),true)
	edge(47,139,355,666,14,fade(ALBUM_BG,.72))
	ribbon("mi_all","全部",67,150,91,not marked_only and not unlocked_only and by_actor=="")
	ribbon("mi_open","已收录",166,150,96,unlocked_only)
	ribbon("mi_only","星标",270,150,102,marked_only)
	ln(64,207,383,207,fade(HAIRLINE,.48))
	var pg=floori(idx/float(ROWS))
	for i in ROWS:
		var k=i+pg*ROWS
		if k>=list.size():break
		var e=list[k]
		var y=221+i*62
		var hot=hit("mi_pick:"+str(k),60,y,319,59)
		var f=idx==k
		if hot or f:
			gradient(56,y,321,58,fade(MINT,.21 if f else .11),fade(HAIRLINE,.0),true)
			ln(57,y+5,57,y+53,GOLD if f else LIT,2.4)
		if e.got and e.key in db.memo.star:
			star(91,y+29,10.,true)
		elif e.got and e.id in db.memo.tests:
			optic_mark(Vector2(92,y+29),10,MINT,true)
		else:
			txt("%02d"%(k+1),78,y+34,14,SUN if f else ALBUM_MUTE,"mono")
		var title=e.title if e.got else "尚未收录"
		if category==4 and e.got:
			title=g.flow.names.get(e.who,e.who)+"  ·  "+e.title
		if title.length()>11: title=title.left(10)+"…"
		fit(title,124,y+37,222,21,GOLD if f else PAPER if e.got else fade(DIM,.78),"bold" if f else "ui")
		if e.got and e.key not in db.memo.seen: dia(361,y+31,3.6,MINT)
		ln(79,y+59,370,y+59,fade(HAIRLINE,.18))
	var last=ceili(list.size()/float(ROWS))
	if list.is_empty():
		center("暂无记录",63,399,323,23,DIM)
	else:
		pill("prev","上页",73,738,82,44,false,last>1,17)
		center("%02d   /   %02d"%[pg+1,last],157,768,138,17,PALE,"mono")
		pill("nextpage","下页",295,738,82,44,false,last>1,17)
	fit("A / D  切换分册      W / S  逐条翻阅      滚轮  翻页",66,849,537,17,PALE)
	if record.get("got",false):
		var on=record.key in db.memo.star
		var h=hit("mi_star",1354,811,158,55)
		star(1386,838,15.,on)
		txt("取消星标" if on else "星标    F",1414,845,18,GOLD if on or h else PALE)
func darkwing(left=916):
	gradient(left-192,114,192,695,fade(BACK,.0),fade(BACK,.865),true)
	rect(left,114,W-left,695,fade(BACK,.865))
	gradient(left,809,W-left,74,fade(BACK,.865),fade(BACK,.0))
func missing():
	darkwing(978)
	var p=Vector2(722,450)
	draw_tex("refract",p.x-239,p.y-239,478,478,Color(.79,.83,.97,.80))
	ln(1060,429,1456,429,fade(MINT,.65))
	txt("尚未收录" if not record.is_empty() else "没有相符的条目",1056,388,37,PAPER,"heading")
	para(record.get("hint","切换到全部条目，或到现场多看看。"),1058,487,410,23,39,PALE)
	if record.is_empty(): pill("mi_all","查看全部",1063,620,210)
func pose_list(who):
	var result=[]
	if who=="b": result=[["b",0],["b",1],["b",2],["bhome",0],["bhome",1],["bsleep",0],["bsleep",2]]
	elif who=="j": result=[["j",0],["j",1],["j",2]]
	elif who=="x": result=[["x",1],["x",0],["x",2]]
	return result
func pose_count(who):
	var a=pose_list(who)
	if not a.is_empty():return a.size()
	if who in ["s","蒋行牧","蒋行露"]:return 1
	var info=g.stage.cast_data.get(who,g.stage.PICT.get(who,[]))
	if info.is_empty():return 0
	return 2 if info.size()>=3 and info[0]!=info[2] and g.has_tex(info[2]) else 1
func bust(who,x,y,h,variant):
	if who in ["蒋行牧","蒋行露"]:
		var detail=Rect2(90,12,774,918) if who=="蒋行牧" else Rect2(896,12,774,918)
		image_part("jiangward25",detail,Rect2(x-h*.422,y-h,h*.844,h),Color.WHITE,false)
		return
	if who=="s":
		draw_tex("refract",x-209,y-h*.71,418,418)
		return
	var plates=pose_list(who)
	var art
	var clip
	var idx2=0
	if not plates.is_empty():
		var d=plates[variant%plates.size()]
		art=d[0]
		idx2=d[1]
		var breaks={"b":[0,619,1279,1902],"j":[0,633,1267,1902],"x":[0,633,1251,1902],"bsleep":[0,627,1265,1902],"bhome":[0,625,1261,1902],"xhome":[0,628,1263,1902]}[art]
		if art in ["x","xhome"]:
			art="red23"
			breaks=[0,620,1267,1902]
		if art=="bsleep":
			art="day23"
			breaks=[0,623,1277,1902]
		clip=Rect2(breaks[idx2]+1,0,breaks[idx2+1]-breaks[idx2]-2,g.tex(art).get_height()-3)
	else:
		var info=g.stage.portrait_info(who,"calm" if variant==0 else "shock",true)
		if info.is_empty(): return
		art=info[0]
		clip=info[1]
		idx2=g.stage.acting.cell_index(art,clip,g.tex(art))
	var w=h*clip.size.x/clip.size.y
	var dx=12.*pow(maxf(.0,1.-flip_age/.26),2.) if g.cfg.motion else 0.
	var area=Rect2(x-w*.5+dx,y-h,w,h)
	var flip=art=="b" and idx2==1
	image_part(art,clip,area,Color.WHITE,flip)
	if not g.cfg.motion and art!="red23":return
	if not g.stage.acting.regions.has(art) or not g.has_tex(art+"speech"): return
	var cels=g.stage.acting.regions[art][idx2]
	var speaking=g.vocals.preview!="" and g.vocals.sample.playing and g.vocals.index[g.vocals.preview].actor==who
	var lips=g.stage.acting.use_lips(art,idx2,g.cfg.motion and speaking and g.vocals.active_mouth(g.vocals.preview,g.vocals.sample))
	var blink=g.cfg.motion and not g.stage.acting.held_eyes(art,idx2) and g.stage.acting.blink_at(who)
	for n in cels.size():
		if not (lips if n==cels.size()-1 else blink):continue
		var a=cels[n]
		if a.size()<4: continue
		var box=Rect2(a[0],a[1],a[2],a[3])
		var adjustment=g.stage.acting.registration(art,idx2)
		var offset=box.position-clip.position+adjustment
		if flip: offset.x=clip.end.x-box.end.x-adjustment.x
		var factor=area.size/clip.size
		g.stage.acting.composite(g.tex(art+"speech"),box,Rect2(area.position+offset*factor,box.size*factor),Color.WHITE,flip)
func portrait():
	var who=record.who
	var r=db.db.cast[who]
	var poses=pose_count(who)
	if poses==0:
		gradient(441,142,1080,631,fade(BACK,.63),fade(BACK,.95),true)
		center(r.name.left(1),503,555,330,186,fade(PALE,.75),"title")
		ln(525,592,873,592,GOLD)
	else:
		bust(who,711,864,696,gesture)
		gradient(409,644,654,248,fade(ALBUM_BG,0.),fade(ALBUM_BG,.97))
	darkwing(1024)
	txt("人 物 簿    /    "+str(idx+1).pad_zeros(2),1052,188,17,MINT,"bold")
	fit(r.name,1045,269,453,55,PAPER,"heading")
	fit(r.role,1051,315,467,22,SUN)
	ln(1050,347,1504,347,fade(MINT,.43))
	para(r.bio,1052,397,449,21,33,PALE)
	tabs(1051,532,["随身细节","习惯动作"])
	para(r.wear if section==0 else r.gesture,1051,618,463,20,31,PALE)
	if poses>1:
		pill("mi_pose","换一面    "+str(gesture+1)+" / "+str(poses),555,729,277,51)
	if data[4].any(func(v):return v.got and v.who==who):
		pill("mi_who","收听语音",1052,729,182,51)
	if who in ["b","j"] and "watch" in db.memo.bonus:
		pill("mi_watch","袖口留半寸    ›",1254,729,244,51,true)
func tabs(x,y,choices):
	for i in choices.size():
		ribbon("mi_section:"+str(i),choices[i],x+i*172,y,157,section==i)
func image_for(area,n):
	var p=area.position
	var size=area.size
	var id=PROPS[n]
	var frac=area.size.x/1000.
	if n==9:
		draw_tex(id,p.x,p.y,size.x,size.y)
		place(p,.0,frac)
		edge(118,176,521,309,21,Color("21538b"),LENS)
		edge(130,190,498,279,17,Color("9ec3c7"),SEA)
		shim(137,198,481,258,SNOW)
		txt("保管   /   家属留存",163,255,25,NIB,"heading")
		ln(163,277,589,277,TINT,1.7)
		txt("两 日",163,330,23,INK2,"bold")
		ln(270,331,540,327,INK2,3.4)
		ln(540,327,528,336,INK2,3.4)
		edge(125,357,513,118,22,Color("295a95"),LIT)
		light_strip(136,362,488,101)
		for i in 24:rect(151.+i*19.,364.,7.,12.,LIT)
		var thread=PackedVector2Array()
		for i in 47:
			var u=i/46.
			thread.append(Vector2(599.+145.*u+34.*sin(u*TAU),226.-68.*sin(u*3.82)))
		path(thread,VERMILION,9.)
		path(thread,Color("ff9181"),3.1)
		disc(596,226,12.,VERMILION)
		circle(596,226,11,GOLD,3.)
		restore()
	elif n==11:
		photo(id,area,Color("a8c5cb"),1.28,Vector2(.0,.51))
		var size2=area.size
		image_part("swallows",Rect2(733,77,701,555),Rect2(p+size2*Vector2(.144,.054),size2*Vector2(.636,.897)))
		place(p,.0,frac)
		edge(276,222,355,108,15,Color("abd8c9"),SEA)
		txt("小份",297,285,24,SEA,"bold")
		edge(386,210,296,108,15,Color("eab880"),UMBER)
		center("柳塘巷    /    旧条",386,272,296,23,VERMILION,"heading")
		restore()
	elif n==1:
		draw_tex(id,p.x,p.y,size.x,size.y)
		if g.cfg.motion and target in [0,1] and not question and age-last_touch<2.45:
			var point=p+size*Vector2(.40 if target==0 else .429,.368 if target==0 else .673)
			var u=clampf((age-last_touch)*(.41 if target==0 else 1.24),0.,1.)
			g.bench.air.fin.warmth([point,u,target,size.x/1420.])
	elif n==4:
		image_part(id,Rect2(237,69,854,480),area)
	elif n==7:
		photo("pulse23",area)
	elif n==6:
		var left=Rect2(p.x,p.y,size.x*.63,size.y)
		var right_box=Rect2(left.end.x,p.y,size.x*.37,size.y)
		draw_tex("twocalendars",p.x,p.y,left.size.x,left.size.y)
		for j in 2:
			var x=p.x+left.size.x*(.298+j*.408)
			var width=left.size.x*.34
			center(["船 时","港 历"][j],x-width*.5,p.y+size.y*.395,width,roundi(26.*frac),TINT,"heading")
			ln(x-width*.38,p.y+size.y*.442,x+width*.38,p.y+size.y*.442,EDGE,1.3)
			center(["第九年","11831"][j],x-width*.5,p.y+size.y*.573,width,roundi(33.*frac),NIB,"serif")
		image_part("watchcg",Rect2(460,0,637,941),right_box)
		var scale=right_box.size/Vector2(637,941)
		var hub=right_box.position+Vector2(331,391)*scale
		g.draw_set_transform(hub,0.,scale)
		if not g.stage.chronometer: g.stage.chronometer=preload("res://world/chronometer.gd").new(g)
		g.stage.chronometer.train(g.stage.chronometer.CLOCK+clock())
		restore()
	else:
		draw_tex(id,p.x,p.y,size.x,size.y)
	if n==0:
		g.bench.low_cloud.lamps(p,size,1.,PackedVector2Array(),age)
	if n==2:
		var q=p+size*Vector2(.06,.643)
		place(q,.0,frac)
		edge(0,0,281,111,14,fade(ALBUM_BG,.89),MINT)
		txt("本机收件     04:40",26,43,24,LIT,"bold")
		txt("未署名    /    自动上传关",26,82,18,PALE)
		restore()
	elif n==5:
		g.bench.draw_tag(area)
	elif n==8:
		center("B - 114",p.x+size.x*.28,p.y+size.y*.432,size.x*.51,roundi(29.*frac),MINT,"mono")
func plot_number():
	if not record.has("page") or not record.page.has("test"): return -1
	return int(record.id.get_slice("_",1))
func section_art(area):
	var n=plot_number()
	if n>=0: image_for(area,n)
	elif record.page.has("close25"):
		var d=record.page.close25
		var aim=Vector2(d[2],d[3])
		var amount=smoothstep(.0,.26,age-last_touch) if g.cfg.motion else 1.
		var q=amount if use_lens else 0.
		exhibit25(d[0],d[1],area,1.+.76*q,Vector2(.5,.5).lerp(aim,q))
	else:
		var b=g.files.books.get(record.page.chapter,{}) if record.has("page") else {}
		var picture=b.get("bg","memorywharf")
		if not g.has_tex(picture): picture="memorywharf"
		photo(picture,area)
func detail_markers(area):
	var n=plot_number()
	if n<0:return
	var tested=db.memo.study.get(record.id,[])
	for k in 2:
		var where=area.position+SPOTS[n][k]*area.size
		var glow=hit("mi_detail:"+str(k),where.x-32,where.y-28,64,56)
		var tone=MINT if k in tested else GOLD
		optic_mark(where,16.,tone,k in tested)
		if glow or target==k: circle(where.x,where.y,23,tone,1.6)
		if glow:
			var x=clampf(where.x-93,area.position.x,area.end.x-186)
			var y=where.y-77. if where.y>area.position.y+86. else where.y+33.
			edge(x,y,186,40,6,fade(BACK,.84))
			center(record.page.test.points[k].label,x,y+27,186,18,tone,"bold")
func life():
	var row=record.page
	var n=plot_number()
	var area=Rect2(450,149,684,384) if not zoom else Rect2(58,117,1102,620)
	if n==6: area=Rect2(450,169,686,355) if not zoom else Rect2(58,139,1103,572)
	if zoom or question:
		rect(0,0,W,H,fade(ALBUM_BG,.89))
		txt(row.title,62,78,36,PAPER,"heading")
		pill("mi_end","回到见闻    ESC",1328,37,200)
	if not zoom:
		gradient(420,116,1180,680,fade(BACK,.8),fade(BACK,.95),true)
	section_art(area)
	corner(area.position.x-1,area.position.y-1,area.size.x+2,area.size.y+2,SUN,18,1.66)
	if not zoom: hit("mi_lens",area.position.x,area.position.y,area.size.x,area.size.y)
	if n>=0 and not question: detail_markers(area)
	var notes=db.memo.study.get(record.id,[])
	var panelx=1174. if not zoom else 1194.
	if not zoom:
		txt("卷 %02d   /   "%row.vol+row.topic,panelx,213,20,MINT,"bold")
		fit(row.title,panelx-3,284,356,38,SNOW,"heading")
		para(row.short,panelx,346,342,21,35,PALE)
		if n>=0:
			var code="核过了" if record.id in db.memo.tests else "未回答"
			txt("观察   %d / 2     ·     "%notes.size()+code,panelx,448,19,SUN)
		pill("mi_zoom","近看  ›",panelx,481,229,50)
		ln(457,566,1512,566,fade(HAIRLINE,.4))
		if target==-1: para(row.body,458,614,1037,22,34,PALE)
	else:
		txt("物件细节",panelx,189,23,MINT,"bold")
		if target==-1: para(row.body,panelx,246,331,21,34,PALE)
		if row.has("close25"):
			var d=row.close25
			var p=area.position+area.size*Vector2(d[2],d[3])
			var hot=hit("mi_focus25:pic",area.position.x,area.position.y,area.size.x,area.size.y)
			if not use_lens:
				circle(p.x,p.y,26,fade(DEEP,.57),4.2)
				optic_mark(p,24 if hot else 17,GOLD,false)
			else:
				ln(panelx,584,panelx+309,584,HAIRLINE,1.4)
				para(row.detail,panelx,635,324,21,33,GOLD)
			pill("mi_focus25","看全图    E" if use_lens else "察看标记处    E",58,788,271,59,use_lens)
			txt("点画面或按 E 切换远近      W / S 翻阅",367,828,20,PALE)
	if n>=0:
		if target>=0:
			var x=panelx if zoom else 460.
			var y=247. if zoom else 622.
			txt(row.test.points[target].label,x,y,26,SUN,"heading")
			para(row.test.points[target].note,x,y+51,328 if zoom else 1007,22,35,PALE)
			if zoom: pill("mi_review","重读说明",x,y+322.,181,46)
		var x=75 if zoom else 451
		for k in 2:
			ribbon("mi_label:"+str(k),("✓  " if k in notes else "◇  ")+row.test.points[k].label,x+k*253,802 if zoom else 733,224,k==target)
		if n==7: fit("私人扫描   /   仅限本舱",718 if zoom else 1068,801 if zoom else 748,280,16,MINT)
		if not zoom and target!=-1: ribbon("mi_review","重读",974,733,96)
		pill("mi_quiz","观察小问    ›" if notes.size()==2 else "观察两处后提问",1266,802 if zoom else 730,241,54,true,notes.size()==2)
		if not zoom: fit("点选图里两处细节，或沿下缘逐项翻看。",626,849,636,18,DIM)
	if question: quiz()
func quiz():
	g.hots.clear()
	rect(0,0,W,H,fade(ALBUM_BG,.79))
	var t=record.page.test
	shim(295,187,990,525,PULP)
	txt("见 闻 札 记    /    "+record.title,374,269,21,SEA,"bold")
	para(t.ask,374,343,822,29,40,NIB,"heading")
	for n in 2:
		var y=419+n*67
		var hot=hit("mi_answer:"+str(n),371,y-19,846,56)
		var col=VERMILION if n==answer and answer!=t.good else SEA if hot or answer==n else INK2
		if hot: gradient(364,y-19,730,49,fade(SEA,.088),fade(PULP,.0),true)
		circle(396,y+8.,13,col,1.6)
		if answer==n: disc(396,y+8.,7,col)
		txt(t.options[n],432,y+16,24,col,"bold")
	ln(370,543,1208,543,EMBOSS)
	if answer!=-1:
		var ok=answer==t.good
		para(("记下了。  " if ok else "再看一眼。  ")+t.reason,373,584,839,21,31,SEA if ok else VERMILION)
	else:txt("这里的记录不影响案件和结局。",375,592,19,INK2)
	pill("mi_review","返回细节",979,630,220,52,true)
func relic(area):
	var r=record.page
	if r.get("id","")=="A3egg":
		var panel=g.tex("quiet23")
		var src=Vector2(floorf(panel.get_width()/2.),floorf(panel.get_height()/2.))
		var view=Vector2(area.size.x,minf(area.size.y,area.size.x*.5625))
		image_part("quiet23",Rect2(Vector2(src.x+4.,4.),src-Vector2(8.,8.)),Rect2(area.get_center()-view*.5,view))
		return
	var shift=sin(clock()*1.63)*3.6
	var p=area.get_center()+Vector2(0,shift)
	var size=area.size
	g.environs.lane.shadow(p+Vector2(0,size.y*.473),size.x*.25)
	g.environs.lane.part(r.asset,r.sprite,p,size.x,size.y,Color.WHITE,-.048+.026*sin(clock()))
func proof(area):
	var r=record.page
	if r.id=="writes" and r.get("chapter","")=="001":
		g.bench.counters.view.icon(area)
		return
	if r.id=="twins":
		g.bench.bow.display.icon(area)
		return
	if r.id=="oldpen" and r.name=="夹芯笔摹片":
		g.bench.pockets.nib.album(area)
		return
	var name=db.CLUE_ART.get(r.id,"")
	if r.id.begins_with("room"):
		var part=r.id.trim_prefix("room").split("_")
		g.environs.lane.part("echoitem"+part[0],int(part[1]),area.get_center(),area.size.x,area.size.y)
		return
	if name=="unfold":
		var factor=minf(area.size.x/924.,area.size.y/555.)
		var size=g.bench.specimens.SLIP*factor
		var origin=area.get_center()-size*.5
		preload("res://world/clinic_stock.gd").sheet(self,Rect2(origin,size))
		place(origin+size*.5,-.04,factor)
		txt("乔氏齿科",-358,-139,39,TINT,"heading")
		txt("11842.01.09",139,-140,30,TINT,"mono")
		ln(-361,-89,368,-89,EDGE,1.6)
		txt("左上第二磨牙",-361,-22,30,INK2,"bold")
		txt("银汞合金充填    /    现金",-360,48,28,NIB,"serif")
		seal_brand(250,100,68,"收讫",VERMILION)
		restore()
	elif name in ["bag","coldnumber","twocalendars","rainsound22","dovetail22"]:
		image_for(area,{"bag":5,"coldnumber":8,"twocalendars":6,"rainsound22":0,"dovetail22":1}[name])
	elif name=="sealspool":
		var size=minf(area.size.x,area.size.y)
		draw_tex(name,area.get_center().x-size*.5,area.get_center().y-size*.5,size,size)
	elif name!="" and g.has_tex(name):
		photo(name,area)
		g.stage.acting.wrist_photo(name,area)
	else:
		var size=area.size
		var x=area.position.x
		var y=area.position.y
		shim(x+3,y+6,size.x,size.y,DENTIN)
		shim(x,y,size.x,size.y,PULP)
		var factor=size.x/632.
		place(area.position,0,factor)
		txt("收 录 副 本    /    "+r.chapter,49,63,19,SEA,"bold")
		fit(r.name,47,144,536,34,NIB,"heading")
		ln(48,175,580,175,EDGE,1.2)
		fit(r.source,48,224,524,22,INK2)
		fit(r.date,50,292,337,20,INK2,"mono")
		seal_brand(518,268,48,"留存",VERMILION)
		restore()
const DENTIN=Color("bba99b")
func item():
	var r=record.page
	if zoom:
		rect(0,0,W,H,fade(BACK,.94))
		var area=Rect2(167,128,1266,712)
		if category==2: relic(area)
		else: proof(area)
		fit(record.title,121,78,1040,38,PAPER,"heading")
		pill("mi_end","返回    ESC",1356,35,164)
		return
	var place=Rect2(433,286,620,349)
	gradient(420,170,679,566,fade(BACK,.4),fade(BACK,.15),true)
	if category==2:
		relic(place)
	else: proof(place)
	hit("mi_lens",place.position.x,place.position.y,place.size.x,place.size.y)
	darkwing(1102)
	var x=1104.
	fit(r.area if category==2 else "卷内留影   /   "+r.chapter+"   ·   "+r.kind,x,212,385,20,MINT,"bold")
	fit(r.title if category==2 else r.name,x-3.,284,399,35,PAPER,"heading")
	ln(x,315,x+393,315,fade(MINT,.48))
	if category==2:
		para(r.desc,x,371,391,21,34,PALE)
		para(r.detail,x,596,399,19,30,SUN)
	else:
		fit(r.source,x,361,413,19,SUN)
		para(r.note,x,417,393,20,33,PALE)
		fit(r.loc,x,675,394,18,MINT)
		fit(r.date,x,711,394,19,DIM)
		if r.certainty!="": fit(r.certainty,x,752,401,17,PALE)
	pill("mi_zoom","检查留影    ›",594,713,262,53)
	fit("本机收藏跨档保留。调查时的证物与线索，以当前存档为准。",620,849,716,18,PALE)
func hearing():
	var k=record.id
	var voiced=record.who
	if pose_count(voiced)>0: bust(voiced,691,870,673,0)
	else: draw_tex("refract",465,266,421,421)
	gradient(406,646,623,219,fade(BACK,.0),fade(BACK,.88))
	darkwing(991)
	var selected=g.vocals.preview==k and g.vocals.sample.playing
	var row=g.vocals.index[k]
	var p=clampf(g.vocals.sample.get_playback_position()/row.length,.0,1.) if selected else 0.
	txt("声音收藏     /     中文合成试音",1017,210,19,MINT,"bold")
	fit(g.flow.names.get(voiced,voiced),1013,289,465,43,PAPER,"heading")
	para(record.page.text,1018,368,460,23,37,PALE)
	var count=88
	for j in count:
		var z=float(j)/count
		var current=row.lips[mini(floori(z*row.lips.length()),row.lips.length()-1)]
		var v=1.5+float("0123456789abcdef".find(current))*2.18
		rect(1019+j*5.36,583-v,2.92,2.*v,MINT if z<p else fade(HAIRLINE,.68))
	txt("%04.1f  /  %04.1f s"%[p*row.length,row.length],1019,653,18,SUN,"mono")
	pill("mi_play","停止试听" if selected else "播放这一句",1016,699,231,56,true)
	pill("mi_reset" if by_actor!="" else "mi_who","所有人物" if by_actor!="" else "只听此人",1268,699,210,56)
	fit("仅展示已收录的试音条目。选中后可重复播放。",612,849,636,18,PALE)
func prize():
	darkwing(1004)
	var p=Vector2(698,467)
	draw_tex("sealspool",p.x-240,p.y-240,480,480)
	var o=data[5].find(record)
	var r=140.
	for s in range(5+o%8):
		var a=TAU*s/(5.+o%8)+.043*clock()
		var y=p+Vector2.from_angle(a)*r
		var tangent=Vector2.from_angle(a+PI*.5)
		poly([y-Vector2.from_angle(a)*16.,y+11.*tangent,y+Vector2.from_angle(a)*47.,y-11.*tangent],MINT if o%2 else SUN)
	disc(p.x,p.y,97.,PULP)
	seal_brand(p.x,p.y,88.,"",VERMILION)
	place(p,-.1)
	center(record.title.left(1),-64,27,128,81,VERMILION,"title")
	restore()
	txt("纪念印     /     %02d"%(o+1),1054,298,22,MINT,"bold")
	fit(record.title,1050,386,436,46,SNOW,"heading")
	para(record.desc,1053,478,435,24,42,PALE)
	fit("本机成就     ·     %02d / %02d"%[got[5],data[5].size()],1055,673,439,18,SUN)
func draw():
	if practice.running:practice.draw();return
	if watch.running:
		watch.draw()
		return
	background()
	if not zoom and not question: navigation()
	if not record.get("got",false):
		missing()
		return
	match category:
		0: portrait()
		1: life()
		2,3: item()
		4: hearing()
		5: prize()
