extends "res://world/binder.gd"
# Sealed excerpts on two readers. The dental chart is only their common index.
# b.placed keeps the document/field indices (2 * field + source) from 0.20.
const SHIP=1
const PORT=0
const HOME=-1
const LINES=[[4,0,2],[5,3,1]]
const TITLES=[["法医检材","现金账","进货联"],["船医签章","用料页","换算附页"]]
const TEXTS=[["B-114","11842.01.09","望津 11841 批"],["船时第九年","T-3-8827","港历 11831"]]
const LEGENDS=[
	["左上第二磨牙 · 银汞充填","乔氏齿科 · 诊疗日","乔氏齿科 · 进货批次"],
	["织女三号    左上第二磨牙","银汞充填     合金批次","船时第九年    对应港历"]]
const NOTES=[
	["编号跟着检材袋。保留原号，先别给检材填人名。","诊所按就诊日登账。现金收据上的齿位和这笔账相符。","货号里带着入库年份。一批合金可以留到下一年再用。"],
	["船医按船上经过的时间记事。第九年还得去附页查对应的港历。","这行字随船医签章交存，指向修复时用的那一批合金。","只按这次交存的附页换算。船上记到年，这里也只抄到年。"]]
const DENIED=[
	["B-114 是检材号。看乔氏凭证上哪一行记着就诊。","","11841 记在进货联上，诊所领料跟用料可以隔年。"],
	["船上过了九年。还要拿历制附页把这笔记录放回港历。","T-3-8827 随合金入档，末四位不能当年份抄。",""]]
const ANSWER=[1,2]
const ROLL=Vector2(508,427)
const DIAL=Vector2(493,430)
const PIN=[Vector2(1182,645),Vector2(421,645)]
const COLOUR=[Color("9b3840"),Color("106060")]
const STEP=TAU/3.
const PITCH=83.
var held=""
var start=Vector2.ZERO
var latest=Vector2.ZERO
var offset=0.
var turn=0.
var flight=0.
var taking=true
var flying=-1
var glint=.0
var wrong_line=-1
var circle_time=.0
var stroke=-1
var drag=.0
var shadow=-1
func reset():
	held=""
	offset=0.
	turn=0.
	flight=.0
	flying=-1
	glint=.0
	circle_time=.0
	drag=.0
	wrong_line=-1
	stroke=-1
	shadow=-1


func init_sheet(b):
	reset()
	if b.has("seals"):return
	# Old correctly matched tags retain their provenance. No new claim is added.
	var q={"v":1,"side":HOME,"roll":0,"dial":0,"dates":0,"paired":false}
	b["seals"]=q
	b.selected=-1
	for j in 2:
		if full(b,j):q.dates|=1<<j
	q.paired=q.dates==3

func valid(s,where):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if not preload("res://world/enamel_trace.gd").valid(s):return false
	var owner=s.get("mode","")=="bench" and b.get("tool","")=="dental"
	if not owner:return not b.has("seals")
	if s.get("chapter","")!="001" or where.get("type","")!="bench" or where.get("tool","")!="dental":return false
	if typeof(b.get("step"))!=TYPE_INT or b.step not in [0,1,2]:return false
	if not b.get("placed") is Dictionary or not b.get("tapped") is Array:return false
	if typeof(b.get("slot"))!=TYPE_INT or b.slot not in [0,1]:return false
	var n=b.tapped.size()
	if n>2 or b.step==0 and n>0 or b.step==2 and n!=2:return false
	for i in b.tapped:
		if typeof(i)!=TYPE_INT or i not in [0,1] or b.tapped.count(i)!=1:return false
	if n>0 and b.slot not in b.tapped:return false
	if b.step==0 and not b.placed.is_empty():return false
	for k in b.placed:
		if k not in ["0","1","2","3","4","5"] or typeof(b.placed[k])!=TYPE_INT or b.placed[k]!=int(k)%2:return false
	if not b.has("seals"):return true
	var q=b.seals
	if not q is Dictionary or q.size()!=6 or typeof(b.get("selected"))!=TYPE_INT or b.selected!=-1:return false
	for k in ["v","side","roll","dial","dates"]:
		if typeof(q.get(k))!=TYPE_INT:return false
	if q.v not in [1,2] or q.side not in [HOME,PORT,SHIP] or q.roll not in range(3) or q.dial not in range(3):return false
	if q.dates not in range(4) or typeof(q.get("paired"))!=TYPE_BOOL or q.paired and q.dates!=3:return false
	if q.v==2:
		var trail=b.get("track")
		if not trail is Array or trail.size()>2:return false
		var mask=0
		for j in trail:
			if typeof(j)!=TYPE_INT or j not in [PORT,SHIP] or mask&(1<<j):return false
			mask|=1<<j
		if mask!=q.dates:return false
	if b.step!=2 and q.side!=HOME:return false
	if b.step==0 and (q.dates!=0 or q.roll!=0 or q.dial!=0):return false
	for j in 2:
		if dated(q,j) and not full(b,j):return false
		var ix=index(q,j)
		if (q.side==j or ix!=0) and not read_at(b,j,ix):return false
	return true

