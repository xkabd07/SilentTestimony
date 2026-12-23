extends "res://world/worktop.gd"
# Reconstruction of three independent records, not a live hospital console.
# Each operation, including a drag, can be replayed without frame timing.
const BAY=[281.,800.,1319.]
const FILE_X=[226.,633.,1040.]
const ID=["B-05","B-07","急三"]
const FACT=["交班时复验栏空白","预留八天，未入住","计了四天加床费"]
const CLUE=["监护自检通过","临时停靠，无监护接口","监护模块离线"]
const DESCRIPTION=[
	"设备留有当晚的自检读数，空床。旁边多一道排程锁。",
	"临时转运位的底座能移动。账上能收费，这里却接不上术后监护。",
	"监护模块已经拆下，最近一条复验记录还在五月。床面能用，监护不能用。"]
const ERROR=[
	"B-05 的监护没通过复验。哪一处的模块拆下后还没装回去？",
	"预约单要求术后监护，设备当晚自检合格。再看接口和自检结果。",
	"急三只出现在加床账单上。哪一处根本没接入固定监护？"]
const TINTS=[Color("90efde"),Color("dddbff"),Color("ffca87")]
const REQUIRED=[1,2,0]
const TAG_Y=705.
const BAY_Y=421.

func begin():
	return init_state({"slots":[-1,-1,-1],"held":-1,"focus":-1,"aligned":false,"pick":-1,"sent":false})

func done(v):return v.sent

func receipt(_v):
	return "11 月 3 日　B-05 尚未复验，急三没有正式监护接口。B-07 自检合格，但当班人员不能解除预留。只申请调阅原签批，未改变真实排班。"

func attach(v,key,slot,op):
	if v.aligned or v.sent:return false
	var old_slot=v.slots.find(key)
	var displaced=v.slots[slot]
	if old_slot==slot:
		v.slots[slot]=-1
		v.held=key
		v.focus=slot
		return set_msg(v,op,"已取下 "+ID[key]+" 的记录。可以换一处。","tick")
	if old_slot!=-1:v.slots[old_slot]=displaced
	v.slots[slot]=key
	v.focus=slot
	v.held=-1
	if old_slot!=-1 and displaced!=-1:
		return set_msg(v,op,"两处记录已交换。再对照一次当晚的设备状态。","tick")
	if displaced!=-1:v.held=displaced
	var left=v.slots.count(-1)
	return set_msg(v,op,"还有 %d 份记录没放好。"%left if left else "三份记录都有了位置。核对完可以试着重放交班。","tick")

func react(v,op):
	if done(v):return false
	match op:
		"slip0","slip1","slip2":
			if v.aligned:return false
			var i=int(op.right(1))
			v.held=i if v.held!=i else -1
			return set_msg(v,op,ID[i]+"  ·  "+FACT[i]+"。点选对应位置。" if v.held!=-1 else "已放下记录。","tick")
		"bed0","bed1","bed2":
			var i=int(op.right(1))
			if v.aligned:
				v.pick=i
				return set_msg(v,op,ID[v.slots[i]]+"　"+DESCRIPTION[i],"tick")
			if v.held!=-1:return attach(v,v.held,i,op)
			v.focus=i
			if v.slots[i]!=-1:v.held=v.slots[i]
			return set_msg(v,op,DESCRIPTION[i],"tick")
		"drop00","drop01","drop02","drop10","drop11","drop12","drop20","drop21","drop22":
			return attach(v,int(op[4]),int(op[5]),op)
		"test":
			if v.aligned or v.slots.has(-1):return false
			for i in 3:
				if REQUIRED[i]!=v.slots[i]:
					v.focus=i
					v.held=-1
					return set_msg(v,op,ERROR[v.slots[i]],"fault")
			v.focus=-1
			v.held=-1
			v.aligned=true
			return set_msg(v,op,"交班记录吻合。假设只解除预留，不调设备，不加人手。哪一处才可能接床？","confirm")
		"verify":
			if not v.aligned or v.pick<0:return false
			if v.pick==1:return set_msg(v,op,"取消预留也接不上监护。急三的账单只能用来核对费用。","fault")
			if v.pick==2:return set_msg(v,op,"床空着，监护模块却还没通过复验。调度授权不能替代设备复验。","fault")
			v.sent=true
			return set_msg(v,op,receipt(v),"stamp")
	return false

func gesture(v,id,to,delta_,p):
	if not v.aligned and to in ["bed0","bed1","bed2"]:
		var k=-1
		if id in ["slip0","slip1","slip2"]:k=int(id.right(1))
		if id in ["bed0","bed1","bed2"] and id!=to:k=v.slots[int(id.right(1))]
		if k>=0:return "drop"+str(k)+to.right(1)
	return super.gesture(v,id,to,delta_,p)

func hint(v,deep):
	if done(v):return "保存本次复原，和听证席拿到的两份回执对照。"
	if v.aligned:
		if deep:return "B-07 的监护自检合格，当班人员缺的是改调权限。"
		return "点选一处，再发出调阅请求。只查手续，不会改变床位。"
	if deep:
		for i in 3:
			if v.slots[i]!=REQUIRED[i]:return ERROR[REQUIRED[i]]
	if not v.slots.has(-1):return "点「重放交班」。如需交换，按住已放好的床号，拖到另一处。"
	if v.held!=-1:return "点上方对应的床。再点一次原记录可以取消选取。"
	return "先看床旁设备，再把下方记录拖到对应位置。也能先点记录，再点床。"

