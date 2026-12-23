extends "res://world/binder.gd"
# The labels, service address and two nightly hand-offs refer to different things.
# The player must read the physical record first and can investigate in any order.
const STOVE=Color("235c58")
const LEAF=Color("136161")
const RICE=Color("fff1d6")
const CLAY=Color("9c4830")
const OLD=Color("eab880")
const NEW=Color("abd8c9")
const SLATE=Color("153656")
const GRAY=Color("52667b")
const GOLD=Color("deb064")
const DONOR=Color("933532")
const FRONT=Rect2(5,177,707,434)
const TOP=Rect2(733,77,701,555)
const INSIDE=Rect2(1448,78,712,548)
const LABELS={
	"rlcab":[
	["有纸条的两只","六只盒，一只标双份，一只标小份。这一户每次只领一份。先取小盒。","导温足靠在木架上的铜箍里。两只盒还有出柜用的纸。"],
	["夹了两层纸","上面的条子宽了一截。把旧条沿着夹轨向右滑，看看底下的柜号。","先别丢掉旧条，留意它压在什么字上。"],
	["松开双扣","下层是二十七号。夹条和标签之间留下一道浅痕。捏住前沿金扣，往下推。","扣住的是内圈密封边，握耳在两侧。"],
	["把盖翻过来","捏住两侧白陶耳向上翻。熬粥的时段表夹在盖内，不在外面的送餐条上。","外夹带路，内夹记备餐和交付，两个夹子不同时开。"],
	["查前一晚","前一晚的小份有备餐印。找同一行记交给谁的那一格。","右列由接餐时另记。计费归到左边。"],
	["再查后一晚","前一晚的交付栏空着。检查后一晚，看看是不是只漏了一次。","两晚要分开核对。"],
	["两格都空着","两晚的饭都备过、记过费，盒盖上却没有独立的交付记录。","这只盒能说明备了饭。还要看外头那张手工回执。"]],
	"rlstub":[
	["一夹两晚","拇指按着上沿，向上推开票夹。看仔细，背面有字。","绿色横线从一头连到另一头，覆盖的是整段配送。"],
	["顺折痕展开","纸被夹过两回。捏住下沿，翻出留在里面的手签。","上行是配送端抄下来的柜号，下行是门口交接时亲手填的。"],
	["收件人","前一晚签收一盒。点出在门口接过这只盒的人。","地址可以被抄到别处。签收人的身份和楼层一起读。"],
	["第二张手签","第二晚送货单的压痕比前一晚淡。看下层小联，这一次是谁收的？","这两张都是路上的签记，不能拿整段绿线给个人销账。"],
	["签在街对面","两晚收下各一盒的都是一层药铺的当班人。转抄处写的却是龚绮的柜号。","还要用现场的门牌和楼层来判断这两处是不是同一家。"]]}
const NOTE={
	"rlcab":"燕耳盒底部封了储热芯。炉座经两只金属足补热，离架后只保温，不能生热。白耳隔热。盖内的薄片夹在干侧，与汤汽隔开。",
	"rlstub":"送餐员在门口留手签，回铺再按柜号归入行程。整段横线变绿，只表示这一趟已登记。手签仍能单独拿来逐户复核。"}
const STREET=[
["拂去牌前的水","沿左边的门牌向右擦。雨幕挡住了最前面一笔。"],
["施工临梯","二字刚刷过。顺着扶手向右上查，看楼梯通到哪扇门。"],
["再核楼层","点上层的实门牌，确认旧十七的去向。"],
["同一条巷的另一边","隔街还有一个十七号。辨认一层的铺面。"],
["两扇门","旧十七改为二十七，临梯上二层。现在的十七在一层，是药铺。"]]
func carrier(i,p,w,shade=Color.WHITE):
	var rect_=[FRONT,TOP,INSIDE][i]
	var dim=rect_.size*(w/rect_.size.x)
	image_part("swallows",rect_,Rect2(p-dim*.5,dim),shade)

func small_ticket(p,w,small,shade=Color.WHITE):
	place(p,-.067 if small else .059,w/300.)
	if small:edge(-67,-52,118,85,3,NEW*shade)
	edge(-60,-42,120,80,3,OLD*shade)
	edge(-26,-53,52,19,4,GOLD*shade,SLATE)
	ln(-39,-12,38,-12,STOVE,5.)
	ln(-39,5,17,5,STOVE,5.)
	restore()