func full(b,side):
	for n in 3:
		if not read_at(b,side,n):return false
	return true
func read_at(b,side,n):return b.placed.has(str(LINES[side][n]))
func dated(q,side):return (q.dates & (1<<side))!=0
func index(q,side):return q.roll if side==SHIP else q.dial
func ready(b):
	return b.step==2 and b.has("seals") and (not b.has("etched") or b.etched.linked) and b.seals.side==HOME and b.seals.paired and b.seals.dates==3 and b.placed.size()==6
func serial(b):
	var q=b.seals
	return "%d_%d_%d_%d_%d_%d"%[q.side,q.roll,q.dial,b.placed.size(),q.dates,int(q.paired)]
func turnable(b):
	return b.get("tool","")=="dental" and b.step==2 and b.has("seals") and b.seals.side!=HOME
func advance(b,by):
	if not turnable(b):return
	var q=b.seals
	var j=q.side
	var n=index(q,j)
	var want=clampi(n+by,0,2) if j==SHIP else posmod(n+by,3)
	if want==n:
		b.note="已经到卷首，向上拨一行。" if n==0 else "到了卷尾，向下拨回前一行。"
		g.sound.fx("paper",.34,.91)
		return
	if j==SHIP:q.roll=want
	else:q.dial=want
	turn=offset-by if g.cfg.motion else .0
	if j==SHIP:turn=offset-(want-n) if g.cfg.motion else .0
	open_line(b)
func open_line(b):
	var q=b.seals
	var j=q.side
	var n=index(q,j)
	var k=str(LINES[j][n])
	b.note=""
	b.wrong=0.
	wrong_line=-1
	if not b.placed.has(k):
		b.placed[k]=j
		glint=.57 if g.cfg.motion else 0.
		g.sound.fx("ink",.64,.92+n*.084)
	else:g.sound.fx("paper",.58,1.04)
	g.reset_focus()
func close(b):
	var prev=b.seals.side
	b.seals.side=HOME
	b.note=""
	reset()
	lift(prev,false)
	g.reset_focus()
	g.sound.fx("paper")
func strike(b,n):
	var q=b.seals
	var j=q.side
	if j==HOME or n not in range(3) or dated(q,j):return
	if not full(b,j):
		b.note="还有没照读的一行。把缺的那道纹拨到读口。"
		return
	if n!=ANSWER[j]:
		wrong_line=n
		g.bench.wrong(DENIED[j][n])
		return
	q.dates|=1<<j
	if q.v==2:b.track.append(j)
	circle_time=.48 if g.cfg.motion else .0
	wrong_line=-1
	glint=.72 if g.cfg.motion else 0.
	g.sound.fx("link")
	g.reset_focus()
func join(b):
	if b.seals.side!=HOME or b.seals.dates!=3 or b.seals.paired:return
	b.seals.paired=true
	shadow=-1
	stroke=-1
	drag=.0
	glint=.83 if g.cfg.motion else .0
	g.sound.fx("link",.93,.86)
	g.reset_focus()
