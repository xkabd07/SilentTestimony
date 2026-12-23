extends "res://world/binder.gd"
# Conservation-table detail shots are drawn from the actual objects on the tray.
# Contact with an exhibit never simulates trying a key, inking a nib or putting
# the receipt back in a seized coat. The movable parts are separate cover slips.
const KEYS=["keys","parkcard","oldpen","receipt","coat"]
const PROOF=[
	["内齿弧钥与木牌","木牌刻「陆」。最小一片的齿肩磨圆。没有试开，光凭这枚木牌无法认定持有人。"],
	["第三公墓 · 叶形卡","夹层内的卡背标明北区十七排。缴费人和来访人仍需另核。"],
	["夹芯笔摹片","帽夹已松，墨囊空。笔尖侧缘有一道裂口，在圆孔前停住。未试写，损伤时间未定。"],
	[],
	["内袋折背","外套换过第二颗扣子。向身侧折过两道的内袋与纸件尺寸相容，来源另查取物人记录。"]]
const WHY=[
	["内齿弧钥","齿在弧片内侧，挂在衣服外面也不勾住纤维。","找木牌刻字，再看哪一片内齿磨得最平。"],
	["叠瓣钱夹","夹层顺着掌心合拢。人翻身时，薄卡也不会从开口滑出去。","沿瓣缝向右上方抽出卡片，再翻到背面。"],
	["夹芯笔","笔颈两侧的白翼撑住桌面，松手时笔尖不会滚出托盘。两条笔脊间可以透光。","先别试写。扫过墨囊和笔尖，再轻点帽夹的末端。"],
	[],
	["内折衣袋","开口朝身侧贴合。拉紧外衣时，内衬会带着袋口一起合拢。","找到换过的扣子，再把量影向内推过两道折背。"]]
const FRAME=Rect2(64,166,950,578)
const AREA=[Rect2(42,43,798,485),Rect2(),Rect2(588,59,551,779),Rect2(),Rect2(929,458,723,437)]
const ANCHORS=[
	[Vector2(612,175),Vector2(232,344),Vector2(357,413),Vector2(443,335)],
	[],
	[Vector2(846,439),Vector2(1046,160),Vector2(995,594)],
	[],
	[Vector2(1326,775),Vector2(1467,758)]]
var nib
func _init(game):
	super(game)
	nib=preload("res://world/nib_trace.gd").new(g)
var pressed=""
var from=Vector2.ZERO
var drag_progress=0.
var drift=0.
var advance=0.
var ginkgo_angle=0.
var trace=0.
var pointing=-1
var flare=0.

func active():
	return g.s.get("mode","")=="bench" and g.s.get("bag",{}).get("tool","")=="bag" and g.s.bag.has("pocket")

func ready(q):
	return int(q.a)==3 and (q.id!=2 or q.get("nib",-1)==3)

func valid(s):
	var bag=s.get("bag",{})
	if not bag is Dictionary:return false
	if bag.has("pocket") and not bag.pocket is Dictionary:return false
	if bag.has("pending_ink"):
		if not s.get("ev") is Dictionary or not clean_ink(bag.pending_ink) or bag.get("tool","")!="bag" or s.get("chapter")!="001" or bag.get("pocket",{}).get("id",-1)==2 or s.get("ev",{}).has("oldpen"):return false
	if not bag.has("pocket"):return true
	if bag.get("tool","")!="bag" or bag.get("step",-1)!=0 or s.get("mode")!="bench" or s.chapter!="001":return false
	var q=bag.pocket
	if not q is Dictionary or typeof(q.get("id"))!=TYPE_INT or q.id not in [0,1,2,4]:return false
	if typeof(q.get("a"))!=TYPE_INT or q.a not in ([0,1,3] if q.id==1 else [0,1,2,3]):return false
	if typeof(q.get("inspected"))!=TYPE_INT or q.inspected not in [0,1,2,3]:return false
	if q.id==2:return clean_ink(q,true)
	return not q.has("nib") and q.inspected==0
func clean_ink(q,old=false):
	if not q is Dictionary or typeof(q.get("id"))!=TYPE_INT or q.id!=2:return false
	if typeof(q.get("a"))!=TYPE_INT or q.a not in [0,1,2,3] or typeof(q.get("inspected"))!=TYPE_INT or q.inspected!=q.a:return false
	if old and not q.has("nib"):return true
	if typeof(q.get("nib"))!=TYPE_INT or q.nib not in [-1,0,1,2,3]:return false
	return q.nib<=0 or q.a==3

