extends "res://world/worktop.gd"
# Three independent predicates. No outcome assigns a clinical intervention.
const XPOS=[358.,800.,1242.]
const NAMES=["B–05","B–07","急三"]
const RAIL=["占用","设备","放行"]
const INFO=[
	["空置","空置","曾加床等待"],
	["报修待复验","监护设备可用","非正式监护床"],
	["停止接收","术后预约保留","账联仍在计费"]]
const CHECK=[
	"占用层只能说明看到的床位状态。急三的收费联不会自动变成接收证明。",
	"B–05 报修叉没划掉。B–07 的监护设备当时可以使用。",
	"当班人不能自行解除 B–07 的保留。急三的收费日也不能代表患者仍在床上。"]
const DETAILS=[
	"十字片还扣着。交班标不接收，11 月 3 日没有复验回执。",
	"双扣下有连续八日的预约。11 月 3 日落在其中，当班人无权拆掉保留。",
	"展开的是临时加床账联。舒芸曾在这里等过，没有登记为正式术后监护位。"]
const COLORS=[Color("ffd2a1"),Color("aef5f4"),Color("edc1ca")]
const SLOTS=[318.,800.,1282.]
func begin():
	return init_state({"layer":-1,"counted":0,"read":0,"chosen":-1,"reported":false})
func done(v):return v.reported
func receipt(_v):return "B–05 空置待复验。B–07 空置、设备可用，受八日预留限制。急三账联不足以证明有正式床。调取 B–07 授权。"
func set_ready(v):return v.counted==7 and v.read==7
func react(v,op):
	match op:
		"rail0","rail1","rail2":
			if done(v):return false
			var i=int(op.right(1))
			v.layer=i
			v.counted|=1<<i
			return set_msg(v,op,CHECK[i],"tick")
		"tag0","tag1","tag2":
			if done(v):return false
			var i=int(op.right(1))
			if set_ready(v):
				v.chosen=i
				return set_msg(v,op,DETAILS[i],"paper")
			v.read|=1<<i
			return set_msg(v,op,DETAILS[i],"tick" if i!=2 else "paper")
		"verify":
			if not set_ready(v) or done(v) or v.chosen<0:return false
			if v.chosen!=1:
				return set_msg(v,op,"B–05 需要设备复验。调度解除保留也不能修好它。" if v.chosen==0 else "加床收费只能追到结算。先找一张设备能用却没有放行的正式床。","fault")
			v.reported=true
			return set_msg(v,op,receipt(v),"stamp")
	return false
func hint(v,deep):
	if done(v):return "调阅授权记录，不改动任何真实床位。"
	if v.counted!=7:return "把底下的铜滑钮移过三处。"+("还缺「"+RAIL[[0,1,2].filter(func(i):return not (v.counted&(1<<i)))[0]]+"」这一层。" if deep else "也可以直接点每层的名字。")
	if v.read!=7:return "拉开还没有白点的床夹，看原来留下的标记。"
	if deep:return "选 B–07。设备可用却保留了八天，需调出作出保留的原签。"
	return "哪张床设备可用，却要另查解除保留的权限？选床夹，再发出调阅。"
func nearest(x):
	return "rail0" if x<559 else "rail1" if x<1041 else "rail2"
func gesture(v,id,to,d,p):
	if id.begins_with("rail") or id=="grip":return nearest(p.x)
	if id.begins_with("tag"):return id
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="grip":return nearest(p.x)
	return super.filter_click(v,id,p)
