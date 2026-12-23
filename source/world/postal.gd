extends "res://ui/ink.gd"
# Four tactile treatments for damaged records. Patterns are generated from
# reversible operations on a valid sample. All the clues are visible in play.
const INFO={
	"strip":["拓片拼合","交换两张窄片。让切边的三道线都接通，包括两侧纸边。","先看纸的左裁口，找相同高度的三处断点。"],
	"tone":["三轨校声","拖动三条波形的滑块，使细峰和两个肩峰与底轨吻合。","看两侧次峰，琥珀色尖峰落在青色轮廓内才算校准。"],
	"veil":["分色还原","依次转动三张分色片。让本色图案的每一处缺口都套在白底纹上。","可以单独点开一张查看。先找最外侧独立的方印。"],
	"press":["交叉压印","点一格会翻转整行和整列，交点翻一次。把全部压印调成实心。","数空心印，某格所在行和列的空心总数为奇数时，按那格。交点只数一次。"]
}
var dragging=false
var drag_from=-1
var motion=0.
var last_pad=-1
var frame_phase=0.
var flash=0.
var cloth
var sun
func sunlight():
	if not sun:sun=preload("res://world/daylight25.gd").new(g)
	return sun
func loom():
	if not cloth:cloth=preload("res://world/cloth25.gd").new(g)
	return cloth
const PAL=[Color("83dfd4"),Color("f6c985"),Color("f7a498")]
const ORIGIN=Vector2(145,294)
const PITCH=137.
const BLANK=Color("e7e0ca")
const SEPIA=Color("544b43")
const COBALT=Color("265170")
const CARMINE=Color("923e40")

func rng_list(rng,lower,upper,n):
	var a=[]
	for i in range(n): a.append(rng.randi_range(lower,upper))
	return a

func rotate_cell(cell,rotation):
	var a=int(cell%5)
	var b=floori(cell/5.)
	for j in range(posmod(int(rotation),4)):
		var prev=a
		a=4-b
		b=prev
	return a+b*5

func invert(mask,index):
	for j in range(16):
		if index%4==j%4 or floori(index*.25)==floori(j*.25): mask[j]=1-int(mask[j])

func press_solution(v):
	var bits=[]
	for i in range(16):
		var c=0
		for j in range(16):
			if i%4==j%4 or floori(i*.25)==floori(j*.25): c+=1-int(v[j])
		if c%2==1: bits.append(i)
	return bits

func interference(key,method):
	var rng=RandomNumberGenerator.new()
	rng.seed=absi(hash("post/2/"+key))
	var f={"data":[],"values":[]}
	match method:
		"strip":
			# Each of the six boundaries has a unique triple of cut heights.
			var order=g.cases.shuffled([0,1,2,3,4],rng)
			if order==[0,1,2,3,4]: order.reverse()
			f.values=order
			while f.data.size()<6:
				var pt=rng_list(rng,0,3,3)
				if not pt in f.data: f.data.append(pt)
		"tone":
			f.data=rng_list(rng,2,14,3)
			for a in f.data:
				f.values.append(posmod(a+rng.randi_range(4,12),17))
		"veil":
			f.values=rng_list(rng,1,3,3)
			# Distinct 90-degree orbits allow each colour only one orientation.
			var offsets=range(6)
			offsets=g.cases.shuffled(offsets,rng)
			var classes=[0,1,2,3,6,7]
			for i in range(3):
				var p=rotate_cell(classes[offsets[i*2]],rng.randi_range(0,3))
				var q=rotate_cell(classes[offsets[i*2+1]],rng.randi_range(0,3))
				f.data.append([p,q,rotate_cell(q,1 if i%2 else 3)])
		"press":
			f.values=[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]
			var targets=g.cases.shuffled(range(16),rng).slice(0,rng.randi_range(3,6))
			for pos in targets: invert(f.values,pos)
	return f

