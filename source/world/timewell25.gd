extends "res://ui/ink.gd"
# All input methods share the actual ink and rail positions. The dial shows
# a shuffled evidence pool. Ranks are filled only by the player's decisions.
const CORE=Vector2(468,426)
const TRACK=949.
const GAP=Color("374a6d")
var example_at=-9.
var pressed=""
var dragging=false
var start_at=Vector2.ZERO
var last_read=-1

func reset():
	example_at=-9.
	pressed=""
	dragging=false
	last_read=-1

func valid(s,b):
	if s.mode!="order":return true
	if b.type!="order" or not b.has("well25"):return false
	var n=b.events.size()
	var t=s.temp
	var undos=t.get("well_undo",[])
	if t.has("proof25"):
		if not b.well25.has("proof") or not t.proof25 is Array or t.proof25.size()>2:return false
		if not t.get("slots") is Array or t.slots.size()!=n or not conflict(b.well25,t.slots).is_empty():return false
		for i in t.proof25:
			if not i is int or i not in t.slots or t.proof25.count(i)>1:return false
	if not undos is Array or undos.size()>16:return false
	if not t.get("order") is Array or t.order.size()!=n:return false
	for row in [t.order,t.get("slots")]+undos:
		if not row is Array or row.size()>n:return false
		var seen=[]
		for a in row:
			if not a is int or a<0 or a>=n or a in seen:return false
			seen.append(a)
	return true

func conflict(info,slots):
	# An inversion can span intervening items. Prefer the narrowest one.
	var fault=[]
	var span=99
	for pair in info.edges:
		var first=slots.find(int(pair[0]))
		var last=slots.find(int(pair[1]))
		if first>=0 and last>=0 and first>last and first-last<span:
			span=first-last
			fault=[last,first]
	return fault

func hint(b,t,deep):
	var info=b.well25
	if t.has("proof25"):
		return info.proof[2] if deep else "在排好的记录里标出两项，能直接核对问题里的说法就够了。再次点选可以撤掉标记。"
	var wrong=conflict(info,t.slots)
	if not wrong.is_empty():
		var i=t.slots[wrong[0]]
		var j=t.slots[wrong[1]]
		if deep:return "对照这两项。「%s」%s  「%s」%s"%[info.items[i][0],info.items[i][1],info.items[j][0],info.items[j][1]]
		return "第 %d 和第 %d 项有冲突。移到两行上查看依据，按住其中一项拖到新位置。"%[wrong[0]+1,wrong[1]+1]
	if t.slots.size()==info.items.size():return "已经排齐。按「核对」提交，随时能打开证物看原件。"
	if deep:
		for i in info.items.size():
			if i not in t.slots:return "看看「%s」。%s"%[info.items[i][0],info.items[i][1]]
	return b.hint

func submit(b,t):
	if t.slots.size()!=b.events.size():return
	if t.has("proof25"):
		if t.proof25.size()!=2:return
		for x in b.well25.proof[1]:
			if int(x) not in t.proof25:
				g.cases.miss(b.well25.proof[2])
				return
		var a=b.well25.proof[1]
		g.s.log.append(["核证",b.well25.proof[0]+"　"+b.well25.items[int(a[0])][2]+" × "+b.well25.items[int(a[1])][2],g.s.loc])
		reset()
		g.cases.say_after(b.done)
		return
	var fault=conflict(b.well25,t.slots)
	if fault.is_empty():
		reset()
		if b.well25.has("proof"):
			t.memo=""
			t["proof25"]=[]
			g.sound.fx("prompt")
			g.reset_focus()
			g.checkpoint()
			return
		g.cases.say_after(b.done)
	else:
		last_read=t.slots[fault[0]]
		g.cases.miss(hint(b,t,false))

func edit(t,slots,undo=false):
	if slots==t.slots:return
	if not t.has("well_undo"):t.well_undo=[]
	if not undo:
		t.well_undo.append(t.slots.duplicate())
		if t.well_undo.size()>16:t.well_undo.pop_front()
	t.slots=slots
	t.memo=""
	example_at=-9.
	g.sound.fx("ink")
	g.checkpoint()

func name_of(id,t):
	if id.begins_with("pivot:"):
		var i=int(id.get_slice(":",1))
		if i in t.order:return i
	if id.begins_with("remove:"):
		var k=int(id.get_slice(":",1))
		if k>=0 and k<t.slots.size():return t.slots[k]
	return -1