func room(r,shade,sec):
	var f=r.size.x/1859.
	var locs=spots()
	# Two narrow wooden shelves pivot inside a stationary circular frame.
	# The front lip hides the rear shelf. Never draw through the nearer crock.
	var opening=g.flow.active().get("type","")=="talk" and not g.s.ev.has("rlcab") and not g.s.flags.has("001.rlmeal") and g.flow.active().get("route_title","")=="没有送到的热饭"
	var switching=opening and g.s.line==5
	var pivot=smoothstep(.27,1.89,g.flow.char_time) if switching and g.cfg.motion else .0 if opening and g.s.line<5 else 1.
	var phase=PI*(1.-pivot)
	var cr=cos(phase)
	var sn=sin(phase)
	var hub=r.position+Vector2(1589.,375.)*f
	for level in range(2):
		var bed=322.+127.*level
		var span=(200.+16.*level)*absf(cr)+46.*sn
		var carrier_mid=r.position+Vector2(1589.,bed)*f
		# Pivoting shelf covers the coloured back rail of the charging recess.
		place(carrier_mid,.0,f)
		var far=Vector2(-span,-sn*19.)
		var near=Vector2(span,sn*19.)
		var skew=sn*19.-cr*sn*42.
		var rail=PackedVector2Array([far+Vector2(0,skew-7),near-Vector2(0,skew+7),near+Vector2(0,10-skew),far+Vector2(0,10+skew)])
		poly(rail,Color("7a432b")*shade)
		outline(rail,SLATE*shade,1.3)
		ln(-span,-sn*19.+skew-5,span,sn*19.-skew-5,GOLD*shade,4.3)
		restore()
		# Camera looks slightly down. Draw the furthest vessel first.
		for j in range(3):
			var i=level*3+j
			var local_x=locs[i].x-1589.
			var depth=local_x*sn
			var factor=1.+.00083*depth
			var pos=r.position+Vector2(1589.+local_x*cr*factor,bed+.14*depth)*f
			var wid=width_of(i)*f*factor
			pos.y-=.283*wid
			var light=shade*Color(1.-maxf(.0,-depth)*.00145,1.-maxf(.0,-depth)*.00131,1.-maxf(.0,-depth)*.001,1.)
			gradient(pos.x-wid*.42,pos.y+wid*.188,wid*.84,wid*.125,fade(DEEP,.48),fade(DEEP,.0))
			edge(pos.x-wid*.354,pos.y+wid*.263,wid*.71,wid*.034,1.3,GOLD*light)
			if i==5 and g.s.ev.has("rlcab"):continue
			carrier(0,pos,wid,light)
			if i in [1,5]:
				# A slotted sleeve holds the address on the outgoing face.
				var face=clampf((cr+.18)*1.37,0.,1.)
				if face>.02:small_ticket(pos+Vector2(.22*sn,-.16)*wid,wid*face,i==5,light)
				else:
					var tab=pos+Vector2(.18*sn,-.209)*wid
					edge(tab.x-.086*wid,tab.y-.026*wid,.17*wid,.056*wid,.014*wid,GOLD*light)
	var pole=hub+Vector2(0.,-167.)*f
	place(pole,.0,f)
	peg(0.,-19.,9.,GOLD)
	ln(0.,-19.,sin(phase)*6.,-19.-cos(phase)*6.,SLATE,2.)
	restore()
	if g.s.mode=="field" and g.has_tex("mealcounter"):
		var carried=g.s.ev.has("rlcab")
		var pair=[[2,427.,421.,1317.],[0 if carried else 1,1190.,455.,309. if carried else 800.]]
		for row in pair:
			var src=[Rect2(127,0,375,934),Rect2(633,0,368,934),Rect2(1129,0,396,934)][row[0]]
			var loc=r.position+Vector2(row[1],689.)*f
			var h=row[2]*f
			var scale2=h/934.
			var ox=(row[3]-src.position.x)*scale2
			g.draw_set_transform(loc,.0,Vector2(1.,.155))
			disc(2.,-24.,h*.174,fade(DEEP,.38))
			restore()
			image_part("mealcounter",src,Rect2(loc.x-ox,loc.y-h,src.size.x*scale2,h),shade*Color("e4e4d7"))
	var n=r.position+Vector2(210.,551.)*f
	place(n,.0,f)
	center("巷 口    •    旧 号",-92,11,184,20,CLAY,"bold")
	restore()
	for j in 3:
		var p=r.position+r.size*Vector2(.318+j*.077,.444)
		g.stage.steam(p)
	if g.cfg.motion:g.stage.drizzle(Rect2(r.position+r.size*Vector2(.047,.02),r.size*Vector2(.201,.49)),48,.74,.97)