func begin(b):
	var s=g.s
	var f={"data":[],"values":[]} if b.has("tailor25") or b.has("sun25") or b.has("sail25") else interference(b.id+"/"+str(int(s.director.seed)),b.doc.method)
	s.mode="postal"
	s.temp={"method":b.doc.method,"data":f.data,"v":f.values,"initial":f.values.duplicate(),"sel":-1,"focus":-1,"undo":[],"failed":[],"stage":0,"feedback":"","confirm":false,"attempts":0,"checked":-1,"moves":0}
	if b.get("sun25","")=="a":sunlight().init(s.temp)
	elif b.has("tailor25") or b.has("sun25") or b.has("sail25"):loom().init(s.temp,b)
	recover()
	g.sound.fx("paper")

func recover():
	model_start=-1.
	model_index=0
	if sun:sun.recover()
	if cloth:cloth.recover()
	dragging=false
	drag_from=-1
	last_pad=-1
	flash=0.
	motion=0.
	frame_phase=0.

func step(dt):
	motion=maxf(0.,motion-dt)
	flash=maxf(0.,flash-dt)
	frame_phase+=dt

func reset_attempt(t):
	t.feedback=""
	t.sel=-1
	motion=.28
	g.sound.fx("ink",.55)
	g.checkpoint()

func count(t):
	var r=0
	match t.method:
		"strip":
			for n in range(6):
				var a=-1 if n==0 else t.v[n-1]
				var b=5 if n==5 else t.v[n]
				if a+1==b: r+=1
		"tone":
			for i in range(3):
				if int(t.v[i])==int(t.data[i]): r+=1
		"veil": r=t.v.count(0)
		"press": r=t.v.count(1)
	return r

func maximum(t):
	return {"strip":6,"tone":3,"veil":3,"press":16}[t.method]

func solved(t):
	if t.has("suntrace25"):return sunlight().done(t)
	if t.has("cloth25"):return loom().done(t,g.flow.active().doc)
	return count(t)==maximum(t)

func hint(deep):
	var t=g.s.temp
	var n=g.flow.active().doc
	if t.stage==2: return "检查复核意见，再把结论交给委托人。"
	if t.stage==1: return "再次阅读下方的原始信息。"+("优先检验第 "+str(int(n.correct)+1)+" 种解释。" if deep else "哪些说法超出了这份物证所能证明的范围？")
	if solved(t): return "已能读取。可以提取这份材料。"
	if t.has("suntrace25"):return sunlight().hint(t,deep)
	if t.has("cloth25"):return loom().hint(t,n,deep)
	if not deep: return demo_header(t)[2]
	match t.method:
		"strip":
			for i in range(5):
				if t.v[i]!=i: return "从左往右数，把第 %d 和第 %d 片交换。"%[i+1,t.v.find(i)+1]
		"tone":
			for i in range(3):
				if t.v[i]!=t.data[i]: return "将第 %d 轨调整到 %d。"%[i+1,t.data[i]]
		"veil":
			for i in range(3):
				if t.v[i]!=0: return "将第 %d 张分色片再转 %d 次。"%[i+1,4-int(t.v[i])]
		"press":
			var a=press_solution(t.v)
			if a.size(): return "先按第 %d 行第 %d 列，再按奇偶数检查其它格。"%[floori(a[0]/4.)+1,a[0]%4+1]
	return INFO[t.method][1]

func remember(t):
	t.undo.append(t.v.duplicate())
	if t.undo.size()>40: t.undo.pop_front()
	t.moves+=1

func slide(i,pos):
	var t=g.s.temp
	var v=clampi(roundi((pos.x-178.)/39.25),0,16)
	if t.v[i]!=v:
		t.v[i]=v
		g.sound.fx("tick",.4,.68+float(v)*.04)
		t.feedback=""
		motion=.16
		g.checkpoint()

