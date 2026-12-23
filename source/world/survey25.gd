extends "res://ui/ink.gd"
# Reconstruct a local scan, then designate the actual places to act on.
# Keep the player's marks in the original grid save. Only a verified scan
# can have a second selection. The independent practice strip is transient.
const LEFT=852.
const TOP=221.
const STEP=157.
const NAVY=Color("11263a")
const CYAN=Color("8ae7e2")
var panel
var example=-10.
var last_index=-1
var last_at=-10.
func _init(game,owner):
	super(game)
	panel=weakref(owner)

func reset():
	example=-10.
	last_index=-1

func light(i):
	last_at=g.time
	last_index=i

func valid(s,b):
	if s.get("mode")!="grid":return true
	var t=s.temp
	if not b.has("act25"):return not t.has("dispatch25")
	if b.type!="grid" or not t.get("marks") is Array or t.marks.size()!=9 or not t.get("given") is Array:return false
	if not t.get("pencil") is bool or not t.get("dx") is int or not t.get("dy") is int:return false
	if t.given.size()!=b.given.size() or t.has("reed"):return false
	for n in t.marks:
		if not n is int or n not in [-1,0,1]:return false
	for v in b.given:
		var i=int(v[1])*3+int(v[2])
		if i not in t.given or t.marks[i]!=(1 if v[0]=="+" else -1):return false
	if not t.has("dispatch25"):return true
	if not t.dispatch25 is Array or t.dispatch25.size()>9 or panel.get_ref().remainder(b,t)>0:return false
	for i in t.dispatch25:
		if not i is int or i<0 or i>=9 or t.dispatch25.count(i)>1:return false
	return true

func address(b,i):
	return b.rows[floori(i/3.)]+" · "+b.cols[i%3]

func hint(b,t,deep):
	if not deep:return b.act25.question+"  亮起的圆环表示「"+b.act25.mark+"」。"
	for i in t.dispatch25:
		if not i in b.act25.targets:return "复查「"+address(b,i)+"」。这一格的记录或位置不符合要求。"
	for i in b.act25.targets:
		if int(i) not in t.dispatch25:return "还要圈出「"+address(b,int(i))+"」。"
	return "已经选齐，可以确认。"

func handle(id,b,t):
	var stage=t.has("dispatch25")
	if id=="survey_example":
		example=g.time
		g.sound.fx("tick")
		return true
	if id=="back_survey" and stage:
		t.erase("dispatch25")
		t.memo=""
		g.checkpoint()
		return true
	if id=="wipe" and stage:
		t.dispatch25.clear()
		t.memo=""
		g.checkpoint()
		return true
	if id.begins_with("dispatch:"):
		if not stage:return true
		var raw=id.get_slice(":",1)
		if not raw.is_valid_int() or int(raw)<0 or int(raw)>8:return true
		var k=int(raw)
		if k in t.dispatch25:t.dispatch25.erase(k)
		else:t.dispatch25.append(k)
		light(k)
		t.memo=""
		g.sound.fx("tick")
		g.checkpoint()
		return true
	if id!="submit":return stage and id.get_slice(":",0) in ["cell","symbol"]
	var table=panel.get_ref()
	if not stage:
		for row in [true,false]:
			for n in 3:
				var q=table.sum_line(b,t,row,n)
				if q[0]==q[1]:continue
				var place=b.rows[n] if row else b.cols[n]
				var delta=q[0]-q[1]
				g.cases.miss("「"+place+"」"+("多标了" if delta>0 else "还差")+str(absi(delta))+"处。先对照"+("右侧" if row else "下方")+"合计，再检查相交的"+("列。" if row else "行。"))
				return true
		reset()
		t.dispatch25=[]
		t.memo=""
		g.sound.fx("link")
		g.checkpoint()
		return true
	if table.remainder(b,t)!=0:return true
	if t.dispatch25.is_empty():
		t.memo="请在扫描图上选出要处理的位置。确认之前，点一下可以取消。"
		return true
	for k in t.dispatch25:
		if k not in b.act25.targets:
			var state="有记录" if t.marks[k]==1 else "没有记录"
			g.cases.miss("「"+address(b,k)+"」"+state+"。再核对一次要找的区域和条件。已选的位置都保留了。")
			return true
	if t.dispatch25.size()!=b.act25.targets.size():
		g.cases.miss("已选的位置都对。还有符合条件的位置没圈进来。")
		return true
	g.cases.say_after(b.done)
	return true