func spots():
	return [Vector2(1467,292),Vector2(1580,292),Vector2(1698,292),Vector2(1437,412),Vector2(1580,412),Vector2(1728,412)]

func width_of(i):
	return [101.,118.,103.,125.,122.,94.][i]

func missed(d,part):
	match part:
		"plain":
			g.s.bag.note="这只盒没有夹条，已经洗净归架。"
			g.sound.fx("bowl",.45,1.24)
		"green":d.refuse(part,"整段变绿只说明行程归档。看看每一晚的落笔人。")
		"bill":d.refuse(part,"这是备餐和计费印，盖印时还没有人接走。沿同一行看右边。")
		"old":d.refuse(part,"十七是上层旧纸写的号。压在它下面的柜条露了一点青边。")
		"low":d.refuse(part,"这扇门在一层，前面没有楼梯。先查临梯上面那户。")
		"first":d.refuse(part,"这一笔是前一晚的。后一晚的联单单独开过。")
		"box":d.refuse(part,"这是回铺后抄入的柜号。查手工回执上的当班签收。")
	g.checkpoint()

func draw(d):
	var k=d.key()
	var b=g.s.bag
	if k=="rlplate":
		rain(d,b)
		return
	env("mealtray")
	if k=="rlcab":cabinet(d,b)
	else:stub(d,b)
	var a=LABELS[k][int(b.step)]
	if b.handling.other:a=["双份","这只盒比旁边深，纸条写双份。这里没有遮住柜号的第二层纸。","点一下陶耳把盒子放回原位，另外一只也有纸条。"]
	d.guide(a[0],a[1],a[2],NOTE[k],1111.,393.)

func cabinet(d,b):
	var p=Vector2(574,454)
	if b.step==0:
		if b.handling.other:
			carrier(0,p,706.)
			shim(458,257,239,151,RICE)
			center("双   份",458,350,239,31,CLAY,"heading")
			edge(518,251,115,32,9,GOLD,SLATE)
			hit("nh:other",214,256,717,438)
			d.mark_at("other",Vector2(874,381),49.,g.hover=="nh:other")
			return
		# Two shelves retained in the same top-to-bottom order as the room.
		for i in 6:
			var x=310.+i%3*264.
			var y=325.+floori(float(i)/3.)*222.
			var w=width_of(i)*1.93
			if i%3==0:
				edge(171,y+58,810,21,10,Color("5f3528"),GOLD)
				edge(175,y+56,804,8,4,OLD)
			carrier(0,Vector2(x,y+62-w*.285),w)
			var id="nh:plain"
			if i in [1,5]:
				var label_="双份" if i==1 else "小份"
				place(Vector2(x,y+44.-w*.56),-.07 if i==5 else .065)
				if i==5:edge(-55,-28,108,67,4,NEW,TINT)
				edge(-49,-22,105,65,4,RICE,TINT)
				center(label_,-49,21,105,22,CLAY,"bold")
				edge(-24,-29,56,17,5,GOLD,TINT)
				restore()
				id="nh:other" if i==1 else "nh:small"
			var hot=hit(id,x-w*.51,y-106,w*1.02,178)
			if hot or (i in [1,5] and g.cfg.help):ln(x-60,y+89,x+60,y+89,MINT if hot else GOLD,2.8)
		return
	var u=d.blend("label")
	var lid=d.blend("lid")
	if lid>.018 and lid<.982:
		turning(lid,b)
		return
	if lid<.5:
		image_part("swallows",TOP,Rect2(p.x-386,p.y-305,772,612))
		if lid<.08:
			var start_pos=address_band(u)
			var x=start_pos.x
			var y=start_pos.y
			var v=d.blend("clasp")
			var lever=Vector2(574,704.+v*58.)
			if b.step==1:
				hit("nh:old",359,326,437,226)
				var hot=hit("nh:label",x,y+10,328,151)
				d.mark_at("label",Vector2(x+302,y+85),36,hot,CLAY)
			if v>.01:
				for i in [-1,1]:
					ln(lever.x+i*29,682.,lever.x+i*29,lever.y,INK,12.)
					ln(lever.x+i*29,682.,lever.x+i*29,lever.y,GOLD,8.)
				edge(528,lever.y-9,93,23,8,GOLD,TINT)
			if b.step==2:d.signal_at("clasp",lever,55.)
			if b.step==3:
				for i in [-1,1]:
					var q=Vector2(574+344*i,433)
					var hot=hit("nh:lid",q.x-57,q.y-114,114,229)
					d.mark_at("lid",q,42.,hot,CLAY)
					ln(q.x,q.y-65,q.x,q.y-123,CLAY,3.)
					poly([Vector2(q.x-7,q.y-113),Vector2(q.x+7,q.y-113),Vector2(q.x,q.y-125)],CLAY)
				hit("nh:lid",310,550,495,111)
		else: return
	else:
		image_part("swallows",INSIDE,Rect2(159,140,831,631))
		if lid<.95:return
		meal_record(b)

