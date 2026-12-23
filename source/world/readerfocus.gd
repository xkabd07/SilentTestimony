extends "res://world/worktop.gd"
# Commissioning a reader is a test on the reader's own numbered ticket.
# The unique damaged film stays in its carrier across this whole operation.
const Sample=preload("res://world/focus_sample.gd")
const CENTRE=Vector2(560,424)
const KNOBS=[Vector2(63,435),Vector2(993,428)]
const HANDS=["softer","sharper"]
const ZONES=["headInk","hookGap","tailInk"]
const NAMES=["票头短笔","回钩缺口","底部弧线"]
const COLORS=[Color("ac383d"),Color("055d77")]
const SCALE=1.89
const OLD=Color("793344")
const AQUA=Color("115467")
const GOLD=Color("ffd797")
const ROTATE=45.
func begin():
	Sample.compute()
	return init_state({"stage":0,"focus":0,"matte":false,"soft":0,"clear":0,"zone":-1,"marked":0,"sent":false})
func done(v):return v.sent
func receipt(_v):
	return "以同一张校读票复验，失焦会吞掉回钩处的空隙，把 5 读成 6。清晰时票头分三笔。校过读片机，原件上的楼号仍须另核。"
func hint(v,deep):
	match v.stage:
		0:return "从右下方送入带有标准五号字的测试票。先不动低温卷套里的母片。"
		1:return "转动两侧轮，故意让读头报错，再留下一次误读。" if not deep else "按任一侧三次。看下半圈何时闭合。用左侧片槽切换读头和肉眼。"
		2:return "把焦点调回来。等票顶能看出三小笔，再记清晰读数。" if not deep else "沿相反方向转动侧轮。中间的缺口应当打开，头顶横画分成三笔。"
		3:
			if done(v):return "测试只说明设备怎样误读。楼梯是否建成要由其他记录证明。"
			if v.marked!=3:return "将放大圈拖到数字的不同部位，看同一块区域在两次留影中如何变化。" if not deep else "分别检查最上面断开的短笔和左下方回钩的空隙。"
			return "核对过笔画的两处变化。签下这次校读的范围。"
	return ""
func focus_level(v):
	if pressed in HANDS or pressed=="barrel":return clampf(float(v.focus)-dragged.y/ROTATE,-4.,4.)
	return tween_to("focus",v.focus)
func zone(pos):
	var best=370.
	var which=-1
	for i in 3:
		var u=spot(i).distance_to(pos)
		if u<best:
			best=u
			which=i
	return which
func spot(i):
	var r=Sample.FRACTIONS[i]
	return CENTRE+(Vector2(r.position)+Vector2(r.size)*.5-Vector2(80.,92.))*SCALE
func gesture(v,id,to,d,p):
	if id in HANDS or id=="barrel":
		var u=clampi(v.focus-roundi(d.y/ROTATE),-4,4)
		return "ring"+str(u+4)
	if id in ZONES or id=="sight":
		var chosen=zone(p)
		return ZONES[chosen] if chosen>=0 else ""
	if id=="insert" and d.y< -15.:return id
	if id=="testpaper" and d.y>20.:return "insert"
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="testpaper":return "insert"
	if id=="barrel":return "matte"
	if id=="sight" and p!=Vector2.ZERO:
		var i=zone(p)
		return ZONES[i] if i!=-1 else ""
	return id
func key_action(v,id):
	if id=="sight":return ZONES[(v.zone+1)%3]
	return filter_click(v,id,Vector2.ZERO)
