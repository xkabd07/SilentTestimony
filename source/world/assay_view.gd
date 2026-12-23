extends "res://world/assay_shared.gd"
# A sealed object stays in its original carrier. The comparison window renders
# the recorded scale. The printed notes are deliberately below the sight line.
func draw(d):
	backdrop()
	var b=g.s.bag
	var k=d.key()
	var contents=d.NOTE[k][b.step]
	var e=g.stage.spot_from_id(k)
	var ready=d.ready()
	txt("锚检站    ·    清晨读窗     /     "+e.source,99,135,20,CHALK,"bold")
	right("只读封存    /    保留原号",681,136,361,18,PAPER)
	match k:
		"cut":section(d,b)
		"clock":events(d,b)
		"med":recording(d,b)
	var x=1143.
	var w=385.
	var n=d.ORDER[k].size()
	fit(e.name,x,194,w-78,22,MINT,"bold")
	right("留档" if ready else "%d / %d"%[b.step+1,n],x+w-76,193,76,18,SUN,"mono")
	for i in n:ln(x+i*w/n,220.,x+(i+1)*w/n-7.,220.,SUN if i<b.step else LIT if i==b.step else LINE,2.8)
	fit(contents[0],x,282,w,32,PAPER,"heading")
	para(contents[1],x,339,w-3,21,35,PALE,"ui",4)
	ln(x,484,x+w,484,fade(SHIFT,.61))
	if b.assay.explain:
		para(d.LEARN[k],x,525,w,19,31,LIT,"ui",5)
	else:para(contents[2],x,526,w,21,33,SUN,"ui",4)
	if hit("aq:learn",x,672,w,57) or b.assay.explain:ln(x,726,x+w,726,MINT,2.1)
	dia(x+12,699,7.,SUN,b.assay.explain)
	txt("合上注解" if b.assay.explain else "这件仪器怎么看",x+35,706,20,MINT,"bold")
	if b.note=="":
		fit("已核完，可留存原件读数。" if ready else "捏住实物沿轨拖动，或直接点按部位。方向键和手柄可选，确认键操作。",253,843,960,19,PALE)

func dark_contact(p,idx,w):
	# Area normalized to the vertical cut, not to a second undocumented ruler.
	var rad=SITE[idx]*12.*w
	place(p,0.,1.)
	g.draw_arc(Vector2(0.,-2.*w),rad+4.*w,.24,PI-.24,26,Color("c47a44"),6.4*w,true)
	g.draw_arc(Vector2.ZERO,rad,.24,PI-.24,27,Color("281824"),6.*w,true)
	g.draw_arc(Vector2.ZERO,rad-4.*w,.47,1.99,23,Color("431b24"),2.9*w,true)
	for j in range(12):
		var dir=Vector2.from_angle(.34+j*.229)
		var len_=(1.7+fposmod(j*4.2,3.))*w
		g.draw_line(dir*(rad+2.*w),dir*(rad+len_+2.*w),Color("511d2d"),1.6*w,true)
	restore()

