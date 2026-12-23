extends "res://ui/ink.gd"
# The desk is an optical copy. It reads the player's notebook, never future
# fields. Evidence stays in the book even if a draft is erased.
const GLASS=Color("091735")
const GLEAM=Color("acd8ff")
const INK25=Color("081428")
const ROSE=Color("ffb1a1")
const COLORS=[Color("95eee1"),Color("ffd390"),Color("c6baff"),Color("9fcfff")]
const HUB=Vector2(1137,398)
var demo=-1.
var sample_item=-1
var set_time=-100.
var cursor=0
var probe=false
var gate_view
var wall_map
var turned_print=-1
var print_at=-5.
func sight():
	if not wall_map:wall_map=preload("res://world/wallview25.gd").new(g)
	return wall_map

func gate():
	if not gate_view:gate_view=preload("res://world/crossing25.gd").new(g)
	return gate_view

func active():
	var s=g.s
	if s.get("mode","") not in ["sort","match"]:return false
	var c=g.cases
	return not (c.berth.active() or c.sky.active() or c.flight.active() or c.exposures.active() or c.minutes.active() or c.folios.active() or c.transfer.active())

func clear_effects():
	turned_print=-1
	print_at=-5.
	demo=-1.
	sample_item=-1
	set_time=-100.
	cursor=0
	probe=false

func init():
	clear_effects()
	if not active():return
	var t=g.s.temp
	var b=g.flow.active()
	if b.has("crossing25"):gate().prepare(t)
	# A legacy slot may have a partial draft but no provenance query.
	# Do not award a mark to a player who has not selected an original.
	if b.has("writ25") and not t.has("original25") and available(g.s,b):
		t.original25={"audit":false,"key":"","page":0}
	if t.has("original25"):
		cursor=int(t.original25.page)
		probe=t.original25.audit
	if t.has("reader25"):
		var pool=records(b)
		var page=pool.find(t.reader25.id)
		if page>=0:
			cursor=page
			probe=probe or t.reader25.open

func remember(t,pool):
	if not pool.is_empty():
		t.reader25={"id":pool[cursor],"open":probe}
	if t.has("original25"):t.original25.page=cursor

func available(s,b):
	for id in b.writ25.all:
		if not s.ev.has(id):return false
	return true

func slots_ok(slots,n,choices,pairing):
	if not slots is Array or slots.size()!=n:return false
	for slot in slots:
		if typeof(slot)!=TYPE_INT or slot not in range(-1,choices):return false
		if pairing and slot>=0 and slots.count(slot)>1:return false
	return true

func valid(s,b):
	if s.get("mode","") not in ["sort","match"]:return true
	var t=s.get("temp",{})
	if not t is Dictionary:return false
	if t.has("water25") and (not b.has("strontium25") or typeof(t.water25)!=TYPE_INT or t.water25 not in range(16)):return false
	if t.has("backs25") and (not b.has("prints25") or typeof(t.backs25)!=TYPE_INT or t.backs25 not in range(8)):return false
	if t.has("watch25") and (not b.has("teachers25") or not sight().state_ok(t.watch25)):return false
	if t.has("gate_plan25") and (not b.has("crossing25") or typeof(t.gate_plan25)!=TYPE_BOOL or not t.gate_plan25):return false
	if t.has("minutes") or t.has("flight25") or t.has("exposure25") or t.has("transfer") or (s.chapter=="008" and s.mode=="sort"):
		return not (t.has("original25") or t.has("reader25") or t.has("undo25"))
	var pairing=b.get("type","")=="match"
	if s.mode!=b.get("type",""):return false
	var n=b.pairs.size() if pairing else b.items.size()
	var choices=n if pairing else b.groups.size()
	if not t.get("order") is Array or not slots_ok(t.get("slots"),n,choices,pairing):return false
	if t.order.size()!=n or t.get("selected",-2) not in range(-1,n):return false
	for i in n:
		if t.order[i] not in range(n) or t.order.count(t.order[i])!=1:return false
	if t.has("undo25"):
		var u=t.undo25
		if not u is Dictionary or typeof(u.get("which"))!=TYPE_INT or u.which not in range(-1,n):return false
		if u.has("watch25") and (not b.has("teachers25") or not sight().state_ok(u.watch25)):return false
		if u.has("water25") and (not b.has("strontium25") or typeof(u.water25)!=TYPE_INT or u.water25 not in range(16)):return false
		if not slots_ok(u.get("slots"),n,choices,pairing):return false
	if t.has("reader25"):
		var view=t.reader25
		if not view is Dictionary or not view.get("id") is String or typeof(view.get("open"))!=TYPE_BOOL:return false
		if not s.get("ev",{}).get(view.id) is Dictionary:return false
		if s.ev[view.id].get("chapter",s.chapter)!=s.chapter:return false
	if not t.has("original25"):return true
	if not b.has("writ25") or not available(s,b):return false
	var r=t.original25
	if not r is Dictionary or typeof(r.get("audit"))!=TYPE_BOOL or not r.get("key") is String:return false
	var pool=b.writ25.all
	if r.get("page",-1) not in range(pool.size()):return false
	if t.has("reader25") and (pool[r.page]!=t.reader25.id or (r.audit and not t.reader25.open)):return false
	if r.key!="" and r.key not in pool:return false
	if r.audit and (t.slots.has(-1) or not failed(b,t).is_empty()):return false
	return true