func stop():
	nib.reset()
	pressed=""
	drag_progress=.0
	drift=.0
	advance=.0
	ginkgo_angle=.0
	trace=.0
	pointing=-1
	flare=.0

func resume():
	stop()
	if not active():return
	var q=g.s.bag.pocket
	if q.id==1:
		advance=1. if q.a>0 else 0.
		ginkgo_angle=PI if q.a==3 else 0.
	elif q.id==4 and q.a&2:trace=1.
	elif q.id==2:
		if not q.has("nib"):q.nib=-1
		nib.sync(q)
		trace=1. if q.a&2 else .34 if q.a&1 else .0

func start(b,n):
	if n not in [0,1,2,4]:return
	stop()
	b.note=""
	b.pocket={"id":n,"a":0,"inspected":0}
	if n==2:
		if b.has("pending_ink"):
			b.pocket=b.pending_ink
			b.erase("pending_ink")
			resume()
		else:b.pocket.nib=-1
	g.reset_focus()
	g.checkpoint()
	g.sound.fx("feltbed",.65)

func back(keep=true):
	if not active():return false
	if keep and g.s.bag.pocket.id==2 and not g.s.ev.has("oldpen"):g.s.bag.pending_ink=g.s.bag.pocket.duplicate(true)
	stop()
	g.s.bag.erase("pocket")
	g.s.bag.note=""
	g.reset_focus()
	g.sound.fx("sleevefall",.44)
	g.checkpoint()
	return true

func step(dt):
	if not active():return
	var q=g.s.bag.pocket
	var rate=dt if g.cfg.motion else 1.
	flare=maxf(.0,flare-2.8*rate)
	drift+=rate if g.cfg.motion else 0.
	if pressed=="":drag_progress=move_toward(drag_progress,.0,rate*6.35)
	if q.id==1:
		advance=move_toward(advance,1. if q.a>0 else drag_progress,rate*6.4)
		ginkgo_angle=move_toward(ginkgo_angle,PI if q.a==3 else .0,rate*PI*4.1)
	elif q.id==4:
		trace=move_toward(trace,1. if q.a&2 else drag_progress,rate*5.5)
	elif q.id==2:
		if nib.opened(q):
			if nib.following and not g.down.begins_with("nib:"):nib.sync(q)
			nib.update(q,dt)
			return
		trace=move_toward(trace,drag_progress if pressed!="" else (1. if q.a&2 else .34 if q.a&1 else .0),rate*8.)

func part_box(n):
	var factor=minf(FRAME.size.x/AREA[n].size.x,FRAME.size.y/AREA[n].size.y)
	var size=AREA[n].size*factor
	var x=FRAME.position.x+140. if n==2 else FRAME.get_center().x-size.x*.5
	return Rect2(Vector2(x,FRAME.get_center().y-size.y*.5),size)

func pt(n,i):
	var dst=part_box(n)
	return dst.position+dst.size*(ANCHORS[n][i]-AREA[n].position)/AREA[n].size

func proceed(bit):
	var b=g.s.bag
	var q=b.pocket
	if q.a&bit:return
	q.a|=bit
	flare=1.
	g.sound.fx("indigochime" if ready(q) else "bead",.53)
	b.note=""
	g.checkpoint()

func commit():
	var s=g.s
	var b=s.bag
	var q=b.pocket
	if not ready(q):
		b.note="还有细节没看清。"
		return
	var n=q.id
	var key=KEYS[n]
	var excerpt=[]
	if n==0:excerpt=[g.flow.first_script["keys"][0]]
	if n==1:excerpt=g.flow.first_script["keys"].slice(1)
	var obj=PROOF[n]
	back(false)
	if n==2:
		g.s.flags["001.nib"]=true
		g.files.earn("tracenib")
	g.bench.mark(b.tapped,n)
	g.flow.obtain({"id":key,"name":obj[0],"note":obj[1],"source":"随身件 · B-114","kind":"现场"})
	check_set()
	if n<=1:
		s.key="keys"
		g.flow.talk(excerpt,"bag")
	else:g.flow.key_line(key,"bag")
	g.checkpoint()

