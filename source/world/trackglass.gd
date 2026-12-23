extends "res://world/worktop.gd"
# Two images, one negative. The illuminated score is the measured axle
# width. Align, take a cross section, change scale, then compare actual carts.
const NEG=preload("res://world/track_negative.gd")
const SEP=NEG.AXLE
const MID=Vector2(800.,396.)
const LX=496.
const RX=1104.
const GLASS=Color("c9e8ff")
const CYAN=Color("006685")
const ROUGE=Color("a42945")
const FOIL=Color("ffe5b5")
const CUT=["reg","west","east"]
const PICK=["copy","original"]
const CART=["outside","inside"]
const PHASES=["合两张底片","定两道轮心","复算标尺","比对实车"]
const GRIPS=[Vector2(726,695),Vector2(479,698),Vector2(1121,698)]
const COUNT=[3,4,4]
const TRAVEL=[62.,32.,32.]
const KEYS=["slide","l","r"]
const RATIO=[42.,38.]
func begin():
	return init_state({"step":0,"slide":2,"l":-2,"r":2,"head":-1,"read":0,"cart":-1,"seen":0,"sealed":false})
func done(v):return v.sealed
func receipt(_v):
	return "井内原照按同一断面两道轮印的中心测得 38 厘米。送审件压短标尺才读成 42 厘米。内井交接簿与原照相符，井外收据另有实车。轮印无法指认唯一入井者。"
func hint(v,deep):
	match v.step:
		0:return "拖动铜梭或按两侧三角，把红边和蓝印叠在一起。再压合两片。" if not deep else "先找偏斜的左轮缺齿，再看右轮旁的裂缝。两处都不能有重影。"
		1:return "分别拖动两束光，沿同一条横线找两道轮印的中心。" if not deep else "让光针穿过中间最细的空隙。左右轮都要居中。两边外沿各多计半个胎宽。"
		2:
			if v.read!=3:return "轮印已锁住。在下槽切换两个光路，各照一次十厘米的标尺。" if not deep else "两份比例都从左针起算。看每一段有多长，再看走到右针需要几段。"
			return "选择能还原现场的比例，压下取尺钮。" if not deep else "独立副机留的是原位照。送审件上的附加标尺更短。"
		_:
			if done(v):return "一辆在井外，一辆在井里。记录可核到的范围。"
			if v.seen!=3:return "选择井内、井外记录，把各自的实车轮距投到原照上。" if not deep else "两辆车都从左针起算，观察右侧轮心能否贴合。"
			return "让能对上原照的那辆车留下轮心，封存对照结果。" if not deep else "回到内井交接簿。两次交接与照片一起保留，未见驾驶者的脸。"
func shift(v,i):
	if pressed==CUT[i]:return clampf(v[KEYS[i]]+dragged.x/TRAVEL[i],-COUNT[i],COUNT[i])
	return tween_to(KEYS[i],v[KEYS[i]])
func gesture(v,id,to,d,p):
	if id in CUT:
		var i=CUT.find(id)
		var n=clampi(v[KEYS[i]]+roundi(d.x/TRAVEL[i]),-COUNT[i],COUNT[i])
		return id+"At"+str(COUNT[i]+n)
	if id in PICK or id in CART or id=="selector":
		if absf(d.x)>16.:return (PICK if v.step==2 else CART)[int(p.x>708.)]
	if id=="combine" and d.y>14.:return id
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id in CUT:
		var i=CUT.find(id)
		if p==Vector2.ZERO:return id+"Plus" if v[KEYS[i]]<COUNT[i] else id+"Minus"
		if i!=0 and p.y<615.:
			var n=roundi((p.x-(LX if i==1 else RX))/16.)
			return id+"At"+str(clampi(n,-COUNT[i],COUNT[i])+COUNT[i])
		return id+("Minus" if p.x<GRIPS[i].x+v[KEYS[i]]*TRAVEL[i] else "Plus")
	if id=="selector":return (PICK if v.step==2 else CART)[int((v.head if v.step==2 else v.cart)!=1)]
	return id
func nudge(v,op,i):
	var tag=CUT[i]
	var prev=v[KEYS[i]]
	var pick=prev
	if op==tag+"Plus":pick=mini(prev+1,COUNT[i])
	elif op==tag+"Minus":pick=maxi(prev-1,-COUNT[i])
	elif op.length()==tag.length()+3 and op.begins_with(tag+"At") and op.right(1).is_valid_int():
		pick=op.right(1).to_int()-COUNT[i]
		if abs(pick)>COUNT[i]:return false
	else:return false
	v[KEYS[i]]=pick
	if i==0:
		return set_msg(v,op,"裂缝和两边胎纹都合在一起。可以压片了。" if pick==0 else "上片只在水平方向移动。比一比缺齿和地面的裂缝。","tick")
	return set_msg(v,op,"两针间暂读 %d 厘米。先核对光针有没有穿过轮迹中心。"%roundi(NEG.read_cm(SEP+(v.r-v.l)*16.,false)),"tick")