func address_band(u):
	var y=348.
	edge(351,y,447,175,23,NEW,STOVE)
	ln(365,y+21,780,y+21,STOVE,1.5)
	center("柳塘巷   /   二十七",365,y+86,412,32,STOVE,"heading")
	center("小份    •    备餐柜",372,y+137,403,20,STOVE,"bold")
	edge(390,y+12,21,153,6,fade(RICE,.42))
	var x=389+334.*u
	edge(x+4,y+16.,328,148,12,fade(DEEP,.25))
	edge(x,y+11.,328,148,12,OLD,CLAY)
	center("十 七",x,y+83,328,39,DONOR,"heading")
	center("配送    /    旧线",x,y+123,328,19,CLAY,"bold")
	ln(x+284,y+44,x+284,y+126,CLAY,1.4)
	arrow(x+302,y+87,CLAY,.95)
	return Vector2(x,y)

func meal_record(b,examine=true):
	edge(350,314,446,296,41,RICE,CLAY)
	center("熬粥时段    /    小份",356,352,436,22,STOVE,"heading")
	ln(375,371,773,371,CLAY)
	for i in 3:
		var x=429.+i*145.
		center(["时 段","备餐计费","交 付"][i],x-63,404,126,20,SLATE,"bold")
		if i!=2:ln(x+70,379,x+70,586,CLAY,1.)
	ln(372,422,777,422,CLAY)
	for i in 2:
		var y=462.+81.*i
		if i!=0:ln(373,y-40,773,y-40,CLAY)
		center("前一晚" if i==0 else "后一晚",367,y+9,127,21,CLAY,"bold")
		flake(574,y,29,STOVE)
		center("备",547,y+8,54,20,STOVE,"bold")
		if not examine:continue
		if b.step==4+i:
			hit("nh:bill",495,y-37,147,73)
			var hot=hit("nh:empty"+str(i+1),651,y-37,130,74)
			if hot or g.cfg.help:corner(654,y-32,117,65,CLAY)
		elif b.step>4+i:
			corner(654,y-32,117,65,STOVE)
			center("无落笔",655,y+8,116,20,STOVE,"bold")


func stub(d,b):
	var u=d.blend("unpin")
	var open=d.blend("fold")
	var y=444.+222.*open
	# The courier's handwritten part is accordion-folded under the route summary.
	shim(255,204,643,261,Color("e6efdc"))
	shim(260,391,635,y-339,RICE,false)
	txt("柳塘巷    /    行程归档",306,291,26,SLATE,"heading")
	var color=Color("208164")
	ln(303,319,851,319,STOVE,8.)
	ln(303,317,851,317,Color("6acf89"),3.1)
	for j in 7:disc(341.+79.*j,318,7.3,color)
	txt("转抄    /    龚绮柜",308,370,22,SLATE,"bold")
	right("十七号",611,370,234,22,CLAY,"bold")
	if b.step>=2:
		hit("nh:green",315,301,541,33)
		hit("nh:box",314,344,538,47)
	ln(268,392,885,392,CLAY,1.7)
	for i in 2:
		var line_y=454.+103.*i
		if y<line_y+20.:continue
		ln(303,line_y+56,849,line_y+56,fade(CLAY,.63))
		txt("前一晚" if not i else "后一晚",309,line_y,19,STOVE,"bold")
		txt("一层    十七",456,line_y,20,SLATE,"bold")
		txt("一盒",310,line_y+37,20,INK2)
		place(Vector2(706,line_y+14),.05 if i==1 else -.08)
		center("药铺  ·  当班",-105,5,223,24,fade(SLATE,.73 if i else .99),"serif")
		path([Vector2(-66,16),Vector2(2,17),Vector2(95,14),Vector2(71,21)],fade(INK2,.70 if i else .87),2.)
		restore()
		if b.step==2+i:
			var hot=hit("nh:recipient" if not i else "nh:repeat",588,line_y-38,273,93)
			if hot or g.cfg.help:corner(602,line_y-32,252,79,CLAY,14)
		if b.step>2+i:
			corner(602,line_y-32,252,79,LEAF,14)
			if i==0 and b.step==3:hit("nh:first",592,line_y-38,273,93)
	edge(252,y-5,650,65,8,Color("edcc97"),CLAY)
	ln(256,y+1,897,y+1,RICE,2.)
	center("手工回执   /   留在铺内",277,y+35,594,19,CLAY,"bold")
	for i in range(6):rect(557+i*9,y+40,4,10,CLAY)
	var pin=Vector2(575,207.-110.*u)
	place(pin)
	edge(-97,-25,195,78,18,SLATE,OLD)
	edge(-81,-12,163,46,14,GOLD,TINT)
	edge(-29,-7,58,39,6,STOVE,RICE)
	for i in [-1,1]:peg(i*61,12,9)
	restore()
	if b.step==0:
		var hot=hit("nh:unpin",pin.x-99,pin.y-36,197,99)
		d.mark_at("unpin",pin+Vector2(0,12),47.,hot)
	if b.step==1:
		var hot=hit("nh:fold",260,y-28,637,112)
		d.mark_at("fold",Vector2(576,y+32),51.,hot,CLAY)

