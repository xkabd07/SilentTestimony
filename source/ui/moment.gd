extends "res://world/binder.gd"
# A separate reader for the optional scene. The only timepiece the player
# can change is a desk copy. No case state, history, or trust is overwritten.
const FEATURE={
	"watchlesson":{"j":[[540,273,109,61],[688,198,105,77],[667,377,115,52]],"b":[[904,437,64,51],[978,371,109,68],[1002,518,109,64]]},
	"catchsmile":{"j":[[687,307,220,96],[992,204,208,101],[948,520,245,121]]}}
const HUB=Vector2(565.,397.)
const SCALE=1.67
const EDGE_R=192.*SCALE
const LETTER=Color("fffff0")
const SHADOW=Color("0c162d")
var running=false
var text
var mode=""
var words=[]
var who=""
var quote=""
var pos=0
var option=-1
var reading=18
var seen=0.
var age=0.
var over_age=.0
var elapsed=.0
var frame_age=.0
var plate=""
var playback=false
var previous=-1
var turns=0
var save_token=""
var hover_tip=false
var confirm_time=.0
var page=0
var history=[]
var reel=false
var zoomed=false
var log_page=0
var finished=false
var start_angle=.0
var drag_reading=18
var display=18.
var loaded=false

func _init(game):
	super(game)
	text=g.cabinet.db.watch
func start():
	g.vocals.stop_preview()
	running=true
	age=.0
	reading=18
	display=18.
	turns=0
	option=-1
	playback=false
	reel=false
	zoomed=false
	history=[]
	plate=""
	finished=false
	if not g.stage.chronometer: g.stage.chronometer=preload("res://world/chronometer.gd").new(g)
	begin("intro")

func close():
	running=false
	reel=false
	zoomed=false
	g.vocals.stop_preview()
	g.reset_focus()
func back():
	if reel or zoomed:
		if reel: g.vocals.stop_preview()
		reel=false
		zoomed=false
		g.reset_focus()
		return false
	close()
	return true

func begin(value):
	mode=value
	words=text[value] if value in ["intro","hold","wrong","right","end"] else text.options[option].lines if value=="branch" else []
	pos=0
	confirm_time=.0
	show_line()
func mark():
	if words.is_empty():return
	g.cabinet.remember(who,quote)
	g.cabinet.record("seen","watch_"+(who+"|"+quote).sha256_text().left(16),true)
	history.append([who,quote])
func cut_to(id):
	if id==plate:return
	plate=id
	frame_age=.0
	if id in FEATURE: g.files.mark_cg(id)
func show_line():
	g.vocals.stop_preview()
	g.reset_focus()
	seen=0.
	over_age=.0
	elapsed=.0
	save_token=""
	loaded=false
	who=""
	quote=""
	if not words.is_empty():
		var row=words[pos].split("|",true,2)
		who=row[0]
		quote=row[2]
		save_token=g.vocals.keycode(who,quote)
		if g.cfg.instant: seen=quote.length()
	match mode:
		"intro":
			if pos==0: cut_to("counter")
			elif pos in [1,2,4]: cut_to("watchcg")
			else: cut_to("watchlesson")
		"hold","wrong","desk":
			if pos==2: cut_to("watchcg")
			else: cut_to("copystand")
		"right": cut_to("copystand" if pos<=1 else "watchlesson")
		"ask": cut_to("watchlesson")
		"branch": cut_to("catchsmile" if pos>=4 else "watchlesson")
		"end": cut_to("watchcg" if pos==0 else "counter")
		"done":
			cut_to("watchlesson")
			g.cabinet.record("bonus","watch"+str(option),true)
			g.files.earn("four")
			g.files.flush()
			finished=true
	if (mode=="intro" and pos==1) or (mode=="hold" and pos==2): g.sound.fx("tick",.55)
	if (mode=="intro" and pos==7) or (mode=="branch" and pos==0): g.sound.fx("paper",.45)
	if mode=="right" and pos==0: g.sound.fx("confirm",.72)
	if mode=="wrong" and pos==0: g.sound.fx("return",.58)

