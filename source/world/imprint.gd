extends "res://ui/ink.gd"
# Two different puzzles over a shared inspection table. Drag events and keyboard
# strokes are bounded to the same stamps. Newly exposed marks must be retained.
const BLUE=Color("236469")
const OXIDE=Color("b44a31")
const CARD=Color("f3e6cb")
const PITCH=82.
const ORIGIN=Vector2(931,241)
var prev=Vector2.ZERO
var start_point=Vector2.ZERO
var base=Vector2i.ZERO
var dragging=false
var visited=[]
var brush=0
var visual=Vector2.ZERO
var rack
var survey
func _init(game):
	super(game)
	rack=preload("res://world/reed_rack.gd").new(g,self)
	survey=preload("res://world/survey25.gd").new(g,self)


func start(b):
	var t=g.s.temp
	t.dx=0
	t.dy=0
	t.marks=[]
	t.given=[]
	t.selected=[]
	t.pencil=false
	t.review=false
	t.reveal=false
	t.vision=0
	if b.type=="grid":
		for r in range(b.rows.size()*b.cols.size()):
			t.marks.append(0)
		for z in b.given:
			var p=int(z[1])*b.cols.size()+int(z[2])
			t.marks[p]=1 if z[0]=="+" else -1
			t.given.append(p)
	recover()
	g.sound.fx("paper")

func recover():
	var t=g.s.temp
	survey.reset()
	visual=Vector2(t.dx,t.dy)
	rack.start(g.flow.active(),t)
	dragging=false
	visited=[]

func update(dt):
	if rack.active():rack.update(dt);return
	var t=g.s.temp
	var at=Vector2(t.dx,t.dy)
	visual=visual.lerp(at,1.-exp(-dt*21.)) if g.cfg.motion and not dragging else at

func cell(point,b,t):
	if point.x<0 or point.y<0 or point.x>4 or point.y>4: return false
	return b.back[point.y][point.x]=="1"

func coverage(b,t):
	var hits=[]
	var surplus=[]
	var stray=0
	var total=0
	for y in range(5):
		for x in range(5):
			if b.back[y][x]=="1":
				total+=1
				var nx=x+t.dx
				var ny=y+t.dy
				if nx<0 or ny<0 or nx>4 or ny>4 or b.front[ny][nx]!="1": stray+=1
				else: hits.append(ny*5+nx)
	for y in range(5):
		for x in range(5):
			if b.front[y][x]=="1" and not y*5+x in hits: surplus.append(y*5+x)
	return {"hits":hits,"new":surplus,"stray":stray,"total":total}

func shift_to(x,y):
	var t=g.s.temp
	if t.review: return
	var goal=Vector2i(clampi(x,-4,4),clampi(y,-4,4))
	if t.dx==goal.x and t.dy==goal.y: return
	t.dx=goal.x
	t.dy=goal.y
	g.sound.fx("tick",.52,1.+(goal.x+goal.y)*.024)
	t.memo=""
	g.checkpoint()

func paint(n,value):
	var t=g.s.temp
	if t.has("dispatch25") or n in t.given or n in visited or n<0 or n>=t.marks.size():return
	survey.reset()
	visited.append(n)
	survey.light(n)
	t.marks[n]=value
	t.memo=""
	g.sound.fx("pencil",.8,1.06 if value==1 else .91)
	g.checkpoint()

func begin(id,p):
	if rack.active():rack.down(id,p);return
	var t=g.s.temp
	dragging=false
	start_point=p
	base=Vector2i(t.dx,t.dy)
	visited.clear()
	if id.begins_with("cell:"):
		var n=int(id.get_slice(":",1))
		var paint_kind=-1 if t.pencil else 1
		brush=0 if t.marks[n]==paint_kind else paint_kind
		paint(n,brush)

func move(id,p):
	if rack.active():rack.move(id,p);return
	if start_point.distance_to(p)>6.: dragging=true
	if id=="sheet":
		var m=base+Vector2i(((p-start_point)/PITCH).round())
		shift_to(m.x,m.y)
	elif id.begins_with("cell:") and g.hover.begins_with("cell:"):
		paint(int(g.hover.get_slice(":",1)),brush)

