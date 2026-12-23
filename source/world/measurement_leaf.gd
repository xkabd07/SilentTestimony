extends "res://world/kitchen_log.gd"
# A dry, removable thread runs above the measured page. Only the review
# cursor is persistent. No value written on Bai's original can be changed.
const STATUS="001.delta_review"
const WATER="001.waterline"
const ORIGIN=Vector2(-214.,-46.)
const SCALE=1.188
const VELVET=Color("102036")
const AMBER=Color("f9cd8f")
const LOAM=Color("693233")
const INDIGO=Color("153f62")
const TEA=Color("136953")
const PICK=[
	Rect2(314.,173.,155.,57.),
	Rect2(675.,294.,106.,51.),
	Rect2(834.,294.,106.,51.),
	Rect2(734.,362.,95.,53.),
	Rect2(839.,362.,151.,53.),
	Rect2(674.,443.,331.,64.),
	Rect2(1016.,294.,114.,51.)]
const NAMES=["九月旧数","初测","复测","本月约数","估读误差","管段图","读差"]
const TITLES=["两次相差多少？","比上月多了多少？","误差写在哪儿？","水压取自哪里？","纸本已复核"]
const WHAT=[
	"找到十月十三日这次落尺的两笔原数。把其中一笔拖到另一笔，或依次轻点。",
	"上月只留了一位小数。用它跟本月记下的约数相连，看看凹口深了多少。",
	"纸上哪一笔提醒你，即使两次读得很接近，陶足也未必贴得一样稳？点那一笔。",
	"找到白序标记住区水压来源的地方。注意，水压和凹口的深度用了两种记录。",
	"初测和复测相差 0.04 毫米。与九月比，凹口约深了半毫米。纸上保留了贴合带来的误差。"]
const MORE=[
	"斜线前后，两次落尺。",
	"把左页的 1.5 连到右页的 2.0。",
	"看约数后面带有 ± 的一段。",
	"找底下那段带两道界线的管子。",
	"收线后仍可随时回看本页。"]
const RESULT=[
	"1.98 和 2.02 相差 0.04 毫米。这只说明两次读数有多接近。",
	"旧页只写了约 1.5。这次约 2.0。两个月相差约 0.5 毫米。",
	"± 0.1 毫米是现场估计的误差。两次读数很接近，也可能都偏向同一边。",
	"住区只报整段的水压。它不能告诉你，三号接头这一点有没有渗水。"]
var rank=0
var origin_rank=0
var chalk=-1
var pressed=-1
var start=Vector2.ZERO
var point=Vector2.ZERO
var slid=false
var error=""
var help=false
var remembered=false
var archive_copy=false
var verdict=""
var moment=.0
var rejected=0
var selected=0
var replay=false

static func pair_ok(x):
	if not x is Array or x.size()!=2:return false
	for i in 2:
		if typeof(x[i]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(x[i])):return false
		if not is_equal_approx(float(x[i]),1.98 if i==0 else 2.02):return false
	return true

static func permitted(s,ch,entry):
	if ch!="001" or not entry is Dictionary or entry.get("id")!="delta":return false
	if not s.get("flags") is Dictionary or not pair_ok(s.flags.get("001.gauge")):return false
	if s.get("chapter","")=="001":
		if s.get("beat",-1)<3 or (s.beat==3 and s.get("line",0)<2):return false
	if entry.has("measures"):
		var m=entry.measures
		if not m is Dictionary or not pair_ok(m.get("pair")):return false
		if m.get("month")!=9 or m.get("seat")!=3 or m.get("previous")!=1.5 or m.get("estimate")!=.1:return false
		return m.get("witness") is bool and m.witness==(s.flags.get(WATER,false)==true)
	return true

static func valid(s):
	# Leave pre-measurement saves alone. A sheet with a recorded exercise
	# must correspond to the player's own readings in the current or prior book.
	var rank2=s.flags.get(STATUS,0)
	if not rank2 is int or rank2<0 or rank2>4:return false
	var book=s.ev if s.chapter=="001" else s.ledger.get("001",{})
	if not book is Dictionary:return false
	var e=book.get("delta",{})
	if not e is Dictionary:return false
	if rank2==0 and not e.has("measures"):return true
	var when=s.duplicate()
	if rank2==0 and s.chapter=="001" and s.beat>=2:
		# Sealed immediately on returning the tool, readable only after writing.
		when.beat=3
		when.line=2
	return permitted(when,"001",e)

static func journal(s,prev,reads):
	if not s.ev.has("delta") or not pair_ok(reads) or not is_equal_approx(float(prev),1.5):return
	s.ev.delta.measures={"month":9,"previous":prev,"seat":3,"pair":reads.duplicate(),"estimate":.1,"witness":s.flags.get(WATER,false)==true}

func begin(s,ch,entry):
	if not permitted(s,ch,entry):return false
	archive_copy=not entry.has("measures")
	var pair=entry.measures.pair if not archive_copy else s.flags["001.gauge"]
	annotate(float(pair[0]),float(pair[1]))
	remembered=not archive_copy and entry.measures.get("witness")==true
	var done=s.flags.get(STATUS,0)
	rank=done if done is int and done in [0,1,2,3,4] else 0
	origin_rank=rank
	if rank>0:verdict=RESULT[rank-1]
	moment=g.time
	return true