func failed(b,t):
	var gaps=[]
	for i in t.slots.size():
		if t.slots[i]!=(i if b.type=="match" else int(b.items[i][1])):gaps.append(i)
	return gaps

func records(b):
	var s=g.s
	if b.has("writ25") and s.temp.has("original25"):
		return b.writ25.all.duplicate()
	var pool=s.ev.keys().filter(func(id):return s.ev[id].get("chapter",s.chapter)==s.chapter)
	pool.reverse()
	return pool

func hint(b,t,deep):
	if b.has("teachers25"):
		return b.hint if deep else "先选老师和图上的站位，看看谁能看见折返处。再把左边的记录分到下面三类。"
	if b.has("strontium25"):
		return "两组水样都包含旧牙样的读数，能凭这个认定唯一的出生地吗？" if deep else "先点右边所有包含 0.7120 的水样。再选左边一句话，点 A 或 B，判断检查能否证明它。"
	if b.has("crossing25"):return gate().hint(b,t,deep)
	if t.has("original25") and t.original25.audit:
		return b.writ25.why if deep else "翻查左侧记录。选好原件，点右边读盘的「附上此件」，再提交。"
	if deep:return b.hint
	return "先选左侧的问题，再选下方能印证它的记录。已有配对可以交换。" if b.type=="match" else "从左边选一句话，再把它归到读盘下方。需要查原件时，点读盘。"

