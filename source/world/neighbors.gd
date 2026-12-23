extends "res://world/binder.gd"
# Local controls shared only by the six objects of the two neighbourhood jobs.
# All gestures have a second path via direct activation (keyboard, pad, accessibility).
const COUNTER=["rpreceipt","rpcounter","rpadd"]
const KITCHEN=["rlplate","rlstub","rlcab"]
const OP={
	"rpreceipt":["thread","seal","line","signature"],
	"rpcounter":["original","feed","scope","duration"],
	"rpadd":["rim","lift","align","blank"],
	"rlplate":["wipe","stairs","upstairs","pharmacy"],
	"rlstub":["unpin","fold","recipient","repeat"],
	"rlcab":["small","label","clasp","lid","empty1","empty2"]}
const TRAVEL={
	"thread":Vector2(-45,-223),"seal":Vector2(382,0),"line":Vector2(302,-6),
	"feed":Vector2(0,349),"scope":Vector2(-106,0),
	"lift":Vector2(0,-174),"align":Vector2(-383,0),
	"wipe":Vector2(192,-22),"stairs":Vector2(240,-206),
	"unpin":Vector2(0,-110),"fold":Vector2(0,227),
	"label":Vector2(274,0),"clasp":Vector2(0,82),"lid":Vector2(0,-315)}
const HELP={
	"rpreceipt":"捏红线抽出防潮夹，横着滑开夹口。在留存联上沿旧墨横线从左向右读，再查签字。",
	"rpcounter":"取首打层，拉下原副联。向左拨开限读片，核对保管项目，不要拿通知代替首打。",
	"rpadd":"从灰片的圆角着手。提起裁片，在两道退墨缺口间套合影印层。查检修项目下的原纸。",
	"rlplate":"拂开牌前的积雨，顺楼梯找二层新号，再看对街一层的药铺。",
	"rlstub":"放松票夹再展开下面那一折。找手写的收件人，随后看另一晚谁签了字。",
	"rlcab":"小份的盒盖压着两层条。向右拨开旧条，松扣、掀盖，检查末两格有无交付痕迹。"}
const MISS={
	"thread":"朝袋口抽。线结还卡在防潮衬里，别把提梁一起扯出来。",
	"seal":"横着拨开挡边。半开时夹口仍会咬住纸。",
	"line":"沿着旧横线走到右边的回钩。找断墨和重新落笔的地方。",
	"feed":"再拉长一点，让首打联下方的家属栏完全露出来。",
	"scope":"沿槽向左推。要看到签字指定的项目。",
	"lift":"只提起灰色影印层。圆角下还有字。",
	"align":"两道回墨缺口仍然错开。把灰片移到左边原签的同一笔上。",
	"wipe":"顺着水沿往右抹，留意十字左边有没有笔画。",
	"stairs":"沿着扶手向右上走到拐角，楼梯下还有一层。",
	"unpin":"先向上推开票夹。卡舌没有完全退出。",
	"fold":"把下边的折页拉到底。要查的是谁签的字。",
	"label":"顺夹轨向右滑，直到旧条底下的字完全露出。",
	"clasp":"先松掉扣住下半盒的双齿，再提耳。",
	"lid":"托住陶耳向上翻足半圈，露出藏在盖里的小联。"}
var copies
var fee
var meal
var grabbed=""
var start=Vector2.ZERO
var delta=Vector2.ZERO
var amount=.0
var hold=.0
var last=""
var age=.0

func _init(owner_game):
	super(owner_game)
	copies=preload("res://world/job_copy.gd").new(g)
	fee=preload("res://world/fee_window.gd").new(g)
	meal=preload("res://world/meal_window.gd").new(g)

func known(id):
	return OP.has(id)

func on():
	var s=g.s
	return s.get("chapter","")=="001" and s.get("bag",{}).get("tool","")=="slip" and known(s.get("temp",{}).get("pending",""))

func key():
	return g.s.temp.pending

func expected():
	var q=OP[key()]
	var step=int(g.s.bag.step)
	return q[step] if step>=0 and step<q.size() else ""