func example_strip():
	var f=clampf((g.time-example)/3.,0.,1.) if g.cfg.motion else 1.
	txt("示范  ·  假设这一排只有一处记录",99,578,19,SUN,"bold")
	for j in 3:
		var x=103.+j*55.
		rect(x,601,47,47,NAVY)
		frame(x,601,47,47,LINE)
		if j==0 or j==2:
			ln(x+16,616,x+31,631,DIM,2)
			ln(x+31,616,x+16,631,DIM,2)
		elif f>.47:
			disc(x+23.,624,15,fade(CYAN,.2))
			circle(x+23.,624,12,CYAN,2)
			dia(x+23.,624.,6,CYAN)
	if f<.74:
		var h=lerpf(265.,181.,smoothstep(.02,.43,f))
		circle(h,624.,10.+9.*sin(PI*f/.74),SUN,2)
	txt("1 / 1" if f>.47 else "0 / 1",293,630,23,CYAN if f>.47 else SUN,"mono")
	txt("两端打了叉，只能选中间。",99,688,19,PALE)
	txt("演示不会改动右图",344,689,17,DIM)

func tally(pair,x,y):
	var c=CYAN if pair[0]==pair[1] else SUN if pair[0]<pair[1] else RED
	center("%d / %d"%pair,x-52,y+7,104,22,c,"mono")
	if pair[0]==pair[1]:ln(x-25,y+19,x+25,y+19,fade(c,.55),1.6)