func touch(b,t,id):
	if id=="writ:demo":
		demo=g.time if demo<.0 else -1.
		g.sound.fx("tick",.49)
		return
	if id=="writ:close":
		demo=-1.
		return
	if demo>=.0:return
	var audit=t.has("original25") and t.original25.audit
	var pool=records(b)
	if b.has("prints25") and not probe and id in ["writ:flip0","writ:flip1","writ:flip2"]:
		turned_print=int(id.right(1))
		t.backs25=int(t.get("backs25",0)) ^ (1<<turned_print)
		print_at=g.time
		g.sound.fx("paper",.71)
		g.checkpoint()
		return
	if b.has("teachers25") and not probe and id in sight().IDS:
		sight().tap(t,id)
		return
	if b.has("strontium25") and not probe and id in ["writ:sr0","writ:sr1","writ:sr2","writ:sr3"]:
		t.undo25={"slots":t.slots.duplicate(),"which":int(t.selected),"water25":int(t.get("water25",0))}
		t.water25=int(t.get("water25",0)) ^ (1<<int(id.right(1)))
		t.memo=""
		g.sound.fx("link",.68)
		g.checkpoint()
		return
	if id in ["writ:prev","writ:next"] or id.begins_with("writ:file"):
		if pool.is_empty():return
		if id.begins_with("writ:file"):
			var p=int(id.trim_prefix("writ:file"))
			if p<0 or p>=pool.size():return
			cursor=p
		else:cursor=posmod(cursor+(-1 if id=="writ:prev" else 1),pool.size())
		probe=true
		t.memo=""
		g.sound.fx("paper",.64)
	elif id in ["writ:review","writ:glass"]:
		if audit or pool.is_empty():return
		probe=not probe
		g.sound.fx("leafup",.6)
	elif id=="writ:draft":
		if not audit:return
		t.original25.audit=false
		probe=false
		t.memo=""
	elif id=="writ:pin" and audit:
		t.original25.key=pool[cursor]
		t.memo=""
		g.sound.fx("feeclip",.76)
	elif id=="submit":
		if not audit and probe:return
		finish(b,t)
		return
	elif audit or probe:return
	elif id=="writ:undo":
		if not t.has("undo25"):return
		if b.has("teachers25") and t.undo25.has("watch25"):t.watch25=t.undo25.watch25.duplicate()
		if b.has("strontium25") and t.undo25.has("water25"):t.water25=t.undo25.water25
		t.slots=t.undo25.slots
		t.selected=t.undo25.which
		t.erase("undo25")
		t.memo=""
		sample_item=-1
		g.sound.fx("paper")
	elif id=="clear":
		if t.slots.count(-1)==t.slots.size() and t.get("water25",0)==0 and t.get("watch25",[-1,-1,0])==[-1,-1,0]:return
		t.undo25={"slots":t.slots.duplicate(),"which":int(t.selected)}
		if b.has("strontium25"):
			t.undo25.water25=t.get("water25",0)
			t.water25=0
		if b.has("teachers25"):
			t.undo25.watch25=t.get("watch25",[-1,-1,0]).duplicate()
			t.watch25=[-1,-1,0]
		t.slots.fill(-1)
		t.selected=-1
		sample_item=-1
		t.memo=""
		g.sound.fx("paper")
	else:
		var key=id.get_slice(":",0)
		var i=int(id.get_slice(":",1))
		var pair=b.type=="match"
		if i<0:return
		if key==("left" if pair else "item"):
			if i>=t.slots.size():return
			t.selected=i
			t.memo=""
		elif key==("right" if pair else "group"):
			if i>=(b.pairs.size() if pair else b.groups.size()):return
			var row=int(t.selected)
			if row<0:
				t.memo="先选下方的一支队伍，再点路口上方的时段。" if b.has("crossing25") else "先在左边挑出要核对的一项。"
				return
			t.undo25={"slots":t.slots.duplicate(),"which":row}
			if pair and i in t.slots:
				var prev=t.slots.find(i)
				t.slots[prev]=t.slots[row]
			t.slots[row]=i
			t.selected=-1
			t.memo=""
			sample_item=row
			set_time=g.time
			g.sound.fx("link" if pair else "ink")
		else:return
	remember(t,pool)
	g.checkpoint()

func item_label(b,i):
	return b.item_labels25[i] if b.has("item_labels25") else b.items[i][0]

func finish(b,t):
	if demo>=.0:return
	if b.has("crossing25"):
		if not probe:gate().finish(b,t)
		return
	var s=g.s
	if b.has("teachers25"):
		var message=sight().issue(t)
		if message!="":
			t.memo=message
			g.sound.fx("tick",.62)
			g.checkpoint()
			return
	if t.slots.has(-1):
		t.selected=t.slots.find(-1)
		t.memo="还有空位。选中左边这行，核对后再提交。"
		g.checkpoint()
		return
	var missing=failed(b,t)
	if not missing.is_empty():
		var wrong=int(missing.front())
		var label=b.get("pair_labels25",b.pairs)[wrong][0] if b.type=="match" else item_label(b,wrong)
		for i in missing:t.slots[i]=-1
		t.selected=wrong
		t.erase("undo25")
		sample_item=-1
		if b.has("teachers25"):
			var tips=["回想黄线外那一段，湛楠有没有见到芙蕾？","问清最后两辆车各载了谁，要翻哪张名单？","褚叶走到墙角，折返处还在视线里吗？","褚老师自己带着队，走过了哪一段？","医务点接到了谁，谁负责核对墙上的签？","两位老师都在门外。隔着关闭的深门能看见里面吗？"]
			g.cases.miss(tips[wrong])
		elif b.has("why25"):
			g.cases.miss(b.why25[wrong])
		else:g.cases.miss("再查「"+label+"」。"+b.hint)
		return
	if b.has("strontium25"):
		var issue=g.stage.dock().water().check(t)
		if issue!="":
			t.memo=issue
			g.sound.fx("tick",.63)
			g.checkpoint()
			return
		s.log.append(["临检室","乙、丁两组都包含旧牙样读数。水源无法唯一确定。",s.loc])
	if t.has("original25"):
		var r=t.original25
		if not r.audit:
			r.audit=true
			probe=true
			remember(t,records(b))
			t.memo=""
			t.selected=-1
			g.reset_focus()
			g.sound.fx("leafup")
			g.checkpoint()
			return
		if r.key=="":
			t.memo="选中原件后，点读盘下方的「附上此件」。"
			return
		if r.key!=b.writ25.answer:
			r.key=""
			g.cases.miss(b.writ25.why)
			return
		s.log.append(["附入原件",s.ev[r.key].name+"　/　"+s.ev[r.key].source,s.loc])
	g.cases.say_after(b.done)