func valid(s,beat):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if not b.has("handling"):return true
	var id=s.get("temp",{}).get("pending","")
	if s.get("chapter")!="001" or not known(id) or b.get("tool")!="slip" or beat.type!="field":return false
	var ok=false
	for e in beat.spots:
		if e.id==id:ok=true
	var h=b.handling
	if not ok or not h is Dictionary or h.get("id")!=id:return false
	if typeof(b.get("step"))!=TYPE_INT or b.step<0 or b.step>OP[id].size():return false
	if not h.get("examined") is Array or not h.get("slips") is Array:return false
	if typeof(h.get("other"))!=TYPE_BOOL or typeof(h.get("law"))!=TYPE_BOOL:return false
	if h.other and (id!="rlcab" or b.step!=0):return false
	return true

func start_object():
	if not on():return
	var b=g.s.bag
	if not b.has("handling"):
		b.handling={"id":key(),"examined":[],"slips":[],"other":false,"law":false}
		# A 0.13 save from the generic flip page contains no observations yet.
		b.step=0
		b.note=""
		b.wrong=.0
		b.align=.0
	reset()

func reset():
	grabbed=""
	delta=Vector2.ZERO
	amount=.0
	age=.0
	hold=.0
	last=""

func ready():
	return on() and g.s.bag.has("handling") and int(g.s.bag.step)==OP[key()].size()

func update(dt):
	age+=dt
	hold=maxf(.0,hold-dt)
	if g.down=="" and grabbed!="":
		grabbed=""
		amount=.0

func begin(id,at):
	if not id.begins_with("nh:"):return
	var part=id.trim_prefix("nh:")
	if part!=expected() or not TRAVEL.has(part):return
	start=at
	amount=.0
	delta=Vector2.ZERO
	grabbed=part

func move(id,at):
	if grabbed=="" or id!="nh:"+grabbed:return
	var v=TRAVEL[grabbed]
	delta=at-start
	var old=amount
	amount=clampf(delta.dot(v)/v.length_squared(),0.,1.)
	if floori(old*6.)!=floori(amount*6.):
		if grabbed in ["label","seal","scope","feed"]:g.sound.fx("tick",.14,1.05+.25*amount)
		elif grabbed=="wipe":g.sound.fx("water",.12,1.42)
		else:g.sound.fx("paper",.13,1.+.2*amount)

func drop(id,at):
	if grabbed=="" or id!="nh:"+grabbed:return false
	move(id,at)
	var pick=grabbed
	var v=TRAVEL[pick]
	var fraction=delta.dot(v)/v.length_squared()
	var side=absf(delta.cross(v))/v.length()
	var drag=delta.length()>8.
	var good=fraction>=.72 and side<maxf(92.,v.length()*.76)
	if pick=="align":good=fraction>=.88 and fraction<=1.14 and side<54.
	grabbed=""
	amount=.0
	if drag and not good:
		refuse("travel_"+pick,MISS[pick])
	else:
		click(id)
		# A full drag already showed the motion. Continue from the released pose.
		if drag:hold*=1.-clampf(fraction,0.,1.)
	return true

func refuse(code,why):
	var b=g.s.bag
	if not b.handling.slips.has(code):
		b.handling.slips.append(code)
		g.bench.wrong(why)
	else:
		b.note=why
		b.wrong=1.43
		g.sound.fx("fault",.39)
		g.checkpoint()

