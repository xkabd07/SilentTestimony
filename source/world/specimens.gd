extends "res://world/binder.gd"
# The receipt is a single, two-sided, creased object. Its three leaves share the
# same hinge positions in the illustration, hit geometry and pen recording step.
const SLIP=Vector2(924,561)
const SEAM=308.
const HOME=Vector2(784,427)
const Stock=preload("res://world/clinic_stock.gd")
const FINDING=[
	["左上第二磨牙","咬合面留下浅磨痕，银汞边缘还很清楚。磨耗受用牙习惯影响，只能粗估修复时间。","找修复材料的接收凭证","切面 · 27"],
	["左无名指","第二节有陈旧骨痂，手指已经长歪。要比受伤前后的原片，不能只凭畸形认人。","伤情可以核对，身份仍待验","骨片 · 左"],
	["肘与膝","右膝、左肘有低温接触痕。它们指出哪里碰过冷面，无法单独说明死因。","把接触和失温分开查","表层 · 冷区"]]
const ZONES=[Vector2(.349,.342),Vector2(.736,.286),Vector2(.816,.647),Vector2(.662,.765)]
const CLOSES=[Vector2(.270,.36),Vector2(.30,.65),Vector2(.620,.18),Vector2(.828,.394),Vector2(.795,.824)]
const SUGGEST=["最小一片的齿肩磨薄","夹层里露出一角卡片","两道笔脊围着一只透明墨囊","封条朝上，纸件有折痕","两颗扣子的材料不同"]
var pulling=false
var touch=Vector2.ZERO
var turn=0.
var settling=0.
var phase=0.
var previous=0
var last=-1
var progress=.0
var flag=.0
var sticky=-1
var photo_age=.0
var status=""

func reset():
	pulling=false
	turn=.0
	settling=.0
	progress=.0
	phase=.0
	last=-1
	sticky=-1
	photo_age=.0
	flag=.0

func update(dt):
	phase+=dt
	settling=move_toward(settling,0.,dt*(2.48 if g.cfg.motion else 99.))
	flag=move_toward(flag,0.,dt*2.4)
	if settling==0. and not pulling: progress=move_toward(progress,.0,dt*4.7)
	if g.s.bag.step==4: photo_age+=dt

func press(id,p):
	touch=p
	pulling=id=="crease" and g.s.bag.step in [1,2,3]
	if pulling:
		settling=0.
		progress=.0
		turn=1. if g.s.bag.step==1 else -1.

func move(id,p):
	if pulling and id=="crease":
		progress=clampf((p.x-touch.x)*turn/250.,0.,1.)
		if progress>.83 and flag==0.:
			flag=.94
			g.sound.fx("paper",.38,1.32)

func up(id,dest,p):
	if id=="crease" and pulling:
		pulling=false
		if progress>.45 or (p.distance_to(touch)<8. and dest==id):
			g.activate("unfold",p)
		else:
			status="从折口向"+("右" if turn>0 else "左")+"拨，或直接点一下折口。"
			g.s.bag.note=status
		return true
	return false

func announce(b):
	previous=int(b.step)
	settling=1.-progress if g.cfg.motion else 0.
	progress=0.
	pulling=false
	if previous==3: photo_age=.0

func printing(idx):
	# All printing is registered to a panel, never to the screen.
	ln(75. if idx==0 else 0.,178.,237. if idx==2 else 308.,178.,UMBER,2.)
	if idx==0:
		txt("乔氏齿科",73,103,37,TINT,"heading")
		txt("望 津 门 诊    /    结 算 联",75,144,17,INK2,"bold")
		txt("牙位",83,243,23,INK2)
		txt("项目",83,311,23,INK2)
		txt("结算",83,396,23,INK2)
		ln(82,346,308,346,FAINT)
		ticks(82,452,39,5.,INK2)
	elif idx==1:
		txt("左上第二磨牙",27,243,32,INK,"heading")
		fit("银汞合金充填  /  邻面成形",27,311,262,22,TINT)
		txt("现金",27,396,26,INK)
		ln(0,346,267,346,FAINT)
	else:
		right("11842.01.09",12,115,223,28,TINT,"mono")
		seal_brand(128,356,76,"收   讫",fade(VERMILION,.81))
		circle(128,356,65,fade(VERMILION,.55),1.1)

func section(p,idx,scale_x=1.,mirror=false,hidden_edge=0.):
	var box=Stock.strip(idx)
	var w=SEAM*maxf(.004,absf(scale_x))
	if scale_x<0.:p.x-=w
	var back=mirror!=(scale_x<0.)
	var dark=clampf(absf(scale_x)*.43+.57,.0,1.)
	image_part(Stock.IMAGE,box,Rect2(p.x,p.y,w,SLIP.y),Color(dark,dark,dark),back)
	if w<4.:return
	g.draw_set_transform(p,0.,Vector2(w/SEAM,1.))
	if back:
		# Folded over the middle, the left panel shows the end of the
		# marginal note. The other half stays hidden until turned over.
		if idx==0:Stock.write(self,Stock.START-Vector2(2.*SEAM,0.),1.,dark,hidden_edge)
	else:printing(idx)
	restore()