func stamp_label(b,idx):
	return b.get("pair_labels25",b.pairs)[idx][1] if b.type=="match" else b.get("group_labels25",b.groups)[idx]

func tag_letter(b,t,idx):
	return String.chr(65+(t.order.find(idx) if b.type=="match" else idx))

# A finding being dragged lives on the reader, not on a floating action card.
func ticket(b,t,pair):
	var left="left:" if pair else "item:"
	var step=414./float(t.slots.size())
	var c=g.cases
	var selected=c.drag_node if c.drag_show else int(t.selected)
	var wide=g.cfg.size==2
	fit("待核问题" if pair else "逐句核对",135.,271.,312.,25,MINT,"heading")
	right("已记　%d / %d"%[t.slots.size()-t.slots.count(-1),t.slots.size()],484,269,244,20,PALE,"bold")
	ln(126,294,729,294,fade(GLEAM,.56))
	for k in t.order.size():
		var i=k if pair else int(t.order[k])
		var y=309.+step*(k+.5)
		var slot=int(t.slots[i])
		var active_=selected==i
		var lit=hit(left+str(i),112.,y-step*.5,634.,step-2.)
		var color=COLORS[slot] if slot>=0 else PALE
		var word=b.get("pair_labels25",b.pairs)[i][0] if pair else item_label(b,i)
		if lit or active_:
			gradient(110,y-step*.44,628,step*.88,fade(GLEAM,.185 if active_ else .10),fade(GLEAM,.0),true)
			ln(109,y-step*.32,109,y+step*.32,GUIDE25 if active_ else MINT,3.)
		txt("%02d"%(k+1),133,y+7,20,SUN if active_ else DIM,"mono")
		fit(word,185.,y+9.,495.,28 if wide else 25,PAPER if lit or active_ or slot<0 else color,"bold" if active_ else "ui")
		if pair and slot>=0:fit(stamp_label(b,slot),185.,y+43.,490.,20,color,"bold")
		var radius=19. if slot>=0 else 8.
		circle(708.,y,radius,SUN if active_ else color,2.)
		if slot>=0:
			center(tag_letter(b,t,slot),678.,y+8.,60.,22,color,"bold")
			if sample_item==i and g.time-set_time<.58 and g.cfg.motion:
				var age=(g.time-set_time)/.58
				circle(708,y,19.+age*17.,fade(color,1.-age),2.)
			if not pair and (lit or active_ and not g.hover.begins_with("item:")):
				center(stamp_label(b,slot),172.,749.,530.,19,color,"bold")
		elif active_:disc(708,y,4.,SUN)
		if k<t.order.size()-1:ln(130.,y+step*.5,729.,y+step*.5,fade(GLEAM,.19))

