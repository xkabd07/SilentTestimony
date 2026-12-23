extends "res://ui/ink.gd"
# Front of house and the shared notebook. Modal panels own their hot regions.
var panel=""
var stack=[]
var guide_origin=""
var age=0.
var page=0
var book_page=0
var group=0
var select=""
var mark=""
var action=""
var notebook=""
var note_id=""
var site_review
const LEAF=preload("res://world/measurement_leaf.gd")
var note_leaf
var content=[]
var tabs=[]
var print_reader
const ColdAlbum=preload("res://world/cold_album.gd")
var cold_album
const Enamel=preload("res://world/enamel_file.gd")
var tooth_file
var enter_x=0.
var menu_over=""
var menu_lit={}
var ending_age=0.
var read_hint=""
var drag=false
var prompt_text=""
var hint_wide=false
var link_from=""
var album_id=""
var selected_achievement=""
var seen_mode=""
var rec_idx=0
var filter="all"
const TITLE_LIST=[["continue_last","继续调查","CONTINUE"],["new","开始游戏","NEW CASE"],["load","读取档案","LOAD"],["chapter","章节回放","CHAPTERS"],["collection","档案馆","ARCHIVE"],["settings","系统设置","SETTINGS"],["quit","退出","QUIT"]]
const PAUSE=[["resume","回到现场","ESC"],["notes","证物手册","B"],["museum","随身图鉴","I"],["log","完整回顾","L"],["tree","决策树","T"],["mailbox","留港信箱","M"],["help","教学与注释","F1"],["save","保存进度","S"],["load","读取档案","F9"],["settings","系统设置",""],["title","返回标题",""]]
const ARCHIVE=[["museum","随身图鉴","I"],["chapter","章节回放"],["album","场面集"],["ach","成就"],["ends","结局簿"],["mailbox","留港信箱"],["revisit","旧案重读"],["help","教学与注释"],["about","制作信息"]]
const MODES={"annex":"隐室观察","postal":"信件复核","path":"路径复原","trace":"比对波形","overlap":"透页","grid":"格位","talk":"对话","slate":"卷首","bench":"现场检验","field":"自由调查","cross":"证词质询","choice":"选择","device":"专案复核","link":"连线推导","route":"委托","sort":"归类","order":"还原","match":"对照","finish":"章末","dial":"校时","argue":"反证"}
const SETTINGS=[
	["volume","总音量",0.,1.,.05],["music","音乐",0.,1.,.05],["fx","动作与界面",0.,1.,.05],["amb","环境声",0.,1.,.05],["dialogue","人声",0.,1.,.05],
	["speed","文字速度",8,80,4],["delay","自动间隔",.6,6.,.2],
	["size","对话字号",["标准","大","特大"]],["instant","整句出现",["关","开"]],["skip_read","快进范围",["所有对话","仅已读"]],["motion","环境与转场动画",["减弱","正常"]],["contrast","高对比字幕",["关","开"]],["help","调查引导",["最简","常规"]],["fullscreen","全屏模式",["窗口","全屏"]],["voiced","智核播报",["关","开"]]]
const LABELS={"museum":"随身图鉴","fates":"后来","afters":"散场以后","optical":"物证原照","mailbox":"留港信箱","save":"保存进度","load":"读取档案","log":"完整回顾","notes":"证物手册","tree":"决策树","help":"调查入门","dictionary":"名词注释","training":"双人实习","album":"场面集","ends":"结局簿","chapter":"章节回放","revisit":"旧案重读","ach":"成就","settings":"系统设置","collection":"档案馆","about":"制作信息","hint":"逐级提示"}
const CREDITS=[
	["原作","《静默证词》   /   望津 · 因果邦联"],
	["剧本","本地原著与提纲改编    ·    Sol 叙事脚本"],
	["画面","原创日式赛璐璐美术    ·    生成图像辅助与程序动画"],
	["音响","程序作曲、拟音与智核播报"],
	["字体","Noto Serif SC   /   Noto Sans SC   /   IBM Plex Mono   /   Barlow Condensed"],
	["运行环境","Godot Engine   /   Windows x86-64   /   离线运行"],
	["软件与素材许可","请参见游戏随附的 Notices 目录。"]]

func clear():
	guide_origin=""
	g.vocals.stop_preview()
	if panel=="museum": g.museum.watch.close();g.museum.practice.close()
	stack=[]
	panel=""
	age=0.
	mark=""
	action=""
	album_id=""
	link_from=""
	rec_idx=0

func process(dt):
	age+=dt
	if panel=="fieldlab":g.guide.lab.step(dt)
	if panel=="museum": g.museum.step(dt)
	if panel=="afters": g.afters.step(dt)
	if panel=="fates": g.rehearsals.fates.step(dt)
	if g.screen=="title":
		for a in TITLE_LIST:
			var id=a[0]
			var target=1. if over(id) and panel=="" else 0.
			menu_lit[id]=lerpf(menu_lit.get(id,0.),target,1.-exp(-28.*dt)) if g.cfg.motion and not g.keyboard else target
	elif g.s.mode=="finish": ending_age+=dt
	else: ending_age=0.

func title_screen():
	var t=g.title_time
	g.bay.title(t)
	if g.bay.active:return
	emblem(100,102,19,MINT)
	txt("W A N G J I N      /      1 1 8 4 2",136,108,15,LIT,"mono")
	ln(417,101,500,101,fade(MINT,.45))
	draw_logo(72,249)
	var saved=g.files.heads.has(0)
	var first=0 if saved else 1
	var y0=384 if saved else 405
	for k in range(first,TITLE_LIST.size()):
		var a=TITLE_LIST[k]
		var id=a[0]
		var y=y0+(k-first)*57
		var reveal=1. if not g.cfg.motion or over(id) else .6+.4*smoothstep(0.,.16,t-.012*(k-first))
		var lit=menu_lit.get(id,0.)
		var x=92.+(lit*9. if g.cfg.motion and not g.keyboard else 0.)
		var col=MINT if lit>.2 or k==first else PAPER
		var hover=hit(id,78,y-37,362,53,panel=="")
		if lit>0.:
			gradient(x-28,y-38,375,53,fade(MINT,.19*lit),fade(MINT,0),true)
			ln(x-22,y+16,x+152,y+16,fade(MINT,lit*.64))
		if k==first or lit>.3:
			dia(x+4,y-9,6,fade(col,reveal),lit>.3)
		else: ln(x,y-9,x+9,y-9,fade(DIM,.53*reveal))
		txt(a[1],x+29,y,26,fade(col,reveal),"heading")
		txt(a[2],x+168,y-2,14,fade(PALE,reveal*(.73+.27*lit)),"mono")
		if hover: arrow(x+317,y-9,MINT)
	g.draw_set_transform(Vector2.ZERO)
	if saved:
		var head=g.files.heads[0]
		fit("CH. "+head.chapter+"     "+g.files.books[head.chapter].title,94,337,466,17,PALE)
	pill("help","调查入门    F1",85,801,180,46,false,true,18)
	tab("bay","H","观港",278,803,112)
	tag("about","制作信息",403,804,99,40,false,16)
	right(("第一章体验版      /      " if g.demo else "S I L E N T    T E S T I M O N Y       /       ")+g.files.revision,956,852,574,14,fade(PAPER,.8),"mono")