func advance():
	if reel or zoomed: back();return
	if mode=="done": g.shell.back();return
	if mode=="desk":
		turns+=1
		begin("right" if reading==22 else "wrong")
		return
	if words.is_empty(): return
	if seen<quote.length():
		seen=quote.length()
		return
	mark()
	pos+=1
	if pos<words.size():
		show_line()
		return
	var after={"intro":"hold","hold":"desk","wrong":"desk","right":"ask","branch":"end","end":"done"}
	begin(after[mode])

func update(dt):
	age+=dt
	if reel or zoomed:return
	frame_age+=dt
	elapsed+=dt
	if mode=="desk":
		if g.down!="mw_ring":previous=-1
		var near=fposmod(reading-display+30.,60.)-30.
		display=reading if not g.cfg.motion or absf(near)<.01 else fposmod(display+near*(1.-exp(-dt*38.)),60.)
	if words.is_empty():return
	if not loaded and elapsed>=.04:
		loaded=true
		if g.cfg.dialogue>.001 and g.cfg.voiced and not g.sound.muted and save_token!="": g.vocals.listen(save_token)
	if seen<quote.length():
		seen=minf(quote.length(),seen+dt*g.cfg.speed)
	elif playback and not g.vocals.sample.playing:
		over_age+=dt
		if over_age>=g.cfg.delay:advance()
func wind(k):
	k=posmod(k,60)
	if k==reading:return
	reading=k
	g.sound.fx("tick",.49,1.1+float(reading%4)*.064)
func move(id,p):
	if id!="mw_ring" or mode!="desk" or reel or zoomed: return
	var d=p-HUB
	if d.length()<EDGE_R*.38:return
	var a=atan2(d.x,-d.y)
	if previous<0:
		drag_reading=reading
		start_angle=a
		previous=1
		return
	wind(drag_reading-roundi(angle_difference(start_angle,a)*60./TAU))
func scroll(dir):
	if reel: log_page=clampi(log_page+dir,0,maxi(0,ceili(history.size()/6.)-1))
	elif mode=="desk" and not zoomed: wind(reading-dir)
func click(id,p):
	if id=="mw_return": g.shell.back();return
	if id=="mw_reel":
		g.reset_focus()
		reel=true
		log_page=maxi(0,ceili(history.size()/6.)-1)
		g.vocals.stop_preview()
		return
	if reel:
		if id=="mw_first": scroll(-1)
		if id=="mw_last": scroll(1)
		if id.begins_with("mw_voice:"): g.vocals.listen(id.get_slice(":",1))
		return
	if zoomed:return
	match id:
		"mw_auto": playback=not playback
		"mw_next","mw_ok": advance()
		"mw_old": g.reset_focus();zoomed=true
		"mw_again": start()
		"mw_inc": wind(reading+1)
		"mw_dec": wind(reading-1)
		"mw_ring": previous=-1
		"mw_0","mw_1":
			if mode=="ask":
				option=int(id.right(1))
				history.append(["选择",text.options[option].label])
				begin("branch")
func key(code):
	if code==KEY_ESCAPE: return false
	if code==KEY_I: g.shell.back();return true
	if g.keyboard and g.focus_id!="" and code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:return false
	if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if mode=="ask" and not reel: g.move_focus(1)
		else: advance()
		return true
	if reel or zoomed:return false
	if mode=="desk" and code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
		wind(reading+(1 if code in [KEY_RIGHT,KEY_D] else -1))
		return true
	if mode=="ask" and code in [KEY_1,KEY_2]:
		click("mw_"+str(code-KEY_1),Vector2.ZERO)
		return true
	if code==KEY_A and not words.is_empty():
		playback=not playback
		return true
	if code==KEY_L:
		click("mw_reel",Vector2.ZERO)
		return true
	return false

func lips(actor):
	if who!=actor:return false
	if save_token!="" and g.vocals.preview==save_token: return g.vocals.active_mouth(save_token,g.vocals.sample)
	if seen<1 or seen>=quote.length() or quote[int(seen)-1] in " ，。？！—…、“”‘’；：,.?!()（）":return false
	return fposmod(elapsed*3.84+.04*sin(elapsed*8.8),1.)<.57