func choose(t,which):
	if which in t.proof25:t.proof25.erase(which)
	else:
		if t.proof25.size()==2:t.proof25.pop_front()
		t.proof25.append(which)
	t.memo=""
	last_read=which
	g.sound.fx("ink")
	g.checkpoint()

func click(id):
	var t=g.s.temp
	var before=t.slots.duplicate()
	var which=name_of(id,t)
	if t.has("proof25"):
		if which>=0:choose(t,which)
		elif id=="submit":submit(g.flow.active(),t)
		elif id in ["clear","stepback"]:
			if id=="clear":t.proof25.clear()
			elif not t.proof25.is_empty():t.proof25.pop_back()
			t.memo=""
			last_read=-1
			g.checkpoint()
		return
	if which>=0:
		last_read=which
		if which in before:before.erase(which)
		else:before.append(which)
		edit(t,before)
	elif id=="stepback":
		if not t.get("well_undo",[]).is_empty():before=t.well_undo.pop_back()
		elif not before.is_empty():before.pop_back()
		edit(t,before,true)
	elif id=="clear":edit(t,[])
	elif id=="submit":submit(g.flow.active(),t)
	elif id=="order_demo":
		example_at=g.cases.age if g.cases.age-example_at>5.2 else -9.
		last_read=-1

func down(id,pos):
	start_at=pos
	pressed=id
	dragging=false
	if name_of(id,g.s.temp)>=0:example_at=-9.

func move(pos):
	if name_of(pressed,g.s.temp)>=0 and pos.distance_to(start_at)>7.:dragging=true

func mark(k,n):
	return Vector2(TRACK,195.+(k+.5)*526./n)

func space(k,n):
	return Rect2(911.,mark(k,n).y-263./n,605.,526./n)

func socket(k,n):
	var a=TAU*float(k)/n-PI*.5
	return CORE+Vector2(cos(a)*331.,sin(a)*246.)

func zone(k,n):
	return Rect2(socket(k,n)-Vector2(105,38),Vector2(210,76))

func target(pos,t):
	for k in t.order.size():
		if space(k,t.order.size()).has_point(pos):
			return mini(k,t.slots.size())
	return -1

func drop(id,dest,pos):
	var t=g.s.temp
	var which=name_of(id,t)
	move(pos)
	var old=pressed
	pressed=""
	if id!=old:
		dragging=false
		return
	if not dragging:
		if id==dest:click(id)
		return
	dragging=false
	if t.has("proof25"):
		var next=name_of(dest,t)
		if next>=0 and next!=which and which>=0:
			t.proof25=[which,next]
			t.memo=""
			g.sound.fx("link")
			g.checkpoint()
		return
	var place=target(pos,t)
	if place<0 or which<0:return
	var after=t.slots.duplicate()
	after.erase(which)
	after.insert(mini(place,after.size()),which)
	last_read=which
	edit(t,after)

func review(row,label,copy,c,large):
	# 270px clear area between the dial tabs, including the five-item layout.
	var size=22 if large else 20
	var body=text_lines(copy,263,size,"ui")
	var y=CORE.y-22.-(body.size()-1)*15.
	center(label,318,y-45,300,19,c,"bold")
	ln(391,y-23,545,y-23,fade(c,.52),1.5)
	for i in body.size():center(body[i],331,y+12+i*30.,274,size,PAPER)
	if row>=0:
		center("已排在第 %d 位"%(row+1),337,y+body.size()*30.+29.,262,16,MINT)
	elif row==-1:
		center("移动到右侧或直接点选",321,y+body.size()*30.+29.,294,16,DIM)

func label_mark(cen,label,number,active,accent):
	var x=cen.x
	var y=cen.y
	var color=accent if active else GAP
	var paper=INK if active else PAPER
	var a=101.
	var v=[Vector2(x-a,y),Vector2(x-a+18,y-31),Vector2(x+a-18,y-31),Vector2(x+a,y),Vector2(x+a-18,y+31),Vector2(x-a+18,y+31)]
	poly(v,accent if active else Color("101e3e"))
	g.draw_polyline(PackedVector2Array(v+[v[0]]),accent if number>=0 or active else color,1.8,true)
	var h=21 if int(g.cfg.size)==2 else 20
	if measure(label,h,"bold")<162:
		center(label,x-92,y+7,184,h,paper,"bold")
	else:
		# Break Chinese names at a balanced boundary, keep Arabic groups intact.
		var p=ceili(label.length()*.5)
		while p<label.length()-1 and label[p-1].is_valid_int() and label[p].is_valid_int():p+=1
		fit(label.left(p),x-88,y-2,176,h,paper,"bold",0)
		fit(label.substr(p),x-88,y+21,176,h,paper,"bold",0)
	if number>=0:
		disc(x-89,y-20,16,DEEP)
		circle(x-89,y-20,16,accent,1.8)
		center(str(number+1),x-105,y-14,32,16,accent,"mono")