func draw_logo(x,y,scale=1.):
	var letters=["静","默","证","词"]
	for i in range(4):
		var xx=x+i*109
		var yy=y+(-5. if i==0 else 0. if i<=2 else 4.)
		txt(letters[i],xx+2,yy+4,110,fade(DEEP,.73),"title")
		txt(letters[i],xx,yy,110,PAPER,"title")
	ln(x+8,y+19,x+423,y-133,fade(MINT,.55),1.35)
	disc(x+222,y-60,4,LIT)
	ln(x+12,y+45,x+67,y+45,MINT,1.3)
	ln(x+370,y+45,x+429,y+45,MINT,1.3)
	center("S I L E N T    T E S T I M O N Y",x+57,y+51,319,15,LIT,"mono")
	dia(x+437,y+45,4,MINT)

func title_click(id):
	match id:
		"bay": g.bay.enter()
		"continue_last": g.files.resume(0)
		"new":
			if g.files.heads.has(0): confirm("restart:001")
			else: g.start_game()
		"quit": confirm("quit")
		_: open(id)

func open(id,push=true):
	g.stage.supper.cancelled()
	g.stage.supper.door.cancel()
	g.bench.bow.cancel()
	g.bench.press_case.cancel()
	g.bench.counters.cancel()
	g.bench.brief.cancel()
	if id==panel: return
	if g.s.get("mode","")=="street": g.street.craft.reset()
	if g.s.get("mode","")=="annex": g.environs.desk.reset()
	if g.s.get("mode","")=="rehearse": g.rehearsals.table.cancel_drag()
	if panel=="":
		guide_origin=g.focus_id if g.keyboard and id in ["hint","help","dictionary"] else ""
	if panel!="" and push: stack.append([panel,page,group,select,notebook,note_id,mark,filter,rec_idx,g.focus_id if g.keyboard and id=="fieldlab" else ""])
	panel=id
	page=0
	group=0
	age=0.
	mark=""
	select=""
	filter="all"
	album_id=""
	link_from=""
	notebook=g.s.get("chapter","")
	note_id=""
	g.reset_focus()
	if panel=="chapter" and not g.files.profile.unlocked.is_empty():
		var latest=g.files.profile.unlocked.back()
		if g.files.books.has(latest): group=int(g.files.books[latest].vol)-1
	if panel in ["notes","log","tree"]:
		if g.s.is_empty(): back(); return
		if panel=="notes" and g.s.ev.size()>0:
			note_id=g.s.ev.keys().back()
			page=floori((g.s.ev.size()-1)/8.)
		if panel=="tree":
			rec_idx=maxi(0,g.s.director.record.size()-1)
			g.branches.begin()
	if panel=="museum": g.museum.begin()
	if panel=="mailbox": g.letters.open_library()
	if panel=="afters": g.afters.reset(g.screen=="title")
	if panel=="fates": g.rehearsals.fates.reset(g.screen=="title" or g.s.get("chapter","")!="100" or g.s.get("mode","")!="finish")
	if panel=="training": g.guide.switch_lesson(0)
	if panel=="dictionary":
		g.guide.term_idx=g.guide.nearby_term()
		page=floori(g.guide.term_idx/10.)
	g.sound.fx("paper",.38 if id=="confirm" else .60)

func back():
	if panel=="fieldlab":g.guide.lab.cancel()
	if panel=="museum" and g.museum.back(): return
	if panel=="fates" and g.rehearsals.fates.playing:
		g.rehearsals.fates.close(g.rehearsals.fates.show_answer)
		return
	if panel=="afters" and g.afters.playing:
		g.afters.close(g.afters.show_answer)
		return
	if panel=="picture":
		album_id=""
	if panel=="notes" and link_from!="":
		link_from=""
		return
	var return_to=""
	if stack.is_empty():
		panel=""
		return_to=guide_origin
		guide_origin=""
	else:
		var item=stack.pop_back()
		panel=item[0]
		page=item[1]
		group=item[2]
		select=item[3]
		notebook=item[4]
		note_id=item[5]
		mark=item[6]
		filter=item[7]
		rec_idx=item[8]
		if item.size()>9:return_to=item[9]
	age=0.
	g.reset_focus()
	if return_to!="":
		g.focus_id=return_to
		g.keyboard=true
	g.sound.fx("return",.6)

func confirm(what):
	open("confirm")
	action=what
	match what.get_slice(":",0):
		"quit": prompt_text="退出游戏？当前进度将写入自动档。"
		"title": prompt_text="返回标题画面？当前进度将写入自动档。"
		"restart": prompt_text="从这章重新开始会更新自动档，手动存档保留。单章回放不继承其他章节的选择。"
		"save": prompt_text="覆盖这一格已有的进度？"
		"load": prompt_text="读取这份档案会替换当前进度。已有手动存档不会被覆盖。"
		"branchpin": prompt_text="回到这项决定之前？将替换自动档并保留一份改选前的进度。再次改选会更新这份进度，手动档不变。"
		"original": prompt_text="返回最近一次改选之前？本次改选的自动档将更新，手动档保留。"
		"reset": prompt_text="将显示、声音和操作偏好恢复为初始设置？"

func accept():
	if panel=="confirm":
		var what=action
		back()
		var sub=what.get_slice(":",1)
		match what.get_slice(":",0):
			"quit":
				g.flush(true)
				g.shutdown()
			"title": g.enter_title()
			"restart": g.start_game(sub)
			"branchpin": g.branches.play_from(int(sub))
			"original": g.branches.restore()
			"save": save_slot(int(sub))
			"load": g.files.resume(int(sub))
			"reset":
				for key in g.files.SETTINGS: g.cfg[key]=g.files.SETTINGS[key]
				g.set_fullscreen(false)
				g.sound.update_settings()
				g.files.dirty=true
	elif panel in ["pause","hint","picture","tutorial"]: back()
	else: g.move_focus(1)

