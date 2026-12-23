extends "res://ui/ink.gd"
# Distances in cm. Minutes measured from 10:00. The preview and dispatch
# use the same capacities, arrivals and clean-up delay.
const SKY=Color("123448")
const STRAW=Color("ffda94")
const BLOCK=Color("ffab91")
const SRC=[Rect2(0,0,674,770),Rect2(681,100,570,681),Rect2(1301,88,599,674)]
const SIGNS=[Vector2(1408,325),Vector2(251,242),Vector2(1092,224),Vector2(707,252)]
const TIPS=[Vector2(1578,515),Vector2(311,540),Vector2(1456,595),Vector2(919,546)]
const CHIPS=[Color("98ede3"),Color("f5ca89"),Color("b3caff"),Color("edb8cd")]

func prepare(t):
	if t.get("gate_plan25",false):return
	# Two former paperwork requests have no physical counterpart. Keep
	# the player's chair and visitor reservations, not the retired labels.
	if t.has("undo25") or t.slots.count(-1)<4:
		var old=t.slots.duplicate()
		t.slots=[old[0] if old[0] in [0,1] else -1,old[1] if old[1] in [0,1] else -1,-1,-1]
		t.selected=-1
		t.erase("undo25")
		t.memo="告示已交值班员核实。还要给维护班和平车各留一个时段。"
	t.gate_plan25=true

func span(d,slots,k):
	var width=int(d.limit[k])
	var maintenance=int(slots[2])
	if k==0 and maintenance==2 and d.start[maintenance]+d.duration<=d.start[k]:
		width+=int(d.recovery)
	return width

func conflict(d,slots,j):
	var k=int(slots[j])
	if k<0:return "还没排到时段。"
	if j==2 and k not in [0,2]:return "维护班从这里够不着盆底的轮锁。"
	if int(d.arrival[j])>int(d.start[k]):return "人还没到。南口到园门还要走六分钟。"
	if k==1 and j!=1:return "南阶有台阶，左侧只放行步行的家属。"
	if k==3 and d.start[k]+d.duration>d.ambulance:return "北门得在十一点前让给急救。"
	if int(d.width[j])>span(d,slots,k):
		if k==0 and slots[2]!=2:return "西坡上有两盆树，得留四分钟让维护班先清路。"
		return "这里还差 %d 厘米，过不去。"%[int(d.width[j])-span(d,slots,k)]
	if j==2 and k==0:return "维护班到得太晚，第一批还过不去。"
	return ""

func hint(b,t,deep):
	if not deep:return "先看谁最宽。北门留给急救前只够走一批。两盆树挪开后，再算一次西坡的宽度。"
	if t.slots[3]!=3:return "平车宽 1.45 米，得走北门。十点五十六分进门，四分钟后刚好能让开。"
	if t.slots[2]!=2:return "维护班能解开盆底轮锁。十点五十四分让他们进西坡，四分钟后能多出六十厘米。"
	if t.slots[0]!=0:return "护理椅队十点五十八分才到，正好赶上西坡第二批。"
	return "南阶左半边能让家属排成单列走。"

func finish(b,t):
	var rejected=[]
	var d=b.crossing25
	var caution=""
	for j in 4:
		var why=conflict(d,t.slots,j)
		if why!="":
			if caution=="":caution=b.pairs[j][0]+"　"+why
			rejected.append(j)
	if rejected.is_empty():
		g.s.log.append(["现场调度","维护班先清西坡，家属走南阶。平车让出北门，护理椅队随后上坡。",g.s.loc])
		g.cases.say_after(b.done)
		return
	t.undo25={"slots":t.slots.duplicate(),"which":int(t.selected)}
	t.selected=rejected[0]
	for j in rejected:t.slots[j]=-1
	t.memo=caution
	# The party is still at a standstill. Only real testimony mistakes
	# contribute to route difficulty.
	g.sound.fx("paper",.65)
	g.checkpoint()

func icon(n,x,y,h,c=Color.WHITE):
	var origin=SRC[n]
	var w=h*origin.size.x/origin.size.y
	var center_x=x-w*(.486 if n==0 else .496)
	var ground=Vector2(x,y-h*.022)
	var ring=PackedVector2Array()
	for i in 24:
		var a=i*TAU/24.
		ring.append(ground+Vector2(cos(a)*w*.411,sin(a)*h*.049))
	poly(ring,fade(DEEP,.29))
	image_part("procession25",origin,Rect2(center_x,y-h,w,h),c)