func mechanism(v,i):
	var label="tag"+str(i)
	var p=Vector2(XPOS[i],338)
	var h=area(label,p,339,342,not v.reported)
	var seen=v.read&(1<<i)
	var was=old.get("read",0)&(1<<i)
	var expose=lerpf(1. if was else .0,1. if seen else .0,progress())
	expose=maxf(expose,move_of(label,Vector2(0,102)))
	var line=COLORS[v.layer] if v.layer>=0 else PAPER
	var chosen=v.chosen==i
	orbit(p,151,LIT if seen else SUN,.9 if h or chosen else .52)
	if chosen:
		circle(p.x,p.y,163,SUN,4.2)
		for j in 4:
			var m=p+Vector2.from_angle(j*PI*.5+PI*.25)*164.
			dia(m.x,m.y,7.,SUN)
	var z=(1.-expose)*.11
	var pos=p+Vector2(0,-26.+z*84.)
	if i==0:
		piece("bedleaves22",i,pos,198.,-expose*.42)
		if expose>0.:
			place(pos+Vector2(19.,.0),.165*expose,expose)
			edge(-79,-18,158,36,7,PULP,EDGE)
			center("待 复 验",-73,7,146,20,VERMILION,"bold")
			restore()
	elif i==1:
		if expose>0.:
			for j in range(8):
				var a=(j-3.5)*.247
				var point=p+Vector2.from_angle(a-PI*.5)*112.*expose
				place(point,a,.9)
				edge(-12,-20,25,60,6,PULP if j%2==0 else Color("b4cdcd"),BRONZE)
				ln(-6,-12,6,-12,SEA,2.)
				restore()
		piece("bedleaves22",i,pos+Vector2(-15.,32.)*expose,222.)
		if expose>.7:note_on(p+Vector2(0.,14.),"预留 8 日",131,SUN)
	else:
		if expose>0.:
			place(pos+Vector2(-42.*expose,18.),-.16,expose)
			shim(-59,-83,149,129,PULP)
			center("加床",-46,-50,123,19,UMBER,"bold")
			ln(-41,-39,70,-39,EMBOSS,1.7)
			center("账联",-44,-8,123,18,TINT)
			restore()
		piece("bedleaves22",i,pos+Vector2(37.*expose,38.*expose),224.,.31*expose)
	optic_mark(p+Vector2(0.,93.),16,LIT if seen else SUN,bool(seen))
	center(NAMES[i],p.x-84,p.y-111,168,23,PALE,"bold")
	if v.layer>=0:
		center(INFO[v.layer][i],p.x-143,p.y+73,286,21,line,"bold")
	if h and not seen:arrow(p.x+108,p.y,BRONZE,1.12)
func draw_state(v):
	env("berthstation22")
	gradient(0,0,W,143,fade(DEEP,.87),fade(DEEP,.0))
	for i in 3:mechanism(v,i)
	for i in 3:
		var on=i==v.layer
		var label=RAIL[i]+"层"
		var p=Vector2(SLOTS[i],610.)
		var hot=area("rail"+str(i),p,249,68,not done(v))
		var ink=COLORS[i] if on or hot else PALE
		var view=bool(v.counted&(1<<i))
		center(label,p.x-74,p.y+10,148,22,ink,"bold")
		optic_mark(p+Vector2(-68.,2.),12,ink,view)
		ln(p.x+60.,p.y+12,p.x+60.,p.y-9,ink,2.)
	var a=int(old.get("layer",v.layer))
	var x=lerpf(173. if a<0 else SLOTS[a],173. if v.layer<0 else SLOTS[v.layer],progress())
	if (pressed.begins_with("rail") or pressed=="grip") and dragged.length()>7:x=clampf(from.x+dragged.x,204.,1360.)
	ln(179,662,1421,662,INK,19.)
	ln(179,660,1421,660,BRONZE,2.)
	for i in 3:disc(SLOTS[i],660,5.5,PALE)
	place(Vector2(x,661))
	edge(-40,-16,80,32,11,BRONZE,SNOW)
	for i in range(-4,5):ln(i*6,-9,i*6,9,EDGE,1.4)
	restore()
	if area("grip",Vector2(x,661),89,55,not done(v)):circle(x,661,30,LIT,1.3)
	if not set_ready(v):
		center("11 月 3 日    /    空置、设备、调度分别核对    ·    点击床夹展开原记号",156,736,1288,21,PAPER,"bold")
	else:
		fit("哪一床还需调取保留授权？",203,738,587,23,SUN,"bold")
		if v.chosen>=0 and not done(v):route_tag("verify","调阅   "+NAMES[v.chosen],Vector2(1191,725),318)
		else:right("调阅已记录" if done(v) else "点上方三枚床夹之一",850,735,551,21,MINT)
func key_action(v,id):
	if id=="grip":return "rail"+str((v.layer+1)%3)
	return super.key_action(v,id)