func save_slot(idx):
	if g.files.put(idx):
		g.sound.fx("stamp",.72)
		g.files.flush()
		g.notify("进度已写入    /    %02d"%idx)
		mark="slot:"+str(idx)

func draw():
	var mode=panel
	if mode=="fieldlab":g.guide.lab.draw();return
	if mode=="optical":print_reader.draw();return
	if mode=="cold_album":cold_album.draw();return
	if mode=="bow_copy":g.bench.bow.show_copy();return
	if mode=="press_copy":g.bench.press_case.read_copy();return
	if mode=="wake_copy":g.bench.counters.review();return
	if mode=="enamel_copy":tooth_file.draw();return
	if mode=="wing_copy":g.bench.brief.wing.view.receipt(g.bench.brief,g.bench.brief.wing,g.bench.brief.wing.archived);return
	if mode=="calibration":note_leaf.draw();return
	if mode=="trace_photo":site_review.revisit();return
	if mode=="jobcopy":g.slip.local_jobs.copies.draw();return
	if panel=="museum": g.museum.draw(); return
	if mode=="fates" and g.rehearsals.fates.playing:
		g.rehearsals.fates.scene()
		return
	if mode=="afters" and g.afters.playing:
		g.afters.scene()
		return
	if mode=="picture":
		rect(0,0,W,H,DEEP)
		if album_id=="baydawn20":g.bay.gallery(age)
		elif album_id in ["quaykey25","namecuff25","rememberlight25","dutykey25","stillroom25"]:g.stage.directing.gallery(album_id,age)
		elif album_id=="foursleeves25":g.stage.shore().farewell().album(age)
		elif album_id in g.stage.supper.ILLUSTRATIONS:g.stage.supper.paint(album_id,age,true)
		elif g.stage.directing.uses(album_id):g.stage.directing.gallery(album_id,age)
		elif album_id=="rightbrace21":g.handling.surface.clocks.at_wrist(Rect2(0,0,W,H),age,1.,Vector2(.5,.5),true)
		elif album_id=="watchcg": g.stage.watch(Rect2(0,0,W,H),age)
		elif album_id in ["watchlesson","catchsmile"]: g.museum.watch.shot(album_id,age,true)
		else:
			photo(album_id,Rect2(0,0,W,H))
			if album_id=="bag":g.bench.draw_tag(Rect2(0,0,W,H))
			g.stage.acting.in_shot(album_id,1.,Vector2(.5,.5),age,true)
		hit("back",0,0,W,H)
		tab("back","X","返回",1423,35,119)
		return
	rect(0,0,W,H,fade(DEEP,.77 if mode in ["pause","hint","confirm","tutorial"] else .982))
	if mode=="confirm":
		rect(410,299,780,302,DARK)
		ln(410,299,1190,299,MINT,2.5)
		txt("确认    /    CONFIRM",461,355,18,MINT,"bold")
		para(prompt_text,460,415,682,22,34,PAPER,"ui",3)
		pill("back","取消",738,510,168,56)
		pill("accept","确定",926,510,205,56,true)
		return
	if mode in ["pause","collection"]:
		draw_rail()
		return
	if mode in ["hint","tutorial"]:
		g.guide.popover()
		return
	emblem(75,73,24,MINT)
	txt(LABELS.get(mode,"调查"),123,89,37,PAPER,"heading")
	ln(68,125,1533,125,fade(MINT,.47))
	pill("back","返回   ESC",1363,47,161,54,false,true,18)
	if mode in ["load","save"] and g.screen=="play":
		tag("tab:save","存档",985,54,149,44,mode=="save",19)
		tag("tab:load","读档",1146,54,150,44,mode=="load",19)
	elif mode in ["tree","notes","log"]:
		var i=0
		for id in ["notes","log","tree","dictionary"]:
			tag("tab:"+id,LABELS[id],683+i*156,54,149,44,mode==id,18)
			i+=1
	match mode:
		"load","save": draw_slots()
		"settings": draw_settings()
		"chapter": draw_chapters()
		"album","ach","revisit","ends","about": draw_extras()
		"afters": g.afters.draw_index()
		"fates": g.rehearsals.fates.draw_index()
		"notes": draw_notes()
		"log": draw_log()
		"tree": g.branches.draw()
		"mailbox": g.letters.draw_library()
		"help","dictionary","training": g.guide.draw()

func draw_rail():
	var list=PAUSE if panel=="pause" else ARCHIVE
	if g.demo: list=list.filter(func(r): return r[0] not in ["ends","mailbox","revisit"])
	var t=clampf(1.-age*4.1,0,1) if g.cfg.motion else 0.
	var x=985+42*t*t
	gradient(442,0,x-441,H,fade(DEEP,0),fade(DEEP,.91),true)
	rect(x,0,W-x,H,fade(DEEP,.98))
	ln(x,66,x,837,fade(MINT,.3))
	emblem(x+92,121,25,MINT)
	txt("暂停调查" if panel=="pause" else "档案馆",x+140,136,37,PAPER,"heading")
	if panel=="pause":
		var ch=g.s.chapter
		txt("CHAPTER    "+ch.to_upper(),94,649,19,MINT,"mono")
		fit(g.files.books[ch].title,89,727,744,49,PAPER,"title")
		txt(g.s.loc+"      /      "+g.files.time_string(g.s.play),94,785,20,PALE)
	for i in range(list.size()):
		var a=list[i]
		var y=193+i*(54. if panel=="pause" else 57.)
		var active=hit(a[0],x+64,y,455,52)
		if active:
			rect(x+64,y,455,52,fade(MINT,.12))
			arrow(x+98,y+28,MINT)
		else: dia(x+98,y+28,4,LINE)
		txt(a[1],x+140,y+37,23,LIT if active else PAPER,"bold")
		if a.size()>2 and a[2]!="": right(a[2],x+349,y+35,141,16,DIM,"mono")
	if panel=="collection": pill("back","返回   ESC",x+205,747,221,53)
	else: txt("已用时    "+g.files.time_string(g.s.play),x+203,842,16,DIM)