func devices(id,r,shade,model=false):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	if id=="westrail25":
		center("G-462",181,369,136,28,shade*PAPER,"mono")
		for j in 2:
			var x=1311+106*j
			rect(x,341,71,15,shade*Color("f2e5ca"))
			center("G-462",x,354,71,14,shade*INK,"mono")
			for line in 5:ln(x+4,376+line*12,x+42+10*sin(line),376+line*12,fade(shade*INK,.38),1.3)
		g.draw_set_transform(Vector2.ZERO)
		return
	var s=g.s
	var step=int(g.flow.active().get("huai25",0))
	var after=step>4 or step==4 and s.mode=="talk"
	var rolling=after and step==4 and int(s.line)==0
	var elapsed=g.flow.char_time if rolling and g.cfg.motion else 5. if after else .0
	var tr=1. if not g.cfg.motion or not model else smoothstep(.0,.63,g.time-g.cases.writ.set_time)
	var clear=smoothstep(.04,1.51,elapsed)
	var show_cart=not after
	if model:
		var slots=s.temp.slots
		clear=(tr if g.cases.writ.sample_item==2 else 1.) if slots[2]==2 else .0
		show_cart=slots[3]!=3
	var corrected=after or model
	center("值班通知" if not corrected else "更正",1243,379,105,16,shade*PAPER,"bold")
	var poster=["北侧门","关 闭"] if not corrected else ["南阶右侧","检 修"]
	for j in 2:center(poster[j],1245,424+32*j,102,19,shade*INK,"bold")
	for j in 4:
		ln(1742+j*5,507-j*8,1784+j*5,507-j*8,fade(shade*MINT,.91 if j==1 else .54),2.)
	var open=smoothstep(.93,1.54,elapsed) if not model else clear
	for j in 9:
		var p=Vector2(1380.,653.).lerp(Vector2(1674.,525.),j/9.)
		var pulse=.76+.22*cos(g.time*5.-j*.77) if g.cfg.motion else .8
		ln(p.x,p.y,p.x+16.,p.y-6.,shade*Color("285064"),7.)
		ln(p.x,p.y,p.x+16.,p.y-6.,fade(shade*(STRAW if open<.96 else MINT),pulse),4.)
	var move2=smoothstep(.19,1.,clear)
	icon(0,lerpf(1565.,1641.,clear),lerpf(558.,513.,clear),120.,shade*Color("e4eefa"))
	icon(0,lerpf(1456.,1343.,move2),lerpf(620.,660.,move2),149.,shade)
	if show_cart:icon(1,827.,685.,212.,shade)
	elif model or rolling:
		var roll=smoothstep(.0,2.25,elapsed) if not model else 1.
		icon(1,827.+78.*roll,682.-140.*roll,209.-138.*roll,shade)
	if rolling or model and s.temp.slots[0]==0 and clear>.97:
		var chair=smoothstep(1.28,3.84,elapsed) if not model else .23
		var wheel=Vector2(1233.,728.).bezier_interpolate(Vector2(1455.,738.),Vector2(1471.,650.),Vector2(1595.,590.),chair)
		icon(2,wheel.x,wheel.y,165.-45.*chair,shade)
	g.draw_set_transform(Vector2.ZERO)

func label_width(width):
	return "%.2f 米"%(width*.01)

func route_stamp(b,t,k):
	var s=SIGNS[k]
	var d=b.crossing25
	var j=t.slots.find(k)
	var hover=hit("right:"+str(k),s.x-129.,s.y-62.,258.,132.)
	var c=CHIPS[j] if j>=0 else LIT if hover else STRAW
	var a=TIPS[k]
	var target=Vector2(a.x*.86,35.+a.y*.86)
	var p=Vector2(s.x+(97. if k==2 else 0.),s.y+66)
	ln(p.x,p.y,target.x,target.y,fade(DEEP,.82),6.)
	ln(p.x,p.y,target.x,target.y,c,2.)
	circle(target.x,target.y,9.,DEEP,5.)
	circle(target.x,target.y,9.,c,2.)
	rect(s.x-129,s.y-62,258,132,fade(SKY if hover else DEEP,.95))
	ln(s.x-127,s.y-62,s.x+127,s.y-62,c,3.)
	var when="10:%02d"%int(d.start[k])
	center(d.gate[k]+"   "+when,s.x-125,s.y-26,250,25,c,"bold")
	var width=span(d,t.slots,k)
	center(label_width(width)+("  单列" if k==1 else "  净宽"),s.x-125,s.y+6,250,22,PAPER)
	if j<0:
		center("待安排",s.x-125,s.y+47,250,20,DIM)
	else:
		center(b.pairs[j][0],s.x-125,s.y+47,250,22,c,"bold")
	if hover:frame(s.x-129,s.y-62,258,132,LIT,2.)