func section(d,b):
	var u=d.blend("lip")
	if u<.998:
		var p=Vector2(449.+174.*u,433.)
		for sign_ in [-1,1]:
			var py=p.y+sign_*174.
			ln(187,py,951,py,fade(END_BLUE,.94),20.)
			ln(181,py-9.,940,py-9.,OPAL,1.7)
			ln(193,py+7.,932,py+7.,SHIFT,1.3)
			for j in 3:peg(853.+32.*j,py,6.,BRONZE)
		token(2,p,712.)
		three_marks(p,712./845.)
		var copper=p+Vector2(-242.,99.)
		if b.step==0:
			hit("aq:shine",p.x-119.,p.y-67.,292.,114.)
			inspection_mark("aq:lip",copper,56.,MINT,false)
			sweep_arrow(copper+Vector2(43,40),copper+Vector2(185,40))
		return
	if b.step>=4:
		cross_section(d,b)
		return
	var lane=d.last_contact()
	var center_=Vector2(166.,434.) if lane<0 else d.PHOTOCENTER[lane]
	if d.grabbed=="loupe":center_=Vector2(clampf(d.at.x,166.,896.),425.)
	elif d.last.begins_with("mark") and d.transition>.0:
		var origin_=Vector2(166.,434.) if d.prior<0 else d.PHOTOCENTER[d.prior]
		center_=origin_.lerp(center_,d.blend(d.last))
	edge(156,296,830,248,40,Color("829ee4"),CHALK)
	edge(167,304,810,231,37,Color("28386e"),LIT)
	edge(177,321,792,200,23,CHALK,EDGE)
	edge(190,343,768,157,20,Color("793833"),EDGE)
	edge(194,349,758,126,15,Color("a45841"),NIB)
	for i in 7:
		ln(215,478.+i*2.4,934,478.+i*2.4,Color("602534") if i%2 else Color("bd774b"),1.6)
	for i in 3:
		var q=d.PHOTOCENTER[i]
		var x=q.x
		var inspected="mark"+str(i) in b.assay.observed
		dark_contact(q-Vector2(.0,24.),i,1.)
		ln(x,305.,x,342.,INK2,2.2)
		if not inspected:inspection_mark("aq:mark"+str(i),q,72.,CHALK,false)
		else:hit("aq:mark"+str(i),x-73.,357.,146.,135.)
		center("触点   "+["Ⅰ","Ⅱ","Ⅲ"][i],x-91.,270.,182.,19,SUN if not inspected else MINT,"bold")
		center(("%.1f / %.1f"%[SITE[i],REF[i]]) if inspected else "—    /    —",x-97.,603.,194.,23,LIT if inspected else DIM,"mono")
		if inspected:ln(x-45,622,x+45,622,MINT,1.9)
	if g.cfg.motion:
		var phase=sin(g.time*.411)*13.
		poly([Vector2(390.+phase,345.),Vector2(453.+phase,345.),Vector2(363.+phase,476.),Vector2(302.+phase,476.)],fade(SNOW,.13))
	var near=-1
	for i in 3:
		if center_.distance_to(d.PHOTOCENTER[i])<48.:near=i
	if near>=0:
		disc(center_.x,center_.y,89.,Color("c4744d"))
		dark_contact(center_-Vector2(.0,26.),near,1.42)
		var u2=SITE[near]*17.
		ln(center_.x-u2,center_.y-11.,center_.x+u2,center_.y-11.,SNOW,1.6)
		for s in [-1,1]:ln(center_.x+u2*s,center_.y-34.,center_.x+u2*s,center_.y+21.,SNOW,2.)
	else:
		disc(center_.x,center_.y,89.,fade(SHIFT,.175))
	var handle=center_+Vector2(102.,.0)
	token(0,center_,270.,.0,Color.WHITE,true)
	inspection_mark("aq:loupe",handle,39.,SUN,false)
	center("现场宽度     /     同型对照      ·      毫米",209,668,729,19,PALE,"bold")

func cross_section(d,b):
	var u=d.blend("path")
	var done=b.step==5
	var x=279.+579.*u
	for i in 3:
		var q=d.PHOTOCENTER[i]
		center("%s  %.1f / %.1f mm"%[["Ⅰ","Ⅱ","Ⅲ"][i],SITE[i],REF[i]],q.x-109,286,218,20,CHALK,"bold")
		ticks(q.x-45.,297.,11,9.,fade(OPAL,.9),5.)
	token(1,Vector2(572.,442.),852.,.0,Color.WHITE,true)
	var border=PackedVector2Array()
	var exposed=PackedVector2Array()
	for i in 154:
		var px=179.+5.1*i
		var y=384.+1.9*sin(px*.044)+.87*sin(px*.217)
		for k in 3:
			var dx=(px-d.PHOTOCENTER[k].x)/(20.*SITE[k])
			y+=pow(maxf(.0,1.-dx*dx),2.5)*[14.,24.,42.][k]
		var p=Vector2(px,y)
		border.append(p)
		if px<=x+1.:exposed.append(p+Vector2(.0,-9.))
	path(border,Color("733635"),12.)
	path(border,Color("291723"),6.21)
	path(exposed,CHALK,2.1)
	light_strip(254,360,697,144)
	if not done:
		hit("aq:laminate",327,458,576,74)
		ln(x,331.,x,546.,LIT,2.7)
		token(2,Vector2(x-39.,597.),167.,-1.57,Color.WHITE,true)
		inspection_mark("aq:path",Vector2(x-39.,628.),48.,MINT,false)
		if u<.3:sweep_arrow(Vector2(306.,630.),Vector2(841.,630.))
	else:
		ln(282.,579.,859.,579.,MINT,1.8)
		for q in d.PHOTOCENTER:ln(q.x,579.,q.x,549.,MINT,1.9)
		center("相连炭层     /     一层",218,639,700,24,LIT,"heading")