func begin_drag(id,pos):
	if g.s.temp.stage!=0 or model_start>=0.: return
	if g.s.temp.has("suntrace25"):sunlight().begin(id);return
	if g.s.temp.has("cloth25"):
		loom().begin(id,pos)
		return
	if id.begins_with("pitch:"):
		remember(g.s.temp)
		dragging=true
		slide(int(id.get_slice(":",1)),pos)
	if id.begins_with("slice:"): drag_from=int(id.get_slice(":",1))

func move(id,pos):
	if g.s.temp.has("suntrace25"):sunlight().move(pos);return
	if g.s.temp.has("cloth25"):loom().move(pos);return
	if dragging and id.begins_with("pitch:"): slide(int(id.get_slice(":",1)),pos)

func drop(id,dest,pos):
	if g.s.temp.has("suntrace25"):sunlight().drop(id,dest,pos);return
	if g.s.temp.has("cloth25"):loom().drop(id,dest,pos);return
	if dragging:
		dragging=false
		g.checkpoint()
	elif drag_from>=0 and dest.begins_with("slice:") and id!=dest:
		g.s.temp.sel=drag_from
		click(dest,pos)
	elif id==dest: g.activate(id,pos)
	drag_from=-1


func click(id,pos=Vector2.ZERO):
	var s=g.s
	var b=g.flow.active()
	var n=b.doc
	var t=s.temp
	var cmd=id.get_slice(":",0)
	var k=int(id.get_slice(":",1))
	if t.stage==0 and not t.has("suntrace25") and not t.has("cloth25"):
		if cmd=="example":
			model_start=frame_phase if model_start<0. else -1.
			model_index=0
			g.sound.fx("tick",.54)
			return
		if model_start>=0.:
			if cmd=="example_next":model_index=(model_index+1)%3
			else:model_start=-1.
			return
	if t.stage==2:
		if id=="mailpass":
			s.log.append(["复核",n.why[int(n.correct)],s.loc])
			g.cases.say_after(n.after)
		return
	if t.stage==1:
		if cmd!="interpret" or k not in [0,1,2] or k in t.failed: return
		t.checked=k
		t.feedback=n.why[k]
		if k==int(n.correct):
			t.stage=2
			g.sound.fx("stamp")
		else:
			t.failed.append(k)
			s.bad+=1
			s.director.errors+=1
			g.sound.fx("fault")
			flash=.48
		g.checkpoint()
		return
	if t.has("suntrace25"):
		if cmd!="readpost":
			sunlight().click(id,t)
			return
		if not sunlight().check(t):return
	if t.has("cloth25"):
		if cmd!="readpost":
			loom().click(id,t,n)
			return
		if not loom().check(t,n):return
	if cmd=="readpost":
		if not solved(t):
			t.feedback="还有 %d 处没有吻合。"%[maximum(t)-count(t)]
			t.attempts+=1
			flash=.4
			g.sound.fx("fault")
		else:
			t.stage=1
			t.sel=-1
			t.feedback=""
			g.sound.fx("paper")
			s.director.checks+=1
			g.flow.obtain({"id":b.id,"name":n.object,"source":n.source,"note":n.reveal,"person":g.letters.rows[b.letter].contact,"kind":"信箱检材","certainty":"提取原始记录"})
			t.undo=[]
		g.checkpoint()
		return
	if cmd=="isolate":
		t.focus=k if k!=t.focus else -1
		g.sound.fx("scan",.5)
		return
	if cmd=="mailundo" and not t.undo.is_empty():
		t.v=t.undo.pop_back()
		t.moves+=1
	elif cmd=="restartpost":
		remember(t)
		t.v=t.initial.duplicate()
	elif cmd=="slice" and k in range(5) and t.method=="strip":
		if t.sel<0:
			t.sel=k
			g.sound.fx("paper",.46)
			return
		if t.sel!=k:
			remember(t)
			var a=t.v[t.sel]
			t.v[t.sel]=t.v[k]
			t.v[k]=a
			last_pad=k
	elif cmd=="pitch" and t.method=="tone":
		remember(t)
		slide(k,pos)
	elif cmd=="pitchadd" and t.method=="tone":
		remember(t)
		t.v[k]=clampi(t.v[k]+int(id.get_slice(":",2)),0,16)
	elif cmd=="rotate" and t.method=="veil":
		remember(t)
		t.v[k]=posmod(int(t.v[k])+1,4)
		last_pad=k
		if t.focus!=-1: t.focus=k
	elif cmd=="pad" and t.method=="press" and k in range(16):
		remember(t)
		invert(t.v,k)
		last_pad=k
	else: return
	reset_attempt(t)
	if solved(t): g.sound.fx("confirm",.6)