func fail(txt1):
	error=txt1
	chalk=-1
	verdict=""
	rejected+=1
	help=false
	g.sound.fx("fault",.34,.94)
	moment=g.time

func info(i):
	if i==4:return "± 0.1 是贴合误差，不能当成另一次落尺。"
	if i==5:return "那条横线记的是住区管段，没有量凹口。"
	if i==6:return "0.04 是相减的结果。回头找产生它的两笔数。"
	if rank==0:return "这是按月记的约数。找同一天、同一个凹口的两次原读数。"
	if rank==1:return "这是一次落尺。要跨月比较，得把两个月都能支持的位数留下。"
	if rank==2:return "原读数能多写一位，现场贴合的精度却没那么高。"
	return "这里记的是凹口尺寸。水压的来源画在另一行。"

func allowed(i):
	return i in [1,2] if rank==0 else i in [0,3] if rank==1 else i==4 if rank==2 else i==5 if rank==3 else false

func advance():
	if rank>=4:return
	error=""
	help=false
	chalk=-1
	verdict=RESULT[rank]
	rank+=1
	moment=g.time
	g.reset_focus()
	g.sound.fx("ink",.74,1.04)
	if rank>origin_rank:
		origin_rank=rank
		g.s.flags[STATUS]=rank
		g.checkpoint()
		if rank==4:
			g.files.earn("scale")
			g.sound.fx("clue",.61,.92)

func choose(i):
	if i<0 or i>=PICK.size() or rank==4:return
	selected+=1
	if rank<2:
		if chalk==-1:
			chalk=i
			error=""
			g.sound.fx("tick",.41,1.08)
		elif chalk==i:
			chalk=-1
			g.sound.fx("paper",.32)
		elif allowed(i) and allowed(chalk):advance()
		else:fail(info(chalk if not allowed(chalk) else i))
	elif allowed(i):advance()
	else:fail(info(i))

func click(id):
	if id=="ml:clue":
		help=not help
		g.sound.fx("paper",.4)
		return
	if id=="ml:again":
		rank=0
		replay=true
		verdict=""
		clear()
		g.reset_focus()
		g.sound.fx("paper",.61)
		return
	if id=="ml:off":
		clear()
		g.sound.fx("tick",.41,.8)
		return
	if id.begins_with("ml:mark") and id.trim_prefix("ml:mark").is_valid_int():choose(int(id.trim_prefix("ml:mark")))

func clear():
	chalk=-1
	pressed=-1
	slid=false
	help=false
	error=""

func track(id,where):
	if not id.begins_with("ml:mark") or not id.trim_prefix("ml:mark").is_valid_int():return
	if int(id.trim_prefix("ml:mark")) not in range(PICK.size()):return
	if pressed<0:
		start=where
		pressed=int(id.trim_prefix("ml:mark"))
	slid=slid or where.distance_to(start)>10.
	point=where

func finish_drag(id,dest):
	var held_mark=pressed
	pressed=-1
	if not id.begins_with("ml:mark") or not slid:return false
	slid=false
	if held_mark<0:return true
	if rank>=2:
		if dest==id:choose(held_mark)
		return true
	if not dest.begins_with("ml:mark"):
		chalk=held_mark
		error="松在线外了。再点一次起笔处就能收线。"
		return true
	var next=int(dest.trim_prefix("ml:mark"))
	if next==held_mark:
		chalk=-1
		return true
	chalk=held_mark
	choose(next)
	return true

func pin(i):
	var q=PICK[i]
	return Vector2(q.get_center().x,q.end.y-2.)

func curve(a,b,col,f=1.,bend=26.):
	var points=PackedVector2Array()
	var sag=minf(a.distance_to(b)*.144,bend)
	for i in 41:
		var t=i/40.*f
		points.append(a.lerp(b,t)+Vector2(.0,sag*4.*t*(1.-t)))
	if f<.001:return
	path(points,fade(col,.33),4.2)
	path(points,col,1.56)
	for p in [a,points[-1]]:
		disc(p.x,p.y,4.9,col)
		disc(p.x-1.,p.y-1.,1.7,PULP)

func month_thread(f):
	# Lay a slack strand along the binding, well clear of the actual numerals.
	if f<.001:return
	var a=pin(0)
	var corner=Vector2(623.,270.)
	var lower=Vector2(661.,409.)
	var b=pin(3)
	var pts=PackedVector2Array()
	for j in 73:
		var u=float(j)/72.*f
		if u<.42:
			pts.append(a.bezier_interpolate(Vector2(502.,242.),Vector2(602.,208.),corner,u/.42))
		elif u<.73:
			pts.append(corner.bezier_interpolate(Vector2(635.,306.),Vector2(626.,385.),lower,(u-.42)/.31))
		else:
			pts.append(lower.bezier_interpolate(Vector2(680.,422.),Vector2(743.,429.),b,(u-.73)/.27))
	path(pts,fade(TEA,.32),4.)
	path(pts,TEA,1.7)
	for p in [a,pts[-1]]:
		disc(p.x,p.y,4.9,TEA)
		disc(p.x-1.,p.y-1.,1.7,PULP)