func react(v,op):
	if done(v):return false
	if not v.stage:
		if op!="insert":return false
		v.stage=1
		return set_msg(v,op,"以五号测试票作对照。把焦点偏开，看看读头会把它读成什么。","paper")
	if v.stage<3:
		if op in ["softerTap","sharperTap"]:op=op.trim_suffix("Tap")
		if op=="matte":
			v.matte=not v.matte
			return set_msg(v,op,"读头把密度超过界限的点记成黑色。留意弯钩有没有连起来。" if v.matte else "回到透光像。底片没有换过，变化来自焦点。","tick")
		if op in HANDS or op.begins_with("ring"):
			if op in HANDS:v.focus=clampi(v.focus+(1 if op=="sharper" else -1),-4,4)
			else:
				if op.length()!=5 or not op.right(1).is_valid_int() or int(op.right(1))>8:return false
				v.focus=int(op.right(1))-4
			var proof=Sample.proof(v.focus)
			var explanation="票头分成三笔，回钩能看出缝。" if proof.digit==5 else "回钩处糊住了。读头把它认成一个闭环。" if proof.digit==6 else "顶上的笔画挤在一起，回钩还没有封住。读头暂时无法判读。"
			return set_msg(v,op,explanation,"tick")
		if op!="capture":return false
		var z=Sample.proof(v.focus)
		if z.digit==0:return set_msg(v,op,"读头仍然待判。等出现能核对的号码，再按留影。","fault")
		if v.stage==1:
			if z.digit!=6:return set_msg(v,op,"这次读得对。要查错号从哪来，试着再偏离焦点一点。","fault")
			v.soft=v.focus
			v.stage=2
			return set_msg(v,op,"失焦时留影为 6。保持这张票不动，把两侧轮调回能看到三短笔的位置。","scan")
		if z.digit!=5 or z.count!=3 or not z.gap:return set_msg(v,op,"这次的开口还没分出来。先把票头的连笔分开。","fault")
		v.clear=v.focus
		v.stage=3
		v.matte=false
		return set_msg(v,op,"两张留影都来自这张测试票。移动放大圈，找出究竟哪些笔画变了。","scan")
	if op in ZONES:
		var i=ZONES.find(op)
		v.zone=i
		if i<2:v.marked|=1<<i
		return set_msg(v,op,["失焦时三笔并在一起。重新对焦，能看到两个窄缝。","回钩的白缝在失焦时闭合，读头把底下这圈算进了 6。","弧底还在原处。这一段的形状无法区分两次读数。"][i],"scan")
	if op!="signTest":return false
	if v.marked!=3:return set_msg(v,op,"还有一处没查。上面如何连笔，下面怎样闭环，都要留下。","fault")
	v.sent=true
	return set_msg(v,op,"已复现误读。可以核查旧片编号，不能替人确认新住址。","confirm")
func focus_rim(f):
	for i in range(-4,5):
		var a=PI*.5-i*.157
		var point=CENTRE+Vector2.from_angle(a)*266.
		var tail=point-Vector2.from_angle(a)*(16. if i==0 else 10.)
		g.draw_line(point,tail,fade(AQUA,.62),2.,true)
		if i==0:disc(tail.x,tail.y,3.2,AQUA)
	var a=PI*.5-f*.157
	var start=CENTRE+Vector2.from_angle(a)*284.
	var tip=CENTRE+Vector2.from_angle(a)*262.
	var side=Vector2.from_angle(a+PI*.5)*12.
	poly([start-side,start+side,tip],OLD)
	outline([start-side,start+side,tip],SNOW,1.42)
func wheel(v,f,i):
	var c=KNOBS[i]
	var name=HANDS[i]
	var q=area(name,c,112.,200.,f> -3.99 if i==0 else f<3.99)
	var t=GOLD if not i else LIT
	var stop=clampf(v.focus*(-1. if not i else 1.),.0,4.)>=3.95
	for j in 4:
		var n=fposmod(j*.25-f*.093,1.)
		var y=c.y+144.*n-72.
		ln(c.x-23.,y,c.x+23.,y,fade(SNOW,sin(n*PI)*(.9 if q else .53)),2.4)
	var x=97. if not i else 981.
	var y=570.
	var clr=DIM if stop else t
	edge(x-58.,y-21.,116.,44.,13,fade(BACK,.93),fade(clr,.74))
	center("退一格" if i==0 else "进一格",x-58.,y+8.,116.,20,clr,"bold")
	area(name+"Tap",Vector2(x,y),118.,53.,not stop)
func slot(id,label,x,hue,enabled=true):
	var h=area(id,Vector2(x,735.),198.,60.,enabled)
	var col=LIT if h else hue if enabled else DIM
	edge(x-93.,715.,186.,44.,5,BACK,fade(col,.46 if enabled else .2))
	center(label,x-88.,745.,176.,21,col,"bold")
	if h or pressed==id:ln(x-72.,752.,x+72.,752.,SNOW,2.5)
func expose(scale,p,f,tone=Color.WHITE,binary=false):
	var texture=Sample.glass(f,binary)
	var size=Vector2(Sample.W,Sample.H)*scale
	g.draw_texture_rect(texture,Rect2(p-size*.5,size),false,tone)