func rain(d,b):
	var u=d.blend("wipe")
	var v=d.blend("stairs")
	var look=d.blend("upstairs")
	var end=d.blend("pharmacy")
	var zoom=1.+(.28*v+.075*u)*(1.-end)
	var diff=Vector2(-52.*v-453.*look+32.*end,-22.*v-39.*look)*(1.-end)
	var at_=Vector2(-82.*u*(1.-end),-54.*u*(1.-end))+diff
	at_=at_.clamp(Vector2(W,H)*(1.-zoom),Vector2.ZERO)
	var rect_=Rect2(at_,Vector2(W,H)*zoom)
	draw_tex("stair27",rect_.position.x,rect_.position.y,rect_.size.x,rect_.size.y)
	var plate=rect_.position+Vector2(311,449)*zoom
	var upper=rect_.position+Vector2(879.,187.)*zoom
	var low=rect_.position+Vector2(1333.,362.)*zoom
	place(plate,0.,zoom)
	center("二十七号",-145.,19.,290,45,SLATE,"heading")
	if u<1.:
		var w=(1.-u)*101.
		gradient(-123+100.*u,-43,w,91,fade(Color("eebf88"),.94),fade(Color("f4d1a0"),.80),true)
		# Droplets gather along the upper meniscus. Wiping only erases the
		# portion already passed, so beading on the right stays in place.
		var line=-126.+u*118.
		for j in 19:
			var tx=-116.+fposmod(61.28*j,89.)
			if tx<line:continue
			var a=sin(j*88.4)
			var speed=(13.+(a+1.)*14.)
			var h=fposmod(41.22*j+(g.time*speed if g.cfg.motion else .0),108.)
			var py=h-53.
			var size2=1.3+(a+1.)*1.27
			var op=smoothstep(0.,11.,h)*(1.-smoothstep(90.,108.,h))*(1.-u)
			var run=3.9+float((j*13)%14)
			var q=Vector2(tx-h*.038,py)
			var colors=[fade(STOVE,.37*op),fade(LENS,.49*op),fade(SNOW,.78*op)]
			for r_ in range(2):
				var back=q+Vector2(float(-r_),float(-r_))
				var tip=Vector2(back.x+1.6,back.y-run)
				path([tip,back+Vector2(size2*.56,-run*.39),back],colors[r_],size2*(1.15-.41*r_))
				disc(back.x,back.y,size2,colors[r_])
			disc(q.x-size2*.4,q.y-size2*.6,size2*.37,colors[2])
		if u>.01:
			var arc=PackedVector2Array()
			for i in 16:
				var t=float(i)/15.
				arc.append(Vector2(line+6.*sin(PI*t),-42.+83.*t))
			path(arc,fade(SLATE,.46*(1.-u)),4.)
			path(arc,fade(SNOW,.83*(1.-u)),1.7)
	restore()
	place(upper,0.,zoom)
	center("二十七",-36,8,72,20,SLATE,"bold")
	restore()
	place(low,-.105,zoom)
	center("十七  药铺",-68.,8.,136.,20,STOVE,"bold")
	restore()
	if g.cfg.motion:
		g.stage.drizzle(Rect2(rect_.position+Vector2(240,26)*zoom,rect_.size*Vector2(.52,.679)),105,1.45,1.27)
		g.stage.drizzle(Rect2(rect_.position+Vector2(98,157)*zoom,rect_.size*Vector2(.216,.678)),53,.83,.8)
	var stair_base=rect_.position+Vector2(586,608)*zoom
	var stair_top=rect_.position+Vector2(816,246)*zoom
	if b.step==0:
		var hot=hit("nh:wipe",plate.x-140,plate.y-57,301,115)
		d.mark_at("wipe",plate+Vector2(-82.+120*u,0),49.,hot,CLAY)
	if b.step==1:
		hit("nh:low",low.x-113,low.y-54,215,248)
		var hot=hit("nh:stairs",stair_base.x-128,stair_base.y-196,298,255)
		d.mark_at("stairs",stair_base,38.,hot)
		if hot or v>.01:
			for j in range(13):
				if j/12.>v:break
				var q=stair_base.lerp(stair_top,j/12.)
				dia(q.x,q.y,6,SUN)
	if b.step==2:
		var hot=hit("nh:upstairs",upper.x-179,upper.y-62,248,198)
		d.mark_at("upstairs",upper,53.,hot)
	if b.step==3:
		var hot=hit("nh:pharmacy",low.x-143,low.y-93,247,305)
		d.mark_at("pharmacy",low,64.,hot)
	if b.step>=3:
		edge(upper.x-227,upper.y+33,202,47,13,fade(BACK,.88),MINT)
		center("原十七   /   二层",upper.x-221,upper.y+64,188,19,LIT,"bold")
	if b.step>=4:
		edge(low.x-90,low.y+53,192,48,13,fade(BACK,.89),SUN)
		center("现十七   /   一层",low.x-84,low.y+84,180,19,SUN,"bold")
	gradient(0,583,W,281,fade(BACK,.0),fade(DEEP,.96))
	rect(0,864,W,36,fade(DEEP,.96))
	gradient(0,0,W,121,fade(DEEP,.98),fade(DEEP,.0))
	var message=STREET[b.step]
	edge(53,665,975,115,13,fade(BACK,.9))
	txt("柳塘巷     /    0"+str(mini(int(b.step+1),4))+"    "+message[0],83,709,23,SUN,"heading")
	fit(message[1],83,753,920,21,SNOW)
	var help_=b.handling.law
	var hot_=hit("nh:law",1088,694,235,66)
	edge(1088,694,235,66,16,fade(BACK,.87),LENS if hot_ else LINE)
	center("合上说明" if help_ else "门牌怎么改的",1090,735,231,19,LIT,"bold")
	if help_:
		edge(770,493,673,162,18,fade(BACK,.97),GOLD)
		para("临梯落地以后，各户重新按正门取号。旧柜条上写的号不跟着门牌走。同一串字可能在不同年份指向两户人，先查现在从哪一层进门。",805,541,606,21,33,PAPER)
	if b.note=="" and b.step<4:txt("看实景    /    直接点按，或按住拖动",251,844,19,PALE)