func drill(start):
	rect(0.,75.,1600.,825.,fade(DEEP,.74))
	rect(232.,160.,1136.,574.,fade(SKY,.978))
	txt("试排演示",311.,238.,32,STRAW,"heading")
	txt("示例　/　运药车要从侧门通过，需要 1 米净宽。",311.,303.,25,PAPER)
	var u=fposmod(g.time-start,4.) if g.cfg.motion else 3.1
	var l=Vector2(493,544)
	var r=Vector2(1027,413)
	var p=l.lerp(r,smoothstep(.65,2.4,u))
	for a in [l,r]:
		rect(a.x-124,a.y-51,248,102,DEEP)
		frame(a.x-124,a.y-51,248,102,LIT if a==l or u>=2.4 else DIM)
	center("侧门　09:00",r.x-105,r.y-7,210,22,STRAW,"bold")
	center("宽 1.25 米",r.x-105,r.y+27,210,21,PAPER)
	center("运药车",l.x-105,l.y+7,210,22,LIT,"bold")
	ln(l.x,l.y,p.x,p.y,LIT,2.7)
	circle(p.x,p.y,14.,LIT,3.)
	txt("拖过去，或先点队伍再点时间。再排一次就可以交换。",312.,672.,22,PALE)
	pill("writ:close","回到现场",1050.,636.,245.,54.,true)

func draw(b,t,demo):
	var d=b.crossing25
	var view=Rect2(0,35,1600,728)
	draw_tex("northforum25",0,35,1600,728,Color("c9d5dc"))
	devices("northforum25",view,Color.WHITE,true)
	gradient(0.,36.,W,180.,DEEP,fade(DEEP,.0))
	rect(0,0,W,158,fade(DEEP,.73))
	fit("每批用时四分钟。北门十一点起要留给急救。",65.,136.,789.,24,STRAW,"bold")
	pill("writ:demo","操作演示",1362.,108.,181.,48.,false,true,21)
	for k in 4:route_stamp(b,t,k)
	gradient(0,589,W,75,fade(DEEP,.0),DEEP)
	rect(0.,664.,W,236.,DEEP)
	for j in 4:
		var x=63.+j*373.
		var selected=t.selected==j or g.cases.drag_show and g.cases.drag_node==j
		var hot=hit("left:"+str(j),x,646.,350.,117.)
		var c=CHIPS[j]
		rect(x,646.,350.,117.,fade(SKY if selected or hot else DARK,.98))
		if selected or hot:frame(x,646,350,117,c,2.)
		ln(x+10,649,x+338,649,c,2.)
		txt(b.pairs[j][0],x+17,686,25,c,"bold")
		right(label_width(d.width[j]),x+180,686,151,23,PAPER)
		var note=["10:52 下车，六分钟到门","能走台阶，需排成单列","工牌解锁，两盆树占 60 厘米","不可抬行，不能占急救道"][j]
		fit(note,x+17,733,317,21,PALE)
		if t.slots[j]>=0:dia(x+157,678.,6,c)
	if g.cases.drag_show:
		g.cases.writ.trace(g.mouse,g.cases.drag_origin,LIT)
	if t.memo!="":
		para(t.memo,64,814,768,23,33,BLOCK,"ui",3)
	else:
		var help="把队伍拖到入口的时段上。西坡能分两批走。" if t.selected<0 else "选一个放行时段。位置已占用时，两支队伍会交换。"
		if not t.slots.has(-1):help="已试排四支队伍。核对通过后，简卓才会放行。"
		fit(help,64,833,762,23,LIT)
	pill("writ:glass","原件",863.,798.,121.,57.,false,true,21)
	pill("writ:undo","撤销",1002.,798.,130.,57.,false,t.has("undo25"),21)
	pill("clear","重排",1150.,798.,120.,57.,false,t.slots.count(-1)<4,21)
	pill("submit","核对并放行",1288.,798.,247.,57.,true,not t.slots.has(-1),23)
	if demo>=.0:
		g.hots.clear()
		drill(demo)