func click(b,id):
	var q=b.seals
	var tail=id.get_slice(":",1)
	var n=int(tail) if tail.is_valid_int() else -1
	if id=="med_close" and q.side!=HOME:
		close(b)
		return
	if q.side==HOME:
		if id=="back_crown":
			b.step=1
			if not b.has("etched"):b.tapped=[0,1]
			reset()
			g.reset_focus()
			g.sound.fx("focus")
		elif id.begins_with("med_open:") and n in [SHIP,PORT]:
			reset()
			q.side=n
			lift(n,true)
			g.sound.fx("paper",.8,.8 if n==SHIP else 1.11)
			open_line(b)
		elif q.dates==3 and not q.paired and id.begins_with("med_pin:") and n in [SHIP,PORT]:
			if shadow>=0 and n!=shadow:join(b)
			else:
				shadow=n if shadow!=n else -1
				g.sound.fx("focus")
		return
	if id.begins_with("med_date:"):strike(b,n)
	elif id=="med_prev":advance(b,-1)
	elif id=="med_next":advance(b,1)
	elif id=="med_roll" and q.side==SHIP:advance(b,1 if q.roll<2 else -1)
	elif id=="med_ring" and q.side==PORT:advance(b,1)
	elif id.begins_with("med_leaf:") and n in range(3):
		var d=n-index(q,q.side)
		if d!=0:advance(b,d if q.side==SHIP else posmod(d+1,3)-1)
		else:open_line(b)
func press(b,id,p):
	held=""
	if b.step!=2 or not b.has("seals"):return
	var q=b.seals
	if (id=="med_roll" and q.side==SHIP) or (id=="med_ring" and q.side==PORT):
		if id=="med_ring" and ((p-DIAL).length()<72. or (p-DIAL).length()>238.):return
		held=id
	elif q.side==HOME and not q.paired and q.dates==3 and id.begins_with("med_pin:"):
		held=id
		stroke=int(id.get_slice(":",1))
		drag=0.
	if held!="":
		start=p
		latest=p
		turn=.0
		offset=.0
		b.note=""
		b.wrong=0.
		wrong_line=-1

func move(b,p):
	if held=="" or g.down!=held or not b.has("seals"):return
	var q=b.seals
	if held=="med_roll" and q.side==SHIP:
		offset=clampf((start.y-p.y)/PITCH,-q.roll-.13,2.-q.roll+.13)
	elif held=="med_ring" and q.side==PORT:
		if p.distance_to(DIAL)<67. or latest.distance_to(DIAL)<67. or (latest-DIAL).dot(p-DIAL)<-.94*(latest-DIAL).length()*(p-DIAL).length():
			latest=p
			return
		offset+=wrapf((latest-DIAL).angle()-(p-DIAL).angle(),-PI,PI)/STEP
	elif stroke>=0:
		drag=clampf((p.x-PIN[stroke].x)/(PIN[1-stroke].x-PIN[stroke].x),0.,1.)
	latest=p
func release(b,id,p):
	if held=="" or held!=id:return false
	var k=held
	held=""
	if not b.has("seals"):return true
	var q=b.seals
	if p.distance_to(start)<7. and absf(offset)<.10:
		offset=.0
		stroke=-1
		drag=0.
		return false
	if k in ["med_ring","med_roll"] and q.side!=HOME:
		var amount=roundi(offset)
		if amount!=0 and (q.side==SHIP or posmod(amount,3)!=0):
			advance(b,amount)
		else:
			turn=offset if g.cfg.motion else 0.
			b.note="拨到相邻白线再松手，也可点卷下的拨片。" if q.side==SHIP else "沿着金圈把另一枚瓣纹转到红尖下。"
		offset=.0
	elif stroke>=0 and q.side==HOME:
		if p.distance_to(PIN[1-stroke])<75.:join(b)
		else:
			shadow=stroke
			b.note="让同一齿位的两个孔相接。松开时落在另一枚齿号上。"
			g.sound.fx("paper",.58,.76)
		stroke=-1
		drag=0.
	g.checkpoint()
	return true