func drop(id,dest,p):
	if rack.active():rack.drop(id,dest,p);return
	if id==dest and not id.begins_with("cell:") and id!="sheet": click(id,p)
	dragging=false
	visited.clear()
	g.checkpoint()

func sum_line(b,t,row,i):
	var have=0
	var need=0
	var n=b.cols.size() if row else b.rows.size()
	for k in range(n):
		var y=i if row else k
		var x=k if row else i
		if b.pattern[y][x]=="1": need+=1
		if t.marks[y*b.cols.size()+x]==1: have+=1
	return [have,need]

func remainder(b,t):
	var incomplete=0
	for i in range(b.rows.size()):
		var pair=sum_line(b,t,true,i)
		if pair[0]!=pair[1]: incomplete+=1
	for j in range(b.cols.size()):
		var pair=sum_line(b,t,false,j)
		if pair[0]!=pair[1]: incomplete+=1
	return incomplete

func click(id,p):
	if rack.active():rack.click(id);return
	var t=g.s.temp
	var b=g.flow.active()
	if b.has("act25") and survey.handle(id,b,t):return
	var i=int(id.get_slice(":",1))
	match id.get_slice(":",0):
		"cell":
			visited.clear()
			var v=-1 if t.pencil else 1
			paint(i,0 if t.marks[i]==v else v)
			visited.clear()
		"symbol": t.pencil=i==1
		"peephole": t.vision=i
		"shiftx": shift_to(t.dx+i,t.dy)
		"shifty": shift_to(t.dx,t.dy+i)
		"imprint":
			if i in t.selected: t.selected.erase(i)
			else: t.selected.append(i)
			g.sound.fx("ink")
			t.memo=""
		"reposition":
			t.review=false
			t.selected.clear()
			t.memo=""
		"wipe":
			if b.type=="grid":
				for n in range(t.marks.size()):
					if n not in t.given: t.marks[n]=0
			else:
				t.review=false
				t.selected.clear()
				t.vision=0
				shift_to(0,0)
			t.memo=""
		"submit":
			if b.type=="grid":
				if remainder(b,t)==0: g.cases.say_after(b.done); return
				g.cases.miss("合计不符。看一下琥珀色的行与列，左边是你已标的数量，右边是记录。")
			else:
				var cmp=coverage(b,t)
				if not t.review:
					if cmp.stray==0:
						t.review=true
						t.vision=0
						t.memo=""
						g.sound.fx("link")
					else: g.cases.miss("仍有 "+str(cmp.stray)+" 个底印没有对应点。检查它们是否落在图外或空格。")
				else:
					var ok=t.selected.size()==cmp.new.size()
					for n in t.selected:
						if n not in cmp.new: ok=false
					if ok: g.cases.say_after(b.done); return
					g.cases.miss("重合处原本就有印记。只圈出正页多出来的全部痕迹。")
	g.checkpoint()

func hint(deep):
	if rack.active():return rack.hint(deep)
	var b=g.flow.active()
	var t=g.s.temp
	if b.has("act25") and t.has("dispatch25"):return survey.hint(b,t,deep)
	if not deep: return b.hint
	if b.type=="grid":
		for y in range(b.rows.size()):
			for x in range(b.cols.size()):
				var need=b.pattern[y][x]=="1"
				if (t.marks[y*b.cols.size()+x]==1)!=need:
					return b.rows[y]+" · "+b.cols[x]+" 的位置"+("需补一处。" if need else "应留空。")+"再按两边的计数复核。"
		return "每行与每列的统计都已符合，可以交付。"
	if not t.review:
		var dx=int(b.shift[0])-t.dx
		var dy=int(b.shift[1])-t.dy
		if dx!=0: return ("向左 " if dx<0 else "向右 ")+str(absi(dx))+" 格。再核对上下方的印记。"
		if dy!=0: return ("向上 " if dy<0 else "向下 ")+str(absi(dy))+" 格。底页不需要翻面。"
		return "对得上。先固定两张纸，圈出仍只有正页印记的格。"
	var result=PackedStringArray()
	for i in coverage(b,t).new: result.append("%d 行 %d 列"%[floori(i/5.)+1,i%5+1])
	return "从左上角起算，多出来的是 "+"、".join(result)+"。"