func code_ink():
	original_margin(ORIGIN,SCALE)
	txt("读差",1030.,291.,17,fade(GRAPHITE,.92),"serif")
	txt("住区管段",905.,482.,20,fade(GRAPHITE,.86),"serif")
	for row in lines:
		if row[4]>=stages[2]:break
		if row[3]>.0:path([row[0],row[1]],row[2],row[3])

func links():
	var u=smoothstep(.0,.48,g.time-moment) if g.cfg.motion else 1.
	if rank>=1:curve(pin(1),pin(2),INDIGO,u if rank==1 else 1.,11.)
	if rank>=2:month_thread(u if rank==2 else 1.)
	if rank>=3:
		var p=pin(4)
		ln(p.x-52.,p.y,p.x+52.,p.y,LOAM,2.8)
		dia(p.x,p.y,4.8,LOAM)
	if rank>=4:
		for x in [746.,875.]:dia(x,495.,5.,INDIGO)
		ln(746.,495.,875.,495.,INDIGO,1.6)
	if rank==4:return
	var original=pressed if pressed>=0 and slid and rank<2 else chalk
	for i in PICK.size():
		var q=PICK[i]
		var p=ORIGIN+q.position*SCALE
		var hovered=hit("ml:mark"+str(i),p.x,p.y,q.size.x*SCALE,q.size.y*SCALE)
		var h=pin(i)
		var is_marked=hovered or original==i
		var tone=TEA if help and allowed(i) else LOAM if is_marked else INDIGO
		var strong=help and allowed(i) or is_marked
		if strong:
			ln(q.position.x+4.,h.y,q.end.x-4.,h.y,tone,2.1)
			circle(h.x,h.y,8.2,tone,1.6)
		else:
			dia(h.x,h.y,4.4,fade(tone,.82),false)
	if original>=0:
		var p=g.center_for(g.focus_id) if g.keyboard else point if slid else g.mouse
		var v=(p-ORIGIN)/SCALE
		var at=Vector2(clampf(v.x,212.,1139.),clampf(v.y,111.,610.))
		if pin(original).distance_to(at)>14.:curve(pin(original),at,LOAM,1.,18.)

func draw():
	var tone=Color("92e3dd")
	photo("metrology",Rect2(.0,.0,W,H),Color("677087"))
	g.draw_set_transform(ORIGIN,.0,Vector2.ONE*SCALE)
	draw_tex("waterleaf20",0.,0.,1672.,941.)
	code_ink()
	links()
	restore()
	gradient(.0,.0,W,196.,fade(BACK,.99),fade(BACK,.0))
	gradient(.0,.0,W,124.,fade(BACK,.79),fade(BACK,.0))
	gradient(.0,787.,W,113.,fade(BACK,.0),fade(BACK,.62))
	gradient(1111.,.0,95.,H,fade(BACK,.0),fade(BACK,.97),true)
	gradient(1206.,.0,394.,H,fade(BACK,.97),fade(VELVET,.99),true)
	txt("白序的纸本     /     三号接头",80.,66.,24,PAPER,"heading")
	txt("随卷旧页" if archive_copy else "收线练习" if replay else "检视副本",1212.,77.,19,AMBER,"bold")
	pill("back","合起    ESC",1362.,44.,167.,49.,false,true,18)
	for i in 4:
		ln(1211.+81.*i,178.,1279.+81.*i,178.,tone if i<rank else AMBER if i==rank else Color("485269"),3.6)
	fit(TITLES[rank],1209.,247.,321.,29,SNOW,"heading")
	para(WHAT[rank],1212.,305.,310.,21,35,PAPER,"ui",6)
	if rank<4:
		if help:para(MORE[rank],1212.,513.,310.,20,33,AMBER,"bold",4)
		if chalk!=-1:pill("ml:off","收回这根线",1211.,649.,309.,50.)
		pill("ml:clue","收起提示" if help else "看提示",1211.,733.,309.,57.)
	elif remembered:
		para("在阀上见过的两处也记得清楚。上游的铜针仍顶着，下游的叶轮已经停了。",1212.,516.,308.,20,33,AMBER,"bold",6)
	if rank==4:pill("ml:again","重新比一遍",1211.,733.,309.,57.)
	var response=error if error!="" else verdict
	if response=="":response="细线只挂在纸面上，不改动白序的笔迹。"
	var title="再看一眼" if error!="" else "复核" if rank else "复查方法"
	var accent=LOAM if error!="" else INDIGO
	ln(552.,617.,1111.,617.,fade(accent,.45),1.65)
	dia(552.,617.,4.1,accent)
	txt(title,552.,658.,20,accent,"bold")
	para(response,552.,704.,555.,23,36,GRAPHITE,"bold",3)