func update(dt):
	if held!="" and g.down!=held:
		held=""
		stroke=-1
		drag=.0
		offset=.0
	flight=maxf(0.,flight-dt)
	circle_time=maxf(.0,circle_time-dt)
	turn=move_toward(turn,.0,dt*5.84)
	glint=maxf(.0,glint-dt)
func hint(b):
	var q=b.seals
	if q.side==HOME:
		if q.dates==3:return "先按齿位 27 比对。沿下方把一枚 27 引到另一枚，再读两处港历记录。" if not q.paired else "两种用料、两条交接链。齿位相同还不足以认定人身。"
		return "左边滚动船医卷，右边转动阅盘。各读三道，随后在抄页各圈出一笔能确定修复时间的港历记录。"
	var move_hint="上下滚动卷身，让三行先后停在两端白线间。" if q.side==SHIP else "握住盘内的字圈转动，三枚花瓣依次对准红尖。"
	if not full(b,q.side):return move_hint+" 也可以点拨片，或用滚轮、方向键。"
	if dated(q,q.side):return "这份资料已记妥。点「放回」再核另一件。"
	return "只抄港历。第九年是船上经过的年序，找附页换算后的年份。" if q.side==SHIP else "进货早于使用。找与收据一致、按就诊日结算的那一笔。"


# Drawing happens in the same 1600 × 900 coordinate frame as the hit areas.
# The star and flower are tied to the fixed housing. Only the sealed index moves.
func ink_star(p,r,col,flower=false):
	var points=PackedVector2Array()
	var count=5 if flower else 4
	for k in (40 if flower else 8):
		var a=k*TAU/(40. if flower else 8.)-PI*.5
		var scale_=0.86+.16*cos((a+PI*.5)*count) if flower else (.33 if k%2 else 1.)
		points.append(p+Vector2.from_angle(a)*r*scale_)
	poly(points,col)
	disc(p.x,p.y,r*.19,PULP)

func tiny_roll(p,bright,checked):
	var w=791.
	var h=w*2./3.
	draw_tex("shipfolio21",p.x-w*.5+3,p.y-h*.5+18,w,h,Color(.03,.08,.14,.65))
	draw_tex("shipfolio21",p.x-w*.5,p.y-h*.5,w,h,SNOW if bright else Color.WHITE)
	ink_star(p-Vector2(199,4),23,SEA)
	ink_star(p+Vector2(199,-4),23,SEA)
	for h1 in [-1,1]:
		ln(p.x-155,p.y+49*h1,p.x+155,p.y+49*h1,fade(SEA,.44),1.36)
	center("织女三号",p.x-178,p.y+3,356,36,SEA,"heading")
	center("船载医疗日志    ·    到港交存",p.x-168,p.y+34,336,19,INK2,"bold")
	if checked:circle(p.x+356,p.y+102,28,SUN,1.6)
func tiny_dial(p,bright,checked,w=446.):
	draw_tex("sampledial21",p.x-w*.5+5,p.y-w*.5+14,w,w,Color(.03,.08,.14,.6))
	draw_tex("sampledial21",p.x-w*.5,p.y-w*.5,w,w,SNOW if bright else Color.WHITE)
	var k=w/446.
	circle(p.x,p.y,126*k,fade(VERMILION,.42),1.2)
	for a in range(3):
		var z=p+Vector2.UP.rotated(a*STEP)*111.*k
		ink_star(z,11.,VERMILION,true)
	center("B-114",p.x-148,p.y+3,296,45,COLOUR[0],"mono")
	center("法医齿科检材",p.x-141,p.y+38,282,20,INK2,"bold")
	if checked:circle(p.x,p.y,138*k,fade(VERMILION,.8),2.)
