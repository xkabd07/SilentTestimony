extends "res://ui/ink.gd"
# The map is a local reconstruction. It can prove a reachable time,
# never who actually took the cargo. No game time elapses while planning.
const Marker=preload("res://world/stops25.gd")
const BLUE=Color("98baff")
const HAZE=Color("0b2032")
const ROSE=Color("f5ae84")
var sights
var at=[]
var curves={}
var draft=[]
var anchor=-1
var origin=Vector2.ZERO
var tracing=false
var lesson=false
var age=0.
var demo_page=-1
var marks=[]

func _init(game):
	super(game)
	sights=Marker.new(g)

func reset(b):
	anchor=-1
	draft=[]
	tracing=false
	lesson=false
	age=0.
	demo_page=-1
	marks=[]
	at=[]
	curves={}
	for p in b.dispatch25.pins:at.append(Vector2(p[0],p[1]))
	for e in b.edges:
		var i=int(e[0])
		var j=int(e[1])
		var arc=0.
		# Keep the two direct freight shortcuts separate from the warm pier.
		if b.dispatch25.volume==6 and j==6 and i in [3,4]:arc=-83. if i==3 else 83.
		var path=PackedVector2Array()
		for k in 49:
			var u=k/48.
			path.append(at[i].lerp(at[j],u)+Vector2(0,arc*sin(PI*u)))
		curves[100*i+j]=path

func update(dt):
	age+=dt

func edge(b,i,j):
	for e in b.edges:
		if int(e[0])==i and int(e[1])==j:return int(e[2])
	return -1

func segments(b,route):
	var a=[]
	for i in range(1,route.size()):a.append(edge(b,route[i-1],route[i]))
	return a

func sum_time(legs):
	var n=0
	for m in legs:n+=int(m)
	return n

func cost(b,route):
	return sum_time(segments(b,route))

func check_path(b,route):
	if not route is Array or route.size()<1 or route.size()>b.nodes.size() or route[0]!=0:return false
	for i in route.size():
		if not route[i] is int or route[i]<0 or route[i]>=b.nodes.size():return false
		if i>0 and edge(b,route[i-1],route[i])<=0:return false
	return true

func valid(s,b):
	if s.get("mode","")!="path":return true
	if b.get("type","")!="path" or not b.has("dispatch25"):return false
	var d=b.dispatch25
	var t=s.get("temp",null)
	if not t is Dictionary or not s.get("ev") is Dictionary:return false
	if not check_path(b,t.get("route")) or not t.get("memo") is String or not t.get("tries") is int or t.tries<0:return false
	if not t.get("cost") is int or not t.get("passed") is Array or t.passed!=segments(b,t.route) or t.cost!=sum_time(t.passed):return false
	for n in t.passed:
		if not n is int:return false
	# Before 0.25 there were no comparison or citation fields.
	var ref=t.get("keep25",[])
	if not ref is Array or (ref!=[] and not check_path(b,ref)):return false
	var cards=t.get("cite25",[])
	if not cards is Array or cards.size()>d.need.size():return false
	if not t.get("read25",0) is int or t.get("read25",0) not in range(d.docs.size()):return false
	for id in d.docs:
		var row=s.ev.get(id)
		if not row is Dictionary or not row.get("name") is String or not row.get("note") is String:return false
	for id in cards:
		if id not in d.docs or cards.count(id)!=1:return false
	return true

func stair(b,path):
	for v in b.dispatch25.avoid:
		if int(v) in path:return true
	return false

func names(b,path):
	var a=PackedStringArray()
	for i in path:a.append(b.nodes[i])
	return " → ".join(a)

func proof_ok(d,cards):
	if cards.size()!=d.need.size():return false
	for key in d.need:
		if key not in cards:return false
	return true

func hint(b,t,deep):
	var d=b.dispatch25
	if t.route.back()==b.nodes.size()-1 and t.cost<=b.limit and not stair(b,t.route):
		if not deep:return d.tip
		var records=PackedStringArray()
		for id in d.need:records.append("「"+g.s.ev[id].name+"」")
		return "查看"+"和".join(records)+"。点开原件，选「引用这份」，再核对时间。"
	if not deep:return b.hint
	var answers=g.transit.solve(b,0,int(b.limit),[0])
	if answers.size()==0:return b.hint
	return names(b,answers[0])+"。走完再看右侧的问题，引用能回答它的原件。"