func react(v,op):
	if done(v):return false
	match v.step:
		0:
			if op!="combine":return nudge(v,op,0)
			if v.slide!=0:return set_msg(v,op,"裂缝分出了两道边。先让红线沿蓝底落下，原片不用动。","fault")
			v.step=1
			return set_msg(v,op,"缺齿、偏斜和裂缝都能对上。下一步只看原照，沿水平方向量轮心。","scan")
		1:
			if op!="span":return nudge(v,op,1) or nudge(v,op,2)
			if v.l!=0 or v.r!=0:
				var bad="右光针" if v.l==0 else "左光针" if v.r==0 else "两束光"
				if v.l==-2 and v.r==2:return set_msg(v,op,"42 厘米量到了两侧外沿。轮距从轮心算起，两边各多算了半个胎宽。","fault")
				if v.l==v.r:return set_msg(v,op,"数值碰巧一样，两束光都偏向同侧。得留下穿过轮心的断面。","fault")
				return set_msg(v,op,bad+"偏在印边。把光针移进两列胎纹中间的空隙。","fault")
			v.step=2
			return set_msg(v,op,"轮心间的影像宽度已固定。把两张底片的比例条轮流投上去。","confirm")
		2:
			if op in PICK:
				v.head=PICK.find(op)
				v.read|=1<<v.head
				var cm=roundi(NEG.read_cm(SEP,v.head==0))
				return set_msg(v,op,"按"+("送审件" if v.head==0 else "原位照")+"的标尺，从左到右是 %d 个十厘米，再加 %d 厘米。读数为 %d 厘米。"%[floori(cm/10.),cm%10,cm],"scan")
			if op!="adopt":return false
			if v.read!=3:return set_msg(v,op,"一份读数没法复核另一份。把两路标尺都照过一遍。","fault")
			if v.head==0:return set_msg(v,op,"送审件是后附的短标尺。用拍摄时就在井里的标尺，才有可核实的长度。","fault")
			v.step=3
			return set_msg(v,op,"原照 38 厘米。拿两处交接记录的实车轮距来，比对它们落在照片上的位置。","confirm")
		3:
			if op in CART:
				v.cart=CART.find(op)
				v.seen|=1<<v.cart
				return set_msg(v,op,"井外收据记的板车宽 42 厘米。左轮压在同一处，右轮心偏出 4 厘米。" if v.cart==0 else "内井交接簿记的专用车为 38 厘米，两道轮心都能对上。","scan")
			if op!="retain":return false
			if v.seen!=3:return set_msg(v,op,"还有一处实车记录没投过。别漏掉另一辆车。","fault")
			if v.cart==0:return set_msg(v,op,"井外板车的右轮心落在印外。送审件的读数不能让它通过这条轨迹。","fault")
			v.sealed=true
			return set_msg(v,op,"留存两处记录。可以辨别哪辆车的轮距相符，无法从轮印认出推车人。","confirm")
	return false
func traction(key,p,active,sc=1.):
	place(p,.0,sc)
	var z=SNOW if clicked(key) or pressed==key else FOIL
	edge(-31,-21,64,49,11,fade(BACK,.64))
	edge(-32,-25,64,49,11,EDGE,NIB)
	edge(-32,-26,64,40,9,BRONZE,z)
	for k in 5:
		var x=-18.+9.*k
		ln(x,-19.,x,8.,EDGE,3.)
		ln(x+1.,-19.,x+1.,6.,z,1.4)
	poly([Vector2(-9,-25),Vector2(9,-25),Vector2(0,-37)],LIT if active else z)
	restore()