func home(b):
	var q=b.seals
	var done=q.dates==3
	var y=354 if done else 403
	var b1=hit("med_open:1",51,y-111,777,244)
	var size=358. if done else 446.
	var b0=hit("med_open:0",1182.-size*.486,y-size*.486,size*.972,size*.972)
	var rise1=8. if g.cfg.motion and b1 else .0
	var rise0=8. if g.cfg.motion and b0 else .0
	tiny_roll(Vector2(433,y-rise1),b1,dated(q,1))
	tiny_dial(Vector2(1182,y-rise0),b0,dated(q,0),size)
	var head="对齐两份记录上的齿位" if done and not q.paired else "左上第二磨牙    /    两份修复记录" if done else "同一齿位，两笔修复相隔多久？"
	center(head,206,130,1188,32,PAPER,"heading")
	for j in [1,0]:
		var c=PIN[j].x
		var hot=b1 if j==1 else b0
		var count=0
		for i in 3:
			if read_at(b,j,i):count+=1
		if not done:
			var label=["检材阅盘","船医卷筒"][j]
			center(label+"     "+("已摘录" if dated(q,j) else "已读  %d  /  3"%count),c-304,673,608,28,MINT if dated(q,j) else SUN if hot else PAPER,"bold")
			center(["转内圈   ·   分看检材、诊疗与进货","滚卷身   ·   查阅船时和港历"][j],c-320,716,640,21,PALE)
			if hot:
				ln(c-131,736,c+131,736,SUN,2.)
				dia(c,736,6.,SUN)
		else:
			var local=TEXTS[j][ANSWER[j]]
			var col=MINT if j else SUN
			center(local,c-228,577,456,32,col,"heading")
			if q.paired:
				center(["望津 11841 批    ·    乔氏齿科","T-3-8827    ·    织女三号"][j],c-275,712,550,23,PAPER,"bold")
	if done:pair_line(q)
	pill("back_crown","复看齿面",65,809,173,53)
	var msg="先拿起一件阅具。蓝绳系着船医卷，红绳固定法医签。阅览时不解原封。"
	if done:msg="拖动一枚齿号，与另一枚相接。也可以依次点两枚齿号。" if not q.paired else "轨迹只按齿位相连。两个修复来源仍须各自保留。"
	bottom(msg,266,974)
func pair_line(q):
	var s=stroke if stroke>=0 else shadow
	var light=SUN if not q.paired else LIT
	var finish=PIN[1].lerp(PIN[0],.5)
	ln(PIN[1].x,645,PIN[0].x,645,fade(LIT,.19),1.3)
	if q.paired:
		tie(PIN[1],PIN[0],MINT,0.)
		for j in 2:
			var p=PIN[j].lerp(finish,.52)
			dia(p.x,p.y,7.,MINT)
		disc(finish.x,finish.y,25,DARK)
		ink_star(finish,21,SUN)
		center("齿位与用料种类相同，修复年份和批次各异。",318,766,964,25,LIT,"heading")
	elif s>=0:
		var pos=PIN[s].lerp(PIN[1-s],drag) if stroke>=0 else PIN[s].lerp(finish,.61)
		tie(PIN[s],pos,SUN,18.*(1.-drag))
		if stroke>=0:circle(pos.x,pos.y,32,SUN,2.1)
	else:
		for j in 2:
			var pos=PIN[j].lerp(finish,.41+.05*sin(clock()*2.71))
			arrow(pos.x,pos.y,SUN,1.14,j==0)
		center("共同齿位",691,630,220,22,SUN,"bold")
	for j in 2:
		var p=PIN[j]
		var hot=hit("med_pin:"+str(j),p.x-47,p.y-45,94,90,not q.paired)
		disc(p.x,p.y,34.,DEEP)
		circle(p.x,p.y,34,light,1.6)
		circle(p.x,p.y,29,fade(light,.66),1.5)
		center("27",p.x-35,p.y+9,70,24,light,"mono")
		if hot or s==j or g.hint_depth>=2 and not q.paired:circle(p.x,p.y,39,light,2.3)