func feedback(msg):
	g.s.temp.memo=msg
	g.sound.fx("fault",.67)

func apply_route(b,t,path):
	if path==t.route:return
	var back=path.size()<t.route.size()
	t.route=path.duplicate()
	t.passed=segments(b,path)
	t.cost=sum_time(t.passed)
	t.memo=""
	g.sound.fx("return" if back else "link")
	g.checkpoint()

func toward(b,path,k):
	if k in path:return path.slice(0,path.find(k)+1)
	if k not in range(b.nodes.size()) or edge(b,path.back(),k)<0:return []
	return path+[k]

func choose(b,t,k):
	if k not in range(at.size()):return
	var next=toward(b,t.route,k)
	if next.is_empty():
		feedback("从%s到%s没有直通的路。点走过的地标可以退回去。"%[b.nodes[t.route.back()],b.nodes[k]])
		return
	if stair(b,[k]):
		feedback("内梯只供行人。推车上不去，看看夜班的通车记录。")
		return
	apply_route(b,t,next)

func start_drag(id,p):
	draft=[]
	tracing=false
	anchor=-1
	if lesson or not id.begins_with("loc:"):return
	anchor=int(id.get_slice(":",1))
	origin=p
	if anchor in g.s.temp.route:
		draft=toward(g.flow.active(),g.s.temp.route,anchor)

func follow(id):
	if draft.is_empty() or not id.begins_with("loc:"):return
	var i=int(id.get_slice(":",1))
	if i==draft.back():return
	var b=g.flow.active()
	var next=toward(b,draft,i)
	if next!=[] and not stair(b,[i]):
		draft=next
		g.sound.fx("tick",.61)

func move(p):
	if anchor<0 or lesson:return
	if origin.distance_to(p)>7.:tracing=true
	if tracing:follow(g.at(p))

func drop(id,dest,p):
	if id.begins_with("loc:") and tracing and not lesson:
		if dest.begins_with("loc:"):
			var k=int(dest.get_slice(":",1))
			var b=g.flow.active()
			follow(dest)
			if draft.is_empty():feedback("从已经到过的地标起笔。也可以直接点下一站。")
			elif stair(b,[k]):feedback("推车不能走内梯。试着从北窗改道。")
			elif draft.back()!=k:feedback("中间还隔着一站。这一笔没记下，沿着箭头再试一次。")
			else:apply_route(b,g.s.temp,draft)
	elif id==dest:click(id)
	draft=[]
	tracing=false
	anchor=-1

func back():
	if tracing:
		draft=[]
		anchor=-1
		g.down=""
		tracing=false
		return true
	if lesson:
		lesson=false
		return true
	return false

func click(id):
	var b=g.flow.active()
	var t=g.s.temp
	var d=b.dispatch25
	var i=int(id.get_slice(":",1))
	if id=="trip_lesson":
		lesson=not lesson
		age=0.
		demo_page=-1
		g.sound.fx("tick")
		return
	if lesson:
		if id.begins_with("trip_step:"):
			demo_page=i
			age=0.
		return
	var ref=t.get("keep25",[])
	match id.get_slice(":",0):
		"loc":choose(b,t,i)
		"pathundo":
			if t.route.size()>1:apply_route(b,t,t.route.slice(0,-1))
		"resetgraph":
			apply_route(b,t,[0])
			t.memo=""
		"trip_keep":
			if t.route.size()==1:return
			t.keep25=t.route.duplicate()
			apply_route(b,t,[0])
		"trip_swap":
			if ref.is_empty():return
			t.keep25=t.route.duplicate() if t.route.size()>1 else []
			apply_route(b,t,ref)
		"trip_view":
			if i not in range(d.docs.size()):return
			t.read25=i
			t.memo=""
			g.sound.fx("paper")
		"trip_cite":
			var cards=t.get("cite25",[]).duplicate()
			var key=d.docs[t.get("read25",0)]
			if key in cards:cards.erase(key)
			else:
				if cards.size()==d.need.size():cards.pop_front()
				cards.append(key)
			t.cite25=cards
			t.memo=""
			g.sound.fx("stamp")
		"submit":
			if stair(b,t.route):feedback("内梯不能推车。请回北窗重新选路。")
			elif t.route.back()!=b.nodes.size()-1:feedback("还没到"+b.end+"。跟着箭头补上后面的路。")
			elif t.cost>b.limit:
				var fine="留给交接的两分钟不能省。" if d.reserve>0 else ""
				g.cases.miss("晚了 %d 分钟。%s把这条路留下来，再试一条，看看哪里能省时间。"%[int(t.cost-b.limit),fine])
			elif t.get("cite25",[]).size()!=d.need.size():feedback("时间合得上。看右边的问题，选中原件，再点「引用这份」。")
			elif not proof_ok(d,t.cite25):g.cases.miss(d.tip)
			else:
				var used=PackedStringArray()
				for doc in t.cite25:used.append(g.s.ev[doc].name)
				g.s.log.append(["路线复核",names(b,t.route)+"　%d 分钟　"%t.cost+"、".join(used),g.s.loc])
				g.cases.say_after(b.done)
				return
		_:return
	g.checkpoint()