const GUIDE25=Color("ffd188")
func receivers(b,t,pair):
	var count=b.pairs.size() if pair else b.groups.size()
	var per=750./count
	var hover=-1
	gradient(783.,606.,817.,105.,fade(INK25,.0),fade(INK25,.94))
	rect(783.,711.,817.,82.,fade(INK25,.94))
	for ix in count:
		var i=int(t.order[ix]) if pair else ix
		var c=COLORS[i]
		var x=797.+per*(ix+.5)
		var press=hit(("right:" if pair else "group:")+str(i),x-per*.5+2.,651.,per-4.,136.)
		if press:hover=i
		var tagged=t.slots.count(i)
		var ring=28. if press else 22.
		ln(x-per*.47,687,x-34.,687,fade(c,.61),1.6)
		ln(x+34.,687.,x+per*.47,687,fade(c,.61),1.6)
		disc(x,687.,ring+3.,GLASS)
		circle(x,687.,ring,c,2. if press else 1.4)
		if tagged>0:disc(x,687.,ring-4.,c)
		center(tag_letter(b,t,i),x-29.,695.,58.,22,INK25 if tagged>0 else c,"bold")
		var text_=stamp_label(b,i)
		var sz=23 if g.cfg.size==2 else 21
		var rows=text_lines(text_,per-20.,sz,"bold")
		for m in mini(2,rows.size()):
			fit(rows[m],x-per*.5+7.,744.+m*28.,per-14.,sz,c if press or tagged>0 else PAPER,"bold",0)
		if not pair:
			for j in tagged:disc(x+10.*(j-(tagged-1)*.5),646.,3.6,c)
	return hover

func trace(at,from,col):
	var pts=PackedVector2Array()
	for i in 33:pts.append(from.bezier_interpolate(from+Vector2(127,-128),at+Vector2(-142,-51),at,float(i)/32.))
	g.draw_polyline(pts,fade(INK25,.87),7.,true)
	g.draw_polyline(pts,col,2.1,true)
	disc(at.x,at.y,9.,INK25)
	circle(at.x,at.y,9.,col,1.9)
	disc(at.x,at.y,4.,col)

func file_page(pool):
	var e=g.s.ev[pool[cursor]]
	var sz=26 if g.cfg.size==2 else 23
	fit(e.name,132.,278.,591.,31,SUN,"heading")
	fit(e.source,132.,327.,590.,22,MINT,"bold")
	ln(130,353,731,353,fade(GLEAM,.42))
	var lines=text_lines(e.note,587.,sz,"serif")
	var line_height=36.
	if lines.size()>8:
		sz=20
		lines=text_lines(e.note,587.,sz,"serif")
		line_height=minf(31.,282./maxi(1,lines.size()))
	for i in mini(lines.size(),12):
		fit(lines[i],130.,403.+i*line_height,586.,sz,PAPER,"serif")
	if lines.size()>12:txt("其余见线索簿",132.,681.,19,PALE)
	ln(130.,694.,732.,694.,fade(GLEAM,.44))
	fit(e.loc,131.,736.,356.,19,GLEAM)
	right(e.date,489.,736.,245.,18,PALE,"bold")