func draw(b):
	var s=g.s
	var t=s.temp
	var n=b.doc
	if t.has("suntrace25"):
		sunlight().draw(b,t)
		return
	if t.has("cloth25"):
		loom().draw(b,t)
		return
	var case_file=g.letters.rows[b.letter]
	var head=demo_header(t)
	g.stage.ambient_frame(s.bg,true)
	rect(0,0,W,H,fade(DEEP,.88))
	txt("留港信箱    /    "+case_file.title,92,148,20,MINT,"bold")
	fit(n.heading,88,210,828,39,PAPER,"heading")
	right("0%d    /    03      ·      %s"%[b.step+1,n.loc],842,151,661,18,PALE)
	ln(933,237,933,815,LINE)
	if t.stage==0:
		var photo=view_album()
		if model_start>=0.:explain(t)
		elif not photo.is_empty() and t.method=="strip":picture_strips(t,photo)
		elif not photo.is_empty() and t.method=="press":picture_press(t,photo)
		else:
			match t.method:
				"strip": strips(t)
				"tone": tones(t)
				"veil": veils(t)
				"press": stamps(t)
		var done=solved(t)
		var x=990.
		txt("处理方式    /    "+head[0],x,270,21,SUN,"bold")
		fit(n.object,x,333,496,34,PAPER,"heading")
		fit(n.source,x,373,520,19,DIM)
		para(head[1],x,437,505,22,36,PALE,"ui",4)
		for i in range(3):
			var y=579+i*39
			dia(x+6,y-6,5,PAL[i],true)
			fit(n.legend[i],x+29,y,442,19,PAPER)
		var ready="材料已可读取" if done else t.feedback if t.feedback!="" else "尚待核对"
		fit(ready,x,730,323,19,MINT if done else RED if t.feedback!="" else DIM)
		right("%02d  /  %02d"%[count(t),maximum(t)],1319,729,176,22,MINT if done else PALE,"mono")
		pill("example","结束演示" if model_start>=0. else "操作演示",439,777,175,52,model_start>=0.)
		if model_start>=0.:
			txt("练习不会改动你的操作。",993,810,20,MINT)
			return
		pill("readpost","提取记录     ›" if done else "核对材料",987,767,514,63,done,true,23)
		pill("mailundo","撤销",103,777,151,52,false,t.undo.size()>0)
		pill("restartpost","复原",267,777,151,52)
		right("经手    %03d"%int(t.moves),515,811,354,17,DIM,"mono")
	else:
		draw_question(n,t,b)
	if flash>.0 and g.cfg.motion: ln(985,847,1497,847,fade(RED,flash*2),2.)