func time_label(d,n):
	if d.epoch<0:return "%d 分"%n
	var m=int(d.epoch+n)
	return "%02d:%02d"%[floori(m/60.),m%60]

func blurb(b,route,mins):
	var d=b.dispatch25
	var left=int(b.limit)-mins
	if stair(b,route):return "内梯不通车，回到北窗改道"
	if left<0:
		return "交接还差 %d 分钟"%(-left) if d.reserve>0 else "超出 %d 分钟"%(-left)
	if route.back()!=b.nodes.size()-1:
		if d.reserve>0:return "路上还可用 %d 分钟，另留 2 分钟交接"%left
		if d.epoch>=0:return "还可走 %d 分钟，最迟 %s 到"%[left,time_label(d,int(b.limit))]
		return "还可走 %d 分钟"%left
	if d.reserve>0:return "路上用时 %d 分钟，余下 %d 分钟当面交接"%[mins,left+int(d.reserve)]
	if d.volume==7:return "时间吻合，谁搬的、箱里装的什么，还要另查。"
	if d.volume==8:return "能赶上关门，仍需当班人试走、签到"
	return "能按时到达。请核对右侧原件。"

func used(route,a,c):
	var i=route.find(a)
	return i>=0 and i<route.size()-1 and route[i+1]==c

func map_bed(d):
	# The three planes echo the room below, access routes, and glass overlay.
	gradient(38,183,1048,462,fade(HAZE,.41),fade(HAZE,.65))
	var ink=fade(BLUE,.084)
	for k in range(26):
		var x=43.+k*43
		var r=minf(1040.-k*43.,437.)
		if r>0:
			ln(x,211,x+r,211+r*.405,ink)
			ln(x,630,x+r,630-r*.405,ink)
	for k in range(23):
		var y=210+k*18
		var length=minf((int(y)-209.)/.405,(630.-y)/.405)
		ln(43,y,43+length,y+length*.405,ink)
		ln(43,y,43+length,y-length*.405,ink)
	corner(41,206,1039,437,fade(BLUE,.47),16,1.6)
	for i in 26:
		var x=78+i*38
		ln(x,205,x,205+(10 if i%5==0 else 4),fade(PALE,.27))
		ln(x,644,x,644-(10 if i%5==0 else 0),fade(PALE,.27))