func fullsheet(x,y,face,sz=1.,reveal=true):
	var w=SLIP.x*sz
	var h=SLIP.y
	var shade=clampf(sz*.55+.45,0.,1.)
	Stock.sheet(self,Rect2(x,y,w,h),not face,Color(shade,shade,shade))
	if w<9.:return
	if face:
		for j in 3:
			g.draw_set_transform(Vector2(x+j*SEAM*sz,y),0.,Vector2(sz,1.))
			printing(j)
	else:
		g.draw_set_transform(Vector2(x,y),0.,Vector2(sz,1.))
		Stock.write(self,Stock.START,1.,shade)
		var r=clampf((photo_age-.54)*1.37,0.,1.) if g.cfg.motion else 1.
		if reveal and r>0.:Stock.under(self,Vector2.ZERO,1,fade(VERMILION,.82),r)
	restore()

func tie_band(p,r):
	# B-114 identifies the detachable transport wrap, not the dental account.
	var k=smoothstep(.0,.58,r)
	var centre=(p+Vector2(0.,-72.)).lerp(Vector2(153.,446.),k)
	centre.y-=118.*sin(PI*k)
	place(centre,-.5*PI*k,1.-.12*k)
	var pos=Vector2(0.,-40.)
	var a=1.
	var col=fade(Color("263f58"),a)
	var rim=fade(Color("e4b770"),a)
	edge(pos.x-163.,pos.y,326.,79.,15.,col,rim)
	ln(pos.x-123.,pos.y+7.,pos.x+123.,pos.y+7.,rim)
	center("B - 114",pos.x-145.,pos.y+53.,290.,34,fade(PAPER,a),"mono")
	edge(pos.x-166.,pos.y+16.,38.,47.,12.,col,rim)
	edge(pos.x+128.,pos.y+16.,38.,47.,12.,col,rim)
	for i in [-1,1]:
		disc(pos.x+147.*i,pos.y+40.,9.,rim)
		disc(pos.x+146.*i,pos.y+37.,4.,fade(SNOW,a))
	restore()

func receipt(b):
	var step=int(b.step)
	var prev=previous if settling>0. else step
	var count=step if settling==0 else prev
	var r=1.-settling if settling>0. else progress
	var delta=1.-cos(r*PI)
	var show=clampi(count,1,4)
	var wide=SEAM*minf(3.,show+delta*.5)
	var top=HOME-Vector2(wide,SLIP.y)*.5
	var x=top.x
	var y=top.y
	var gradient_size=Vector2(wide,SLIP.y)
	var arrow=1. if step==1 else -1.
	if show==2:
		x=HOME.x-SEAM+SEAM*delta*.25
	var final_width=wide
	if show==3 and r>.0: final_width=maxf(5.,absf(cos(r*PI))*SLIP.x)
	var first=HOME.x-final_width*.5
	rect(first+21,y+24,final_width-23.,SLIP.y-29.,fade(DEEP,.43))
	rect(first+14,y+17,final_width-22.,SLIP.y-24.,fade(BACK,.41))
	if show<=2:
		if show==1:
			section(Vector2(x+SEAM,y),0,-1.,false,SEAM*maxf(0.,1.-delta))
			section(Vector2(x+SEAM,y),2,delta-1.)
		if show==2:
			section(Vector2(x,y),1)
			section(Vector2(x+SEAM-.1,y),2)
			section(Vector2(x,y),0,1.-delta,true)
			if delta<.96: gradient(x+(1.-delta)*SEAM,y+8,36,SLIP.y-22,fade(NIB,.25),fade(NIB,0.),true)
		var u=HOME.x+(SEAM*.49 if show==1 else .0)
		gradient(u-11,y+10,11,SLIP.y-24,fade(NIB,0.),fade(NIB,.12),true)
		ln(u,y+10,u,y+SLIP.y-14,fade(SNOW,.64),1.25)
	else:
		fullsheet(first,y,show==3 and r<.5,final_width/SLIP.x)
	tie_band(Vector2(x+SEAM*.5,HOME.y),r if show==1 else 1.)
	if step<=3:
		var end=HOME.x+[-1.,.5,0.,1.43][step]*SEAM
		var hot=hit("crease",end-65,y+66,136,SLIP.y-126)
		if not pulling and settling==0.:
			var p=Vector2(end,HOME.y+108.)
			var off=arrow*(71+8.*sin(3.*clock()))
			ln(p.x,p.y,p.x+off,p.y,LIT,2.5)
			optic_mark(p,15.,MINT if hot else SUN)
			path([p+Vector2(off-arrow*11.,-8.),p+Vector2(off,.0),p+Vector2(off-arrow*11.,8.)],MINT,2.8)
		var label=["","第一折   /   朝右展开","第二折   /   朝左展开","看过日期，向左翻到背面"][step]
		center(label,363,771,840,21,PAPER,"bold")
	elif show==4:
		center("右下角的小字挤过了折痕。把两面一起拍下，谁写的还得另查。",276,765,1031,20,LIT)
		var hot=hit("unfold",first+309.,y+362.,572.,156.)
		corner(first+315.,y+372.,562.,128.,SEA if hot else fade(INK2,.68),24.,2.)
		Stock.detail(self,Vector2(first,y),g.mouse.x-first,-1,-1,hot and g.cfg.motion and not g.keyboard)
	pill("refold","收起",66,805,158,52)
	pill("unfold",["","展开第一折","展开第二折","翻到背面","拍照入卷"][step],1243,804,286,58,true,settling<.35)
	if b.note!="": fit(b.note,300,840,896,20,SUN)

