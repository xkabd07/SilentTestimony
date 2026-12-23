extends "res://ui/ink.gd"
# The hearing draft is deliberately separate from the evidence: nobody can
# change a signed source here. Retain a partially completed legacy sort.
const BLACK_INK=Color("192640")
const PENCIL=Color("7f5545")
const SEAL=Color("97401e")
const LABELS=["属实","与原件相反","无法确认"]
const SHORT=["实","误","缺"]
const ABBR=["甲","乙","丙"]

func active():
	return g.s.get("mode","")=="sort" and g.s.get("temp",{}).has("minutes") and g.flow.active().has("minutes")

func init():
	if g.s.get("mode","")!="sort" or not g.flow.active().has("minutes"):return
	var t=g.s.temp
	if t.has("minutes") or t.slots.count(-1)!=t.slots.size() or t.selected!=-1 or t.tries!=0:return
	var links=[]
	var marks=[]
	for i in t.slots.size():
		links.append(-1)
		marks.append(-1)
	t.minutes={"v":1,"open":-1,"links":links,"marks":marks,"issue":-1,"ready":false}
	t.selected=int(t.order[0])

func cites(row,leaf):
	# Godot JSON decodes an integer answer as a float. Array.find uses the
	# variant type, so compare the integer indices rather than the variants.
	for k in row[1]:
		if int(k)==int(leaf):return true
	return false

func valid(s,b):
	if s.get("mode","")!="sort":return true
	var t=s.temp
	if not b.has("minutes"):return not t.has("minutes")
	var a=b.minutes
	var length_=a.rows.size()
	if not t.get("order") is Array or not t.get("slots") is Array:return false
	if t.order.size()!=length_ or t.slots.size()!=length_:return false
	if t.get("selected",-4) not in range(-1,length_):return false
	for i in length_:
		if i not in t.order or t.slots[i] not in range(-1,b.groups.size()):return false
	if not t.has("minutes"):return true
	var m=t.minutes
	if not m is Dictionary or m.get("v",0)!=1 or not m.get("ready") is bool:return false
	if m.get("open",-4) not in [-1,0,1,2] or m.get("issue",-4) not in range(-1,length_) or t.selected<0:return false
	if not m.get("links") is Array or not m.get("marks") is Array:return false
	if m.links.size()!=length_ or m.marks.size()!=length_ or t.slots.count(-1)!=length_:return false
	for id in a.sources:
		if not s.ev.get(id) is Dictionary or not s.ev[id].get("note") is String:return false
	for i in length_:
		if m.links[i] not in [-1,0,1,2] or m.marks[i] not in [-1,0,1,2]:return false
		if (m.links[i]==-1)!=(m.marks[i]==-1):return false
		if m.ready and (not cites(a.rows[i],m.links[i]) or m.marks[i]!=int(a.rows[i][2])):return false
	if m.ready and (m.issue!=-1 or m.open!=m.links[t.selected]):return false
	if m.issue>=0 and (m.ready or m.issue!=t.selected or m.links[t.selected]<0):return false
	return true

func hint(deep=false):
	var t=g.s.temp
	var m=t.minutes
	if m.ready:return "逐行查看更正理由。确认无误后，点右下角提交。"
	if g.flow.active().minutes.get("deck",false) and not deep:
		return "选一条待核消息，再点上方的撤离牌、广播或通信面板。资料明确否认这句话才选相反。缺少外站回信的事，暂时不能确认。"
	if deep:
		var a=g.flow.active().minutes
		var j=t.selected
		var row=a.rows[j]
		return "当前这句先查「"+a.tags[int(row[1][0])]+"」。"+str(row[3])
	return "选左页的一句话。翻看右侧三份原件，停在最能检验这句的那一份，再落印。没记这件事，和写了相反的内容，处理不同。"

func click(id):
	var b=g.flow.active()
	var a=b.minutes
	var t=g.s.temp
	var m=t.minutes
	var part=id.get_slice(":",0)
	var ix=int(id.get_slice(":",1))
	var j=int(t.selected)
	if part=="item" and ix in range(m.marks.size()):
		t.selected=ix
		m.open=m.links[ix]
		if m.issue!=ix:
			t.memo=""
			m.issue=-1
		g.sound.fx("paper")
	elif m.ready:
		if id=="handoff":
			for line in t.order:
				var r=a.rows[line]
				g.s.log.append([("撤离通报 · " if a.get("deck",false) else "核稿 · ")+a.tags[int(m.links[line])],r[0]+"　"+LABELS[int(r[2])]+"。"+r[3],g.s.loc])
			g.cases.say_after(b.done)
			return
		return
	elif part=="leaf" and ix in [0,1,2]:
		m.open=ix
		g.sound.fx("paper")
	elif part=="judge" and ix in [0,1,2] and m.open>=0:
		m.links[j]=m.open
		m.marks[j]=ix
		m.issue=-1
		t.memo=""
		g.sound.fx("stamp")
		for n in t.order:
			if m.marks[n]<0:
				t.selected=int(n)
				m.open=-1
				break
	elif id=="erase":
		m.links[j]=-1
		m.marks[j]=-1
		m.issue=-1
		t.memo=""
		g.sound.fx("pencil")
	elif id=="submit":
		for n in t.order:
			if m.marks[n]<0:
				t.selected=int(n)
				m.open=-1
				m.issue=-1
				t.memo=""
				g.checkpoint()
				return
		for n in t.order:
			var row=a.rows[n]
			if not cites(row,m.links[n]) or m.marks[n]!=int(row[2]):
				m.issue=int(n)
				t.selected=int(n)
				m.open=m.links[n]
				g.cases.miss("这份原件答不了这句话。再翻另一份，查直接依据。" if not cites(row,m.links[n]) else row[3])
				return
		m.ready=true
		m.open=m.links[j]
		m.issue=-1
		t.memo=""
		g.sound.fx("confirm")
	else:return
	g.checkpoint()