func lens(b,t,pool,audit):
	var available_=not pool.is_empty()
	if available_:
		cursor=clampi(cursor,0,pool.size()-1)
		var e=g.s.ev[pool[cursor]]
		if audit or probe:file_page(pool)
		if g.cfg.motion:
			var p=g.time*.63
			g.draw_arc(HUB,178.,p,p+1.35,61,fade(MINT,.57),2.,true)
			g.draw_arc(HUB,178.,PI+p,PI+p+.41,23,fade(SUN,.74),1.7,true)
		var pic=object_view(e)
		if pic.is_empty():g.exhibits.stamp(e,Vector2(HUB.x,370),192.)
		else:specimen(pic)
		fit(e.name,HUB.x-178,510.,356.,24,PAPER,"bold",0)
		if not audit:
			var over_=hit("writ:glass",966.,254.,340.,303.)
			center("返回判断" if probe else "翻看原件",HUB.x-114,552.,228.,21,SUN if over_ else MINT,"bold")
		else:
			var held=t.original25.key==e.id
			pill("writ:pin","已附入" if held else "附上此件",HUB.x-103.,528.,206.,46.,held,true)
		if probe:
			for pos in [-1,1]:
				var x=HUB.x+204.*pos
				var key="writ:prev" if pos==-1 else "writ:next"
				var over_=hit(key,x-41,350.,82.,99.)
				disc(x,HUB.y,29.,INK25)
				circle(x,HUB.y,30.,MINT if over_ else PALE,2.)
				ln(x-5*pos,HUB.y-11,x+6*pos,HUB.y,LIT,2.6)
				ln(x-5*pos,HUB.y+11,x+6*pos,HUB.y,LIT,2.6)
			center("%02d  /  %02d"%[cursor+1,pool.size()],HUB.x-120.,616.,240.,18,LIT,"mono")
		elif pic.is_empty():center("本章留件",HUB.x-100.,282.,200.,18,PALE,"bold")
	else:
		var selected=int(t.selected)
		var pair=b.type=="match"
		center("口述整理",HUB.x-115,310.,230.,21,MINT,"bold")
		var curr=b.hint if selected<0 else b.get("pair_labels25",b.pairs)[selected][0] if pair else item_label(b,selected)
		var lines=text_lines(curr,322.,23,"serif")
		for i in mini(4,lines.size()):center(lines[i],HUB.x-181,365.+i*34,362.,23,PAPER,"serif")
		pill("log","回看对话    L",HUB.x-110.,494.,220.,52.)
	if not probe:return
	gradient(810,638,790,57,fade(INK25,.0),fade(INK25,.95))
	rect(810,695,790,98,fade(INK25,.95))
	if audit:
		var w=747./pool.size()
		for j in pool.size():
			var col=SUN if t.original25.key==pool[j] else MINT if j==cursor else PALE
			var x=826.+w*j
			var hovered=hit("writ:file"+str(j),x,677.,w-7,103.)
			ln(x+4.,709,x+w-16,709,col,2. if cursor==j or hovered else 1.)
			if cursor==j:dia(x+(w-12.)*.5,709,8.,col,true)
			fit(g.s.ev[pool[j]].name,x,751.,w-8.,21,col,"bold",0)
	else:
		center("仅查看本章已取得的材料，左右翻件。",843.,715.,665.,21,PALE)
		center("再点读盘回到刚才的判断。",843.,754.,665.,21,MINT)

func object_view(e):
	match g.s.chapter+"."+e.id:
		"063.care":return ["portlanes25",480,443,119]
		"063.claim":return ["portlanes25",1620,465,132]
		"063.pass":return ["portseals25",608,537,98]
		"063.chalk":return ["portseals25",1240,539,96]
		"063.union":return ["portseals25",335,419,173]
		"063.outer":return ["portseals25",939,419,173]
		"063.republic":return ["portseals25",1509,419,173]
		"063.route":return ["porthaven25",155,486,123]
		"063.medx":return ["porthaven25",435,484,131]
		"063.copyx":return ["porthaven25",692,429,129]
		"065.fiber":return ["portbinding25",263,420,179]
		"065.press":return ["portbinding25",706,507,118]
		"065.admit":return ["portbinding25",1262,435,151]
		"065.invoice":return ["portbinding25",1606,500,125]
		"065.dam":return ["pulpbend20",266,459,179]
		"065.cal":return ["pulpbend20",980,453,245]
		"065.mass":return ["pulpbend20",1658,443,157]
		"064.lesson":return ["riveratlas20",263,510,149]
		"064.dates":return ["wellprint20",335,491,138]
		"035.dressing":return ["mendtray25",310,503,223]
		"035.image":return ["mendtray25",812,409,226]
		"035.accounted":return ["mendtray25",1300,485,257]
		"036.full":return ["hearingloop25",534,454,105]
		"036.independent":return ["hearingloop25",919,442,168]
		"036.stop":return ["hearingloop25",1407,475,127]
		"037.aid":return ["triagevault25",477,460,149]
		"037.signal":return ["triagevault25",928,455,145]
		"037.access":return ["triagevault25",1557,491,179]
	return []

func specimen(pic):
	var tx=g.tex(pic[0])
	var outline=PackedVector2Array()
	var uv=PackedVector2Array()
	var center_=Vector2(1137.,370.)
	for j in 72:
		var p=Vector2.from_angle(TAU*j/72.)
		uv.append((Vector2(pic[1],pic[2])+p*pic[3])/tx.get_size())
		outline.append(center_+p*105.)
	g.draw_polygon(outline,PackedColorArray([Color.WHITE]),uv,tx)
	circle(center_.x,center_.y,106.,fade(GLEAM,.7),1.8)