func draw_state(v):
	photo("shiftfloor25",Rect2(0,0,W,H))
	var stable=v.aligned
	var completed=done(v)
	var selected=v.pick if stable else v.focus
	var question="把三份记录放回当晚的床位。" if not stable else "只解除预留，哪张床才有可能接人？"
	if completed:question="已申请调阅 B-07 当晚的预留签批。"
	fit(question,93,123,1020,27,SNOW,"heading")
	right("11 月 3 日    /    交班留影    ·    隐名副本",1018,122,486,19,DIM)
	ln(94,145,1506,145,fade(MINT,.3),1.4)
	var hand=from+dragged
	var drag=-1
	if not stable and dragged.length()>9.:
		if pressed in ["slip0","slip1","slip2"]:drag=int(pressed.right(1))
		elif pressed in ["bed0","bed1","bed2"]:drag=v.slots[int(pressed.right(1))]
	var dragging_over=-1
	for i in 3:
		var x=BAY[i]
		var idx=v.slots[i]
		var which="bed"+str(i)
		var hot=area(which,Vector2(x,402.),489.,466.,not completed)
		if hot:dragging_over=i
		var lit=i==selected or hot
		var c=RED if i==selected and v.error else (SUN if lit else TINTS[i])
		center(CLUE[i],x-235,196,470,22,c,"bold")
		if idx!=-1:
			center(ID[idx],x-171,250,342,31,SNOW,"bold")
		else:
			center("待核",x-160,248,320,19,DIM)
		var cut=66. if lit or idx>=0 else 14.
		ln(x-cut,272,x+cut,272,c,3.2)
		if lit or idx!=-1:
			var spread=.8+.2*progress() if i==selected else 1.
			var w=134.*spread
			ln(x-w,563,x+w,563,fade(DEEP,.85),48.)
			var label=FACT[idx] if idx!=-1 else "放在这里"
			if i==selected and stable:label="调阅对象   /   "+ID[idx]
			if v.error and selected==i:label="与记录冲突"
			center(label,x-w,570,2.*w,20,c,"bold")
		if i==0:
			var q=sin(elapsed*3.5) if g.cfg.motion else .0
			disc(503.,447.,9.,fade(MINT,.4+.2*q))
			disc(503.,447.,4.,LIT)
		if i==2:ln(1366,360,1366,385,fade(SUN,.87),5.)
	gradient(0,610,W,155,fade(DEEP,.0),fade(DEEP,.94))
	if not stable:
		for i in 3:
			var x=FILE_X[i]
			var at=Vector2(x,TAG_Y)
			var hot=area("slip"+str(i),at,374,82,true)
			var placed=v.slots.has(i)
			var selected_file=hot or v.held==i or drag==i
			var c=SUN if selected_file else MINT if placed else PALE
			ln(x-176,663,x+176,663,fade(c,.95 if selected_file else .5),2.)
			fit(ID[i],x-171,715,91,25,c,"bold")
			fit(FACT[i],x-70,714,251,20,c if placed else PAPER)
			if placed:ln(x-164,731,x-108,731,MINT,2.4)
		if not v.slots.has(-1):
			route_tag("test","重放交班",Vector2(1396,TAG_Y),246.)
		else:
			center("已放回    %d / 3"%(3-v.slots.count(-1)),1263,713,261,21,MINT,"bold")
		if drag>=0:
			var endpoint=Vector2(BAY[dragging_over],BAY_Y) if dragging_over>=0 else hand
			g.draw_line(from,endpoint,fade(SUN,.74),2.2,true)
			disc(hand.x,hand.y,39.,fade(DEEP,.93))
			center(ID[drag],hand.x-65,hand.y+7,130,20,SUN,"bold")
		elif v.held==-1 and v.slots.count(-1)==3 and v.focus==-1 and pressed=="":
			# Rehearse on a separate unnumbered copy in the free space
			# beside the records. Never imply a match to a real bed.
			rehearsal()
	else:
		fit("只调阅签批记录，不会更改医院的排班。" if not completed else "设备、排程、占用记录已随申请保存。",94,717,826,23,LIT)
		if not completed and selected!=-1:route_tag("verify","申请调阅   "+ID[v.slots[selected]],Vector2(1300,TAG_Y),375.)
		elif not completed:right("点选上方一处",1002,712,477,21,SUN)

func rehearsal():
	var t=fposmod(elapsed,4.8) if g.cfg.motion else 3.65
	var u=smoothstep(.62,1.94,t)
	var press=smoothstep(.12,.49,t)*(1.-smoothstep(1.96,2.31,t))
	var a=Vector2(1322.,727.)
	var b=Vector2(1444.,612.)
	var p=a.lerp(b,u)-Vector2(20.,13.)*sin(PI*u)
	var ink=fade(MINT,1.-smoothstep(4.05,4.75,t))
	rect(1228,581,303,176,fade(DEEP,.91))
	txt("操作示范",1246,613,16,PALE)
	center("床位",b.x-55,b.y+7,110,18,ink,"bold")
	ln(b.x-43,b.y+16,b.x+43,b.y+16,ink,2.)
	ln(a.x-42,a.y+13,a.x+42,a.y+13,fade(MINT,.51),2.)
	if t<2.43:
		center("记录",a.x-47,a.y+4,94,18,fade(PAPER,1.-u))
		if press>.03:
			g.draw_line(a,p,fade(SUN,.48*press),2.,true)
			disc(p.x,p.y,17.,fade(DEEP,press))
		circle(p.x,p.y,18.-6.*press,fade(SUN,.93),2.8)
		fit("按住记录" if t<.65 else ("移到床位" if t<1.86 else "松开"),1246,656,113,19,SUN,"bold")
	else:
		if t<3.45:circle(b.x,b.y,20.+22.*smoothstep(2.43,3.41,t),fade(LIT,1.-smoothstep(2.45,3.4,t)),2.)
		txt("也可以依次点选",1246,661,18,SUN)
		txt("① 记录     ② 床位",1246,713,19,LIT,"bold")