func shot(id,t,album=false):
	if not g.stage.chronometer: g.stage.chronometer=preload("res://world/chronometer.gd").new(g)
	var tx=g.tex(id)
	if not tx:return
	var flip=id=="watchlesson"
	var cam=Vector2(.52,.37) if flip else Vector2(.48,.33)
	var source=tx.get_size()
	var scale=maxf(W/source.x,H/source.y)
	if not album and g.cfg.motion: scale*=1.+.054*(1.-exp(-t*.27))
	var size=source*scale
	var start=(Vector2(W,H)-size)*cam
	image_part(id,Rect2(Vector2.ZERO,source),Rect2(start,size),Color.WHITE,flip)
	if flip:
		var hub=start+Vector2(source.x-688.,711.)*scale
		g.draw_set_transform(hub,.092,Vector2(.51,.199)*scale)
		g.stage.chronometer.train(37560+(22 if album else reading))
		restore()
	if not g.cfg.motion:return
	var tx2=g.tex(id+"speech")
	if not tx2:return
	for actor in FEATURE[id]:
		var points=FEATURE[id][actor]
		var blink=g.stage.acting.blink_at(actor)
		var talk=not album and lips(actor)
		for n in points.size():
			if not (talk if n==points.size()-1 else blink):continue
			var r=points[n]
			var uv=Rect2(r[0],r[1],r[2],r[3])
			var off=uv.position
			if flip:off.x=source.x-uv.end.x
			g.stage.acting.composite(tx2,uv,Rect2(start+off*scale,uv.size*scale),Color.WHITE,flip)

func background():
	if not g.stage.chronometer: g.stage.chronometer=preload("res://world/chronometer.gd").new(g)
	match plate:
		"watchlesson","catchsmile": shot(plate,frame_age)
		"watchcg": g.stage.watch(Rect2(0,0,W,H),frame_age)
		"copystand":
			image_part("copystand",Rect2(Vector2.ZERO,g.tex("copystand").get_size()),Rect2(0,0,W,H),Color.WHITE,true)
			place(Vector2(1375,201),-.38,.85)
			center("收讫",-58,12,116,32,VERMILION,"heading")
			restore()
			place(HUB,.0,SCALE)
			g.stage.chronometer.train(37560+display)
			restore()
		_: photo("vaultdesk",Rect2(0,0,W,H),Color.WHITE,1.+(.035*(1.-exp(-frame_age*.35)) if g.cfg.motion else .0))
	if g.cfg.motion and frame_age<.24: rect(0,0,W,H,fade(SHADOW,.61*(1.-frame_age/.24)))

func desk():
	gradient(883,0,224,H,fade(SHADOW,.0),fade(SHADOW,.92),true)
	rect(1107,0,493,H,fade(SHADOW,.92))
	txt("收件时     /     右腕原数",1096,196,21,SUN,"bold")
	txt("拨动副盘",1093,269,44,LETTER,"heading")
	para("外轮记秒。一格一秒。把刚才读到的秒数送到顶端红线下。",1095,331,413,23,35,PALE)
	ln(1097,441,1507,441,fade(SUN,.63),1.5)
	center("10:26:%02d"%reading,1093,523,410,61,LETTER,"mono")
	pill("mw_dec","−   1 秒",1093,569,193,57)
	pill("mw_inc","＋   1 秒",1307,569,193,57)
	pill("mw_old","再看两份原数",1093,661,407,57)
	pill("mw_ok","留下这个读数    ›",1093,749,407,66,true,true,22)
	hit("mw_ring",HUB.x-EDGE_R,HUB.y-EDGE_R,2.*EDGE_R,2.*EDGE_R)
	if over("mw_ring") or g.down=="mw_ring":
		var d=g.mouse-HUB
		var a=d.angle()
		g.draw_arc(HUB,EDGE_R+9.,a-.172,a+.172,18,SUN,3.,true)
	gradient(0,725,1070,175,fade(SHADOW,0.),fade(SHADOW,.92))
	center("按住外轮转动     /     滚轮或 ←  → 微调     /     回车确认",48,849,958,20,LETTER)
func originals():
	rect(0,0,W,H,SHADOW)
	g.stage.chronometer.in_area(Rect2(0,0,W,H),.0)
	gradient(0,0,532,H,fade(SHADOW,.98),fade(SHADOW,.0),true)
	txt("同一次落戳",74,174,32,LETTER,"heading")
	txt("公署纸面",78,285,20,PALE)
	txt("10:26:18",75,349,45,SUN,"mono")
	txt("纪行舟右腕",78,440,20,PALE)
	txt("10:26:22",75,504,45,MINT,"mono")
	gradient(0,653,W,247,fade(SHADOW,.0),fade(SHADOW,.94))
	txt("这是落戳那一刻的留影。纸和表都不会随副盘改动。",77,815,23,PALE)
	pill("mw_return","收起留影    ESC",1171,762,335,66,true)