func ridge(v,i):
	var p=GRIPS[i]
	var length=COUNT[i]*TRAVEL[i]
	var u=shift(v,i)
	var x=p.x+u*TRAVEL[i]
	var key=CUT[i]
	var delta1=length+66.
	ln(p.x-length-15.,p.y-1.,p.x+length+15.,p.y-1.,BRONZE,3.)
	for n in range(-COUNT[i],COUNT[i]+1):
		var x1=p.x+TRAVEL[i]*n
		dia(x1,p.y-1.,4.,SNOW)
		ln(x1,p.y+9.,x1,p.y+18.,BRONZE,2.)
	for dir in [-1.,1.]:
		var x1=p.x+delta1*dir
		var z=key+("Minus" if dir<0. else "Plus")
		var en=v[KEYS[i]]*dir<COUNT[i]
		var h=area(z,Vector2(x1,p.y),61,61,en)
		circle(x1,p.y,21.,LIT if h else BRONZE if en else LINE,2.2)
		arrow(x1,p.y,LIT if h else SUN if en else LINE,1.2,dir<0.)
	area(key,p,length*2+66.,60)
	traction(key,Vector2(x,p.y+1.),absf(u)<.23)
func needle(x,y,target,tag,hot):
	# Only the common section is measured. A left wheel may be canted.
	var active=absf(x-target)<2.
	var c=CYAN if active else ROUGE
	var q=SNOW if hot else GLASS
	ln(x,247.,x,554.,fade(q,.86),6.2)
	ln(x,252.,x,549.,c,2.5)
	for s in [-1,1]:
		var yy=y+s*35.
		poly([Vector2(x,yy-s*13.),Vector2(x-8.,yy),Vector2(x+8.,yy)],c)
	circle(x,y,15.,SNOW,5.)
	circle(x,y,15.,c,2.5)
	disc(x,y,3.,c)
	center(tag,x-70.,580.,140.,19,c,"bold")
func pin(key,text,x,en=true):
	var h=area(key,Vector2(x,697),178,61,en)
	place(Vector2(x,697))
	var a=BRONZE if en else INK2
	var c=FOIL if h else Color("ffd098") if en else FAINT
	edge(-84,-24,168,56,21,NIB,a)
	edge(-84,-28,168,50,21,c,EDGE)
	for j in [-69,69]:peg(j,-4.,4.)
	center(text,-65.,5.,130.,21,TINT,"bold")
	restore()
func registration(v):
	var dx=shift(v,0)*42.
	place(MID)
	NEG.negative(self,false,dx,ROUGE,clampf(.95-absf(dx)*.001,.63,.95))
	restore()
	var match_ratio=1.-clampf(absf(dx)/32.,.0,1.)
	var q=Vector2(532.,355.)
	var s=Vector2(1011.,446.)
	g.draw_arc(q,34.,-2.,3.9,68,fade(UMBER,.79),2.,true)
	g.draw_arc(s,46.,-2.,3.9,68,fade(UMBER,.79),2.,true)
	path([q+Vector2(23.,-25.),Vector2(615.,299.),Vector2(683.,299.)],UMBER,1.6)
	path([s+Vector2(-42.,20.),Vector2(879.,518.),Vector2(804.,518.)],UMBER,1.6)
	txt("左轮缺齿",627.,285.,19,TINT,"bold")
	txt("地面裂缝",809.,542.,19,TINT,"bold")
	center("原位照   /   实印",605,379,390,21,CYAN,"bold")
	center("送审页   /   描边",605,414,390,21,ROUGE,"bold")
	center("两处重合" if match_ratio>.93 else "拖红边，合两影",619.,461.,362.,27,SEA if match_ratio>.93 else TINT,"heading")
	area("reg",Vector2(800,398),1130.,317.)
	ridge(v,0)
	pin("combine","压片",1191.)
func measurement(v):
	var a=LX+shift(v,1)*16.
	var b=RX+shift(v,2)*16.
	ln(244,396,1356,396,fade(INK2,.72),1.7)
	for j in 2:
		var t=Vector2(LX if not j else RX,396.)
		var key=CUT[1+j]
		var h=area(key,t,225,363)
		needle(a if not j else b,396.,t.x,"左光针" if not j else "右光针",h)
		ridge(v,j+1)
	disc(800.,396.,107.,fade(NEG.PALE,.93))
	orbit(MID,99.,TINT,.54)
	center("原照   /   暂读",668,357,264,18,INK2,"bold")
	center("%d cm"%roundi(NEG.read_cm(b-a,false)),640,413,320,42,CYAN,"mono")
	center("两针之间",660,454,280,19,TINT,"bold")
	pin("span","锁轮心",800.)