func draw(b,t):
	var table=panel.get_ref()
	var a=b.act25
	var stage=t.has("dispatch25")
	var demo=g.time-example<5.5 and not stage
	g.stage.ambient_frame(g.s.bg,true)
	gradient(0,0,W,H,fade(DEEP,.34),fade(DEEP,.68))
	# Lens centres on the source plate are (976,235) + n * 224.
	leaf([Vector2(5,110),Vector2(71,46),Vector2(630,46),Vector2(688,109),Vector2(688,818),Vector2(628,880),Vector2(64,880),Vector2(5,818)],0.,Vector2(35,75),Vector2(700./688.,720./941.))
	leaf([Vector2(688,111),Vector2(785,12),Vector2(1580,12),Vector2(1658,90),Vector2(1658,849),Vector2(1580,928),Vector2(798,928),Vector2(688,818)],688.,Vector2(729,135),Vector2(.701,.701))
	txt("02    /    现场处置" if stage else "01    /    复原记录",98,181,19,SUN if stage else CYAN,"bold")
	fit(a.name,96,238,387,41,PAPER,"title")
	g.routes.forks.plate(b.fork,Vector2(538,193),194.)
	ln(97,280,608,280,fade(CYAN,.42))
	txt("亮圈代表",97,326,19,DIM)
	fit(a.mark,216,328,391,24,CYAN,"bold")
	if stage:
		para(a.question,96,398,499,25,40,PAPER,"serif",4)
		txt("在右图圈选。再点一次取消。",98,594,21,PALE)
		txt("已选  %d  处"%t.dispatch25.size(),98,652,26,SUN,"bold")
		pill("back_survey","回看推算",405,612,179,57)
	else:
		para("右边是每排的数量，下方是每列的数量。比如 1 / 2，表示该亮两处，你只标出了一处。",97,381,507,22,35,PAPER,"ui",3)
		tag("symbol:0","标记",97,471,141,54,not t.pencil,21)
		tag("symbol:1","排除",250,471,141,54,t.pencil,21)
		pill("survey_example","重播示范" if demo else "看示范",409,471,177,54)
		if demo:example_strip()
		else:
			para("金角标是智核已核实的位置。点一下或拖过空位就能标记，再点可撤销。用「排除」打叉，叉不计数。",97,577,500,20,32,PALE,"ui",3)
			var remaining=table.remainder(b,t)
			txt("还有 %d 组数字没对上"%remaining if remaining else "合计相符，可以复核了。",97,700,22,SUN if remaining else CYAN,"bold")
	var c1=SUN if stage else CYAN
	ln(1007,181,1168,181,fade(c1,.62),3.2)
	for n in 3:
		var x=LEFT+(n+.5)*STEP
		var y=TOP+(n+.5)*STEP
		tag_plate(x,204,110,36)
		center(b.cols[n],x-73,211,146,20,PALE,"bold")
		tag_plate(785,y,124,50)
		center(b.rows[n],727,y+7,116,20,PALE,"bold")
		tag_plate(1400,y,137,56)
		tally(table.sum_line(b,t,true,n),1400,y)
		tag_plate(x,715,131,54)
		tally(table.sum_line(b,t,false,n),x,715)
	var wave=g.time*.7 if g.cfg.motion else 0.
	for i in 9:
		var x=LEFT+(i%3+.5)*STEP
		var y=TOP+(floori(i/3.)+.5)*STEP
		var fixed=i in t.given
		var picked=stage and i in t.dispatch25
		var marked=t.marks[i]==1
		var hot=hit(("dispatch:" if stage else "cell:")+str(i),x-72,y-72,144,144,stage or not fixed)
		if hot or picked:
			disc(x,y,62,fade(c1,.17))
			circle(x,y,62,c1,2.2)
		if g.cfg.motion and i==last_index and g.time-last_at<.33:
			var op=(g.time-last_at)/.33
			circle(x,y,26.+op*37.,fade(c1,1.-op),2.6)
		if marked:
			disc(x,y,44,fade(CYAN,.12))
			circle(x,y,39,CYAN,2.)
			g.draw_arc(Vector2(x,y),46,wave+i,wave+i+1.85,30,CYAN,3.,true)
			dia(x,y,17,CYAN,false)
			dia(x,y,9,CYAN)
		elif t.marks[i]==-1 or stage:
			ln(x-17,y-17,x+17,y+17,DIM,2.6)
			ln(x-17,y+17,x+17,y-17,DIM,2.6)
		else:
			circle(x,y,24,fade(DIM,.27))
			disc(x,y,3,fade(DIM,.61))
		if picked:
			circle(x,y,54,SUN,3.6)
			dia(x+41,y+41,10,SUN)
		if fixed:poly([Vector2(x-65,y-65),Vector2(x-41,y-65),Vector2(x-65,y-41)],SUN)
	if g.cfg.motion and not stage:
		var yy=TOP+fposmod(g.time*98.,3.*STEP)
		ln(LEFT,yy,LEFT+STEP*3.,yy,fade(CYAN,.12),1.4)
	pill("wipe","取消圈选" if stage else "清除标记",1027,799,164,62)
	pill("submit","确认位置    ›" if stage else "复核记录    ›",1205,799,291,62,true,true,22)

func tag_plate(x,y,w,h):
	var pts=PackedVector2Array([Vector2(x-w*.5,y-h*.5+9),Vector2(x-w*.5+9,y-h*.5),Vector2(x+w*.5,y-h*.5),Vector2(x+w*.5,y+h*.5-9),Vector2(x+w*.5-9,y+h*.5),Vector2(x-w*.5,y+h*.5),Vector2(x-w*.5,y-h*.5+9)])
	g.draw_colored_polygon(pts,Color("081829"))
	g.draw_polyline(pts,fade(CYAN,.52),1.4,true)

func leaf(path,offset,origin,scale_by):
	var art=g.tex("surveyglass25")
	var pts=PackedVector2Array()
	var uvs=PackedVector2Array()
	for v in path:
		pts.append(origin+(v-Vector2(offset,0))*scale_by)
		uvs.append(v/Vector2(1672.,941.))
	g.draw_polygon(pts,PackedColorArray([Color.WHITE]),uvs,art)