func lines():
	hit("mw_next",0,0,W,H)
	var base=690.
	var fs=[24,27,30][int(g.cfg.size)]
	var n=g.flow.names.get(who,who) if who!="n" else "阅卷间"
	gradient(0,490,W,325,fade(SHADOW,.0),fade(SHADOW,.97))
	rect(0,815,W,85,fade(SHADOW,.97))
	if g.cfg.contrast: rect(0,605,W,295,fade(DEEP,.66))
	ln(106,base-38,1495,base-38,fade(PALE,.36),1.1)
	ln(106,base-38,258,base-38,SUN,2.5)
	txt(n,106,base-62,31,LETTER if who!="n" else SUN,"heading")
	para(quote,107,base+22,1367,fs,fs+15,LETTER,"ui",3,int(seen))
	if save_token!="":
		var a=save_token==g.vocals.preview and g.vocals.sample.playing
		for j in range(9):
			var v=2.+(8.*absf(sin(j*.93+clock()*9.)) if a else (j*7)%5)
			rect(275+6*j,base-73-v,3.,2.*v,MINT if a else DIM)
	tag("mw_reel","回顾    L",992,829,144,45)
	tag("mw_auto","自动    A",1148,829,144,45,playback)
	tag("mw_next","继续     ›",1304,829,175,45,true)
	if seen>=quote.length(): dia(1497.,735.+3.*sin(clock()*4.),6,SUN)
func journal():
	rect(0,0,W,H,fade(DEEP,.95))
	txt("袖口留半寸   /   本次回顾",96,90,34,LETTER,"heading")
	for i in 6:
		var k=log_page*6+i
		if k>=history.size():break
		var row=history[k]
		var y=175+i*99
		var actor=row[0]
		txt(g.flow.names.get(actor,actor) if actor!="n" else "阅卷间",96,y,22,SUN,"bold")
		para(row[1],284,y,1045,21,32,PALE)
		var clip=g.vocals.keycode(actor,row[1])
		if clip!="":pill("mw_voice:"+clip,"停" if clip==g.vocals.preview and g.vocals.sample.playing else "听",1409,y-29,81,48)
		ln(97,y+55,1497,y+55,LINE)
	var last=maxi(0,ceili(history.size()/6.)-1)
	pill("mw_first","上一页",94,784,161,57,false,log_page>0)
	center("%d  /  %d"%[log_page+1,last+1],255,821,186,18,PALE,"mono")
	pill("mw_last","下一页",441,784,161,57,false,log_page<last)
	pill("mw_return","返回    ESC",1269,784,222,57,true)
func draw():
	background()
	if zoomed: originals();return
	if reel: journal();return
	if mode=="desk": desk()
	elif mode=="ask":
		gradient(0,357,W,543,fade(SHADOW,.0),SHADOW)
		center(text.ask,125,623,1350,35,LETTER,"heading")
		for i in 2:
			var x=239+i*582
			pill("mw_"+str(i),str(i+1)+"    "+text.options[i].label,x,698,542,78,false,true,25)
			if "watch"+str(i) in g.cabinet.memo.bonus: center("已读",x,828,542,19,SUN)
	elif mode=="done":
		gradient(0,390,W,510,fade(SHADOW,.0),SHADOW)
		center("袖口留半寸",390,647,820,43,LETTER,"heading")
		center("纪念印已收录    /    "+text.options[option].label,234,711,1132,21,SUN)
		pill("mw_again","重新读一遍",464,768,311,60)
		pill("mw_return","回到人物簿    ›",801,768,311,60,true)
		return
	else: lines()
	if mode!="desk":
		gradient(0,0,W,118,fade(SHADOW,.83),fade(SHADOW,.0))
		txt("旧港余话     /     袖口留半寸",72,66,20,LETTER,"bold")
	pill("mw_return","返回    ESC",1368,33,163,49)