func rail(t,data,focus,wrong,over_rail):
	var n=t.order.size()
	var filled=t.slots.size()
	var selecting=t.has("proof25")
	var marks=t.get("proof25",[])
	txt("标出两项" if selecting else ("交接次序" if data.plan else "事件先后"),993,182,22,SUN,"bold")
	right("%02d  /  02"%marks.size() if selecting else "%02d  /  %02d"%[filled,n],1291,181,208,19,MINT,"mono")
	if marks.size()==2:
		var p=mark(t.slots.find(marks[0]),n)
		var q=mark(t.slots.find(marks[1]),n)
		g.draw_polyline(PackedVector2Array([p,p+Vector2(-45,0),q+Vector2(-45,0),q]),SUN,3.,true)
	var target_rank=over_rail
	if dragging and target_rank>=0 and name_of(pressed,t) in t.slots:
		target_rank=mini(target_rank,filled-1)
	for k in n:
		var p=mark(k,n)
		var area=space(k,n)
		var on=k<filled
		var chosen=on and t.slots[k] in marks
		var selected=on and t.slots[k]==focus or chosen
		var tone=RED if k in wrong else (SUN if selected or k==target_rank else (MINT if on else DIM))
		if on:hit("remove:"+str(k),area.position.x,area.position.y,area.size.x,area.size.y)
		var y=p.y
		var x=p.x
		if selected or target_rank==k or k in wrong:
			gradient(x,y-35,561,70,fade(tone,.21),fade(tone,.0),true)
		disc(x,y,23,DEEP)
		circle(x,y,21,tone,2.)
		center("%02d"%(k+1),x-24,y+6,48,17,tone,"mono")
		if on:
			var item=data.items[t.slots[k]]
			fit(item[2],996,y+1,419,24,PAPER,"bold")
			txt(item[0],998,y+26,16,tone)
			if selecting:dia(1475,y,11.,tone,chosen)
			else:
				for m in 3:ln(1465,y-6+m*6,1486,y-6+m*6,tone,1.8)
		elif k==filled:
			txt("从这里开始" if k==0 else "放下一项",997,y+7,20,DIM)
		if k==target_rank:
			ln(x+29,y+33,1497,y+33,SUN,2.6)
			dia(1498,y+33,5,SUN)
		elif k!=n-1:
			ln(994,area.end.y,1502,area.end.y,fade(GAP,.65),1.2)

func active_id(t):
	if dragging:return name_of(pressed,t)
	var id=g.focus_id if g.keyboard else g.hover
	return name_of(id,t)