func click(id):
	if not id.begins_with("nh:") or not on():return
	var part=id.trim_prefix("nh:")
	var b=g.s.bag
	var h=b.handling
	b.note=""
	b.wrong=.0
	if part=="law":
		h.law=not h.law
		g.sound.fx("paper",.37)
		g.checkpoint()
		return
	if part=="other" and key()=="rlcab" and b.step==0:
		h.other=not h.other
		if not h.examined.has(part):h.examined.append(part)
		g.sound.fx("bowl",.5,1.18 if h.other else .86)
		g.reset_focus()
		age=.0
		g.checkpoint()
		return
	if part!=expected():
		if key() in COUNTER:fee.missed(self,part)
		else:meal.missed(self,part)
		return
	if h.other:return
	h.law=false
	b.step+=1
	age=.0
	last=part
	hold=(.72 if part=="lid" else .41) if g.cfg.motion else .0
	h.examined.append(part)
	g.sound.fx({"thread":"feestring","seal":"feeclip","line":"pencil","feed":"feeprint","scope":"feeclip","lift":"leafup","align":"link","wipe":"rainwipe","stairs":"shift","unpin":"feeclip","fold":"paper","small":"bowl","label":"leafup","clasp":"mealclick","lid":"mealrise"}.get(part,"ink"),.78)
	g.reset_focus()
	g.checkpoint()

func blend(action):
	if grabbed==action:return amount
	if action==last and hold>0.:
		var span=.72 if action=="lid" else .41
		return smoothstep(.0,span,span-hold)
	return 1. if g.s.bag.handling.examined.has(action) else 0.

func draw():
	if key() in COUNTER:fee.draw(self)
	else:meal.draw(self)

func room(id,r,shade,sec):
	if id=="mealport":meal.room(r,shade,sec)
	elif id=="feeport":fee.room(r,shade,sec)

func label():
	return {"rlplate":"标出两扇门","rlcab":"收录盖内表","rlstub":"收录回执","rpreceipt":"留存手写联","rpcounter":"附首打留存","rpadd":"截取底纹"}.get(key(),"收录")

func guide(title,desc,context,explain,x=1120.,width=395.):
	var b=g.s.bag
	var h=b.handling
	var n=OP[key()].size()
	gradient(x-103,123,108,614,fade(BACK,0.),fade(BACK,.81),true)
	rect(x+5.,123,1600.-x,614,fade(BACK,.81))
	gradient(x-8,93,1610-x,30,fade(BACK,.0),fade(BACK,.76))
	gradient(x-8,737,1610-x,45,fade(BACK,.76),fade(BACK,.0))
	x+=22
	txt("望津    /    "+("收费复核" if key() in COUNTER else "柳塘巷"),x,191,18,MINT,"bold")
	var status="已核" if ready() else "%02d   /   %02d"%[b.step+1,n]
	right(status,x+width-156,191,156,17,SUN,"bold")
	for j in n:
		var u=width/n
		ln(x+u*j,218,x+u*j+u-6,218,SUN if j<b.step else MINT if j==b.step else LINE,3.)
	fit(title,x-1,291,width,34,PAPER,"heading")
	para(desc,x,352,width-5,22,37,PALE,"ui",4)
	ln(x,493,x+width,493,fade(PALE,.41))
	if h.law:
		para(explain,x,531,width,19,30,PAPER,"ui",5)
	else:
		para(context,x,534,width,20,31,SUN,"ui",4)
	var hit_=hit("nh:law",x-1,657,width,56)
	dia(x+11,685,8,MINT,hit_ or h.law)
	fit("收起注解" if h.law else "物件注解",x+36,692,width-33,20,LIT,"bold")
	if b.note=="" and not ready():fit("可直接点按实物  ·  方向键或手柄选部位，确认操作",247,843,940,18,PALE)

func signal_at(id,p,r=28.,tint_c=SUN):
	var hot=hit("nh:"+id,p.x-r,p.y-r,2*r,2*r)
	mark_at(id,p,r,hot,tint_c)
	return hot

func mark_at(id,p,r,hot,tint_c=SUN):
	if not g.cfg.help and not hot:return
	var alpha=.92 if hot else .65
	var spin=sin(age*3.)*.16 if g.cfg.motion else .0
	for k in [0,1]:
		g.draw_arc(p,r+(1.-cos(age*3.) if g.cfg.motion else 0.),spin-.87+PI*k,spin+.87+PI*k,18,fade(DEEP,.61),5.,true)
		g.draw_arc(p,r+(1.-cos(age*3.) if g.cfg.motion else 0.),spin-.87+PI*k,spin+.87+PI*k,18,fade(tint_c,alpha),2.6,true)