func lamp(v):
	if not v.stage:
		var t=move_of("testpaper",Vector2(.0,142.))
		orbit(CENTRE,189.,AQUA,.41)
		center("校读位",349.,365.,422.,33,TINT,"heading")
		center("等待测试票",366.,413.,388.,22,AQUA,"bold")
		ln(504.,466.,616.,466.,fade(AQUA,.6),2.4)
		ln(560.,436.,560.,496.,fade(AQUA,.6),2.4)
		if t>0.:expose(.77+t,CENTRE,.0,fade(INK2,t))
		var hot=area("testpaper",Vector2(1243,407),277,381)
		center("智核 · 旧读头复测",1122,257,246,22,OLD,"heading")
		center("校读票",1122,318,246,28,TINT,"heading")
		expose(.94,Vector2(1243,419.+t*96.),0)
		ln(1118.,518.,1361.,518.,fade(OLD,.64),1.7)
		center("标准字    /    五",1114,566.,250.,23,OLD,"bold")
		slot("insert","送入测试票",1135.,LIT if hot else GOLD)
		slot("capture","留影",1355.,DIM,false)
		return
	var f=focus_level(v)
	var idx=roundi(f)
	if v.stage<3:
		area("barrel",CENTRE,416.,433.)
		for j in 2:wheel(v,f,j)
		focus_rim(f)
		var entry=Sample.proof(idx)
		var digit=entry.digit
		var output="待判" if not digit else str(digit)
		center("读头取点" if v.matte else "透光像",382.,217.,356.,22,AQUA,"bold")
		var lo=floori(f)
		var z=f-float(lo)
		# Both exposures are produced from the moving read head, never
		# a transition to a different letter or a substituted picture.
		expose(SCALE,CENTRE,lo,fade(Color.WHITE,1.-z),v.matte)
		if z>.001:expose(SCALE,CENTRE,mini(lo+1,4),fade(Color.WHITE,z),v.matte)
		center("上拨进    ·    下拨退",398.,621.,324.,18,INK2,"bold")
		center("复现错号" if v.stage==1 else "取清晰留影",1115,256.,262.,26,TINT,"heading")
		center("测试票     /     5",1118.,306.,254.,20,INK2,"bold")
		ln(1129.,330.,1364.,330.,fade(EDGE,.6),1.55)
		center("读头报号",1110,370,263.,19,INK2,"bold")
		center(output,1103,439,275.,52,OLD if digit==6 else AQUA,"bold" if digit==0 else "mono")
		center("票头  %d  笔  ·  "%entry.count+("有缝" if entry.gap else "闭合"),1110.,481.,268.,21,TINT,"bold")
		ln(1118.,513.,1355.,513.,fade(EDGE,.54),1.3)
		para("已留误读    /    6" if v.stage==2 else "尚未留下误读",1124.,561.,235.,21,30,OLD,"bold",1)
		slot("matte","看透光像" if v.matte else "看读头取点",1135.,LIT)
		slot("capture","留影",1355.,GOLD)
		return
	comparison(v)
func comparison(v):
	var m=v.zone
	if pressed in ZONES or pressed=="sight":
		m=zone(from+dragged)
		if m<0:m=v.zone
	center("校读留影",356,222.,408.,22,AQUA,"bold")
	expose(SCALE,CENTRE,v.clear)
	if not done(v):area("sight",CENTRE,383.,365.)
	for j in 3:
		var p=spot(j)
		var seen=(j<2 and (v.marked&(1<<j))!=0)
		var hot=area(ZONES[j],p,127 if j==1 else 187,81,not done(v))
		var key=AQUA if seen else OLD
		if hot or m==j:
			var d=Vector2(Sample.FRACTIONS[j].size)*SCALE
			corner(p.x-d.x*.5,p.y-d.y*.5,d.x,d.y,key,21.,3.)
		var rightside=j!=1
		var tx=734. if rightside else 350.
		var q=p.x+64. if rightside else p.x-37.
		var y=p.y-(13. if j==0 else .0)
		ln(q,y,tx,y,fade(key,.72),1.76)
		disc(tx,y,4.3,key)
		center(NAMES[j],tx-56.,y-12.,112.,20,key,"bold")
	if m<0:
		center("两张留影",1114,257,264,25,OLD,"heading")
		para("在左边圈取一处。把同一个位置放大，看读头留下了哪些点。",1134,349,225,22,35,TINT,"ui",5)
	else:
		center(NAMES[m],1114,252,266,24,TINT,"heading")
		var region=Rect2(Sample.FRACTIONS[m])
		var sz=region.size*minf(243./region.size.x,100./region.size.y)
		for i in 2:
			var y=294.+164.*i
			var pos=Vector2(1241.-i*8.,y+63.)
			center("失焦    /    6" if not i else "对焦    /    5",pos.x-113.,y,226,19,COLORS[i],"bold")
			var r=Rect2(pos-sz*.5,sz)
			g.draw_texture_rect_region(Sample.glass(v.soft if not i else v.clear,true),r,region,Color.WHITE)
			corner(r.position.x-5.,r.position.y-5.,r.size.x+10.,r.size.y+10.,COLORS[i],10.,1.4)
		ln(1120.,422.,1352.,422.,fade(EDGE,.5),1.56)
	slot("sheets","已核 %d / 2"%[int(bool(v.marked&1))+int(bool(v.marked&2))],1135.,DIM,false)
	slot("signTest","签校读票",1355.,GOLD,not done(v))
func draw_state(v):
	draw_tex("emulsionlens20",.0,.0,W,H)
	gradient(0.,0.,W,146.,fade(DEEP,.97),fade(DEEP,.0))
	gradient(0.,728.,W,52.,fade(DEEP,.0),DEEP)
	rect(.0,779.,W,121.,DEEP)
	lamp(v)