func draw_question(n,t,b):
	var px=98
	rect(px+13,260,752,552,Color("7b7b6d"))
	rect(px,248,752,552,BLANK)
	rect(px,248,10,552,CARMINE)
	txt("提取记录     /     "+n.object,px+51,310,25,INK,"heading")
	fit(n.source,px+48,356,650,19,SEPIA)
	ln(px+48,388,px+690,388,fade(INK,.33))
	para(n.reveal,px+48,441,647,24,41,INK,"serif",7)
	ln(px+48,710,px+690,710,fade(INK,.28))
	fit("编号    "+b.id.to_upper(),px+50,761,329,17,COBALT,"bold")
	if t.stage==2:
		circle(px+628,719,57,CARMINE,3.)
		circle(px+628,719,49,CARMINE,1.25)
		center("核毕",px+572,730,112,26,CARMINE,"heading")
	para(n.prompt,984,260,509,25,37,PAPER,"heading",4)
	for i in range(3):
		var y=411+i*84
		var use=not i in t.failed and t.stage!=2
		var on=hit("interpret:"+str(i),975,y,531,72,use)
		var c=MINT if i==t.checked and t.stage==2 else RED if i in t.failed else PALE
		rect(975,y,531,72,c if on else DARK)
		txt(String.chr(i+65),998,y+44,21,INK if on else c,"mono")
		fit(n.answers[i],1044,y+44,438,20,INK if on else c,"bold")
		if i in t.failed: ln(1043,y+36,1471,y+36,fade(RED,.84))
	para(t.feedback if t.feedback!="" else "先读材料。哪些内容能由它独立支持？",979,702,524,19,29,MINT if t.stage==2 else RED if t.feedback!="" else DIM,"ui",3)
	if t.stage==2: pill("mailpass","确认意见，回复当事人    ›",975,785,527,58,true,true,21)

# An optional, deterministic example. It acts on its own sample only.
var model_start=-1.
var model_index=0
func demo_header(t):
	var strip=t.method=="strip"
	var pic=view_album()
	if not pic.is_empty() and strip:
		return ["比对实物留照","将一段影像拖到另一段上，或依次点两段，交换位置。接好盒边和木纹。两侧锁扣也要朝外。","先从盒盖的颜色看归属，再看尾羽和柄根能不能接上。"]
	if not pic.is_empty() and t.method=="press":
		return ["消除交叉偏光","智核按行和列校正影像。点一处，整行和整列明暗互换，交点只换一次。让整张照片显影，读取随附记录。","暗处是反相的区域。看两次点选有哪几行相交。"]
	return INFO[t.method]

func view_album():
	var a=g.flow.active()
	if a.get("letter","")=="mail6" and a.get("prefix","")!="a11":return "portmould25"
	return ""