func draw(b,t):
	var info=b.well25
	var selecting=t.has("proof25")
	var n=t.order.size()
	var i=active_id(t)
	var example=g.cases.age-example_at
	var explain=example<5.2
	var wrong=conflict(info,t.slots) if t.memo!="" and not t.get("valid",false) else []
	var pos=target(g.mouse,t) if dragging and not selecting else -1
	if selecting and g.s.chapter=="073" and b.get("dock25",-1)==5:
		photon(t,info,i)
		return
	if selecting and b.get("shore25",-1)==8 and g.s.chapter=="056":
		check_dispatch(t,info,i)
		return
	photo("timewell25",Rect2(0,0,W,H))
	var clock=g.cases.age if g.cfg.motion else 0.
	if g.cfg.motion:
		g.draw_arc(CORE,236.,clock*.34,clock*.34+.46,17,fade(MINT,.46),1.8,true)
		g.draw_arc(CORE,236.,clock*.34+PI,clock*.34+PI+.46,17,fade(MINT,.46),1.8,true)
	for k in n:
		var index=t.order[k]
		var area=zone(k,n)
		hit("pivot:"+str(index),area.position.x,area.position.y,area.size.x,area.size.y)
		var num=t.slots.find(index)
		var chosen=selecting and index in t.proof25
		var c=SUN if chosen else (RED if num in wrong else (MINT if num>=0 else SUN))
		label_mark(socket(k,n),info.items[index][2],num,chosen or i==index and not explain,c)
	var view=i if i>=0 or selecting else last_read
	if explain:
		var phase=mini(2,int(example/1.72))
		if not g.cfg.motion:phase=-1
		var copy="移到事件上读出处。点选即可排入右侧。再点一次取回。"
		if phase==0:copy="把光标移到事件上。先读出处，找出谁先谁后。"
		if phase==1:copy="按住一项拖到右侧，松手放好。点一下也能排到末尾。"
		if phase==2:copy="按住右边一行上下拖动。点一下就能取回。"
		review(-2,"操作示范   /   不计入作答",copy,SUN,false)
	elif view>=0 and view<n:
		var item=info.items[view]
		review(t.slots.find(view),"依据  ·  "+item[0],item[1],MINT,g.cfg.size==2)
	elif selecting:
		var details="从时间线上挑两份记录，看看它们合在一起能说明什么。"
		if t.proof25.size()==1:details="已标出「"+info.items[t.proof25[0]][2]+"」。再找一份能和它对照的记录。"
		elif t.proof25.size()==2:
			details=info.items[t.proof25[0]][2]+"\n×\n"+info.items[t.proof25[1]][2]
		review(-2,"核对说法",details,SUN,false)
	else:
		review(-1,"无先后限制的项可交换" if info.parallel else ("交接前提" if info.plan else "调查问题"),info.question,SUN,true)
	rail(t,info,i,wrong,pos)
	if dragging and selecting:
		ln(start_at.x,start_at.y,g.mouse.x,g.mouse.y,SUN,3.)
		dia(g.mouse.x,g.mouse.y,8.,LIT)
	elif dragging and i>=0:
		var p=g.mouse.clamp(Vector2(109,113),Vector2(1482,760))
		label_mark(p,info.items[i][2],-1,true,SUN)
	elif explain:
		# A separate, unnumbered example follows the pointer. Keep the
		# example out of the real history, so a replay cannot give a solution.
		var a=socket(1,n)+Vector2(65.,21.)
		var d=mark(1,n)+Vector2(226.,0.)
		var p=a.lerp(d,smoothstep(1.72,3.12,example))
		if example>3.44:p=d.lerp(mark(0,n)+Vector2(226.,0.),smoothstep(3.44,4.92,example))
		if not g.cfg.motion:p=a
		if example>=1.72 and g.cfg.motion:
			ln(a.x,a.y,p.x,p.y,fade(SUN,.74),2.)
			label_mark(p-Vector2(54.,5.),"示范记录",-1,true,SUN)
		disc(p.x,p.y,17.,fade(DEEP,.83))
		circle(p.x,p.y,16,SUN,2.4)
		dia(p.x,p.y,6,SUN)
	if selecting:
		var feedback=t.memo if t.memo!="" else "点选两项或从一项拖到另一项，再提交。再点可取消。"
		para(feedback,72,812,900,20,30,RED if t.memo!="" else LIT,"ui",3)
		pill("stepback","撤销",983,791,124,63,false,not t.proof25.is_empty())
		pill("clear","清空",1117,791,122,63,false,not t.proof25.is_empty())
		pill("submit","提交依据",1252,791,258,63,true,t.proof25.size()==2,22)
		return
	var message="移到事件上看依据，点选或拖到右侧。再点可取回。"
	if not t.slots.is_empty():message="按住右边一行上下拖动，也可以取回再排。"
	if info.parallel:message="点选或拖到右侧。时间重叠或无先后要求的两项可以互换。"
	if t.memo!="":message=t.memo
	if dragging:message="松手放到金线标出的位置。" if pos>=0 else "拖到右边的编号上。在轨道外松手会取消。"
	para(message,72,818,731,20,32,RED if not wrong.is_empty() and not dragging else PALE,"ui",2)
	pill("order_demo","结束示范" if explain else "操作示范",824,791,149,63,false,true,19)
	pill("stepback","撤销",983,791,124,63,false,not t.get("well_undo",[]).is_empty() or not t.slots.is_empty())
	pill("clear","清空",1117,791,122,63,false,not t.slots.is_empty())
	pill("submit","核对交接" if info.plan else "核对顺序",1252,791,258,63,true,t.slots.size()==n,22)