func table_base(b,subtitle):
	rect(69,145,1462,598,fade(DEEP,.64))
	ln(71,145,1530,145,fade(MINT,.68))
	txt(subtitle,114,208,17,MINT,"bold")
	fit(b.label,112,287,528,41,PAPER,"title")
	corner(696,166,783,552,LINE,21,1.6)
	rect(713,182,751,516,Color("182f3b"))
	for i in range(15):
		ln(725+i*52,183,725+i*52,697,fade(MINT,.058))
	for i in range(10): ln(713,205+i*52,1464,205+i*52,fade(MINT,.058))

func draw(b):
	if rack.active():rack.draw(g.s.temp);return
	if b.has("act25"):survey.draw(b,g.s.temp);return
	if b.type=="grid": draw_grid(b,g.s.temp)
	else: draw_overlay(b,g.s.temp)

func draw_tally(num,xx,yy):
	var ok=num[0]==num[1]
	var col=MINT if ok else SUN if num[0]<num[1] else RED
	disc(xx-38,yy-5,3.2,col)
	center("%d / %d"%num,xx-32,yy,77,20,col,"mono")

func draw_grid(b,t):
	table_base(b,"痕迹复原     /     MATRIX")
	para("逐格标出痕迹，同时满足每行、每列的合计。带角钉的格已核实，不能改。",115,355,476,23,37,PALE,"ui",3)
	var nx=b.cols.size()
	var ny=b.rows.size()
	var pending=remainder(b,t)
	var scale1=88. if maxi(nx,ny)==4 else 104.
	var origin=Vector2(1105.-nx*scale1*.5,453.-ny*scale1*.5)
	rect(origin.x-19,origin.y-19,scale1*nx+38,scale1*ny+38,Color("c4b799"))
	rect(origin.x-16,origin.y-16,scale1*nx+32,scale1*ny+32,CARD)
	for y in range(ny):
		var my=origin.y+scale1*(y+.5)
		fit(b.rows[y],725,my+7,origin.x-762,20,PALE,"bold",1)
		draw_tally(sum_line(b,t,true,y),origin.x+scale1*nx+85,my+7)
		for x in range(nx):
			var mx=origin.x+scale1*(x+.5)
			var n=y*nx+x
			var v=t.marks[n]
			var fixed=n in t.given
			var limit=scale1*.5
			var hot=hit("cell:"+str(n),mx-limit,my-limit,scale1,scale1,not fixed)
			rect(mx-limit+1,my-limit+1,scale1-2,scale1-2,Color("fff6df") if hot else Color("cfbe9f") if fixed else Color("e7dabb"))
			frame(mx-limit,my-limit,scale1,scale1,fade(INK,.43))
			for a in [-1,0,1]:
				ln(mx-limit+6,my+a*19-4,mx+limit-7,my+a*19+3,fade(INK,.07),2)
			if v==1:
				disc(mx,my,limit*.566,fade(BLUE,.27))
				dia(mx,my,limit*.39,BLUE)
				circle(mx,my,limit*.569,BLUE,2)
			elif v== -1:
				ln(mx-15,my-15,mx+15,my+15,OXIDE,2.5)
				ln(mx-15,my+15,mx+15,my-15,OXIDE,2.5)
			if fixed:
				disc(mx-limit+9,my-limit+9,6.,INK)
				disc(mx-limit+8,my-limit+8,2.,CARD)
			if hot: corner(mx-limit+4,my-limit+4,scale1-8,scale1-8,BLUE,11,2.8)
	for x in range(nx):
		var mx=origin.x+(x+.5)*scale1
		fit(b.cols[x],mx-scale1*.5,origin.y-36,scale1-3,19,PALE,"bold",0)
		draw_tally(sum_line(b,t,false,x),mx,origin.y+scale1*ny+54)
	tag("symbol:0","实印",113,489,152,53,not t.pencil,20)
	tag("symbol:1","排除",280,489,152,53,t.pencil,20)
	para("用实印计数。可以按住连续涂格，再点撤销。排除记号可帮你标出空格。",115,587,498,18,30,DIM,"ui",2)
	fit("待核对的行列     %02d"%pending if pending else "行列全部相符",115,692,514,23,SUN if pending else MINT,"bold")
	pill("wipe","清除笔记",1029,780,176,62)
	pill("submit","复核交付    ›",1222,780,269,62,true,true,22)