func toast():
	if g.text_hidden or g.toasts.is_empty() or panel not in ["","save","load","confirm","settings"]: return
	# Keep the work surface clear. During a puzzle use only the space
	# reserved by the header. A failed submission takes priority.
	if panel!="" or g.s.get("mode","")!="field":
		var item=g.toasts.back()
		for toast_item in g.toasts:
			if toast_item.alert and toast_item.age<1.6: item=toast_item
		var a=minf(1.,item.age/.13)*minf(1.,(2.82-item.age)/.37)
		var c=RED if item.alert else SUN
		var width=464 if panel=="" else 516
		var x=992-width if panel=="" else 396.
		var y=22. if panel=="" else 51.
		if panel=="" and g.s.get("mode","")=="order":
			x=1036.
			y=84.
		rect(x,y,width,47,fade(DEEP,.99*a))
		ln(x,y+46,x+width,y+46,fade(c,.49*a))
		dia(x+16,y+24,5,fade(c,a))
		fit(item.message,x+35,y+31,width-45,18,fade(PAPER,a),"bold")
		return
	var y=109
	for item in g.toasts:
		var a=minf(1.,item.age/.13)*minf(1.,(2.82-item.age)/.37)
		if a<.01: continue
		var x=1521.-clampf(measure(item.message,18)+75,282,717)+(1.-a)*24.
		var width=1520-x
		var c=RED if item.alert else SUN
		rect(x,y,width,47,fade(DEEP,.95*a))
		rect(x,y,3,47,fade(c,a))
		dia(x+27,y+24,5,fade(c,a))
		fit(item.message,x+48,y+31,width-59,18,fade(PAPER,a),"bold")
		y+=54.

func count_pages():
	match panel:
		"save","load": return 2
		"notes": return maxi(1,ceili(archive_notes().size()/8.))
		"log": return maxi(1,ceili(log_lines().size()/7.))
		"tree": return maxi(1,ceili(g.s.decisions.size()/4.))
		"album": return maxi(1,ceili(g.files.profile.cg.size()/6.))
		"dictionary": return maxi(1,ceili(g.guide.terms.size()/10.))
		"revisit": return maxi(1,ceili(g.files.legacy.size()/6.))
		"ach": return maxi(1,ceili(g.files.ACHIEVES.size()/10.))
	return 1

func pager(x=1110,y=799):
	var n=count_pages()
	page=clampi(page,0,n-1)
	pill("prev","‹  上一页",x,y,125,48,false,page>0,18)
	center("%02d    /    %02d"%[page+1,n],x+129,y+30,135,17,DIM,"mono")
	pill("nextpage","下一页  ›",x+269,y,125,48,false,page<n-1,18)

func wheel(delta):
	if panel=="cold_album":cold_album.page(delta);return
	if panel=="enamel_copy":tooth_file.step(delta);return
	if panel=="fieldlab":g.guide.lab.wheel(delta);return
	if panel=="optical":
		print_reader.scale_index=int(delta<0)
		return
	if panel=="museum": g.museum.scroll(delta);return
	if panel=="training":
		g.guide.switch_lesson(clampi(g.guide.lesson+delta,0,g.guide.chapters.size()-1))
		return
	page=clampi(page+delta,0,count_pages()-1)
	if panel=="tree": g.branches.after_page()
	if panel=="dictionary": g.guide.term_idx=page*10
	if panel=="notes" and not archive_notes().is_empty():
		note_id=archive_notes().keys()[page*8]
	g.reset_focus()

func slot_content(index,x,y,w,h):
	var live=g.files.heads.has(index)
	var title="自动" if index==0 else "%02d"%index
	var hot=hit("slot:"+str(index),x,y,w,h,(panel=="save" and index>0) or (panel=="load" and live))
	var col=SUN if hot or mark=="slot:"+str(index) else MINT if live else DIM
	rect(x,y,w,h,fade(DARK,1. if live else .55))
	if hot: frame(x,y,w,h,SUN,1.7)
	rect(x,y,3,h,col if live or hot else LINE)
	if index==0:
		txt(title,x+22,y+51,20,col,"bold")
		if live:
			var a=g.files.heads[index]
			fit("CH. "+a.chapter+"     "+g.files.books[a.chapter].title,x+137,y+51,442,21,PAPER,"bold")
			fit(a.loc,x+588,y+51,388,18,PALE)
			txt(g.files.time_string(a.seconds),x+1006,y+51,18,MINT,"mono")
			right(a.at,x+1136,y+51,276,17,DIM,"mono")
		else: txt("尚无自动存档",x+139,y+50,19,DIM)
		return
	txt(title,x+22,y+43,21,col,"mono")
	if live:
		var a=g.files.heads[index]
		var ch=g.files.books[a.chapter]
		fit("CH. "+a.chapter.to_upper()+"     "+ch.title,x+85,y+44,w-108,21,PAPER,"bold")
		fit(a.loc,x+24,y+94,w-46,20,PALE)
		var desk_mode="席位试投" if a.mode=="dial" and a.get("chapter","")=="048" else MODES.get(a.mode,"调查")
		fit(desk_mode+"    /    证物 %02d"%int(a.count),x+24,y+130,w-49,17,DIM)
		ln(x+25,y+h-67,x+w-26,y+h-67,LINE)
		txt(a.at,x+25,y+h-31,16,DIM,"mono")
		right(g.files.time_string(a.seconds),x+w-177,y+h-31,147,17,MINT,"mono")
	else:
		center("空白档案",x,y+126,w,22,fade(DIM,.67),"serif")
		if hot: center("点击写入",x,y+174,w,17,col)

func draw_slots():
	slot_content(0,86,159,1427,86)
	for k in range(6): slot_content(1+k+page*6,86+(k%3)*483,270+floori(k/3.)*256,460,229)
	pager()
	txt("自动档随调查更新。手动档保留最近一次写入前的备份。",89,829,18,DIM)

func draw_settings():
	ln(788,175,788,745,LINE)
	for i in range(SETTINGS.size()):
		var d=SETTINGS[i]
		var key=d[0]
		var value=g.cfg[key]
		var left=i<7
		var x=96 if left else 850
		var y=181+(i if left else i-7)*73
		txt(d[1],x,y+27,20,PAPER,"bold")
		if left:
			var v=inverse_lerp(float(d[2]),float(d[3]),float(value))
			var num=("%d%%"%roundi(value*100)) if i<5 else "%d 字/秒"%int(value) if i==5 else "%.1f 秒"%value
			pill("less:"+str(i),"−",x+155,y-5,45,45,false,true,21)
			var hot=hit("range:"+str(i),x+209,y-8,264,56)
			rect(x+221,y+17,240,4,LINE)
			rect(x+221,y+17,240*v,4,MINT)
			dia(x+221+240*v,y+19,9,SUN if hot else LIT)
			pill("more:"+str(i),"＋",x+484,y-5,45,45,false,true,21)
			right(num,x+532,y+26,98,17,PALE)
		else:
			var w=343./d[2].size()
			for j in range(d[2].size()):
				tag("set:"+str(i)+":"+str(j),d[2][j],x+248+j*w,y-5,w-6,45,int(value)==j,18)
		ln(x,y+62,x+622,y+62,fade(LINE,.55))
	txt("字幕预览",100,705,17,MINT)
	txt("委托人是谁，和谁付钱，是两回事。",98,760,[25,29,34][int(g.cfg.size)],PAPER)
	pill("reset","恢复默认设置",1218,791,220,55)
	txt("首章的智核可播报三条设备提示。人物对白以字幕呈现。",98,830,17,DIM)
	if g.vocals.index.size():
		var id=g.vocals.keycode("s","贴地感知启用。只读这间屋的接触振动。")
		if id!="": pill("vplay:"+id,"停止试听" if g.vocals.sample.playing else "试听智核",1013,791,182,55)