func check_set():
	for key in KEYS:
		if not g.s.ev.has(key):return
	g.files.earn("fivefold")

func click(id):
	if not active():return
	var b=g.s.bag
	var q=b.pocket
	b.note=""
	if id=="pv:out":back();return
	if id=="pv:keep":commit();return
	if nib.opened(q):nib.click(b,id);return
	if id=="pv:pull" and q.id==1 and q.a==0:
		proceed(1)
		g.sound.fx("foil",.43)
	elif id=="pv:turn" and q.id==1 and q.a==1:
		proceed(2)
		g.sound.fx("leafup",.49)
	elif id=="pv:shadow" and q.id==4:proceed(2)
	elif id=="pv:light" and q.id==2:
		var i=1 if q.a&1 else 0
		glass_point(i)
	elif id.begins_with("pv:point"):
		var i=id.right(1).to_int()
		if i<0 or i>=ANCHORS[q.id].size():return
		pointing=i
		match q.id:
			0:
				if i==0:proceed(1)
				elif i==3:proceed(2)
				elif i==1:b.note="蓝釉片齿肩分明。再看靠木牌的一片。"
				else:b.note="中间一片齿口还很深。换另一片。"
			2:glass_point(i)
			4:
				if i==0:proceed(1)
				else:b.note="这颗还在原窝内。另一颗边上有线。"

func glass_point(i):
	var q=g.s.bag.pocket
	pointing=i
	if i<=1:
		q.inspected|=1<<i
		proceed(1<<i)
	elif q.nib<0:
		q.nib=0
		g.s.bag.note="帽夹末端已经离壳，别把它扣回去。" if not nib.opened(q) else ""
		g.sound.fx("feltbed",.53)
		g.checkpoint()

func down(id,p):
	if nib.opened(g.s.bag.pocket):
		nib.press(g.s.bag,id,p)
		return
	if id not in ["pv:pull","pv:turn","pv:shadow","pv:light"]:return
	pressed=id
	from=p
	drag_progress=0.

func move(id,p):
	if nib.following:
		nib.along(g.s.bag,p)
		return
	if id=="" or id!=pressed or nib.opened(g.s.bag.pocket):return
	var delta=p-from
	var q=g.s.bag.pocket
	match id:
		"pv:pull":drag_progress=clampf(delta.dot(Vector2(.85,-.53))/213.,.0,1.)
		"pv:turn":drag_progress=clampf(absf(delta.x)/214.,.0,1.)
		"pv:shadow":drag_progress=clampf(-delta.x/190.,.0,1.)
		"pv:light":
			var v=(pt(2,1)-pt(2,0)).normalized()
			var distance=p-pt(2,0)
			drag_progress=clampf((distance.dot(v)+115.)/(pt(2,1).distance_to(pt(2,0))+115.),.0,1.)
			if absf(distance.cross(v))<119.:
				for j in 2:
					if p.distance_to(pt(2,j))<69.:glass_point(j)

func up(id,dest,p):
	if not active():return false
	if nib.following:return nib.up(g.s.bag,p)
	if pressed=="" or id!=pressed:return false
	if nib.opened(g.s.bag.pocket):
		pressed=""
		return true
	move(id,p)
	pressed=""
	if p.distance_to(from)<10. and dest==id:click(id);return true
	if id=="pv:light":
		if not ready(g.s.bag.pocket):g.s.bag.note="亮带要从透明小窗一直移到笔尖。"
	elif drag_progress>.56:click(id)
	else:g.s.bag.note="没有到位，顺着小箭头再试一次。也可以直接轻点。"
	return true

func action(p,id,r,done=false):
	var hot=hit(id,p.x-r,p.y-r,2.*r,2.*r)
	var hue=MINT if done else SUN
	if done or hot or g.cfg.help:
		optic_mark(p,11 if hot else 8,hue,done)
		if hot:circle(p.x,p.y,26.,fade(DEEP,.74),3.8);circle(p.x,p.y,26.,PAPER,1.45)
	return hot

func form(i,dst,angle=0.):
	var width=dst.size.x
	var h=dst.size.y
	g.draw_set_transform(dst.get_center(),angle)
	image_part("ginkgofree20",Rect2(724*i+1,0,722,724),Rect2(-width*.5,-h*.5,width,h))
	restore()