# Rigid shell of the reversible cover. Dimensions come from the two orthogonal
# product views. The retaining ring, domed front and recessed back have separate
# profiles. UVs shade the shell. Silhouette and visibility are physical.
const WHEEL=64
var axis=Vector2.ZERO
var depth_ratio=.0
var rise=.0
var cosine=1.
var sine=.0
var unit=1.
var bound
var atlas

func on_shell(x,y,z):
	return axis+Vector2(x*unit,(y*cosine-z*sine)*unit*depth_ratio)

func cap_rings(sign_,profiles,hub,radius,shade):
	var prev=[]
	var uv0=[]
	for slice in profiles:
		var rim=[]
		var uv=[]
		for i in range(WHEEL):
			var p=Vector2.from_angle(i*TAU/WHEEL)*slice.x
			rim.append(on_shell(300.*p.x,300.*p.y,slice.y))
			# The moving catch and the static print occupied the same arc in
			# the atlas. Use neighbouring enamel for this narrow cap strip.
			var v=Vector2(p.x,p.y*sign_)
			var near_latch=1.-smoothstep(.14,.31,absf(v.x))
			var limit=.744 if v.y<0. else .895
			if sign_>0.:v.y=lerpf(v.y,clampf(v.y,-limit,limit),near_latch)
			elif v.y<0. and absf(v.x)<.24:
				var slip=signf(v.x) if absf(v.x)>.006 else 1.
				v=v.rotated(slip*.265*smoothstep(.74,.953,absf(v.y))*near_latch)
			uv.append((hub+v*radius)/atlas)
		if prev.size():
			for i in range(WHEEL):
				var k=(i+1)%WHEEL
				if (rim[i]-prev[i]).cross(rim[k]-prev[i])*sign_<=.0:continue
				var vertices=PackedVector2Array([prev[i],rim[i],rim[k],prev[k]])
				var coords=PackedVector2Array([uv0[i],uv[i],uv[k],uv0[k]])
				g.draw_primitive(vertices,PackedColorArray([shade]),coords,bound)
		prev=rim
		uv0=uv