func change(key,value):
	g.cfg[key]=value
	g.files.dirty=true
	if key=="fullscreen" and not g.is_replay: g.set_fullscreen(value)
	g.sound.update_settings()

func move(id,where):
	if panel=="fieldlab":g.guide.lab.move(id,where);return
	if panel=="optical":print_reader.move(id,where);return
	if panel=="calibration":note_leaf.track(id,where);return
	if panel=="museum" and g.museum.practice.running:g.museum.practice.move(id,where);return
	if panel=="museum" and g.museum.watch.running: g.museum.watch.move(id,where);return
	if not id.begins_with("range:") or panel!="settings": return
	var data=SETTINGS[int(id.get_slice(":",1))]
	var f=clampf((where.x-317.)/240.,0.,1.)
	var val=snappedf(lerpf(float(data[2]),float(data[3]),f),float(data[4]))
	change(data[0],clampf(val,data[2],data[3]))

func draw_chapters():
	var b=g.files.books
	var entries=[]
	for i in range(1 if g.demo else 8):
		var y=165+i*78
		tag("group:"+str(i),"卷 %02d     %s"%[i+1,g.files.VOLS[i+1]],86,y,405,64,group==i,20)
	for id in g.files.order:
		if b[id].vol==group+1: entries.append(id)
	for k in range(entries.size()):
		var id=entries[k]
		var ch=b[id]
		var unlocked=g.files.profile.unlocked.has(id)
		var complete=g.files.profile.complete.has(id)
		var x=539+(k%2)*494
		var y=168+floori(k/2.)*76
		var hot=hit("chapterid:"+id,x,y,466,64,unlocked)
		rect(x,y,466,64,fade(MINT,.16 if hot else .057))
		var key="%02d"%int(ch.side) if ch.get("side",0)>0 else id.to_upper()
		var col=SUN if ch.get("side",0)>0 else MINT
		txt(("支案 "+key) if ch.get("side",0)>0 else key,x+22,y+40,16,col if unlocked else LINE,"ui")
		fit(ch.title if unlocked else "未解锁",x+111,y+41,301,21,PAPER if unlocked else fade(DIM,.52),"bold")
		if complete: dia(x+428,y+32,6,MINT)
		elif hot: arrow(x+428,y+32,SUN)
	ln(87,796,1491,796,LINE)
	txt("第一章体验版    /    改选已做的决定，请从章末打开决策树。" if g.demo else "回放从所选章节单独开始。完整历程与跨卷选择请通过读档继续。",88,841,18,DIM)
	right("已读完   %03d   /   %03d"%[g.files.profile.complete.size(),b.size()],1070,841,419,17,MINT)

func archive_notes():
	if g.s.is_empty(): return {}
	return g.s.ev if notebook==g.s.chapter else g.s.ledger.get(notebook,{})

func log_lines():
	if g.s.is_empty(): return []
	return g.s.log if notebook==g.s.chapter else g.s.traces.get(notebook,[])

func notebook_tabs():
	var entries=g.s.traces.keys()
	entries.append(g.s.chapter)
	entries.sort()
	var i=entries.find(notebook)
	pill("older","‹",93,155,55,42,false,i>0,26)
	pill("newer","›",471,155,55,42,false,i>=0 and i<entries.size()-1,26)
	var title=g.files.books[notebook].title
	fit(notebook.to_upper()+"     "+title,162,184,296,19,LIT,"bold",0)
	if notebook!=g.s.chapter: tag("current","返回当前章",546,155,176,42)

func draw_log():
	notebook_tabs()
	var list=log_lines()
	if list.is_empty(): center("这章还没有可回顾的记录。",0,452,W,23,DIM)
	for i in range(7):
		var at=list.size()-1-page*7-i
		if at<0: break
		var row=list[at]
		var y=228+i*78
		var color=MINT if row[0] in ["白序","取证","关联","选择"] else SUN if row[0] in ["白栩","纪行舟","委托"] else PALE
		fit(row[0] if row[0]!="" else "见闻",97,y+28,173,19,color,"bold")
		var audio=g.vocals.keycode(row[0],row[1])
		para(row[1],291,y+28,1084 if audio!="" else 1163,20,28,PAPER,"ui",2)
		if audio!="":
			var listening=g.vocals.preview==audio and g.vocals.sample.playing
			pill("vplay:"+audio,"停止" if listening else "回听",1394,y+1,97,48,listening,true,17)
		ln(98,y+68,1494,y+68,fade(LINE,.56))
	txt("最近的记录在上。可切换章节查看已发生的选择和证言。",97,829,18,DIM)
	pager()

