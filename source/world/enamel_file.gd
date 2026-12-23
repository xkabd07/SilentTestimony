extends "res://world/binder.gd"
# One observation belongs to B-114. The ship log can lead the reader to
# that observation but is never assigned an image of someone else's tooth.
const Trace=preload("res://world/enamel_trace.gd")
const Paper=preload("res://world/medical_seals.gd")
const FILE=preload("res://world/field_print.gd")
const NAVY=Color("202a42")
const SHALE=Color("133850")
const CUT=Rect2(614.,238.,435.,298.)
const PLATE=Rect2(111.,220.,737.,505.)
const HEAD=["齿面","批次","时间"]
var card={}
var mode=0
var spot_id=0
var changed=.0
var start_mode=0
var count=0
var exposure=false

static func pair(x):
	return x is Array and x.size()==2 and typeof(x[0])==TYPE_INT and typeof(x[1])==TYPE_INT and x[0] in [0,1] and x[1]==1-x[0]

static func stamp(s,b):
	if not b.has("etched") or not b.etched.linked or not b.seals.paired or b.seals.dates!=3 or not pair(b.track):return
	s["crown_leaf22"]={"v":1,"part":"B-114","tooth":27,"form":b.tapped.duplicate(),"dates":b.track.duplicate(),"check":"receipt"}

static func bind(s,e):
	if not s.has("crown_leaf22"):return
	e["crown22"]=s.crown_leaf22
	e["certainty"]="同齿位有不同修复记录，单凭形状与磨耗不能确认身份"
	s.erase("crown_leaf22")

static func good(d):
	return d is Dictionary and d.size()==6 and typeof(d.get("v"))==TYPE_INT and d.v==1 and d.get("part")=="B-114" and typeof(d.get("tooth"))==TYPE_INT and d.tooth==27 and pair(d.get("form")) and pair(d.get("dates")) and d.get("check")=="receipt"

static func accessible(group):
	if not group is Dictionary:return false
	for k in ["local","dental","receipt"]:
		var e=group.get(k)
		if not e is Dictionary or e.get("chapter")!="001" or e.get("id")!=k:return false
	return good(group.local.get("crown22"))

static func valid(s):
	if s.has("crown_leaf22"):return false
	var notes=FILE.register_for(s)
	if not notes is Dictionary:return false
	for k in notes:
		var e=notes[k]
		if e is Dictionary and e.has("crown22"):
			if k!="local" or not accessible(notes):return false
	return true

static func caption(d):
	return "查验顺序    /    "+("浅纹 → 边缘" if d.form[0]==0 else "边缘 → 浅纹")+"     ·     "+("诊所 → 船上" if d.dates[0]==0 else "船上 → 诊所")

func prepare(notes,which):
	if not accessible(notes):return false
	card=notes.local.crown22.duplicate(true)
	spot_id=card.form[0]
	mode=0 if which=="local" else 2
	start_mode=mode
	changed=g.time-1.
	exposure=false
	count=0
	return true

func click(id):
	if id.begins_with("cf:sheet:"):
		var next=int(id.get_slice(":",2))
		if next not in range(3) or next==mode:return
		start_mode=mode
		changed=g.time
		mode=next
		g.sound.fx("opticseat22",.51,.95+.08*mode)
	elif id.begins_with("cf:spot:") and mode==0:
		var n=int(id.get_slice(":",2))
		if n not in [0,1]:return
		spot_id=n
		exposure=false
		g.sound.fx("opticgrain22",.66,.96+.12*n)
	elif id=="cf:clear" and mode==0:
		exposure=not exposure
		g.sound.fx("paper",.7,1.08)
	else:return
	count+=1

func step(n):
	click("cf:sheet:"+str(posmod(mode+n,3)))

func image_point(i,t):
	return PLATE.position+(Trace.image(i,t)-CUT.position)/CUT.size*PLATE.size