func draw():
	if g.flow.active().minutes.get("deck",false):
		g.stage.ice_bay().dispatch(g.flow.active().minutes,g.s.temp)
		return
	var s=g.s
	var a=g.flow.active().minutes
	var t=s.temp
	var m=t.minutes
	var j=int(t.selected)
	var total=t.order.size()
	var todo=m.marks.count(-1)
	var size=[20,22,25][int(g.cfg.size)]
	draw_tex("hearingdesk25",0,0,W,H)
	fit(a.title,138,219,428,32,BLACK_INK,"heading")
	right("%02d / %02d"%[total-todo,total],564,219,136,21,SEAL,"mono")
	ln(134,240,713,240,PENCIL,1.45)
	var dh=395./total
	for k in total:
		var i=int(t.order[k])
		var y=253+k*dh
		var sel=i==j
		var hot=hit("item:"+str(i),123,y,607,dh-2)
		if sel or hot:
			gradient(128,y+6,577,dh-11,fade(Color("edaf45"),.36 if sel else .15),fade(SUN,.026),true)
		if sel:
			var cy=y+.5*dh
			poly([Vector2(114,cy-6),Vector2(124,cy),Vector2(114,cy+6)],SEAL)
		var baseline=y+dh*.5+7
		txt("%02d"%(k+1),139,baseline,17,PENCIL,"mono")
		fit(a.rows[i][0],179,baseline,447,size,BLACK_INK,"serif")
		ln(134,y+dh-1,712,y+dh-1,fade(PENCIL,.33),1.)
		if m.links[i]!=-1:
			var col=SEAL if m.marks[i]==1 else BLACK_INK
			var cx=685.
			var cy=y+dh*.5
			if m.marks[i]==1:
				ln(179,cy+2,181+minf(438.,measure(a.rows[i][0],size,"serif")),cy-2,fade(SEAL,.85),1.6)
			if m.issue==i:ln(181,cy+17,359,cy+14,SEAL,2.)
			center(ABBR[int(m.links[i])],635,baseline,26,17,PENCIL)
			circle(cx,cy,17,col,1.4)
			center(SHORT[int(m.marks[i])],cx-20,baseline,40,19,col,"bold")
	fit("核对完成　原件未改动" if m.ready else "仅校对底稿　　实 · 属实　　 误 · 相反　　 缺 · 证据不足",138,683,585,17,PENCIL)
	if m.ready:
		txt("核准依据　 /　"+a.tags[int(m.open)],897,221,23,MINT,"bold")
	else:
		for k in 3:
			var x=888.+182.*k
			var hot=hit("leaf:"+str(k),x,176,175,69)
			var col=SUN if m.open==k else PAPER if hot else PALE
			center(ABBR[k]+"　"+a.tags[k],x,220,175,22,col,"bold")
			ln(x+8,240,x+167,240,fade(col,1. if k==m.open else .29),3. if k==m.open else 1.)
	if m.open<0:
		txt("这句话有依据吗？",897,320,32,PAPER,"heading")
		para(a.rows[j][0],899,386,514,size+2,38,SUN,"serif",2)
		ln(898,478,1411,478,fade(MINT,.33))
		para("翻开上面的一份原件。找到直接依据以后，在这份原件下选一个判断。",900,529,496,21,35,PALE,"ui",3)
		if g.cfg.motion:
			var y=265.+sin(g.time*3.)*3.
			for i in 3:dia(975.+182*i,y,4.,MINT,false)
	else:
		var ev=s.ev[a.sources[int(m.open)]]
		fit(ev.name,898,296,512,29,PAPER,"heading")
		fit(ev.source,898,335,510,18,MINT)
		para(ev.note,899,385,509,size,34,PAPER,"serif",6)
		ln(897,571,1420,571,fade(MINT,.32))
		if m.ready:
			fit(LABELS[int(m.marks[j])],899,609,500,21,SUN,"bold")
			para(a.rows[j][3],899,648,507,19,29,PAPER,"ui",2)
		else:
			txt("用这份原件核对左页选中的句子",897,610,19,PALE)
			for k in 3:
				var x=886.+182.*k
				var hot=hit("judge:"+str(k),x,625,175,63)
				var on=m.marks[j]==k and m.open==m.links[j]
				var col=SUN if on else PAPER if hot else MINT
				circle(x+19,656,8.,col,1.6)
				if on or hot:disc(x+19,656,4.,col)
				center(LABELS[k],x+34,665,134,22,col,"bold")
	if m.ready:
		fit("校完了。点左页任一句复查依据，再提交。",102,841,980,22,MINT)
		pill("handoff","提交校订稿　›",1206,800,310,65,true)
	else:
		if todo==0 and m.open!=m.links[j]:
			fit("正在参考另一份原件。重新落印才会改变这句的依据。",92,840,897,21,SUN)
			pill("erase","撤销此句",1010,800,198,63,false,m.links[j]!=-1)
			pill("submit","按原标注复核",1232,800,284,63,false)
			return
		var line=a.task if todo>0 else "可以逐句改动。核对完毕后，再把底稿送审。"
		if m.issue>=0:line=t.memo
		fit(line,92,840,897,21,SUN if m.issue>=0 else PAPER)
		pill("erase","撤销此句",1010,800,198,63,false,m.links[j]!=-1)
		pill("submit","复核底稿" if todo==0 else "下一处未核",1232,800,284,63,todo==0)