func cylinder(b):
	var q=b.seals
	var vc=q.roll+turn+offset
	var p=ROLL
	var hot=hit("med_roll",53.,302.,908.,249.)
	var w=956.
	var h=w*2./3.
	draw_tex("shipfolio21",p.x-w*.5+2,p.y-h*.5+19,w,h,Color(.0,.02,.08,.72))
	draw_tex("shipfolio21",p.x-w*.5,p.y-h*.5,w,h)
	for i in [-1,1]:
		var x=p.x+330*i
		ln(x,p.y+1,x+82*i,p.y+1,fade(SNOW,.96),1.8)
		dia(x,p.y+1,6.,SUN)
		ln(p.x-300,p.y+34*i,p.x+300,p.y+34*i,fade(SEA,.64),1.21)
		var xx=p.x+300*i
		ln(xx,p.y-5,xx,p.y+6,SEA,2.)
	# Text follows a cylindrical section. Adjacent records are foreshortened.
	for n in 3:
		var d=n-vc
		if absf(d)>1.44:continue
		var v=sin(d*.98)
		var pos=Vector2(p.x,p.y+v*90.)
		var k=clampf(cos(d*.98),.28,1.)
		var alpha=1.-smoothstep(1.06,1.43,absf(d))
		var col=fade(SEA if absf(d)<.5 else TINT,alpha*(.34+.66*k))
		g.draw_set_transform(pos,.0,Vector2(.91+.09*k,.64+.36*k))
		ink_star(Vector2(-260,0),12.,col)
		txt(TITLES[1][n],-223,8,21,col,"bold")
		txt(TEXTS[1][n],-89,11,32,col,"heading")
		right("0%d"%(n+1),158,9,100,20,col,"mono")
		restore()
	if hot or held=="med_roll":
		for sgn in [-1,1]:
			var x=508.
			var y=p.y+sgn*119.
			if (q.roll==0 and sgn==1) or (q.roll==2 and sgn==-1):continue
			path([Vector2(x-12,y),Vector2(x,y+7.*sgn),Vector2(x+12,y)],SUN,2.4)
	center("织女三号    /    船医日志",103,173,810,33,PAPER,"heading")
	center("持两端不动，拨卷身。白线间的一行落进抄页。",90,218,836,21,PALE)
	var kn=clampi(roundi(vc),0,2)
	center(LEGENDS[1][kn],137,636,742,26,SUN,"bold")
	for i in 3:
		var box=Vector2(346+162*i,711)
		var hov=hit("med_leaf:"+str(i),box.x-77,box.y-29,154,58)
		var c=SUN if hov or i==q.roll else MINT if read_at(b,1,i) else DIM
		ln(box.x-65,box.y+20,box.x+65,box.y+20,fade(c,.72),1.62)
		if q.roll==i:dia(box.x,box.y+20,5.,c)
		center(TITLES[1][i],box.x-81,box.y+4,162,21,c,"bold")