func draw_notes():
	notebook_tabs()
	var notes=archive_notes()
	if notes.is_empty():
		center("这章暂未取得证物。",0,431,W,26,DIM)
		return
	if not notes.has(note_id): note_id=notes.keys().front()
	for i in range(8):
		var k=i+page*8
		if k>=notes.size(): break
		var eid=notes.keys()[k]
		var y=226+i*66
		var hot=hit("clue:"+eid,95,y,437,58)
		var active=eid==note_id
		rect(95,y,437,58,fade(MINT,.17 if active else .105 if hot else .042))
		if active: rect(95,y,3,58,MINT)
		txt("%02d"%(k+1),117,y+36,16,MINT if active else DIM,"mono")
		var pic=notes[eid].has("carrier") or notebook=="001" and eid in g.exhibits.PHOTOS
		if pic: g.exhibits.note_icon(notes[eid],Vector2(182,y+29),48)
		fit(notes[eid].name,218 if pic else 173,y+38,279 if pic else 316,21,PAPER if active else PALE,"bold")
		if eid==link_from: dia(510,y+29,7,SUN)
	var e=notes[note_id]
	var links=g.s.links if notebook==g.s.chapter else g.s.prior_links.get(notebook,[])
	var pair=[]
	for h in links:
		if note_id==h.a or note_id==h.b: pair.append(h)
	ln(565,215,565,744,LINE)
	txt("EVIDENCE    /    "+e.kind,623,250,17,MINT,"bold")
	var photo_data=g.optics.object_for(notebook,note_id)
	var log_page=LEAF.permitted(g.s,notebook,e)
	var has_form=notebook=="001" and note_id in ["local","dental"] and Enamel.accessible(notes)
	if log_page:pill("open_leaf","翻看纸本",1044,236,185,53,false,true,18)
	elif has_form:pill("crown_view","复查两处来源",1044.,236.,185.,53.,false,true,18)
	elif notebook=="001" and note_id=="contract" and g.bench.brief.wing.valid_entry(e):pill("wing_view","翻看校样",1044.,236.,185.,53.,false,true,18)
	elif notebook=="001" and note_id=="writes" and g.bench.counters.valid_entry(e):pill("wake_view","重看两卷",1044.,236.,185.,53.,false,true,18)
	elif notebook=="001" and note_id=="p7":pill("press_view","复查三张拓片",1044.,236.,185.,53.,false,true,18)
	elif notebook=="001" and note_id=="twins":pill("bow_view","翻看公示片",1044.,236.,185.,53.,false,true,18)
	elif ColdAlbum.can_review(notebook,e):pill("cold_view","复查封存页",1044.,236.,185.,53.,false,true,18)
	elif g.bench.reading.survey.present(e,notebook):pill("see_trace","重看取景",1044,236,185,53,false,true,18)
	elif not photo_data.is_empty(): pill("optical","复查原图",1044,236,185,53,false,true,18)
	fit(e.name,619,307,416 if has_form or log_page or notebook=="001" and note_id in ["twins","p7","contract","writes"] or e.has("survey") or not photo_data.is_empty() or ColdAlbum.can_review(notebook,e) else 621,34,PAPER,"heading")
	fit(e.date+"   ·   "+g.files.time_string(e.time),624,347,839,18,DIM)
	fit("来源    "+e.source,623,392,855,20,SUN,"bold")
	para(e.note,622,441,841,22,33,PAPER,"ui",4)
	if e.has("field_print") and not photo_data.is_empty() and g.optics.Print.valid_entry(note_id,e):
		var order=e.field_print.order
		var names=photo_data.targets
		fit("查验顺序    /    "+names[order[0]][4]+"   ›   "+names[order[1]][4],623,541,845,18,LIT,"bold")
	elif e.has("contact_file") and ColdAlbum.can_review(notebook,e):
		fit(g.bench.Cold.itinerary(e),623.,541.,845.,18,LIT,"bold")
	elif g.bench.Morning.seen(e):
		fit(g.bench.Morning.caption(e),623.,541.,845.,18,LIT,"bold")
	elif has_form:
		fit(Enamel.caption(notes.local.crown22),623.,541.,845.,18,LIT,"bold")
	elif notebook=="001" and note_id=="twins":
		fit(g.bench.bow.caption(e),623.,541.,845.,18,LIT,"bold")
	elif notebook=="001" and note_id=="p7":
		fit(g.bench.press_case.caption(e),623.,541.,845.,18,LIT,"bold")
	elif e.get("citations",[]).size()>0:
		fit(e.read_by+"    /    "+"   ›   ".join(e.citations),623,541,845,18,LIT,"bold")
	elif e.has("station_mm") and e.station_mm.size()==4:
		var readout=[]
		for slot in e.station_mm:
			if slot is Dictionary and slot.get("seat",-1) in [0,1,2,3] and slot.get("tenth_mm",.0)==g.bench.assay.dock.ORIGINAL[slot.seat]:readout.append(g.bench.assay.dock.FROM_BOW[slot.seat]+" %.1f"%(slot.tenth_mm*.1))
		if readout.size()==4:fit("实测次序    /    "+"   ›   ".join(readout)+"   mm",623,541,845,18,LIT,"bold")
	var desc=e.get("certainty","")
	if desc=="": desc="保留原话，须交叉复核" if e.kind=="证言" else "仅在原始观察范围内有效"
	fit("证明力    "+desc+"      /      "+e.loc,624,572,839,17,DIM)
	ln(622,595,1475,595,LINE)
	if link_from!="":
		para("从「"+notes[link_from].name+"」出发。选取另一张证物，建立或撤去一条待证假设。",624,638,836,21,34,MINT,"ui",3)
	else:
		if pair.is_empty(): txt("暂无关联。可以把两份材料放在一起，留作假设。",623,638,20,DIM)
		for i in range(mini(3,pair.size())):
			var a=pair[pair.size()-1-i]
			var other=a.b if a.a==note_id else a.a
			var fg=MINT if a.proved else SUN
			var y=639+i*40
			var hot=hit("clue:"+other,620,y-27,862,37)
			dia(632,y-6,5,fg,a.proved)
			fit(notes[other].name+"    /    "+a.text,657,y,808,18,fg if hot else PALE)
	if notebook==g.s.chapter: pill("connect","留作假设" if link_from=="" else "取消连线",1251,236,217,53,false,notes.size()>1)
	pager()
	pill("dictionary","名词注释   G",94,799,197,48)
	txt("本章    %02d    件"%notes.size(),341,829,18,DIM)

func choose_clue(id):
	var notes=archive_notes()
	if not notes.has(id): return
	if link_from!="" and link_from!=id and notebook==g.s.chapter:
		var key=g.cases.pair_id(link_from,id)
		var exist=null
		for link in g.s.links:
			if g.cases.pair_id(link.a,link.b)==key:
				exist=link
				break
		if exist==null:
			g.s.links.append({"a":link_from,"b":id,"text":"待证假设，尚未形成证据链。","why":"自行关联","proved":false})
			g.sound.fx("link")
		elif not exist.proved: g.s.links.erase(exist)
		link_from=""
		g.checkpoint()
	note_id=id
	page=floori(notes.keys().find(id)/8.)