func example(pair):
	var k=fposmod(g.time-demo,6.2) if g.cfg.motion else 5.1
	rect(0,78,W,746,fade(INK25,.92))
	txt("试用件　／　包裹到站",213.,224.,39,PAPER,"heading")
	txt("演示不会改动你的判断。",216.,280.,22,GLEAM)
	var first=Vector2(665.,414.)
	var dest=Vector2(946.,527.)
	var p=first.lerp(dest,smoothstep(1.,2.9,k))
	var done=k>2.9
	ln(203,444,700,444,fade(PALE,.52))
	txt("前台看见包裹到了" if not pair else "哪张单据能证明包裹到了？",222.,422.,29,PAPER,"serif")
	circle(665.,414.,13.,MINT,2.)
	for i in 2:
		var c=MINT if done and i==1 else PALE
		var y=376.+151.*i
		circle(946.,y,24.,c,2.)
		center(["A","B"][i],918.,y+7.,56.,22,c,"bold")
		txt((["发件单","前台签收联"] if pair else ["尚待到站","已有在场见证"])[i],1002.,y+9.,28,c,"bold")
	if k>.56:trace(p,first,MINT)
	if not done:
		center("按住左边一句话，拖到右边对应的标记。也可以先后点两处。",140.,661.,1320.,24,PAPER)
	else:
		center("寄出之后仍可能在路上。亲自点收的人能确认包裹到了。",140.,661.,1320.,24,MINT)
	pill("writ:close","结束演示",1180.,183.,211.,57.,true)

func draw(b,t):
	var pair=b.type=="match"
	if b.has("crossing25") and not probe:
		gate().draw(b,t,demo)
		return
	var audit=t.has("original25") and t.original25.audit
	var c=g.cases
	draw_tex("writrail25" if g.s.chapter in ["030","031","032","034","035","036","037"] else "writcore25",0,0,W,H)
	gradient(0,67,W,134,fade(INK25,1.),fade(INK25,.79))
	if demo>=.0:
		if b.has("teachers25"):sight().show_demo(demo)
		elif b.has("strontium25"):g.stage.dock().water().demo(g.time-demo)
		else:example(pair)
		return
	var pool=records(b)
	if pool.is_empty():probe=false
	var purpose=b.writ25.ask if audit else "核实这份记录由谁提供，原文里究竟说了什么。" if probe else b.get("question25","每份记录只用一次。两项配反了，改其中一项就能交换。" if pair else "逐句读，意思相近的可以归到同一组。")
	var heading="附证" if audit else "阅件" if probe else "对照" if pair else "分记"
	txt(heading,91.,146.,23,SUN,"bold")
	ln(172.,115.,172.,158.,fade(GLEAM,.56))
	fit(purpose,201.,149.,1122.,30 if g.cfg.size==2 else 28,PAPER,"heading")
	if not probe:pill("writ:demo","操作演示",1342.,107.,187.,52.)
	var hot=-1
	if not probe:ticket(b,t,pair)
	if b.has("prints25") and not probe:contact_prints(t)
	elif b.has("teachers25") and not probe:sight().map_display(t)
	elif b.has("strontium25") and not probe:g.stage.dock().water().desk(t)
	else:lens(b,t,pool,audit)
	if not probe:hot=receivers(b,t,pair)
	if c.drag_show and c.drag_node>=0 and not probe:
		trace(g.mouse,c.drag_origin,COLORS[hot] if hot>=0 else SUN)
	rect(0,793,W,107,fade(INK25,.988))
	if t.memo!="":
		var width=945. if audit or probe else 735.
		var sz=23 if g.cfg.size==2 else 21
		while sz>17 and text_lines(t.memo,width,sz).size()>3:sz-=1
		var count=mini(3,text_lines(t.memo,width,sz).size())
		para(t.memo,65.,853.-(count-1)*15.,width,sz,30,ROSE,"ui",3)
	elif audit:
		var prompt="点下方的名称翻看原件，选好后点「附上此件」。"
		if t.original25.key!="":prompt="已附入　/　"+g.s.ev[t.original25.key].name
		fit(prompt,70.,854.,880.,22,MINT if t.original25.key!="" else PALE,"bold")
	elif probe:
		fit("按左右两侧的箭头切换。查完后可以回去改判。",67.,854.,840.,21,PALE)
	else:
		var prompt="拖到读盘下的标记，或先后点选两处。"
		if t.selected>=0:prompt="选下方对应的记录。重选会交换两项。" if pair else "点读盘下的类别，随时可以改判。"
		if not t.slots.has(-1):prompt="已全部标记。核对无误后提交。" if not t.has("original25") else "核对完再附原件，说明判断的依据。"
		if b.has("strontium25"):
			prompt="先比对水样，再把每句话拖到对应的类别。也可以依次点选。"
			if t.selected>=0:prompt="点 A 或 B 归类。这句话能凭检验结果确定吗？"
			if not t.slots.has(-1):prompt="别漏选水样。确认右边点亮的色带都包含 0.7120。"
		if b.has("teachers25"):
			prompt="选一位老师，点图中的起始位置。看清视线被哪面墙挡住。" if not sight().ready(t) else "从左边选一句，再点下方类别。位置可以重选。" if t.slots.has(-1) else "核对两位老师的起始位置和六句话，再提交。"
		if b.has("prints25"):
			prompt="点照片翻面。再选左边一句话，点下方类别。" if t.slots.has(-1) else "核对公开的内容，再提交判断。"
		fit(prompt,57.,854.,770.,21,PALE)
	if audit:
		pill("writ:draft","返回改判",1043.,817.,157.,56.)
		pill("submit","提交附证",1222.,817.,297.,56.,true,t.original25.key!="",22)
	elif probe:
		pill("writ:review","返回判断",1217.,817.,281.,56.,true)
	else:
		pill("writ:undo","撤销上一步",844.,817.,182.,56.,false,t.has("undo25"))
		pill("clear","重排",1043.,817.,128.,56.,false,t.slots.count(-1)<t.slots.size() or t.get("water25",0)!=0 or t.get("watch25",[-1,-1,0])!=[-1,-1,0])
		pill("submit","核对并附证" if t.has("original25") else "提交判断",1191.,817.,326.,56.,true,not t.slots.has(-1),22)