func draw_lines(b,d,route,ref,focus,clock):
	var labels=[]
	var linked=[]
	var last=int(route.back())
	var world_time=0.
	if clock>0 and g.cfg.motion:world_time=fposmod(age*.40,1.)*clock
	for pass_ in 2:
		for e in b.edges:
			var a=int(e[0])
			var c=int(e[1])
			var n=int(e[2])
			var lit=used(route,a,c)
			var next=a==last
			var closed=stair(b,[a,c])
			if next:linked.append(c)
			var kept=used(ref,a,c)
			var important=next or lit
			if (pass_==1)!=important:continue
			var col=DIM
			if kept:col=BLUE
			if next:col=SUN
			if lit:col=MINT
			if next and c==focus:col=PAPER
			if closed:col=RED
			var path=curves[100*a+c]
			g.draw_polyline(path,Color("06131f"),16.,true)
			g.draw_polyline(path,fade(col,.72 if important else .37),12.,true)
			g.draw_polyline(path,HAZE,9.,true)
			if kept:
				var line=path.duplicate()
				for k in line.size():line[k]+=Vector2(0,9)
				for k in range(0,47,3):g.draw_line(line[k],line[k+2],BLUE,2.3,true)
			if not closed:g.draw_polyline(path,fade(col,1. if lit else .72),3.2 if lit else 1.6,true)
			if lit and g.cfg.motion:
				var since=cost(b,route.slice(0,route.find(a)+1))
				var phase=(world_time-since)/n
				if phase>=0 and phase<1:
					var f=phase*48.
					var pt=path[int(f)].lerp(path[int(f)+1],f-int(f))
					disc(pt.x,pt.y,11,fade(MINT,.32))
					disc(pt.x,pt.y,5,PAPER)
			# The two diagonal links cross without a stop. Put their
			# timing stamps before the crossing, arrows just after.
			var cross=(a==2 and c==3 or a==1 and c==4) and int(d.volume) in [4,5,6]
			var mid=path[13 if cross else 24]
			var tip=path[31] if path[0].distance_to(path[-1])>208 else path[32]
			var u=(path[33]-path[30]).normalized()
			poly([tip+u*9,tip-u*7+u.orthogonal()*7,tip-u*7-u.orthogonal()*7],col)
			labels.append([mid,col,str(n),lit,closed])
	marks=labels
	for stamp in labels:
		var p=stamp[0]
		var c=stamp[1]
		disc(p.x,p.y,20,DEEP)
		circle(p.x,p.y,18,c,1.65)
		if stamp[3]:disc(p.x,p.y,15,c)
		center(stamp[2] if not stamp[4] else "×",p.x-18,p.y+7,36,20,DEEP if stamp[3] else c,"mono")
	return linked

func site(b,d,k,route,linked,focus):
	var pos=at[k]
	var past=k in route
	var blocked=stair(b,[k])
	var current=k==route.back()
	var c=MINT if past else SUN if k in linked else Color("88afd8")
	if blocked:c=RED
	var hot=hit("loc:"+str(k),pos.x-61,pos.y-57,122,116)
	if hot:c=LIT if not blocked else RED
	var lift=0. if not hot or not g.cfg.motion else 4.
	var v=pos-Vector2(0,lift)
	if current or hot:
		var halo=PackedVector2Array()
		for a in range(49):halo.append(pos+Vector2(cos(TAU*a/48.)*59,sin(TAU*a/48.)*26))
		g.draw_polyline(halo,fade(c,.65),2.1,true)
	sights.draw_site(d.symbols[k],v,c,current)
	var y=pos.y+30
	var label=b.nodes[k]
	if d.volume==6 and k==1:label="手梯货台"
	if blocked:label+=" · 步行"
	var w=measure(label,19,"bold")+20.
	var col=fade(Color("061524"),.94)
	rect(pos.x-w*.5,y,w,30,c if current else col)
	if k in linked or hot:ln(pos.x-w*.5,y+30,pos.x+w*.5,y+30,c,2.1)
	center(label,pos.x-w*.5,y+22,w,19,DEEP if current else c if k in linked or hot or blocked else PAPER,"bold")

func itinerary(b,d,route,ref):
	var legs=segments(b,route)
	var spent=sum_time(legs)
	var panel=Color("0a1927")
	rect(40,657,1042,101,fade(panel,.89))
	var now=RED if spent>b.limit or stair(b,route) else MINT
	var cap=int(b.limit)+int(d.reserve)
	var scale=maxi(cap,maxi(spent+d.reserve,cost(b,ref)+d.reserve))
	var unit=575./scale
	var x=230.
	fit("推演  "+time_label(d,spent),59,695,165,20,now,"bold")
	ln(x,680,x+575.,680,LINE,3.)
	var here=x
	for i in legs.size():
		var c=now if i%2==0 else now.lerp(HAZE,.27)
		var width=legs[i]*unit
		rect(here,670,width-2,22,c)
		center(str(legs[i]),here,687,width-1,17,DEEP,"bold")
		here+=width
	if d.reserve>0:
		rect(here,670,unit*2,22,SUN)
		center("＋2",here,687,unit*2,16,INK,"bold")
	var limit=x+unit*cap
	ln(limit,661,limit,669,PAPER,2.1)
	ln(limit,693,limit,702,PAPER,2.1)
	poly([Vector2(limit-6,661),Vector2(limit+6,661),Vector2(limit,668)],PAPER)
	fit(("限时 " if d.epoch<0 else "最晚 ")+time_label(d,cap),825,692,205,19,PAPER,"bold")
	if ref!=[]:
		var before=cost(b,ref)
		fit("对照  "+time_label(d,before),59,737,165,19,BLUE,"bold")
		ln(x,709,x+unit*before,709,BLUE,4)
		if d.reserve>0:ln(x+unit*before,709,x+unit*(before+2),709,SUN,4)
		var diff=before-spent
		var info=""
		if ref.back()==route.back():info="　当前路线快 %d 分钟"%diff if diff>0 else "　当前路线慢 %d 分钟"%(-diff) if diff<0 else "　用时相同"
		fit(names(b,ref)+info,x,741,810,19,BLUE)
	else:
		fit(names(b,route),59,737,978,20,PALE)