func draw_extras():
	var profile=g.files.profile
	if panel=="about":
		for i in range(CREDITS.size()):
			var d=CREDITS[i]
			var y=227+77*i
			txt(d[0],148,y,20,MINT,"bold")
			fit(d[1],463,y,927,22,PAPER)
			ln(147,y+27,1443,y+27,LINE)
		center("S I L E N T     T E S T I M O N Y       /       "+g.files.revision,0,815,W,17,DIM,"mono")
		return
	if panel=="album":
		for i in range(6):
			var k=page*6+i
			var x=88+i%3*483
			var y=178+floori(i/3.)*286
			if k>=profile.cg.size():
				rect(x,y,452,254,fade(DARK,.65))
				emblem(x+226,y+127,22,LINE)
			else:
				var id=profile.cg[k]
				if id=="watchcg": g.stage.watch(Rect2(x,y,452,254),0.)
				elif id=="quaykey25":exhibit25(id,3,Rect2(x,y,452,254))
				elif id=="foursleeves25":exhibit25(id,1,Rect2(x,y,452,254))
				elif id=="serving22":g.stage.supper.thumb(Rect2(x,y,452,254))
				elif id=="rightbrace21":g.handling.surface.clocks.at_wrist(Rect2(x,y,452,254))
				elif id=="watchlesson": image_part(id,Rect2(Vector2.ZERO,g.tex(id).get_size()),Rect2(x,y,452,254),Color.WHITE,true)
				else:
					photo(id,Rect2(x,y,452,254))
					if id=="bag":g.bench.draw_tag(Rect2(x,y,452,254))
					g.stage.acting.wrist_photo(id,Rect2(x,y,452,254))
				gradient(x,y+169,452,86,fade(DEEP,0),fade(DEEP,.82))
				txt("%02d    /    "%(k+1),x+21,y+232,16,SUN,"mono")
				fit("望津湾  ·  黎明" if id=="baydawn20" else g.stage.directing.TITLES.get(id,"片刻留影"),x+97,y+232,326,20,PAPER,"heading")
				if hit("view:"+id,x,y,452,254): corner(x-2,y-2,456,258,MINT,15,2.4)
		txt("已留存场面    %02d"%profile.cg.size(),94,829,18,DIM)
	elif panel=="ach":
		for i in range(10):
			var idx=page*10+i
			if idx>=g.files.ACHIEVES.size(): break
			var id=g.files.ACHIEVES.keys()[idx]
			var a=g.files.ACHIEVES[id]
			var got=id in profile.ach
			var x=94+722*(i%2)
			var y=170+floori(i/2.)*119
			rect(x,y,684,102,fade(MINT,.088 if got else .033))
			emblem(x+55,y+51,23,SUN if got else LINE)
			txt(a[0] if got else "尚未点亮",x+107,y+41,22,PAPER if got else DIM,"heading")
			fit(a[1] if got else "调查途中可解锁",x+107,y+77,526,18,DIM)
		txt("已解锁   %02d / %02d"%[profile.ach.filter(func(k):return g.files.ACHIEVES.has(k)).size(),g.files.ACHIEVES.size()],94,829,18,DIM)
	elif panel=="ends":
		var keys=profile.get("ends",[])
		for i in range(g.routes.endings.size()):
			var key=g.routes.endings.keys()[i]
			var end=g.routes.endings[key]
			var y=185+i*115
			ln(149,y+82,1420,y+82,LINE)
			var show=key in keys
			txt("0"+str(i+1),156,y+43,19,MINT if show else LINE,"mono")
			txt(end.title if show else "未抵达",266,y+45,30,PAPER if show else DIM,"heading")
			if show: fit(end.lines[0].get_slice("|",2),578,y+43,801,20,PALE)
		pill("fates","后来    ›",921,781,222,60,false,profile.runs>0 and not g.demo)
		pill("afters","散场以后    ›",1161,781,259,60,true,profile.runs>0)
		txt("沿着自己的调查方式走下去。未抵达的去向不会提前显示。",150,821,19,DIM)
		return
	elif panel=="revisit":
		var a=g.files.legacy
		for i in range(6):
			var idx=page*6+i
			if idx>=a.size(): break
			var item=a[idx]
			var y=165+i*98
			var open_now=g.files.profile.runs>0 and item.at in profile.complete
			var accessed=idx in profile.echo
			rect(99,y,1408,85,fade(MINT,.047))
			txt(item.at if open_now else "—",124,y+51,19,MINT,"mono")
			fit(item.title if open_now else "终卷后可重读",209,y+53,415,21,PAPER,"bold")
			if open_now:
				if accessed: para(item.note,656,y+35,804,18,28,PALE,"ui",2)
				else: pill("echo:"+str(idx),"翻阅旧注",1244,y+16,210,53)
		txt("重读只标出材料的位置，含义留给读者。",96,829,18,DIM)
	pager()

func chapter_result():
	var s=g.s
	var book=g.routes.variant(s)
	var ch=s.chapter
	var next=g.flow.following()
	var last=ch=="100"
	var available=g.files.books.has(next)
	var end=g.routes.endings.get(s.director.end,{})
	g.stage.ambient_frame(s.bg,false)
	gradient(0,0,1080,H,fade(DEEP,.985),fade(DEEP,.70),true)
	gradient(1080,0,520,H,fade(DEEP,.70),fade(DEEP,.24),true)
	emblem(135,156,31,MINT)
	txt("卷 %02d      /      %s"%[s.vol,g.files.VOLS[s.vol]],200,164,23,LIT,"bold")
	txt("CHAPTER    "+ch.to_upper()+"     /     "+("CLOSED" if last else "ARCHIVED"),112,273,20,SUN,"mono")
	fit("尾声 · "+end.get("title","") if last else book.title,106,360,1233,65,PAPER,"title")
	var sub="在案材料已封存。" if ch!="001" else "有限意见已递交。保全原件，等待冷备抵达。"
	if last: sub="本次历程已归入结局簿。档案馆中开放了旧案重读。"
	if g.demo: sub="首章完。有限意见已递交。重开决策树，可以追查同一天里未见的证人。"
	txt(sub,114,425,23,PALE)
	ln(117,477,807,477,LINE)
	var data=[["收录证物","%02d"%s.ev.size()],["有效关联","%02d"%s.links.filter(func(a): return a.proved).size()],["本章用时",g.files.time_string(s.play-s.chapter_time)]]
	for i in range(3):
		var x=118+i*216
		txt(data[i][0],x,526,18,DIM)
		txt(data[i][1],x,588,36,MINT,"mono")
	pill("notes","证物手册",113,663,165,53)
	pill("tree","决策树",289,663,165,53)
	pill("save","保存进度",465,663,165,53)
	if g.demo: pill("museum","随身图鉴   I",641,663,187,53)
	elif ch=="001":
		pill("museum","随身图鉴   I",641,663,165,53)
		pill("title","返回标题",641,763,165,53)
	else: pill("title","返回标题",641,663,165,53)
	if not s.mail.is_empty(): pill("mailbox","留港信箱   M",817,663,165,53)
	if g.slip.local_jobs.copies.present():pill("jobcopy","委托留底   ›",289,763,213,52)
	g.partners.draw_offer()
	g.rehearsals.draw_offer()
	g.street.draw_offer()
	g.handling.offer()
	if last: pill("afters","散场以后    ›",1143,663,337,61,true)
	if available: fit("下一章    /    "+g.files.books[next].title,1006,705,472,21,PAPER,"heading",1)
	pill("continue","继续调查       ›" if available else "返回标题",1143,755,337,72,true,true,24)
	txt("本机自动存档",116,812,17,DIM)