func events(d,b):
	var f=d.blend("spindle")
	var out=d.blend("log")
	var match_=d.blend("seal")
	# The reader's three physical vanes catch window light. The copper crimp
	# is left intact. A detent at the lower horn releases the paired carrier.
	if f<.991:
		var hub=Vector2(445.,447.)
		var angle=f*PI*.42
		var claw=hub+Vector2(180.,8.).rotated(angle)
		disc(hub.x,hub.y,214.,Color("081535"))
		circle(hub.x,hub.y,218.,SHIFT,2.)
		circle(hub.x,hub.y,227.,COPPER,1.6)
		for i in 21:
			var dir=Vector2.from_angle(i*.068)
			g.draw_line(hub+dir*219.,hub+dir*(235. if i%5==0 else 226.),MINT,1.8,true)
		token(0,hub,449.,angle)
		if b.step==0:
			inspection_mark("aq:spindle",claw,45.,LIT,false)
			if g.cfg.help or over("aq:spindle"):sweep_arrow(Vector2(681.,470.),Vector2(658.,615.))
		place(Vector2(834.,411.),-.112)
		for i in [2,1,0]:
			ticket(-109.+12.*i,-110.+18.*i,206.,245.,"P-7",CARDINAL)
			if i==0:
				for j in 5:ln(-78,-29.+j*15.,66,-29.+j*15.,EMBOSS,2.4)
				center("13:07:12",-103.,108.,191.,25,CARDINAL,"mono")
		restore()
		hit("aq:report",703,275,286,355)
		center("出单副本    × 3",709.,633.,276.,18,CHALK,"bold")
		return
	var axis=Vector2(309.,445.)
	if out<.985:
		token(0,axis,291.,PI*.42)
		var x=471.+338.*out
		edge(346,310,x-327,266,19,VELLUM,COPPER)
		ln(363,445,x+14,445,EDGE,1.8)
		if out>.29:
			for i in 2:
				fit(["写入提交","保护事件"][i],387,394.+129.*i,x-381,28,NIB,"heading")
		edge(x-17.,308.,78.,273.,21,COPPER,CHALK)
		ln(x+11,349.,x+11.,514.,CHALK,4.)
		ln(x+27,349.,x+27.,514.,CHALK,4.)
		if b.step==1:
			inspection_mark("aq:log",Vector2(x+17.,448.),54.,LIT,false)
			sweep_arrow(Vector2(562.,446.),Vector2(904.,446.))
		return
	center("封存原页    ·    从上到下追加",223,271,683,21,CHALK,"heading")
	var loc=Vector2(189.,305.)
	for i in 2:
		var origin_=loc+Vector2((1.-match_)*226.*i,159.*i)
		var dx=origin_.x
		var dy=origin_.y
		place(origin_)
		shim(.0,.0,591.,135.,VELLUM if i==0 else Color("e1ede6"))
		edge(12,13,115,108,11,Color("254569"),COPPER)
		center("同笔" if match_>.988 else "索引",13,77,112,23,LIT,"bold")
		txt("第五次写入" if i==0 else "设备保护",151,59,26,INK2,"heading")
		txt("已提交" if i==0 else "已进入",154,101,21,SEA,"bold")
		if i==0:txt("13:07:12",378,73,27,CARDINAL,"mono")
		else:txt("相邻记项",383,75,22,INK2,"bold")
		for j in [0,1,2,3]:
			var offset=[22.,45.,85.,102.][j]
			var y=125. if not i else -13.
			edge(offset,y,12.,21.,3.,COPPER if not i else DARK_BLUE,NIB)
		restore()
		if b.step==2:
			if i==1:
				inspection_mark("aq:seal",origin_+Vector2(72.,69.),58.,MINT,false)
				sweep_arrow(origin_+Vector2(-9,66),loc+Vector2(35,225))
			else:hit("aq:face",dx+350,dy+19,202,99)
		if b.step==3:
			var on=hit("aq:early" if not i else "aq:late",dx+7,dy+2,573,122)
			if on or g.cfg.help:corner(dx+141,dy+16,389,104,SEA,16.)
	if match_>.989:
		ln(817,367,817,525,MINT,3.1)
		path([Vector2(809,512),Vector2(817,525),Vector2(825,512)],MINT,3.1)
		center("先",844,375,94,25,LIT,"heading")
		center("后",844,541,94,25,LIT,"heading")
		if b.step==4:
			stamp_oval(Vector2(724,542),"后",CARDINAL)
			center("同笔事务    ·    提交先于保护",212.,657.,710.,22,LIT,"bold")
	else:center("对齐索引的两对缺齿",253.,653.,660.,19,PALE)