func rim_wall():
	var high=PackedVector2Array()
	var low=PackedVector2Array()
	var c=Color("976842")
	for i in range(WHEEL/2+1):
		var p=Vector2.from_angle(i*TAU/WHEEL)*300.
		high.append(on_shell(p.x,p.y,9.))
		low.append(on_shell(p.x,p.y,-16.))
	if sine<.001:return
	for i in range(WHEEL/2):
		var edge_c=Color("8f6148") if i<4 or i>25 else Color("d2a67c") if i>17 else Color("f5d7af")
		var idx=i+1
		var pts=PackedVector2Array([high[i],high[idx],low[idx],low[i]])
		g.draw_primitive(pts,PackedColorArray([edge_c]),PackedVector2Array())
	path(high,SLATE,2.4)
	path(low,SLATE,2.7)
	var seam=PackedVector2Array()
	for i in range(high.size()):seam.append(high[i].lerp(low[i],.67))
	path(seam,c,2.9)
	for i in [7,8,12]:
		var p=seam[i].lerp(high[i],.36)
		var q=seam[i+1].lerp(high[i+1],.36)
		ln(p.x,p.y,q.x,q.y,SNOW,2.2)

func hold_pin(front):
	var p=on_shell(.0,296.*front,.0)
	var r=unit*(.65+.35*absf(cosine))
	# Raised front catch folds flat against the axle before rolling over.
	if front>0. and cosine>.35:
		var h=unit*maxf(.16,smoothstep(.35,.85,cosine))
		for j in [-1,1]:
			var x=p.x+j*19.*unit
			edge(x-12.*unit,p.y-30.*h,24.*unit,73.*h,7.,GOLD,SLATE)
			ln(x-6*unit,p.y-21.*h,x-6*unit,p.y+16.*h,SNOW,2.8)
			ln(x-8*unit,p.y+12.*h,x+9*unit,p.y+12.*h,CLAY,3.)
		return
	var w=unit*64.
	edge(p.x-w,p.y-14.*r,2.*w,31.*r,5.,Color("9d6431"),TINT)
	for j in range(-7,8):
		var x=p.x+6.*j*unit
		ln(x,p.y-12.*r,x,p.y+13.*r,Color("613c2d"),2.)
		ln(x+1.7,p.y-8.*r,x+1.7,p.y+3.*r,GOLD,2.2)
	for j in [-1,1]:
		var x=p.x+j*53.*unit
		edge(x-14*unit,p.y-34*r,28*unit,68*r,10,GOLD,TINT)
		ln(x-8*unit,p.y-21*r,x-8*unit,p.y+9*r,SNOW,3.6)
		ln(x-5*unit,p.y+25*r,x+7*unit,p.y+25*r,CLAY,4.)