func compare():
	# A straight-on positive. Toggling the clip only lifts the ink.
	glass(PLATE.position.x-17,PLATE.position.y-17,PLATE.size.x+34,PLATE.size.y+34,SHALE)
	image_part("crown",CUT,PLATE)
	for i in 2:
		var r=image_point(i,Trace.last(i)*.52)
		var hover=hit("cf:spot:"+str(i),r.x-111.,r.y-53.,222.,106.)
		if exposure:continue
		var pts=PackedVector2Array()
		for k in Trace.last(i)+1:pts.append(image_point(i,k))
		var c=SUN if i==spot_id or hover else MINT
		path(pts,fade(DEEP,.92),8.)
		path(pts,c,3.9)
		var side=image_point(i,0.)
		var mark=Vector2(side.x+76.,side.y-58.)
		g.draw_line(side,mark,NAVY,2.5,true)
		disc(mark.x,mark.y,23,NAVY)
		circle(mark.x,mark.y,21,c,2.2)
		center(str(1+card.form.find(i)),mark.x-22,mark.y+8,44,21,c,"bold")
		if i==spot_id or hover:circle(r.x,r.y,35.,fade(c,.95),2.1)
	# Handwriting is the same quote seen on the reverse in the morgue.
	place(Vector2(1206.,313.),-.052)
	preload("res://world/clinic_stock.gd").crop(self,Rect2(-286.,-116.,574.,241.),not exposure and spot_id==1)
	restore()
	txt("乔氏收据    /    背面手写",965.,469.,19,SUN,"bold")
	txt(Trace.NAMES[spot_id],963.,547.,32,PAPER,"heading")
	para(Trace.LIMITS[spot_id],965.,599.,515.,23,39,PALE)
	pill("cf:clear","放回拓片" if exposure else "揭起拓片",959.,698.,232.,56.,false,true,21)
	fit("B-114    /    封存像    ·    按查验顺序编号",110.,783.,795.,20,MINT,"bold")
	fit("点选磨痕或边缘。船医卷只提供记录，没有另一枚齿模。",107.,848.,1140.,21,PALE,"bold")

func two_sources():
	var dates=mode==2
	var ship=Vector2(458.,358.)
	var port=Vector2(1162.,345.)
	var kit=g.bench.dentistry.seals
	kit.tiny_roll(ship,false,true)
	kit.tiny_dial(port,false,true,377.)
	var turn=clampf((g.time-changed)*3.6,0.,1.) if g.cfg.motion else 1.
	for n in 2:
		var x=port.x if n==0 else ship.x
		var tone=VERMILION if n==0 else SEA
		var c=SUN if n==0 else MINT
		var r=card.dates.find(n)
		var y=529.+(1.-smoothstep(.0,1.,turn))*47.*(-1. if n==0 else 1.)
		place(Vector2(x,y+107.),-.017 if n==0 else .021)
		shim(-277.,-101.,554.,208.,PULP)
		peg(.0,-82.,9.)
		txt("0"+str(1+r),-239.,-52.,20,tone,"mono")
		kit.ink_star(Vector2(227.,-54.),17.,tone,n==0)
		center(("门诊现金账" if dates else "进货联") if n==0 else ("历制换算附页" if dates else "船医用料页"),-215.,-42.,430.,22,tone,"bold")
		var line=Paper.ANSWER[n] if dates else (2 if n==0 else 1)
		center(Paper.TEXTS[n][line],-233.,16.,466.,36,NIB,"heading")
		ln(-159.,37.,159.,37.,fade(tone,.49),1.38)
		center(("就诊日，能核到日" if dates else "进货年份早于诊疗日") if n==0 else ("船时第九年，只换算到年" if dates else "合金批号，末四位不记年"),-236.,74.,472.,21,INK2)
		restore()
		ln(x-235.,y-27.,x+235.,y-27.,fade(c,.49),1.45)
		disc(x,y-27.,6.,c)
		tie(Vector2(x,y-27.),Vector2(x,y+24.),c,1.)
	var note="两地相隔约十一年。船医那一份只记到年，不能补上具体月日。" if dates else "两处都用银汞合金。进货联和船医用料页指向不同的批次。"
	center(note,125.,806.,1350.,25,MINT,"heading")
	center("两份原件分开保全，同一齿位只作查找依据。",118.,852.,1364.,20,PALE)

func draw():
	env("vaultdesk",.45)
	txt("左上第二磨牙",89.,100.,36,PAPER,"heading")
	txt("27    /    复核留底",92.,143.,19,MINT,"bold")
	if mode==0:compare()
	else:two_sources()
	# Rotate one selector across the three physical leaves of the file.
	ln(511.,104.,1081.,104.,fade(MINT,.45),1.7)
	var u=smoothstep(.0,.27,g.time-changed) if g.cfg.motion else 1.
	for j in 3:
		var x=558.+j*236.
		var hot=hit("cf:sheet:"+str(j),x-96.,46.,192.,111.)
		var c=SUN if hot else MINT if mode==j else PALE
		disc(x,104.,13.,BACK)
		circle(x,104.,10.,c,2.)
		center(HEAD[j],x-81.,78.,162.,23,c,"bold")
	var x=558.+lerpf(float(start_mode),float(mode),u)*236.
	dia(x,104.,7.,SUN)
	center(caption(card),380.,158.,840.,19,PALE)
	pill("back","返回证物册",1297.,69.,217.,56.,false,true,21)