# The back is a physical feature of the photo. Turning one over does not
# grade the claim, alter the undo stack, or count as a new observation.
func contact_prints(t):
	var who=int(t.get("backs25",0))
	var ink=Color("273052")
	var orange=Color("8e371a")
	rect(802,277,729,303,fade(INK25,.84))
	txt("三号窗     /     领证留影",832,245,24,PAPER,"bold")
	pill("writ:glass","翻看原件",1306.,201.,202.,55.)
	for k in 3:
		var cx=931.+234.*k
		var hot=hit("writ:flip"+str(k),cx-112.,306.,224.,228.)
		var back=bool(who&(1<<k))
		var phase=clampf((g.time-print_at)/.32,.0,1.) if g.cfg.motion and k==turned_print else 1.
		if phase<.5:back=not back
		var sw=maxf(.038,absf(cos(phase*PI)))
		g.draw_set_transform(Vector2(cx,413.-8.*sin(phase*PI)),[-.047,.018,.051][k],Vector2(sw,1.))
		rect(-102,-89,219,193,fade(INK25,.61))
		rect(-109,-93,218,190,Color("fff1d6") if hot else Color("f3e1ba"))
		if back:
			center("底片号",-91.,-48.,182.,20,ink,"bold")
			center("W3·0705·07",-109.,-6.,218.,24,orange,"mono")
			ln(-81,17,81,17,fade(ink,.48),1.4)
			center("印件    "+["甲","乙","丙"][k],-96.,59.,192.,22,ink,"bold")
		else:
			draw_tex("applicant25",-101.,-81.,202.,113.7)
			center("07.05    09:42",-101.,74.,202.,20,ink,"mono")
		g.draw_set_transform(Vector2.ZERO)
		ln(cx-87,537,cx+87,537,SUN if hot else fade(GLEAM,.32),2.)
	center("再点一次可以看正面" if who==7 else "点照片翻面，查看底片号",833,570,665,19,MINT,"bold")