func receipt_view(b):
	photo("vaultdesk",Rect2(0,0,W,H),Color(.78,.87,.96))
	rect(0,0,W,H,fade(BACK,.25))
	gradient(0,0,W,255,fade(DEEP,.98),fade(DEEP,0.))
	gradient(0,713,W,187,fade(DEEP,0.),fade(DEEP,.98))
	txt("阅片台    /    胸口内袋",70.,146.,19,PALE,"bold")
	receipt(b)

func bag(b):
	if b.step>0: receipt_view(b); return
	env("vaultdesk",.64)
	var area=Rect2(51,142,1112,625.5)
	g.draw_set_transform(Vector2(2,12))
	edge(53,147,1110,621,26,fade(DEEP,.79))
	restore()
	photo("bag",area)
	g.bench.draw_tag(area)
	var aim=-1
	var seen=0
	for k in range(5):
		var q=g.bench.BAGS[k]
		var at=area.position+area.size*Vector2(q[2],q[3])
		var size=area.size*Vector2(q[4],q[5])
		var top=at-size*.5
		var hot=hit("pick:"+str(k),top.x,top.y,size.x,size.y)
		var done=g.s.ev.has(g.bench.pockets.KEYS[k])
		if done: seen+=1
		var pos=area.position+area.size*CLOSES[k]
		if hot:
			aim=k
			optic_mark(pos,15,SUN,done)
			circle(pos.x,pos.y,28+sin(clock()*4.)*1.5,fade(SEA,.78),1.9)
		elif done: optic_mark(pos,12,MINT,true)
		elif g.cfg.help or g.hint_depth>0: optic_mark(pos,10,SUN)
	var show=aim if aim>=0 else last
	if aim>=0: last=aim
	txt("B - 114    ·    %d / 5"%seen,1196,170,17,MINT,"mono")
	if show==-1:
		txt("随身件",1195,240,32,PAPER,"heading")
		ln(1196,262,1503,262,fade(MINT,.56))
		para("把光标移到物件上，透镜会放大对应细节。点按后可逐件核查。",1196,318,307,23,38,PALE)
		para("胸口内袋里取出了一张纸。它比其他物件多一道封签。",1195,534,298,22,37,SUN)
	else:
		var tex=g.tex("bag")
		var size=tex.get_size()
		var origin=(CLOSES[show]*size-Vector2(145.,145.)).clamp(Vector2.ZERO,size-Vector2(290.,290.))
		if aim>=0 and area.has_point(g.mouse) and not g.keyboard:
			var mouse=(((g.mouse-area.position)/area.size)*size-Vector2(145.,145.)).clamp(Vector2.ZERO,size-Vector2(290.,290.))
			origin=origin.lerp(mouse,.70)
		edge(1189,205,337,340,21,Color("182840"),fade(LIT,.45))
		image_part("bag",Rect2(origin,Vector2(290,290)),Rect2(1201,220,312,312))
		if show==0:
			var loc=Vector2(1201,220)+(size*Vector2(.365,.186)-origin)*312./290.
			if Rect2(1233,255,247,244).has_point(loc):
				place(loc,.0)
				center("陆",-50,24,100,78,Color("ffe3b5"),"heading")
				restore()
		corner(1200,219,314,314,MINT,18.,2.3)
		txt(g.bench.BAGS[show][1],1198,606,28,PAPER,"heading")
		para(SUGGEST[show],1198,654,304,21,34,SUN)
		if g.s.ev.has("receipt" if show==3 else g.bench.BAGS[show][0]):
			txt("已留档",1199,746,18,MINT,"bold")
	if g.s.ev.has("receipt"): bottom("原始编号和纸件两面都已入卷。其他物件仍可查。",249,924)
	else: bottom("找出夹在外套里的折纸，沿折痕展开。",249,916)