func papers(b,d,t):
	var no=int(t.get("read25",0))
	var docs=t.get("cite25",[])
	var key=d.docs[no]
	var row=g.s.ev[key]
	var x=1129
	gradient(1107,114,441,644,Color("192e41"),Color("091622"))
	ln(1107,114,1107,758,fade(BLUE,.51),2.)
	txt("现场原件",x,150,19,SUN,"bold")
	right("已引 %d / %d"%[docs.size(),d.need.size()],1261,150,254,18,LIT)
	para(d.query,x,195,395,22,32,PAPER,"bold",2)
	for i in range(3):
		var y=246+i*59
		var id=d.docs[i]
		var c=MINT if id in docs else DIM
		var hot=hit("trip_view:"+str(i),x-5,y,403,54)
		if hot or i==no:
			rect(x-5,y,403,54,fade(c,.14))
			rect(x-5,y,3,54,c)
		else:ln(x-5,y+51,x+394,y+51,fade(c,.24))
		txt("%02d"%(i+1),x+11,y+33,16,c,"mono")
		fit(g.s.ev[id].name,x+57,y+35,290,20,PAPER if no==i or hot else PALE,"bold")
		if id in docs:dia(x+374,y+26,8,MINT)
		else:dia(x+374,y+26,6,LINE,false)
	fit(row.source,x,456,391,17,SUN,"bold")
	para(row.note,x,501,392,20 if g.cfg.size<2 else 22,29,PALE,"ui",6)
	pill("trip_cite","撤下这份" if key in docs else ("换用这份" if docs.size()==d.need.size() else "引用这份"),1128,684,397,53,key not in docs,true,20)

func draw(b,t):
	var d=b.dispatch25
	if lesson:draw_demo();return
	var route=draft if tracing and not draft.is_empty() else t.route
	var keep=t.get("keep25",[])
	var n=cost(b,route)
	var focus=-1
	for i in at.size():
		if over("loc:"+str(i)):focus=i
	gradient(0,89,1600,811,fade(DEEP,.06),fade(DEEP,.45))
	fit(d.title,55,141,800,30,PAPER,"heading")
	fit(d.task,56,180,802,21,PALE)
	pill("trip_lesson","看操作示范",887,121,190,54,false,true,19)
	map_bed(d)
	var next=draw_lines(b,d,route,keep,focus,n)
	for k in range(at.size()):site(b,d,k,route,next,focus)
	if tracing and not draft.is_empty() and focus<0:
		g.draw_dashed_line(at[route.back()],g.mouse,SUN,2.,8.)
	itinerary(b,d,route,keep)
	papers(b,d,t)
	var note=blurb(b,route,n)
	if t.get("cite25",[]).size()==d.need.size() and route.back()==b.nodes.size()-1 and n<=b.limit and not stair(b,route):note="路线和原件已选好。复核后再交给当班人。" if int(d.volume) not in [7,8] else note
	var second="点地标或从当前站拖过去。线上数字是分钟。"
	if tracing:second="在地标上松手，在空处松手会取消这次拖动。"
	elif focus>=0 and focus!=route.back():
		var preview=toward(b,route,focus)
		if stair(b,[focus]):second="内梯只供行人，推车走不了。"
		elif focus in route:second="点这里可以退回"+b.nodes[focus]+"。"
		elif not preview.is_empty():
			second="去%s要 %d 分钟，%s%s。"%[b.nodes[focus],edge(b,route.back(),focus),"预计到达 " if d.epoch>=0 else "累计用时 ",time_label(d,cost(b,preview))]
		else:second="去这里还得先经过别处。"
	elif route.size()>1 and keep.is_empty():second="按「留作对照」可保留这条路，另试一条。"
	elif keep!=[]:second="虚线是保留的走法，点「调回」交换两条路。"
	var bad=t.memo!=""
	if bad:para(t.memo,51,801,538,20,30,RED,"ui",2)
	else:
		fit(note,51,797,538,21,RED if n>b.limit else MINT,"bold")
		fit(second,51,835,538,19,PALE)
	pill("pathundo","退一站",614,779,119,61,false,t.route.size()>1)
	pill("resetgraph","重走",743,779,107,61,false,t.route.size()>1)
	pill("trip_keep","留作对照" if keep.is_empty() else "替换对照",861,779,164,61,false,t.route.size()>1)
	pill("trip_swap","调回",1035,779,105,61,false,not keep.is_empty())
	var can=t.route.back()==b.nodes.size()-1
	var ready=t.get("cite25",[]).size()==d.need.size()
	pill("submit","核对路线与原件    ›" if ready else "复核路线    ›",1154,779,387,61,can,can,21)