# In this proof the documents stay where the investigator found them.
# Keep the time rail as the keyboard equivalent. Both address the exact
# same slots and therefore share the save, undo and contradiction checks.

# Both stations use the same coordinate time. Paths run left to right
# and have a common slope magnitude. Hollow nodes are predictions.
const TRACE_POINTS=[Vector2(164,292),Vector2(294,512),Vector2(424,512),Vector2(554,292),Vector2(814,512)]
const TRACE_LABELS=["画面发出","停用令发出","收到画面","命令最早到达","最早收到回执"]
const TRACE_CLOCKS=["15:54","16:00","16:06","16:12","16:24"]
func photon(t,info,i):
	var hue=Color("81dbed")
	var soft=Color("283f61")
	rect(0,0,W,H,Color("081627"))
	gradient(48,134,847,629,Color("152d49"),Color("0c1e33"))
	txt("东口引导屏    /    收发记录",74,184,25,LIT,"heading")
	right("同一站时      光时  12 分钟",418,183,431,19,PALE)
	ln(73,205,876,205,soft)
	for k in 2:
		var y=292.+220.*k
		ln(105,y,864,y,soft,2.3)
		txt(["外环","本站"][k],64,y+6,19,PALE,"bold")
	for q in 6:
		var x=164.+130.*q
		for m in 11:ln(x,299.+19.*m,x,306.+19.*m,soft)
	# After 16:09 no local receipt can be asserted.
	ln(489,244,489,575,fade(PAPER,.46),1.3)
	txt("此刻　16:09",366,333,16,PALE)
	for pair in [[0,2],[1,3],[3,4]]:
		var a=TRACE_POINTS[pair[0]]
		var b=TRACE_POINTS[pair[1]]
		var ink=hue if pair[0]==0 else SUN
		var future=pair[0]>0
		for q in 24:
			if future and (pair[0]==3 or q>=18) and q%2:continue
			g.draw_line(a.lerp(b,q/24.),a.lerp(b,(q+1)/24.),fade(ink,.54 if future else .92),2.4,true)
		var r=.59 if not future else .34
		var arrow=a.lerp(b,r)
		var uv=(b-a).normalized()
		poly([arrow+uv*10.,arrow-uv*7.+uv.orthogonal()*6.,arrow-uv*7.-uv.orthogonal()*6.],ink)
		if g.cfg.motion and pair[0]<3:
			var cycle=fposmod(g.cases.age*.36,1.)
			var p=a.lerp(b,cycle*(.75 if future else 1.))
			disc(p.x,p.y,4.,ink)
			circle(p.x,p.y,8.,fade(ink,.36),1.5)
	for k in 5:
		var p=TRACE_POINTS[k]
		var top=p.y<400
		var ink=hue if k in [0,2] else SUN
		var sel=k in t.proof25
		var box=Rect2(p.x-60,p.y-78. if top else p.y-16.,120,93)
		var hot=hit("pivot:"+str(k),box.position.x,box.position.y,box.size.x,box.size.y)
		var c=LIT if hot or i==k else ink
		if sel:rect(box.position.x+2,box.position.y,116,91,fade(ink,.14))
		if sel or hot:corner(box.position.x+1,box.position.y,118.,91.,c,8.,2.)
		disc(p.x,p.y,12,DEEP)
		circle(p.x,p.y,10,c,2.)
		if sel:dia(p.x,p.y,6.,LIT)
		elif k<3:disc(p.x,p.y,4.,c)
		center(TRACE_CLOCKS[k],p.x-61,p.y+(-25. if top else 38.),122,24,c,"mono")
		fit(TRACE_LABELS[k],p.x-61,p.y+(-54. if top else 63.),122,19,PAPER,"bold",0)
	ln(70,610,866,610,soft)
	var viewing=i if i>=0 else (t.proof25.back() if t.proof25 else -1)
	if viewing>=0:
		txt(info.items[viewing][0],78,649,21,SUN,"bold")
		para(info.items[viewing][1],78,690,780,22,34,PAPER,"ui",2)
	else:
		txt("两条线交叉时，信号各自继续向前。",78,659,24,PAPER,"bold")
		txt("实心点是已有记录。虚线是推算，不能当作已收到的回执。",78,704,21,PALE)
	rail(t,info,i,[],-1)
	if dragging:
		ln(start_at.x,start_at.y,g.mouse.x,g.mouse.y,SUN,3.)
		dia(g.mouse.x,g.mouse.y,8.,LIT)
	para(t.memo if t.memo!="" else "在图中连起同一条消息的起点与终点。也可以点两处时刻，再提交。",72,818,888,21,30,RED if t.memo!="" else LIT,"ui",2)
	pill("stepback","撤销",983,791,124,63,false,not t.proof25.is_empty())
	pill("clear","清空",1117,791,122,63,false,not t.proof25.is_empty())
	pill("submit","提交依据",1252,791,258,63,true,t.proof25.size()==2,22)