func draw_overlay(b,t):
	table_base(b,"纸页比对     /     REGISTER")
	para("已固定。逐个圈出正页上新出现的印记，再提交。" if t.review else "拖动下层纸页，把所有青色底印移到正页朱印处。不能旋转或翻面。",115,346,499,23,37,PALE,"ui",3)
	var r=coverage(b,t)
	var x=ORIGIN.x
	var y=ORIGIN.y
	var w=5*PITCH
	var pane=Rect2(x-12,y-12,w+24,w+24)
	rect(pane.position.x,pane.position.y,pane.size.x,pane.size.y,CARD)
	for j in range(5):
		ln(x-4,y+j*PITCH,x+w+4,y+j*PITCH,fade(INK,.29))
		ln(x+j*PITCH,y-4,x+j*PITCH,y+w+4,fade(INK,.29))
		center(str(j+1),x+j*PITCH,212,PITCH,16,DIM,"mono")
		right(str(j+1),x-77,y+(j+.5)*PITCH+6,42,16,DIM,"mono")
	ln(x,y+w,x+w,y+w,fade(INK,.29))
	ln(x+w,y,x+w,y+w,fade(INK,.29))
	for j in range(25):
		var cx=x+(j%5+.5)*PITCH
		var cy=y+(floori(j/5.)+.5)*PITCH
		var front=b.front[floori(j/5.)][j%5]=="1"
		if t.vision!=2 and front:
			disc(cx,cy,22,fade(OXIDE,.23))
			circle(cx,cy,19,OXIDE,3.2)
			circle(cx,cy,14,OXIDE,1.5)
		if t.review and front:
			var hot=hit("imprint:"+str(j),cx-39,cy-39,78,78)
			if j in t.selected or hot: corner(cx-33,cy-33,66,66,INK if j in t.selected else BLUE,12,3)
	if not t.review: hit("sheet",x-25,y-25,w+50,w+50)
	var clipping=Rect2(716,184,746,509)
	var plate=Rect2(ORIGIN+visual*PITCH,Vector2(w,w))
	var inside=clipping.intersection(plate)
	if t.vision!=1 and inside.has_area():
		rect(inside.position.x,inside.position.y,inside.size.x,inside.size.y,fade(BLUE,.142))
		frame(inside.position.x,inside.position.y,inside.size.x,inside.size.y,fade(BLUE,.71),1.7)
		for j in range(25):
			if b.back[floori(j/5.)][j%5]!="1": continue
			var pt=plate.position+Vector2(j%5+.5,floori(j/5.)+.5)*PITCH
			if not clipping.grow(-16).has_point(pt): continue
			dia(pt.x,pt.y,11,Color("57eed6"))
			dia(pt.x,pt.y,10,BLUE)
			dia(pt.x,pt.y,3,CARD)
	if not t.review:
		for i in range(3): tag("peephole:"+str(i),["叠看","正页","底页"][i],112+i*154,456,145,47,t.vision==i,19)
		pill("shiftx:-1","←",113,571,88,51,false,t.dx> -4,24)
		pill("shiftx:1","→",292,571,88,51,false,t.dx<4,24)
		pill("shifty:-1","↑",204,520,85,51,false,t.dy> -4,24)
		pill("shifty:1","↓",204,623,85,51,false,t.dy<4,24)
		txt("横移  %+d"%t.dx,421,579,19,DIM)
		txt("纵移  %+d"%t.dy,421,617,19,DIM)
		txt("未重合   %02d"%int(r.stray),899,822,19,SUN if r.stray else MINT)
	else:
		txt("已圈    %d / %d"%[t.selected.size(),r.new.size()],114,522,24,MINT,"bold")
		pill("reposition","松开纸夹",113,583,174,56)
	pill("wipe","重置",1068,780,139,62)
	pill("submit","核验增印    ›" if t.review else "固定两页    ›",1224,780,265,62,true,true,22)