func turning(u,b):
	var pose=smoothstep(.10,.96,u)
	var lean=pose*PI
	cosine=cos(lean)
	sine=sin(lean)
	unit=lerpf(.964,1.076,pose)
	depth_ratio=lerpf(.868,.839,pose)
	rise=sin(PI*u)
	axis=Vector2(574.,447.).lerp(Vector2(578.,478.),pose)+Vector2(-14.*rise,-110.*rise)
	bound=g.tex("swallows")
	atlas=bound.get_size()
	var light=Color.WHITE.lerp(Color("efdcc4"),sine*.54)
	var lower=smoothstep(.69,.97,u)
	# Bowl stays on the bronze contacts. The inner plate settles above it.
	if lower<1.:
		g.draw_set_transform(Vector2(574,480),.0,Vector2(1.-lower*.11,.84-lower*.09))
		disc(7.,20.,303,fade(DEEP,.40))
		disc(.0,10.,295,SLATE)
		disc(.0,10.,290,Color("033448"))
		disc(.0,2.,287,Color("10656b"))
		disc(.0,-8.,283,Color("b38058"))
		disc(.0,-8.,277,GOLD)
		disc(.0,-8.,268,SLATE)
		disc(.0,-8.,261,Color("a3bcb7"))
		disc(.0,2.,247,Color("8d9d9c"))
		disc(.0,15.,227,Color("ead7b8"))
		disc(.0,17.,222,Color("ebdfc8"))
		g.draw_arc(Vector2(.0,17.),219.,.85,2.51,29,SNOW,3.6,true)
		g.draw_arc(Vector2(.0,-8.),266.,.63,1.42,25,SNOW,2.,true)
		for j in [1,2,3]:
			g.draw_arc(Vector2(.0,17.),211.+j*2.,.42+j*.142,1.39,21,fade(EDGE,.26),1.4,true)
		restore()
		var catch_p=Vector2(574.,704.+58.*(1.-smoothstep(.01,.38,u)))
		edge(537,702,74,32,9,SLATE,Color("0e363c"))
		for j in [-1,1]:
			ln(catch_p.x+j*29.,708.,catch_p.x+j*29.,catch_p.y,SLATE,14.)
			ln(catch_p.x+j*29.,708.,catch_p.x+j*29.,catch_p.y,GOLD,9.)
		edge(528,catch_p.y-9,93,23,8,GOLD,TINT)
		g.draw_set_transform(Vector2(594.,479.),.0,Vector2(.98,.2+.62*absf(cosine)))
		disc(.0,.0,266.,fade(SLATE,.52))
		restore()
	# The insulated horns are attached to the axle, not to the hot shell.
	for j in [-1,1]:
		var grip=axis+Vector2(296.*j,0.)*unit
		# Chamfered ears remain horizontal in the investigator's hands.
		# Their pivots rotate independently of the vessel's upper rim.
		var edge_pts=[]
		var inner_pts=[]
		var half=92.*unit*(1.-.28*sine)
		for i in 25:
			var a=float(i)/24.
			var y=a*2.-1.
			var spread=pow(maxf(.0,1.-y*y),1.41)
			edge_pts.append(grip+Vector2((67.*spread+8.+y*8.)*j*unit,y*half-24.))
			inner_pts.push_front(grip+Vector2((-14.+22.*spread+y*6.)*j*unit,y*half-24.))
		edge_pts.append_array(inner_pts)
		poly(edge_pts,Color("fce3c8")*light)
		outline(edge_pts,TINT,2.6)
		var highlight=[]
		for k in range(4,12):highlight.append(edge_pts[k]-Vector2(j*9.*unit,-2.))
		path(highlight,SNOW,4.)
		path(inner_pts.slice(4,18),Color("bd926b"),5.)
		edge(grip.x-19*unit,grip.y-27*unit,38*unit,42*unit,9.,TINT,BRONZE)
		peg(grip.x,grip.y-4.,14.*unit,BRONZE)
	rim_wall()
	# Draw back-facing profile first. Steep sections are culled per sector.
	var crown=[Vector2(0,57),Vector2(.49,57),Vector2(.81,47),Vector2(.93,31),Vector2(1.,9.)]
	var recess=[Vector2(0,-5),Vector2(.81,-5),Vector2(.865,-21),Vector2(.948,-22),Vector2(1.,-16.)]
	cap_rings(1.,crown,Vector2(1084.,348.),Vector2(261.,226.),light)
	cap_rings(-1.,recess,Vector2(1807.,371.),Vector2(279.,234.),light)
	hold_pin(1.)
	if cosine>.12:hold_pin(-1.)
	if cosine>.08:
		# Both slips stay secured in one side rail throughout the lift.
		var k=.934+unit*.066
		var spot=on_shell(.0,.0,59.)
		var fy=k*cosine
		g.draw_set_transform(spot-Vector2(574.*k,448.*fy),.0,Vector2(k,fy))
		address_band(1.)
		restore()
	elif cosine<-.06:
		var k=unit/1.076
		var fy=k*-cosine
		var spot=on_shell(.0,.0,-7.)
		g.draw_set_transform(spot-Vector2(578.*k,478.*fy),.0,Vector2(k,fy))
		meal_record(b,false)
		restore()