func explain(t):
	var ref=g.cfg.motion
	var phase=(int(maxf(0.,frame_phase-model_start)/1.58)%3 if ref else model_index)
	rect(69,231,838,520,NIGHT25)
	corner(80,239,816,490,LINE,14.,1.5)
	txt("操作演示     /     练习样本",115,288,24,AZURE25,"bold")
	right("0%d   /   03"%[phase+1],653,285,184,21,PALE,"mono")
	var caption=""
	if t.method=="strip":
		var sequence=[2,1,0]
		var photo=view_album()
		if phase==2:sequence=[0,1,2]
		for j in 3:
			var x=187.+201.*j
			var y=333.-(16. if j==0 and phase!=2 else 0.)
			if not photo.is_empty():
				var tx=g.tex(photo)
				var cut=tx.get_size()/Vector2(3.,1.)
				g.draw_texture_rect_region(tx,Rect2(x,y,198.,230.),Rect2(Vector2(cut.x*sequence[j],cut.y*.12),Vector2(cut.x,cut.y*.68)))
			else:
				rect(x,y,196,231,BLANK)
				for m in 3:
					var height=y+51.+61.*m-8.*sequence[j]
					ln(x,height,x+196,height-8.,[SEPIA,CARMINE,COBALT][m],3.)
			if j==0 or j==2:corner(x-3,y-4,203.,239.,MINT if phase==2 else SUN if j==phase*2 else LINE,15.,2.3)
		if phase<2:disc(266.+402.*phase,466.,8.,SUN)
		caption=["先选左边要换走的那一片。","再选右边这片。也可以从左拖到右。","两片互换。沿接缝看，断开的线接上了。"][phase]
	elif t.method=="press":
		for j in 9:
			var x=372.+83.*(j%3)
			var y=331.+83.*floori(j/3.)
			var touch=j%3==1 or floori(j/3.)==1
			rect(x,y,78,78,fade(AZURE25,.17) if touch else DARK)
			var full=not touch or phase==2
			if full:disc(x+39,y+39,23.,MINT)
			else:circle(x+39,y+39,22.,SUN,2.)
			if touch and phase==1:frame(x,y,78,78,SUN,2.)
			if j==4 and phase<2:dia(x+39,y+39,7.,SUN)
		caption=["练习片上有五个空心点。选中间。","十字上的五处一起翻转，中心也只翻一次。","现在图像完整了。撤销可以退回上一步。"][phase]
	elif t.method=="veil":
		for j in 2:
			var x=296.+391.*j
			circle(x,447,87.,LINE,2.)
			var v=Vector2.UP.rotated(PI*.5*(phase-2 if j==0 else 0))
			disc(x+v.x*78.,447+v.y*78.,10.,SUN if j==0 else MINT)
			center("手中这片" if j==0 else "底片",x-92,584,184,21,PALE)
		caption=["看缺口和底片相差几个直角。","点控制圆盘，顺时针转九十度。","再转一次，记号同向。真题里要把各色记号转进框内。"][phase]
	else:
		wave_curve(0,11,494,MINT,4.2)
		wave_curve(0,[3,9,11][phase],494,SUN,2.1)
		dia(178+[3,9,11][phase]*39.25,494,9.,SUN)
		caption=["先按住琥珀色的高峰。","拖到青色高峰附近，再用加减号微调。","中间和两侧的波峰都重合，换到下一条。"][phase]
	center(caption,93,658,788,22,PAPER,"bold")
	if not ref:pill("example_next","下一步",370,679,230,47,false,true,19)

const NIGHT25=Color("0a1b2e")
const AZURE25=Color("7be6fe")
func picture_strips(t,pic):
	var tx=g.tex(pic)
	var slice=tx.get_size()/Vector2(5,1)
	for j in 5:
		var x=ORIGIN.x+j*PITCH
		var on=hit("slice:"+str(j),x,ORIGIN.y-20,PITCH-3,395)
		var y=ORIGIN.y-(14. if on or t.sel==j else .0)
		g.draw_texture_rect_region(tx,Rect2(x,y,PITCH-3,375),Rect2(Vector2(t.v[j]*slice.x,0),slice))
		if on or t.sel==j:corner(x-3,y-3,PITCH+3,381,MINT,14.,2.)
		center("0"+str(j+1),x,y+410,PITCH-3,18,PALE,"mono")
	for j in 6:
		var a=-1 if j==0 else t.v[j-1]
		var b=5 if j==5 else t.v[j]
		dia(ORIGIN.x+PITCH*j-2,246,6.,MINT if a+1==b else DIM)
	if drag_from>=0 and g.mouse.distance_to(g.pressed_at)>12.:
		ln(g.pressed_at.x,g.pressed_at.y,g.mouse.x,g.mouse.y,SUN,1.5)
		disc(g.mouse.x,g.mouse.y,8.,SUN)

func picture_press(t,pic):
	var tx=g.tex(pic)
	var cut=tx.get_size()/4.
	var cursor=-1
	for j in 16:
		if over("pad:"+str(j)):cursor=j
	for j in 16:
		var p=Vector2(j%4,floori(j/4.))
		var x=104.+194.*p.x
		var y=264.+112.*p.y
		var on=hit("pad:"+str(j),x,y,193,111)
		var active=cursor>=0 and (cursor%4==j%4 or floori(cursor/4.)==floori(j/4.))
		var visible=t.v[j]==1
		g.draw_texture_rect_region(tx,Rect2(x,y,193,111),Rect2(p*cut,cut),Color.WHITE if visible else Color("304472"))
		if active:frame(x+1.,y+1.,191,109,SUN if on else fade(SUN,.7),2.)
		if visible:disc(x+17,y+18,5.5,MINT)
		else:circle(x+17,y+18,6.,SUN,2.)
	center("空心处仍未显影     ·     选中后沿十字翻转",119,750,729,18,PALE)