func ring(b):
	var q=b.seals
	var vc=q.dial+turn+offset
	var n=posmod(roundi(vc),3)
	var p=DIAL
	var w=685.
	var hot=hit("med_ring",p.x-238,p.y-238,476.,476.)
	draw_tex("sampledial21",p.x-w*.5+3,p.y-w*.5+15,w,w,Color(.0,.02,.08,.67))
	draw_tex("sampledial21",p.x-w*.5,p.y-w*.5,w,w)
	circle(p.x,p.y,161.,COLOUR[0],1.3)
	circle(p.x,p.y,153.,fade(COLOUR[0],.5),1.36)
	for i in 3:
		var a=(i-vc)*STEP
		var col=COLOUR[0] if i==n else INK2
		g.draw_arc(p,211.,a-2.53,a-.61,37,fade(col,.53),1.57,true)
		g.draw_arc(p,167.,a-2.48,a-.66,37,fade(col,.51),2.6,true)
		place(p,a)
		for sgn in [-1,1]:
			ink_star(Vector2(126*sgn,-141),9.,col,true)
			dia(155.*sgn,-97.,5.,col)
			for k in 4:
				ln((66.+k*10)*sgn,-176.+k*5.,(68.+k*10)*sgn,-182.+k*5.,col,1.31)
		center(TITLES[0][i],-79,-180,158,22,col,"bold")
		restore()
	var ok=absf(vc-roundi(vc))<.32
	ink_star(p-Vector2(0,107),13.,COLOUR[0],true)
	if ok:
		center(TITLES[0][n],p.x-150,p.y-49,300,21,VERMILION,"bold")
		center(TEXTS[0][n],p.x-145,p.y+7,290,32 if n!=0 else 41,NIB,"heading")
		ln(p.x-92,p.y+26,p.x+92,p.y+26,fade(EDGE,.57),1.36)
		fit(LEGENDS[0][n],p.x-130,p.y+62,260,19,INK2,"bold",0)
	else:
		for i in 5:
			var d=absf(i-2)
			ln(p.x-83+d*18,p.y-46+i*20,p.x+83-d*18,p.y-46+i*20,fade(INK2,.23),3.)
		center("对准红尖",p.x-130,p.y+80,260,21,COLOUR[0],"bold")
	for k in 3:
		disc(p.x-15+k*15,p.y+98,4. if k==n else 2.2,COLOUR[0] if k==n else INK2)
	if hot or g.hint_depth>=2:
		g.draw_arc(p,222,-1.94,-1.20,31,VERMILION,2.,true)
	for i in [-1,1]:
		var x=493.+i*372.
		var y=453.
		var id="med_prev" if i<0 else "med_next"
		var hov=hit(id,x-58,y-55,116,113)
		var c=SUN if hov else PALE
		g.draw_arc(Vector2(x,y),34.,-.45,4.72,30,c,1.53,true)
		arrow(x,y,c,1.4,i<0)
		center("换瓣",x-53,y+66,106,18,c)
func page(b):
	var q=b.seals
	var j=q.side
	var x=1012.
	var y=142.
	var tone=COLOUR[j]
	var done=dated(q,j)
	var filled=full(b,j)
	var current=index(q,j)
	var count=0
	for i in 3:
		if read_at(b,j,i):count+=1
	var label="船医卷    /    交存摘录" if j==SHIP else "检材盘    /    分件摘录"
	place(Vector2(x+240.,y+289.),.036)
	shim(-239.,-288.,479.,581.,Color("b4aeab"))
	restore()
	shim(x,y,484.,586.,PULP)
	ln(x+23,y+17,x+23,y+567,fade(tone,.37),1.3)
	for i in 3:
		disc(x+10,y+124+i*166,5.,tint(tone,.71))
		ln(x-13,y+126+i*166,x+9,y+126+i*166,BRONZE,4.4)
	txt(label,x+48,y+68,28,tone,"heading")
	right("%d  /  3"%count,x+333,y+68,109,21,INK2,"mono")
	ln(x+47,y+93,x+444,y+93,tone,1.41)
	for i in 3:
		var top=y+125+i*86.
		var known=read_at(b,j,i)
		var hover=hit("med_date:"+str(i),x+36,top-23,425.,79.,filled and not done)
		if hover or (i==current and glint>.0 and not done):
			gradient(x+34,top-19,412,68,fade(tone,.107),fade(tone,.0),true)
		var c=tone if known else fade(INK2,.59)
		if i==current:ink_star(Vector2(x+46,top+13),8.,tone,j==PORT)
		txt(TITLES[j][i],x+65,top+22,21,c,"bold")
		if known:
			fit(TEXTS[j][i],x+185,top+24,208.,25,NIB,"bold")
			if done and i==ANSWER[j]:
				place(Vector2(x+284,top+14),-.037)
				var pts=PackedVector2Array()
				var count_=maxi(2,roundi(77.*(1.-circle_time/.48)))
				for it in count_:
					var a=it*.088
					pts.append(Vector2.from_angle(a)*Vector2(114.,31.+1.7*sin(a*3.))+Vector2(it*.053,it*-.036))
				path(pts,fade(VERMILION,.85),2.7)
				restore()
			elif not done and filled:
				circle(x+419,top+13,13,tone,1.55)
				if hover:disc(x+419,top+13,6,tone)
				if wrong_line==i:
					for k in [-1,1]:ln(x+412,top+13-7*k,x+426,top+13+7*k,VERMILION,2.9)
		else:
			for k in 11:ln(x+201+k*17.,top+20,x+209+k*17.,top+20,EMBOSS,2.)
		ln(x+47,top+52,x+442,top+52,EMBOSS,1.)
	var task="圈出港历里的修复时间" if filled else "沿白线读完三行" if j==SHIP else "把三联依次转到红尖下"
	var help=NOTES[j][current]
	if wrong_line!=-1:help=DENIED[j][wrong_line]
	if done:
		task="保留原来的时间精度"
		help="年序另抄在边上。附页只给了年份，不补月份和日子。" if j==SHIP else "检材仍按 B-114 存放。诊疗日和进货批次分栏抄。"
	txt(task,x+47,y+411,23,tone,"bold")
	para(help,x+48,y+456,393.,20,32,INK2)
	if done:
		place(Vector2(x+396,y+528),-.14)
		seal_brand(.0,.0,43,"已核",VERMILION)
		restore()
	else:
		ln(x+47,y+549,x+420,y+549,fade(INK2,.33),1.)
		ink_star(Vector2(x+431,y+549),10.,tone,j==PORT)