func click(id,where):
	var tagid=id.get_slice(":",0)
	var arg=id.get_slice(":",1)
	var n=int(arg)
	if panel=="calibration" and id!="back":note_leaf.click(id);return
	if panel=="trace_photo":site_review.review_click(id);return
	if panel=="jobcopy" and tagid in ["turncopy","turncopykey"]:g.slip.local_jobs.copies.flip();return
	if tagid=="vplay": g.vocals.listen(arg); return
	if tagid in ["back","resume"]: back(); return
	if panel=="fieldlab":g.guide.lab.click(id,where);return
	if panel=="optical":print_reader.click(id,where);return
	if panel=="cold_album":cold_album.click(id);return
	if panel=="bow_copy":g.bench.bow.copy_action(id);return
	if panel=="press_copy":g.bench.press_case.read_click(id);return
	if panel=="wake_copy":g.bench.counters.read_click(id);return
	if panel=="enamel_copy":tooth_file.click(id);return
	if panel=="wing_copy":
		if id=="back":back()
		elif id.begins_with("wing:read:"):
			var q=int(id.get_slice(":",2))
			if q in [-1,0,1,2]:
				g.bench.brief.wing.selected_report=q
				g.sound.fx("courtread22",.58,.93+.046*q)
		return
	if tagid=="accept": accept(); return
	if tagid=="title": confirm("title"); return
	if tagid=="prev": wheel(-1); return
	if tagid=="nextpage": wheel(1); return
	if panel=="museum": g.museum.click(id,where); return
	if tagid=="tab": open(arg,false); return
	if id in LABELS and id!="optical": open(id); return
	if panel=="afters": g.afters.click(id); return
	if panel=="fates": g.rehearsals.fates.click(id); return
	if panel=="tree" and g.branches.on_click(id): return
	if panel=="mailbox":
		g.letters.library_click(id)
		return
	if panel in ["training","help","hint","dictionary","tutorial"]:
		g.guide.click(id,where)
		return
	match tagid:
		"slot":
			if panel=="save" and n!=0:
				if g.files.heads.has(n): confirm("save:"+arg)
				else: save_slot(n)
			elif panel=="load" and g.files.heads.has(n):
				if g.screen=="play": confirm("load:"+arg)
				else: g.files.resume(n)
		"more","less":
			var a=SETTINGS[n]
			change(a[0],clampf(g.cfg[a[0]]+a[4]*(1 if tagid=="more" else -1),a[2],a[3]))
		"range": move(id,where)
		"set":
			var val=int(id.get_slice(":",2))
			change(SETTINGS[n][0],val if SETTINGS[n][0]=="size" else bool(val))
		"reset": confirm("reset")
		"group": group=n
		"chapterid":
			if arg in g.files.profile.unlocked:
				if g.files.heads.has(0) or g.screen=="play": confirm("restart:"+arg)
				else: g.start_game(arg)
		"view":
			open("picture")
			album_id=arg
		"echo":
			if not n in g.files.profile.echo: g.files.profile.echo.append(n)
			g.files.dirty=true
			if g.files.profile.echo.size()>=3: g.files.earn("echo")
		"clue": choose_clue(arg)
		"see_trace":
			if panel!="notes" or not archive_notes().has(note_id):return
			var remember_link=link_from
			site_review=preload("res://world/survey.gd").new(g)
			if site_review.facsimile_start(archive_notes()[note_id],notebook):
				open("trace_photo")
				link_from=remember_link
		"open_leaf":
			if panel!="notes" or not archive_notes().has(note_id):return
			var intent=link_from
			note_leaf=LEAF.new(g)
			if note_leaf.begin(g.s,notebook,archive_notes()[note_id]):
				open("calibration")
				link_from=intent
		"wing_view":
			if panel!="notes" or notebook!="001" or note_id!="contract" or not archive_notes().has(note_id):return
			var intent=link_from
			var device=g.bench.brief.wing
			var ev=archive_notes()[note_id]
			if device.valid_entry(ev):
				device.archived=ev
				device.selected_report=-1
				open("wing_copy")
				link_from=intent
		"crown_view":
			if panel!="notes" or notebook!="001" or note_id not in ["dental","local"]:return
			var intent=link_from
			tooth_file=Enamel.new(g)
			if tooth_file.prepare(archive_notes(),note_id):
				open("enamel_copy")
				link_from=intent
		"wake_view":
			if panel!="notes" or notebook!="001" or note_id!="writes" or not archive_notes().has(note_id):return
			var intent=link_from
			if g.bench.counters.open_copy(archive_notes()[note_id]):
				open("wake_copy")
				link_from=intent
		"press_view":
			if panel!="notes" or notebook!="001" or note_id!="p7" or not archive_notes().has(note_id):return
			var intent=link_from
			if g.bench.press_case.open_copy(archive_notes()[note_id]):
				open("press_copy")
				link_from=intent
		"bow_view":
			if panel!="notes" or notebook!="001" or note_id!="twins" or not archive_notes().has(note_id):return
			var intent=link_from
			if g.bench.bow.open_copy(archive_notes()[note_id]):
				open("bow_copy")
				link_from=intent
		"cold_view":
			if panel!="notes" or not archive_notes().has(note_id):return
			var intent=link_from
			if not cold_album:cold_album=ColdAlbum.new(g)
			if cold_album.prepare(notebook,archive_notes()[note_id]):
				open("cold_album")
				link_from=intent
		"optical":
			if panel!="notes" or not archive_notes().has(note_id):return
			var intent=link_from
			var chart=g.optics.object_for(notebook,note_id)
			if not print_reader:print_reader=preload("res://world/print_reader.gd").new(g)
			if print_reader.prepare(chart,archive_notes()[note_id],note_id):
				open("optical")
				link_from=intent
		"connect": link_from=note_id if link_from=="" else ""
		"older","newer","current":
			var a=g.s.traces.keys()
			a.append(g.s.chapter)
			a.sort()
			var i=clampi(a.find(notebook)+(-1 if tagid=="older" else 1),0,a.size()-1)
			notebook=g.s.chapter if tagid=="current" else a[i]
			page=0
			note_id=""
			link_from=""
		"prevrec": rec_idx=maxi(0,rec_idx-1)
		"nextrec": rec_idx=mini(g.s.director.record.size()-1,rec_idx+1)