func wallet(q):
	var start=Vector2(403,519)
	var p=start.lerp(Vector2(753,363),smoothstep(.0,1.,advance))
	var ang=-.23*(1.-advance)
	var v=ginkgo_angle
	if pressed=="pv:turn":v=drag_progress*PI*.47
	var diam=510.+120.*advance
	var width=diam*maxf(.012,absf(cos(v)))
	var rr=Rect2(p-Vector2(width,diam)*.5,Vector2(width,diam))
	# The top lip of the outer leaf covers the lower part of the pass until
	# it is clear of the wallet. Rotating it reveals only the reverse engraving.
	form(0,Rect2(28,207,632,632),-.068)
	form(1 if v<PI*.5 else 2,rr,ang)
	if advance<.83:
		g.draw_set_transform(Vector2(344.,523.),-.068)
		var dst=Rect2(-316,0,632,316)
		image_part("ginkgofree20",Rect2(1,362,722,362),dst)
		restore()
	if v>2.97:
		var at=p+Vector2(-13.,-52.)
		center("第三公墓",at.x-149,at.y-4,298,32,INK2,"heading")
		ln(at.x-88,at.y+11,at.x+88,at.y+11,fade(BRONZE,.87))
		center("北 区    ·    十 七 排",at.x-149,at.y+50,298,22,SEA,"bold")
	elif q.a==0:
		var u=Vector2(520,398)
		if hit("pv:pull",u.x-131,u.y-109,278,179) or g.cfg.help:
			dia(u.x,u.y,7,SUN)
			ln(u.x,u.y,u.x+151,u.y-99,PAPER,2.)
			ln(u.x+132,u.y-98,u.x+151,u.y-99,PAPER,2.)
			ln(u.x+144,u.y-83,u.x+151,u.y-99,PAPER,2.)
		tab("pv:pull","","向上抽出",220,726,176)
	elif q.a==1:
		if hit("pv:turn",544,216,428,315):
			corner(539,207,447,343,MINT,17,2.)
		tab("pv:turn","","翻看背面",656,651,190)
	if q.a==3: center("卡背原刻",592,660,320,18,PALE)

func badge(q):
	var p=pt(0,0)
	center("陆",p.x-86,p.y+39,172,108,Color("693024"),"heading")
	center("陆",p.x-88,p.y+35,172,108,Color("ffe6bf"),"heading")
	for j in range(4):
		var point=pt(0,j)
		var pos=point+Vector2(-117 if j==0 else 0,0)
		if action(pos,"pv:point"+str(j),53. if j else 66.,bool(q.a&1) if j==0 else (j==3 and bool(q.a&2))):pointing=j
		if j==0:
			hit("pv:point0",p.x-52,p.y-61,189,124)
		elif j==3:
			var fill=fade(MINT,.4 if q.a&2 else .09)
			for k in 3:
				var z=point+Vector2(-16.,-16.)+Vector2(4*k,16*k)
				ln(z.x,z.y,z.x+33.,z.y-8.,fill,3.5)
	if pointing>0:
		var key_ix=pointing
		var tag=Vector2(857.,578.)
		var f=pt(0,key_ix)
		ln(f.x+38.,f.y,tag.x-108,tag.y,NIB,2.4)
		disc(tag.x,tag.y,117.,NIB)
		for i in 5:
			var y=tag.y+(i-2)*24.
			var x=tag.x-54.-i*1.5
			var length=75. if key_ix!=3 else 18.+5.*absf(i-2.)
			ln(x,y,x+length,y-11.,Color("bda283"),16.)
			ln(x,y-5,x+length,y-16.,Color("fff4c8"),4.)
			if key_ix==3:disc(x+length-2.,y-11.,8.,Color("e0c39a"))
		circle(tag.x,tag.y,112.,BRONZE,2.)
		center("齿肩侧影  /  示意",tag.x-109,tag.y+96,218,15,PALE)