func strips(t):
	for i in range(5):
		var x=ORIGIN.x+PITCH*i
		var y=ORIGIN.y
		var active=hit("slice:"+str(i),x,y-20,PITCH-3,395)
		var left=t.data[t.v[i]]
		var right_side=t.data[t.v[i]+1]
		if active or t.sel==i: y-=14.
		rect(x+3,y+6,PITCH-5,375,Color("60594f"))
		rect(x,y,PITCH-5,375,BLANK if t.sel!=i else LIT)
		for k in range(3):
			var tone=[COBALT,SEPIA,CARMINE][k]
			var last=Vector2.ZERO
			for sample in range(31):
				var a=sample/30.
				var h=(1.-a)*left[k]+a*right_side[k]
				var now=Vector2(x+(PITCH-5)*a,y+47+k*106+h*25+sin(a*PI)*cos(a*PI*3.+k*2+t.v[i])*19.)
				if sample>0: ln(last.x,last.y,now.x,now.y,tone,2.6)
				last=now
			for side in range(2):
				var xx=x+side*(PITCH-5)
				var yy=y+47+k*106+[left,right_side][side][k]*25
				disc(xx,yy,3.6,tone)
		if active or i==t.sel: corner(x-3,y-3,PITCH+1,381,MINT,14,2)
		center("0"+str(i+1),x,y+415,PITCH-5,18,SUN if t.sel==i else DIM,"mono")
	for i in range(6):
		var x=ORIGIN.x+PITCH*i-3
		var a=-1 if i==0 else t.v[i-1]
		var b=5 if i==5 else t.v[i]
		dia(x,247,6,MINT if a+1==b else LINE)
		if i in [0,5]:
			for k in range(3):
				var y=ORIGIN.y+47+k*106+t.data[i][k]*25
				ln(x,y,x+(-28 if i==0 else 28),y,PAL[k],3.)
	if drag_from>=0 and g.mouse.distance_to(g.pressed_at)>12:
		ln(g.pressed_at.x,g.pressed_at.y,g.mouse.x,g.mouse.y,SUN,1.5)
		disc(g.mouse.x,g.mouse.y,9.,SUN)


func wave_curve(i,at,y,color,thick):
	var pts=PackedVector2Array()
	for j in range(193):
		var x=j/12.
		var q=x-float(at)
		var peak=exp(-q*q*9.)+(.5+i*.09)*exp(-pow((q+1.45),2.)*6.)+.34*exp(-pow((q-1.59),2.)*7.)
		pts.append(Vector2(178+x*39.25,y-peak*73.+(2.+5.*peak)*sin((q+.2)*(8.8+i*.6))))
	g.draw_polyline(pts,color,thick,true)

func tones(t):
	for i in range(3):
		var y=347+i*176
		rect(97,y-106,788,157,fade(DARK,.88))
		for j in range(17):
			var xx=178+j*39.25
			ln(xx,y-85,xx,y+12,fade(LINE,.41))
			ln(xx,y,xx,y+8,LINE)
			if j%4==0: center(str(j),xx-20,y+34,40,14,DIM,"mono")
		var hovering=hit("pitch:"+str(i),169,y-95,648,138)
		var valid=t.v[i]==t.data[i]
		wave_curve(i,t.data[i],y-6,fade(MINT,.81),4.)
		wave_curve(i,t.v[i],y-6,MINT if valid else SUN,2.1)
		var x=178+t.v[i]*39.25
		ln(x,y-94,x,y+6,MINT if valid else SUN,1.8)
		dia(x,y,9,MINT if valid else SUN)
		center("%02d"%int(t.v[i]),101,y-67,63,19,MINT if valid else PAPER,"mono")
		tag("pitchadd:"+str(i)+":-1","−",106,y-39,49,48,hovering,24)
		tag("pitchadd:"+str(i)+":1","＋",827,y-39,49,48,hovering,24)