func recording(d,b):
	var u=d.blend("sample")
	if u<.985:
		var origin_=Vector2(493,440)
		token(1,origin_,473.)
		var q=Vector2(501.,513.-131.*u)
		edge(q.x-42.,q.y-14.,81.,33.,12.,BRONZE,UMBER)
		ln(q.x-24.,q.y-8.,q.x+24.,q.y-8.,SNOW,3.)
		if b.step==0:
			inspection_mark("aq:sample",q,49.,MINT,false)
			sweep_arrow(Vector2(573.,476.),Vector2(573.,329.))
		ln(690.,447.,783.,447.,SHIFT,1.8)
		txt("本地读头",807.,453.,23,LIT,"heading")
		txt("罩外联动",807.,491.,18,OPAL)
		return
	var n=d.blend("span")
	var block=Rect2(712.,326.,185.,182.)
	center("本地采样时序    /    间距为示意",161,276,778,22,CHALK,"heading")
	ln(199,364,956,364,fade(OPAL,.39),1.4)
	ln(199,474,956,474,fade(OPAL,.39),1.4)
	txt("采样",138.,375.,19,LIT,"bold")
	txt("干扰",138.,480.,19,LIT,"bold")
	for i in 18:
		var x=220.+i*42.
		var v=Vector2(x,364.+sin(i*1.17)*13.+cos(i*.53)*6.)
		if i<=13:
			if i>0:
				var k=i-1
				ln(x-42.,364.+sin(k*1.17)*13.+cos(k*.53)*6.,v.x,v.y,MINT,2.1)
			disc(v.x,v.y,7.,MINT)
			disc(v.x-2,v.y-2,2.5,SNOW)
		else:circle(x,364.,6.,fade(LINE,.98),1.7)
		ln(x,515.,x,522.,PALE,1.4)
	var band=PackedVector2Array()
	for i in 245:
		var x=220.+2.91*i
		var width=maxf(.0,1.-pow((x-794.)/87.,2.))
		band.append(Vector2(x,474.-(19.*sin(i*3.6)+25.*sin(i*.62)+7.*sin(i*.13))*width))
	path(band,SUN,2.1)
	var p=Vector2(766.,364.+sin(13.*1.17)*13.+cos(13.*.53)*6.)
	if b.step==1:
		hit("aq:after",708,415,214,99)
		inspection_mark("aq:last",p,34.,MINT,false)
	elif b.step>=2:
		corner(p.x-17.,p.y-19.,34.,38.,MINT,10.)
		ln(p.x,p.y-26.,p.x,304.,LIT,1.8)
		center("记录止点",663,300,203,17,MINT,"bold")
	if b.step==2:
		if hit("aq:burst",692.,416.,207.,110.) or g.cfg.help:corner(702.,416.,185.,103.,SUN)
	elif b.step>=3:
		rect(block.position.x,block.position.y,block.size.x,block.size.y,fade(SUN,.094))
		for i in 14:
			var x=715.+13.*i
			ln(x,415.,x+7.,403.,fade(SUN,.69),1.8)
		txt("误差带",137,615,19,OPAL,"bold")
		ln(231,604,956,604,OPAL,2.3)
		var spread=8.+223.*n
		var axis=661.
		var q=Vector2(axis+spread,607.)
		gradient(axis-spread,571.,spread,67.,fade(SHIFT,.09),fade(LIT,.35),true)
		gradient(axis,571.,spread,67.,fade(LIT,.35),fade(SHIFT,.09),true)
		for sign_ in [-1.,1.]:
			var x=axis+sign_*spread
			ln(x,567.,x,646.,LIT,3.)
		token(2,q,124.,.0,Color.WHITE,true)
		if b.step==3:
			hit("aq:precise",230.,558.,367.,93.)
			inspection_mark("aq:span",q,48.,MINT,false)
			sweep_arrow(Vector2(735.,566.),Vector2(912.,566.))
		else:
			center("外部对时仍有误差",260.,613.,521.,19,LIT,"bold")
	else:
		center("实心为有效采样    ·    空心表示无有效值",172.,603.,822.,20,PALE)