func tabs(v):
	var rec=v.step==3
	var cur=v.cart if rec else v.head
	var got=v.seen if rec else v.read
	var choose=CART if rec else PICK
	var desc=["井外收据","井内交接簿"] if rec else ["送审比例","原位比例"]
	for i in 2:
		var x=440.+i*510.
		var a=area(choose[i],Vector2(x,696.),240.,60.,not done(v))
		var c=LIT if a else SUN if i==cur else PALE
		dia(x-92.,695.,8.,LIT if got&(1<<i) else c,got&(1<<i)!=0)
		center(desc[i],x-80.,705.,173.,24,c,"bold")
		if i==cur:ln(x-83.,716.,x+70.,716.,c,2.3)
	area("selector",Vector2(695,696),252,64,not done(v))
	var p=tween_to("cart" if rec else "head",cur)
	var xx=695. if cur<0 else 625.+maxf(p,.0)*140.
	if pressed=="selector":xx=clampf(from.x+dragged.x,625.,765.)
	ln(602.,696.,787.,696.,BRONZE,3.)
	traction("selector",Vector2(xx,696.),false)
	pin("retain" if rec else "adopt","留存" if rec else "取尺",1225.,not done(v))
func bands(v):
	# Transparent copies on the horizontal axis, each restarted at the
	# left optical pin. No raw pixel count is interpreted without a scale.
	needle(LX,396.,LX,"左轮心",false)
	needle(RX,396.,RX,"右轮心",false)
	for i in 2:
		var c=ROUGE if not i else CYAN
		var y=335.+i*129.
		var a=.95 if i==v.head else .56
		center("送审件" if not i else "原位照",234,y+6.,174,21,c,"bold")
		if (v.read&(1<<i))==0:
			center("光路未开",628,y+8.,337,22,INK2,"bold")
			continue
		var d=NEG.COPY_TEN if not i else NEG.TEN
		for j in range(4-i):
			var x=LX+j*d
			NEG.scale_mark(self,x,y,i==0,c,a)
			center("10",x,y-19.,d,19,c,"mono")
		var pos=LX+d*(4-i)
		ln(pos,y,RX,y,c,3.)
		ln(RX,y-9.,RX,y+9.,c,2.)
		center("2" if i==0 else "8",pos,y-19.,RX-pos,19,c,"mono")
		center("%d cm"%int(NEG.read_cm(SEP,i==0)),1186.,y+8.,176.,27,c,"mono")
		for j in range(1,4):
			ln(LX+d*j,y+8.,LX+d*j,y+21.,fade(c,a),1.5)
	center("同一段影像     /     每大格十厘米",585.,574.,430.,19,INK2,"bold")
	tabs(v)
func cart_check(v):
	if v.cart>=0:ln(364,396,1286,396,fade(INK2,.72),1.7)
	needle(LX,396.,LX,"共同起点",false)
	needle(RX,396.,RX,"原照右轮心",false)
	if v.cart<0:
		center("将交接记录投上原照",579.,403.,442.,28,CYAN,"heading")
	else:
		var value=RATIO[v.cart]
		var size_cm=value
		if old.get("cart",-1)>=0:size_cm=lerpf(RATIO[old.cart],value,progress())
		var x1=LX+size_cm*16.
		var c=ROUGE if not v.cart else SEA
		for x in [LX,x1]:
			ln(x,278.,x,519.,fade(c,.94),3.)
			circle(x,396.,43.,c,3.)
			for y in [357.,435.]:dia(x,y,8.,c)
		ln(LX,517.,x1,517.,c,2.6)
		center("井内   /   专用板车" if v.cart else "井外   /   私人板车",571.,330.,458.,21,c,"bold")
		edge(691.,351.,218.,83.,32,NEG.PALE,c)
		center("%d cm"%int(value),662.,405.,276.,36,c,"mono")
		center("轮心重合" if v.cart else "右轮心偏出 4 厘米",581.,475.,438.,22,c,"bold")
		if v.cart==0:ln(RX,284.,x1,284.,c,2.8)
	tabs(v)
func draw_state(v):
	draw_tex("prism20",0.,-57.,1600.,900.)
	rect(0.,842.,W,58.,BACK)
	gradient(0,0,W,162,fade(DEEP,.94),fade(DEEP,.0))
	gradient(0,733,W,52,fade(DEEP,.0),DEEP)
	rect(0,785,W,115,DEEP)
	txt("档案井    /    双片验影",78.,144.,23,SNOW,"heading")
	right("%02d    /    "%(v.step+1)+PHASES[v.step],1010.,144.,510.,23,FOIL,"bold")
	place(MID)
	NEG.negative(self,true,.0,NEG.AZURE,.88 if v.step<2 else .4)
	restore()
	match v.step:
		0:registration(v)
		1:measurement(v)
		2:bands(v)
		3:cart_check(v)