func veils(t):
	var ox=123.
	var oy=267.
	for idx in range(25):
		var x=ox+(idx%5)*90
		var y=oy+floori(idx/5.)*90
		rect(x,y,86,86,Color("152938"))
		disc(x+43,y+43,2,LINE)
		for k in range(3):
			if t.focus!=k and t.focus>=0: continue
			if idx in t.data[k]:
				frame(x+12,y+12,62,62,PALE,1.9)
				ln(x+24,y+16,x+62,y+16,PAL[k],3)
	for k in range(3):
		if t.focus!=k and t.focus>=0: continue
		var col=PAL[k]
		for n in t.data[k]:
			var idx=rotate_cell(n,t.v[k])
			var x=ox+(idx%5)*90+43+(k-1)*12
			var y=oy+floori(idx/5.)*90+43
			match k:
				0: disc(x,y,10,col)
				1: dia(x,y,13,col)
				2: rect(x-9,y-9,18,18,col)
	for k in range(3):
		var x=611.
		var y=276+k*151
		var valid=t.v[k]==0
		var col=PAL[k]
		rect(x,y,259,128,DARK)
		var hover=hit("rotate:"+str(k),x,y,126,126)
		circle(x+63,y+62,43,col,2.)
		var angle=PI*.5*int(t.v[k])
		if last_pad==k and g.cfg.motion: angle-=pow(motion/.28,2.)*PI*.5
		var v=Vector2(1,0).rotated(angle)
		disc(x+63+37*v.x,y+62+37*v.y,6,col)
		center(["圆","菱","方"][k],x+39,y+72,48,23,col,"heading")
		tag("isolate:"+str(k),"单看",x+133,y+74,109,41,t.focus==k)
		fit("已对齐" if valid else "转九十度",x+138,y+47,118,20,col if hover or valid else PAPER,"bold")
		if hover: frame(x,y,126,126,fade(col,.6),1.4)

func stamps(t):
	var cursor=-1
	for n in range(16):
		if over("pad:"+str(n)): cursor=n
	for n in range(16):
		var x=164+int(n%4)*118
		var y=258+floori(n/4.)*118
		var on=hit("pad:"+str(n),x,y,111,111)
		var active=cursor>=0 and (n%4==cursor%4 or floori(n*.25)==floori(cursor*.25))
		rect(x,y,111,111,Color("ecdfc2") if on else Color("284455") if active else DARK)
		var v=int(t.v[n])
		var c=CARMINE if on else SUN if v else DIM
		circle(x+55,y+55,37,c,1.35)
		var moving=motion>0 and g.cfg.motion and last_pad>=0 and (last_pad%4==n%4 or floori(last_pad*.25)==floori(n*.25))
		var k=absf(cos(PI*motion/.28)) if moving else 1.
		if v: disc(x+55,y+55,31*k,c)
		dia(x+55,y+55,11*k,INK if v else c,false)
		if on: corner(x,y,111,111,MINT)
	var x=683
	txt("印版",x,304,19,SUN,"bold")
	para("交点只翻一次。",x,348,181,19,29,PALE)
	for k in range(9):
		var col=MINT if k%3==1 or floori(k/3.)==1 else LINE
		rect(x+(k%3)*52,407+floori(k/3.)*52,48,48,fade(col,.42))
		if k==4: dia(x+76,483,8,MINT)
	para("浅色位置会一起翻转。",x,612,169,18,29,DIM)