func draw_demo():
	# This rehearsal uses an unrelated practice delivery. Only transient
	# UI state changes, so saving while the overlay is open is safe.
	var run=demo_page<0 and g.cfg.motion
	var page=int(fposmod(age/3.4,3.)) if run else maxi(demo_page,0)
	var u=smoothstep(.08,.81,fposmod(age/3.4,1.)) if run else 1.
	rect(48,108,1504,719,fade(DEEP,.96))
	txt("练习线路   /   操作示范",101,171,21,MINT,"bold")
	txt("换班前，把值班牌送到候车厅",98,230,34,PAPER,"heading")
	txt("沿途用时已包含等候。可用六分钟，演示不会改动你的路线。",101,278,22,PALE)
	pill("trip_lesson","回到现场",1305,146,174,55,true)
	var pos=[Vector2(194,496),Vector2(486,381),Vector2(501,625),Vector2(829,496)]
	var color=BLUE if page>0 else MINT
	for edge_ in [[0,1,2],[1,3,5],[0,2,3],[2,3,2]]:
		var a=pos[edge_[0]]
		var b=pos[edge_[1]]
		var top=edge_[0]==1 or edge_[1]==1
		var c=color if top else MINT if page>0 else DIM
		var mid=(a+b)*.5
		g.draw_line(a,b,c,3.,true)
		disc(mid.x,mid.y,24,HAZE)
		center(str(edge_[2]),mid.x-22,mid.y+8,44,22,c,"bold")
	var j=1 if page==0 else 2
	var hand=pos[0].lerp(pos[j],minf(2*u,1.)) if u<.5 else pos[j].lerp(pos[3],2.*u-1.)
	for i in 4:
		var pt=pos[i]
		sights.draw_site(["ticket","gate","bridge","house"][i],pt,BLUE if i==1 else MINT,i==0)
		center(["值班室","验票口","连桥","候车厅"][i],pt.x-90,pt.y+55,180,20,PALE,"bold")
	if page==2:
		rect(947,482,499,98,HAZE)
		txt("当班签收联　　候车厅值守",969,522,20,SUN,"bold")
		txt("换班前六分钟，自值班室发出。",969,558,19,PALE)
		txt("◆   引用这份",967,631,22,MINT,"bold")
		hand=Vector2(1108,620)
	elif page==1:txt("验票口   7 分钟     /     连桥   5 分钟",962,545,21,BLUE)
	disc(hand.x,hand.y,8,SUN)
	circle(hand.x,hand.y,17,PAPER,2)
	txt(["沿箭头试走","留下第一条路，再走一条","引用能回答问题的记录"][page],962,370,25,SUN,"bold")
	para(["从值班室拖过验票口，到候车厅松手。也能逐站点选。两段合计七分钟，晚了一分钟。","按「留作对照」，改走连桥。头一段多花一分钟，全程反倒少了两分钟。","换班前还剩几分钟？选中记录，读完原文再点「引用这份」。最后一起复核。"][page],962,423,477,21,31,PAPER,"ui",4)
	for i in 3:pill("trip_step:"+str(i),["1　试走","2　比较","3　引证"][i],308+i*239,730,216,55,page==i)
	if g.cfg.motion:pill("trip_step:-1","自动重播",1026,730,208,55,run)