func draw(b):
	var q=b.seals
	if flight>.0:
		transfer(b)
		return
	if q.side==HOME:
		home(b)
		return
	if q.side==SHIP:cylinder(b)
	else:ring(b)
	page(b)
	pill("med_close","放回阅具",65,809,173,53,dated(q,q.side))
	var msg="沿卷身上下拖动，或点下方页名。白线对齐后松手。" if q.side==SHIP else "抓住盘内的字圈绕中心转动。外侧封绳不动。也可点两翼换瓣。"
	if full(b,q.side):msg="从右边抄页圈出一行，在港历上确定这次修复的时间。"
	if dated(q,q.side):msg="摘录已留在案卷。可以复查任一记录，或把阅具放回原位。"
	bottom(msg,263,976)


func lift(j,forward):
	if not g.cfg.motion:return
	flying=j
	taking=forward
	flight=.41
func transfer(b):
	var both=b.seals.dates==3
	var h=354. if both else 403.
	var t=1.-flight/.41 if taking else flight/.41
	var u=smoothstep(0.,1.,t)
	var arc=sin(t*PI)
	var side=flying==SHIP
	var p=Vector2(433. if side else 1182.,h).lerp(ROLL if side else DIAL,u)
	var wide=lerpf(791.,956.,u) if side else lerpf(358. if both else 446.,685.,u)
	var dia2=wide*2./3. if side else wide
	var id="shipfolio21" if side else "sampledial21"
	var hh=wide*.5
	var lh=dia2*.5
	var start=Vector2(1182. if side else 433.,h)
	if side:tiny_dial(start,false,dated(b.seals,PORT),358. if both else 446.)
	else:tiny_roll(start,false,dated(b.seals,SHIP))
	rect(0,78,1600,711,fade(BACK,.91*u))
	if u>.23:
		var x=1012.+(1.-u)*666.
		shim(x,142.,484.,586.,PULP)
		for k in 3:ln(x+46,316.+85*k,x+438,316.+85*k,EMBOSS)
	place(p+Vector2(0,10+arc*14.),.12*arc*(1 if side else -1))
	draw_tex(id,-hh,-lh,wide,dia2,Color(0.,.03,.07,.59))
	place(p+Vector2(0,-41*arc),.12*arc*(1 if side else -1))
	draw_tex(id,-hh,-lh,wide,dia2)
	if side:
		center("织女三号",-142.,10.,284.,33,SEA,"heading")
		for k in [-1,1]:ink_star(Vector2(k*175.,0.),21.,SEA)
	else:
		center("B-114",-151.,10.,302.,40,VERMILION,"mono")
		circle(0.,0.,wide*.264,fade(VERMILION,.6),1.7)
	restore()