func check_dispatch(t,info,i):
	rect(0,0,W,H,Color("07152a"))
	gradient(0,87,899,465,fade(Color("395b81"),.67),fade(DEEP,0.))
	txt("北岸   /   查验出库记录",75,179,23,LIT,"heading")
	var plate=Rect2(62,206,805,366)
	image_part("loadbank25",Rect2(0,0,1860,846),plate)
	# An index of the records, in spatial order on the actual platform.
	var entries=[
		[0,Rect2(144,263,189,84),"备件日报",Vector2(172,239)],
		[2,Rect2(131,359,203,93),"出门复称",Vector2(222,492)],
		[1,Rect2(357,382,226,68),"司机签收",Vector2(470,492)],
		[3,Rect2(625,356,76,84),"巡检",Vector2(644,300)],
		[4,Rect2(701,356,77,84),"保全",Vector2(774,300)]]
	for link in entries:
		var ix=link[0]
		var r=link[1]
		var p=link[3]
		var selected=ix in t.proof25
		var id="pivot:"+str(ix)
		var over_object=hit(id,r.position.x,r.position.y,r.size.x,r.size.y)
		var tint=SUN if selected else (PAPER if over_object or i==ix else LIT)
		g.draw_line(p,r.get_center(),fade(DEEP,.87),5.,true)
		g.draw_line(p,r.get_center(),tint,1.7,true)
		corner(r.position.x,r.position.y,r.size.x,r.size.y,tint,12.,2.4)
		var w=112. if ix>=3 else 145.
		var label_area=Rect2(p.x-w*.5,p.y-21,w,42)
		# Independent targets without increasing keyboard tab stops.
		if not g.keyboard:hit(id,label_area.position.x,label_area.position.y,w,42)
		rect(p.x-w*.5,p.y-21,w,42,tint if selected else fade(DEEP,.94))
		center(link[2],p.x-w*.5,p.y+7,w,20,INK if selected else tint,"bold")
		if selected:
			disc(r.end.x-5,r.position.y,13.,DEEP)
			circle(r.end.x-5,r.position.y,13.,SUN,1.6)
			center(str(1+t.proof25.find(ix)),r.end.x-21,r.position.y+6,32,16,SUN,"mono")
	ln(64,572,865,572,LIT,1.3)
	var preview=i if i>=0 else last_read
	if preview<0 and not t.proof25.is_empty():preview=t.proof25.back()
	if preview>=0:
		txt(info.items[preview][0],78,619,22,SUN,"bold")
		para(info.items[preview][1],78,656,768,22,32,PAPER,"ui",2)
	else:
		txt("出库单上写了备件，车上究竟装了多重的货？",78,627,24,PAPER,"bold")
		txt("点现场的标记看原件。两处都选好后提交。",78,673,22,PALE)
	if 1 in t.proof25 or 2 in t.proof25:
		ln(78,712,850,712,GAP)
		txt("包装     4.4 + 2 × 0.2 kg" if 1 in t.proof25 else "包装     待核",78,751,22,SUN,"bold")
		txt("净载     4.8 kg" if 2 in t.proof25 else "净载     待核",472,751,22,MINT,"bold")
	rail(t,info,i,[],-1)
	if dragging:
		ln(start_at.x,start_at.y,g.mouse.x,g.mouse.y,SUN,3.)
		dia(g.mouse.x,g.mouse.y,8.,LIT)
	para(t.memo if t.memo!="" else "连起两份原件，或点右边的记录。再点一次取消。",72,819,889,21,30,RED if t.memo!="" else LIT,"ui",2)
	pill("stepback","撤销",983,791,124,63,false,not t.proof25.is_empty())
	pill("clear","清空",1117,791,122,63,false,not t.proof25.is_empty())
	pill("submit","提交依据",1252,791,258,63,true,t.proof25.size()==2,22)