func pen_light(q):
	var a=pt(2,0)
	var z=pt(2,1)
	var v=(z-a).normalized()
	var aim=(a-v*115.).lerp(z,trace)
	var hot=hit("pv:light",a.x-139,z.y-51,339.,(a-z).length()+185.)
	place(aim,v.angle()+PI*.5)
	gradient(-111,-34,222,34,fade(MINT,.0),fade(LIT,.53))
	gradient(-111,0,222,36,fade(LIT,.53),fade(MINT,0))
	ln(-115,0,115,0,LIT if hot else MINT,2.)
	disc(-114,0,8,INK)
	disc(114,0,8,INK)
	restore()
	for i in 3:
		var p=pt(2,i)
		if i==2: action(p,"pv:point2",34.,q.nib>=0)
		elif g.cfg.help or q.a&(1<<i):optic_mark(p,10.,SUN,bool(q.a&(1<<i)))
	var zoom=Rect2(714,238,283,295)
	var ext=Vector2(180.,188.)
	var source=(AREA[2].position+(aim-part_box(2).position)/part_box(2).size*AREA[2].size-ext*.5).clamp(Vector2(594,38),Vector2(959,646))
	edge(702,226,307,319,14,NIB,BRONZE)
	image_part("belongings21",Rect2(source,ext),zoom)
	ln(aim.x+94.,aim.y,702,413,fade(MINT,.87))
	center("低角度侧光",689,588,330,20,PALE)
	tab("pv:light","","移动光带",752,644,207)

func coat(q):
	var n=4
	for i in 2: action(pt(n,i),"pv:point"+str(i),53.,i==0 and q.a&1)
	var hand=Vector2(894,381)+Vector2(-237.,42.)*trace
	var got=bool(q.a&2)
	if not got:hit("pv:shadow",hand.x-137,hand.y-96,273,187)
	place(hand,-.187)
	edge(-179,-104,345,199,19,fade(Color("b2f6f7"),.30),LIT)
	for j in 2:
		var x=-63.+j*100.
		ln(x,-101,x,91,LIT,1.75)
		ln(x+4,-100,x+4,91,INK,1.)
	disc(162,-3.,18.,NIB)
	arrow(162,-3.,MINT,1.,true)
	center("折纸量影",6,-49,151,18,NIB,"bold")
	restore()
	if not got:tab("pv:shadow","","向内推量影",244,631,177)

func draw():
	var b=g.s.bag
	var q=b.pocket
	var i=q.id
	if nib.opened(q):
		nib.draw(b)
		return
	env("vaultdesk",.85)
	gradient(0,0,W,257,fade(DEEP,.74),fade(DEEP,0.))
	gradient(0,682,W,218,fade(DEEP,0),fade(DEEP,.88))
	if i==1:wallet(q)
	else:
		var dst=part_box(i)
		edge(dst.position.x-10,dst.position.y-10,dst.size.x+20,dst.size.y+20,13,NIB,fade(LIT,.57))
		image_part("belongings21",AREA[i],dst)
		match i:
			0:badge(q)
			2:pen_light(q)
			4:coat(q)
	txt("B–114     /     %02d"%(i+1),1083,204,16,MINT,"mono")
	txt(WHY[i][0],1081,262,36,PAPER,"heading")
	ln(1083,284,1516,284,fade(MINT,.48),1.5)
	para(WHY[i][1],1083,337,418,22,35,PALE)
	var labels=[["木牌刻字","最小一片"],["夹层取卡","卡背原刻"],["墨囊","笔尖"],[],["换过的扣子","两道折背"]][i]
	for j in 2:
		var done=bool(int(q.a)&(1<<j))
		var y=476+j*48
		dia(1096,y-8,7,MINT if done else DIM,done)
		txt(labels[j],1120,y,20,LIT if done else DIM)
		if done:right("已核",1379,y,118,17,MINT)
	var explain=PROOF[i][1] if ready(q) else WHY[i][2]
	if i==2:
		var inspected=q.nib>=0
		dia(1096,564,7,MINT if inspected else DIM,inspected)
		txt("帽夹末端",1120,572,20,LIT if inspected else DIM)
		if inspected:right("已核",1379,572,118,17,MINT)
		if q.a==3:explain="看右边短帽上金夹的末端。轻点它，隔着保护层确认是否松动。"
		elif inspected:explain="帽夹末端已离壳。扫过笔身透光腔与笔尖，不试写。"
	para(explain,1083,627,425,22,36,SUN,"ui",4)
	pill("pv:out","放回托盘",61,811,167,51)
	var line=b.note if b.note!="" else ("核对完毕。可单独记入随身件。" if ready(q) else "可点按或使用方向键与确认键，原件留在保护层下。")
	fit(line,271,845,922,20,PALE if b.note=="" else SUN)
	pill("pv:keep","记入手册    ›",1269,805,262,58,true,ready(q),21)

