extends "res://world/binder.gd"
# The saved indices stay stable across editions. Each one points at a physical
# feature of the carrier and a transcription of what that feature supports.
const OPTICS=preload("res://world/traceplate.gd")
var reading_glass
const EXTRACTS={
 "bank":{"i":2,"lines":["收线盘在东堤离线","收线盘每五分钟存一次","简晨收线时在 22:15 到 22:20 之间"],"bad":"收线盘没有逐秒记。东堤那一眼，最早和最晚分别在几点？"},
 "dock":{"i":0,"lines":["东侧吊机记下 22:18，用的是泊位钟","吊机的定位灯亮过一次","接收组在东线，船名空白"],"bad":"白光可能来自吊机，也可能来自船上。先对照时刻，判断该调出哪一趟作业。"},
 "plan":{"i":1,"lines":["原申请写的是停查、保留原件","销毁附页列出望津过渡库 02、05、09 架","销毁批准一栏没有署名"],"bad":"找箱子得拿着库位去。附页要他们清掉哪几架的资料？"},
 "cargo":{"i":2,"lines":["挂在栈桥的是空箱交接牌","三张牌的下一站都是旧市政厅地下库","牌背写着望津过渡库 02、05、09 架"],"bad":"要查这三枚牌对应什么，先找它们是从哪个库位开出来的。"},
 "tag":{"i":1,"lines":["七月五日 09:40 核封","签收清单只有表链和书袋","七月六日交给家属"],"bad":"核封和交还各有一个日子。问的是她拿走了哪两样。"},
 "civil":{"i":0,"lines":["发生日，七月十一日","重印类别 03","港务，亲领遗体"],"bad":"先看当前要查的是日期还是交接的内容。"},
 "map":{"i":2,"lines":["各部门旧表并用","03 类一律填亲领","旧表递交日写进新表发生日"],"bad":"这里要核的是七月十一日。沿着日期那一行，看它来自旧表哪一栏。"},
 "stamp":{"i":1,"lines":["失联牌仍未销号","背签写着取自重印件","发牌人只收了名单"],"bad":"能查到公示根据哪张表，才好再往前核。"},
 "thermal":{"i":1,"lines":["停机确认，01:20.000","管理仓的事件号，R71-3","原联盖有管理仓印章"],"bad":"整秒也会被补上三个零。要追这笔确认从哪儿来，找这笔事自己的编号。"},
 "receipt":{"i":0,"lines":["外部接收，引用 R71-3","03:12，地磅本机称重","接收页由地磅站保管"],"bad":"移柜时的重量是地磅自己记的。往前找，凌晨一点二十那条是什么来路？"},
 "raw":{"i":2,"lines":["机修员在场，封签完整","法警见证，三月二十一日移交","探头只写原卡，不向管理仓送数"],"bad":"封签告诉你谁保管过它。查查探头的读数送到了哪里。"},
 "extension":{"i":0,"lines":["R71 是一类文书","旧目录来自深井分站","转件没收到最后一页"],"bad":"类别相同未必是同一件。还要找完整的事件号。"},
 "p7": {
  "i": 1,
  "lines": [
   "三份成文都到千分之一秒",
   "现场、法医、锚摘要均调用 P-7",
   "室温记录为 4 ℃"
  ],
  "bad": "三张纸能否独立作证，取决于是谁把时间填进去的。"
 },
 "stub": {
  "i": 2,
  "lines": [
   "登记号 W-7-0311-442",
   "末次追加显示 13:07:12",
   "底记录只追加，面前仅有输出摘要"
  ],
  "bad": "摘要里的秒数不能证明底记录怎么写。先看你手上的是哪一层。"
 },
 "dental": {
  "i": 0,
  "lines": [
   "左上第二磨牙，船时九年，T-3-8827",
   "织女三号返港后交存",
   "船医已经签章"
  ],
  "bad": "签章能追溯文件。要追材料，还缺齿位、批号和使用日期。"
 },
 "local": {
  "i": 1,
  "lines": [
   "乔氏齿科，诊金以现金结清",
   "同一齿位，11841 进货，次年补牙",
   "收据从外套内袋取出"
  ],
  "bad": "付钱和保管收据的人都可能另有其人。检材能查到哪一批？"
 },
 "contract": {
  "i": 2,
  "lines": [
   "契约由身份法庭归档",
   "约定远航期间生效",
   "陆衡获准承名，归并要另行核验"
  ],
  "bad": "保管地和适用期间没有说明契约究竟授权了什么。"
 },
 "twins": {
  "i": 0,
  "lines": [
   "进港和核验室都以同一登记号在册",
   "六年前建议人工复核",
   "对外公示用的是陆原的名字"
  ],
  "bad": "同名可能只是重名。两处公示还有什么相同的记录？"
 },
 "statement": {
  "i": 1,
  "lines": [
   "老廖于约 13:20 闻到焦味",
   "未再登记，只查过预约表",
   "上次预约时长四十分钟"
  ],
  "bad": "要判断老廖能否排除开机，得先看他说没人用的依据。"
 },
 "chair": {
  "i": 2,
  "lines": [
   "设备放在地下二层",
   "软垫贴着弧形内沿",
   "三处收缩有焦屑，形成时间未定"
  ],
  "bad": "位置和外形不能回答设备是否出现过异常，看看接触面。"
 },
 "rlplate": {
  "i": 2,
  "lines": [
   "雨大时容易看不清门牌",
   "临时楼梯通往二层",
   "龚绮家旧十七改二十七，现十七在对街一层"
  ],
  "bad": "把施工前后的两块门牌对好，签收地究竟对应哪一户？"
 },
 "rlstub": {
  "i": 0,
  "lines": [
   "一层药铺代签十七号，抄入龚绮柜号",
   "两晚有手工回执",
   "每次签收一盒"
  ],
  "bad": "签字的人和记账的户主是谁？只看有几份回执不够。"
 },
 "rlcab": {
  "i": 1,
  "lines": [
   "盒内有熬粥时段表",
   "备餐已记，新二十七号被旧配送条遮住",
   "龚绮点小份"
  ],
  "bad": "从备餐到签收，哪个环节又用了旧号码？"
 }
}
const FINDINGS={
 "pier_time":{"ask":"白序在窗边记下 22:17。可以据此认船吗？","choices":["能。吊机比船上晚亮灯一分钟。","先调东线这段记录。两边的钟还没校过。","不能。吊机和船一定在不同航道。"],"correct":1,"note":"把两面钟摆到一起之前，不能把纸上的一分钟算成船走的时间。"},
 "pier_crates":{"ask":"该让救援队先去哪儿核对原件？","choices":["到过渡库查这三个架位，另查接收联。","三只箱子就在栈桥上，当场封好。","到旧市政厅开箱，交接已经完成。"],"correct":0,"note":"看牌面写的是什么箱。下一站已经填了，谁签过接收？"},
 "courtyard_when":{"ask":"这张回执能把哪件事定在十一日？","choices":["关素蘅在港口接回丈夫。","有人把一份表交了上去。","殡仪馆把遗物还给了关素蘅。"],"correct":1,"note":"再看旧表栏名。办事的人把申请交上去，不等于事情在同一天办完。"},
 "courtyard_what":{"ask":"眼下有哪一笔交接可以确认？","choices":["十一日家属又来领过一次。","书袋和遗体是同一趟交的。","关素蘅签收过两样遗物。"],"correct":2,"note":"一张有她签下的物品清单，另一张没有家属签名。哪一笔能找她核实？"},
 "scale_receipt":{"ask":"昨天那份指认，哪儿出了错？","choices":["地磅只管称重，不可能收到停机消息。","两张原联上的章都是伪造的。","同一笔确认在两处留了记录。"],"correct":2,"note":"看接收页的「引用」。印章只能说明谁交出了这份原联。"},
 "scale_raw":{"ask":"原卡还封在袋里。现在能写下什么？","choices":["可申请开封，核对当时的柜温。","探头肯定也记下了袁长顺的名字。","封签完好，柜温就一定正常。"],"correct":0,"note":"原卡还没读过。它能测温，能凭温度认出谁按了确认吗？"},
 "p7": {
  "ask": "哪一条意见经得起复核？",
  "choices": [
   "三份独立记录同时指向死亡。",
   "三页同源，另调锚底记录。",
   "末次写入即是死亡时刻。"
  ],
  "correct": 1,
  "note": "P-7 只负责出单。缺了底层记录，三页同秒不能独立定时。"
 },
 "dental": {
  "ask": "材料能把结论推进到哪一步？",
  "choices": [
   "同一齿位，两条不同的用料记录。",
   "同为银汞合金，来自同一批。",
   "可以凭用料当场确认死者姓名。"
  ],
  "correct": 0,
  "note": "船上记录折合港历 11831。港内这批 11841 才进货，材料来源分开了，身体归属仍需核实。"
 },
 "contract": {
  "ask": "同一登记号，足以确认什么？",
  "choices": [
   "已经核准了两人的身体归属。",
   "同号说明其中一份登记是伪造的。",
   "存在合法承名，归并仍须复核。"
  ],
  "correct": 2,
  "note": "契约允许使用名字。核对两地读数之前，不能凭公示给身体定名。"
 },
 "statement": {
  "ask": "预约表空白，现场有焦痕。接下来呢？",
  "choices": [
   "据此排除上周三之后开机。",
   "另查开机记录，暂不推定焦痕时间。",
   "认定焦痕形成于 13:20。"
  ],
  "correct": 1,
  "note": "闻到焦味、出现焦痕和开机是三件事。预约表并不记录开机时间。"
 },
 "rlplate": {
  "choices": [
   "收到了签字，龚绮就拿到了饭。",
   "签的是一层药铺，应分户核验。",
   "旧十七号仍指向原来的住户。"
  ],
  "correct": 1,
  "note": "施工后十七号已经换了位置，龚绮在另一边二层。"
 },
 "rlcab": {
  "choices": [
   "两份药铺回执正好核销两餐。",
   "龚绮的饭没有备好。",
   "旧路线并错了户，须补领和改线。"
  ],
  "correct": 2,
  "note": "备饭已登记，签收却在药铺。回到配送柜查压住新号码的旧条。"
 }
}
const CENTER=Vector2(800.,441.)
const INKS=[Color("8be5e4"),Color("ffb779"),Color("ccbbff"),Color("f8df96")]
const SKEW=[-.13,.063,-.035,-.123,.086,.05,.13,-.051,.101,-.068]
const STATIONS=[[299,273],[763,238],[1231,269],[1400,449],[1174,623],[786,610],[397,632],[182,437]]
const FULL=[[217,272],[563,227],[962,243],[1333,247],[1422,436],[1286,615],[934,626],[578,605],[267,632],[164,446]]
var elapsed=.0
var raised=[]
var alert=.0
var token=""
var catch_age=.0
var from_row=""
var pointer=Vector2.ZERO
var dragging=false
var root=Vector2.ZERO
var row_pins={}
var folio=0
var drift=[]
func reset():
	elapsed=0.
	token=""
	catch_age=.0
	alert=.0
	raised=[]
	drift=[]
	from_row=""
	dragging=false
	folio=0
func active():
	return g.screen=="play" and g.s.get("mode","")=="link"
func editing():
	return active() and g.s.temp.has("lacing")
func finding(pair):
	return pair.get("finding25",pair.a)

# The red corner receipt does two different jobs. Keep its chronological
# and material readings separate, independent of which side it was pinned on.
func target25(v,key):
	if key=="civil" and (v.a=="tag" or v.b=="tag"):return 2
	return EXTRACTS[key].i

func on_plate(ch,b,key):
	if ch=="085":return b.get("pairglass25","")==ch and key in OPTICS.PIER
	if ch=="078":return b.get("pairglass25","")==ch and key in OPTICS.DYE
	if ch=="001":return key in EXTRACTS and key not in OPTICS.SCALES and key not in OPTICS.DYE and key not in OPTICS.PIER
	return b.get("pairglass25","")==ch and ch=="059" and key in OPTICS.SCALES

func valid(s,b):
	var t=s.get("temp",{})
	if s.mode!="link":return not t.has("lacing")
	if b.type!="link":return false
	for key in ["pool","solution","checked"]:
		if not t.get(key) is Array:return false
	var pool=t.pool
	if pool.size()<2 or pool.size()>10:return false
	if typeof(t.get("selected"))!=TYPE_INT or t.selected< -1 or t.selected>=pool.size():return false
	if typeof(t.get("q"))!=TYPE_INT or t.q<0 or t.q>=b.pairs.size():return false
	var allowed=[]
	for e in b.pairs:
		if e.a not in pool or e.b not in pool:return false
		allowed.append(g.cases.pair_id(e.a,e.b))
	var seen=[]
	for e in pool:
		if typeof(e)!=TYPE_STRING or not s.ev.has(e) or e in seen:return false
		seen.append(e)
	seen=[]
	for e in t.solution+t.checked:
		if typeof(e)!=TYPE_STRING or e in seen:return false
		var keys=e.split("|")
		if keys.size()!=2 or keys[0] not in pool or keys[1] not in pool or keys[0]>=keys[1]:return false
		if e in t.solution and e not in allowed:return false
		seen.append(e)
	if not t.has("lacing"):return true
	var v=t.lacing
	if not v is Dictionary or t.selected!=-1:return false
	if not on_plate(s.chapter,b,v.get("a","")) or not on_plate(s.chapter,b,v.get("b","")):return false
	if v.get("a") not in pool or v.get("b") not in pool or v.a==v.b:return false
	for k in ["left","right","opinion"]:
		if typeof(v.get(k))!=TYPE_INT or v[k] not in [-1,0,1,2]:return false
	for k in ["msg","phase"]:
		if typeof(v.get(k))!=TYPE_STRING:return false
	if not v.get("failed") is Array or v.failed.size()>12:return false
	for failure in v.failed:
		if typeof(failure)!=TYPE_STRING or failure.length()>32:return false
	if g.cases.pair_id(v.a,v.b) in t.solution+t.checked:return false
	if v.phase=="read":return v.opinion==-1
	if v.phase!="claim":return false
	var ix=index_of(b,v.a,v.b)
	return ix>=0 and v.left==target25(v,v.a) and v.right==target25(v,v.b)

func index_of(b,a,d):
	var key=g.cases.pair_id(a,d)
	for i in b.pairs.size():
		var v=b.pairs[i]
		if key==g.cases.pair_id(v.a,v.b):return i
	return -1

func update(dt):
	elapsed+=dt
	alert=maxf(.0,alert-dt)
	catch_age+=dt
	var t=g.s.temp
	if from_row!=g.down:
		from_row=""
		dragging=false
	if raised.size()!=t.pool.size():
		raised.resize(t.pool.size())
		raised.fill(.0)
	for i in raised.size():
		var up=not editing() and (g.hover=="node:"+str(i) or t.selected==i or (g.cases.drag_show and g.cases.drag_node==i))
		var val=1. if up else .0
		raised[i]=lerpf(raised[i],val,1.-exp(-dt*17.)) if g.cfg.motion else val

func begin(a,d):
	var b=g.flow.active()
	if not on_plate(g.s.chapter,b,a) or not on_plate(g.s.chapter,b,d):return false
	var t=g.s.temp
	for pair in b.pairs:
		if finding(pair) not in FINDINGS:return false
	if g.cases.pair_id(a,d) in t.solution+t.checked:return false
	t.lacing={"a":a,"b":d,"left":-1,"right":-1,"phase":"read","opinion":-1,"failed":[],"msg":""}
	t.memo=""
	t.selected=-1
	elapsed=.0
	g.sound.fx("paper",.83,1.02)
	g.reset_focus()
	g.checkpoint()
	return true

func cancel():
	if not active():return false
	var t=g.s.temp
	if editing():
		if t.lacing.phase=="claim":
			t.lacing.phase="read"
			t.lacing.msg=""
			t.lacing.opinion=-1
		else:t.erase("lacing")
	elif t.selected>=0:t.selected=-1
	else:return false
	g.cases.drag_show=false
	g.cases.drag_node=-1
	g.reset_focus()
	g.sound.fx("return",.72)
	g.checkpoint()
	return true

func reject(v,id,msg):
	v.msg=msg
	alert=.41
	if id not in v.failed:
		v.failed.append(id)
		g.s.director.errors+=1
		g.s.bad+=1
		g.s.temp.tries+=1
	g.sound.fx("fault",.49)

func apply():
	var t=g.s.temp
	var v=t.lacing
	var b=g.flow.active()
	var i=index_of(b,v.a,v.b)
	if v.phase=="read":
		if v.left<0 or v.right<0:
			v.msg="两边各点一处铜扣，或把一端直接牵到另一端。"
			return
		if i<0:
			var cross=EXTRACTS[v.a].lines[v.left]+" ／ "+EXTRACTS[v.b].lines[v.right]
			g.s.log.append(["待检假设",cross,g.s.loc])
			t.erase("lacing")
			g.cases.check_link(v.a,v.b,true)
			g.reset_focus()
			return
		if v.left!=target25(v,v.a) or v.right!=target25(v,v.b):
			var target=v.a if v.left!=target25(v,v.a) else v.b
			var note=EXTRACTS[target].bad
			if target=="civil":
				note="类别是给机器分组用的。找回执上那个日子出现在哪一栏。" if target25(v,target)==0 else "这次要比的是两张单子上写着领走的东西。"
			reject(v,target+"."+str(v.left)+"."+str(v.right),note)
			return
		v.phase="claim"
		v.msg=""
		t.q=i
		elapsed=.0
		g.sound.fx("ink",.65)
		g.reset_focus()
	else:
		if v.opinion<0:
			v.msg="选定一句可以写进复核记录的意见。"
			return
		var q=FINDINGS[finding(b.pairs[i])]
		if v.opinion!=q.correct:
			reject(v,"claim"+str(v.opinion),q.note)
			return
		var grounds=EXTRACTS[v.a].lines[v.left]+" ／ "+EXTRACTS[v.b].lines[v.right]
		var flag=g.s.chapter+".grounds"
		if not g.s.flags.has(flag):g.s.flags[flag]={}
		g.s.flags[flag][finding(b.pairs[i])]=[grounds,q.choices[v.opinion],v.failed.size()]
		g.s.log.append(["核对依据",grounds+"\n"+q.choices[v.opinion],g.s.loc])
		t.erase("lacing")
		g.cases.check_link(v.a,v.b,true)
		token=g.cases.pair_id(v.a,v.b)
		catch_age=.0
		for j in b.pairs.size():
			var p=b.pairs[j]
			if g.cases.pair_id(p.a,p.b) not in t.solution:
				t.q=j
				break
		g.reset_focus()

func bind(id):
	var v=g.s.temp.lacing
	var side=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	if side not in ["left","right","opinion"] or i<0 or i>=3:return
	if (v.phase=="read")==(side=="opinion"):return
	v[side]=i
	v.msg=""
	g.sound.fx("tick",.42,.87+i*.13)

func click(id):
	if not active():return false
	var t=g.s.temp
	if id=="loose":
		if not t.checked.is_empty():
			t.checked.pop_back()
			t.memo="已撤下最近一条虚线。"
			t.valid=true
			g.checkpoint()
			g.sound.fx("paper")
		return true
	if not editing():return false
	if id.begins_with("line:"):bind(id)
	elif id=="plait_cancel":cancel()
	elif id=="plait_ok":apply()
	g.checkpoint()
	return true

func key(code):
	if not editing():return false
	var v=g.s.temp.lacing
	if code>=KEY_1 and code<=KEY_3:
		var target="opinion" if v.phase=="claim" else ("left" if v.left==-1 else "right")
		click("line:"+target+":"+str(code-KEY_1))
	elif code==KEY_BACKSPACE:cancel()
	elif code in [KEY_SPACE,KEY_KP_ENTER,KEY_ENTER] and not g.keyboard:click("plait_ok")
	else:return false
	return true

func start(id,pos):
	if not editing() or not id.begins_with("line:") or g.s.temp.lacing.phase!="read":return
	from_row=id
	root=pos
	pointer=pos
	dragging=false
func move(id,pos):
	if id!=from_row or from_row=="":return
	pointer=pos
	if root.distance_to(pos)>6.:dragging=true
func end(id,dest,pos):
	if not editing():return false
	move(id,pos)
	if dragging and id==from_row and dest.begins_with("line:") and dest.get_slice(":",1)!=id.get_slice(":",1):
		bind(id)
		bind(dest)
		g.checkpoint()
	elif id==dest:click(id)
	from_row=""
	dragging=false
	return true

func tip(deep):
	var v=g.s.temp.lacing
	var b=g.flow.active()
	var i=index_of(b,v.a,v.b)
	if i<0:return "这两件物证缺少直接联系。可用两个细节做一条待证线，或返回改选。"
	if not deep:return b.pairs[i].why
	if v.phase=="read":return "比对左侧的「%s」与右侧的「%s」。"%[OPTICS.MARKS[v.a][target25(v,v.a)][2],OPTICS.MARKS[v.b][target25(v,v.b)][2]]
	var q=FINDINGS[finding(b.pairs[i])]
	return q.choices[q.correct]

func position_for(i,n):
	if n in [8,10]:
		var a=(STATIONS if n==8 else FULL)[i]
		return Vector2(a[0],a[1])
	var angle=(i+.12)*TAU/n-PI*.68
	return CENTER+Vector2(cos(angle)*592.,sin(angle)*198.)
func miniature(key,at,side,tilt=.0,shadow=true):
	var e=g.s.ev[key]
	var asset=g.exhibits.sprite(e)
	var sz=asset[1].size*side/maxf(1.,maxf(asset[1].size.x,asset[1].size.y))
	var area=Rect2(-sz*.5,sz)
	if shadow:
		place(at+Vector2(5.,11.),tilt)
		image_part(asset[0],asset[1],area,Color(.024,.027,.08,.57))
	place(at,tilt)
	if e.get("chapter","") in ["084","085","086"]:g.exhibits.stamp(e,Vector2.ZERO,side,1.,Color.WHITE,at,tilt)
	else:image_part(asset[0],asset[1],area)
	restore()
func cord(p,q,shade,flex,solid=true,tension=1.,draw_bead=true):
	var pts=PackedVector2Array()
	var diff=q-p
	if diff.length()<3.:return
	var arc=diff.orthogonal().normalized()*flex*tension
	for j in 37:
		var u=j/36.
		var a=p.lerp(q,u)+4.*u*(1.-u)*(arc+Vector2(0.,16.*tension))
		pts.append(a)
	path(pts,fade(BACK,.88),7.)
	if solid:
		path(pts,fade(shade,.51),4.)
		path(pts,shade,2.1)
		for i in range(2,35,3):
			g.draw_line(pts[i],pts[i+1],fade(SNOW,.65),1.3,true)
		if draw_bead:
			var half=pts[18]
			place(half,(pts[19]-pts[17]).angle())
			edge(-14.,-6.,28.,12.,5,UMBER,BRONZE)
			for x in [-8,-4,0,4,8]:ln(x-2.,5.,x+1.,-5.,SNOW if x==0 else shade,2.)
			restore()
	else:
		for j in range(0,36,2):g.draw_line(pts[j],pts[j+1],shade,2.2,true)
func draw(b,t):
	if t.has("lacing"):
		if not reading_glass:reading_glass=OPTICS.new(g)
		reading_glass.draw(self,b,t.lacing)
		return
	env("nacre",.14)
	var n=t.pool.size()
	var pins={}
	var anchor={}
	var attach={}
	var current=int(t.selected) if not g.cases.drag_show else g.cases.drag_node
	var peek=-1
	var sizes=167. if n<=8 else 145.
	g.cases.coords.clear()
	var focus=b.pairs[int(t.q)]
	for i in b.pairs.size():
		var q=b.pairs[i]
		var key=g.cases.pair_id(q.a,q.b)
		var known=key in t.solution
		var tint2=INKS[i%4] if known else PALE
		ringtab("why:"+str(i),("✓" if known else "%02d"%(i+1)),123+70*i,127,23.,true,i==t.q,tint2)
	var left=145+70*b.pairs.size()
	fit(focus.why,left+24,136,1180-left,26,SNOW,"heading")
	right("已核   %d / %d     待证   %d"%[t.solution.size(),b.pairs.size(),t.checked.size()],1148,134,334,19,MINT,"bold")
	for i in n:
		var k=t.pool[i]
		var p=position_for(i,n)
		var forward=(CENTER-p).normalized()
		var o=raised[i] if i<raised.size() else 0.
		anchor[k]=p
		g.cases.coords[i]=p
		pins[k]=p+forward*93.
		if forward.y>.67:
			pins[k]=p+Vector2(102. if forward.x>=0 else -102.,52.)
		attach[k]=[]
		if hit("node:"+str(i),p.x-113.,p.y-sizes*.434,226.,sizes*.435+98.):peek=i
		if i==current or i==peek:
			var start=clock()*.51+i
			for j in 3:
				var an=start+j*TAU/3.
				g.draw_arc(p,73.+o*14.,an,an+1.48,24,SUN if i==current else MINT,2.35,true)
			circle(p.x,p.y,66.+o*14.,fade(SNOW,.49),1.)
	var k0=0
	for tag2 in t.checked+t.solution:
		var keys=tag2.split("|")
		var sealed=tag2 in t.solution
		var j=index_of(b,keys[0],keys[1])
		var col=INKS[j%4] if sealed else Color("afbbc7")
		var pull=1.+1.65*pow(1.-clampf(catch_age/.58,0.,1.),2.)*cos(catch_age*21.) if g.cfg.motion and token==tag2 else 1.
		var distance=pins[keys[0]].distance_to(pins[keys[1]])
		var bend=(42.+14.*(k0%3))*(-1. if k0%2==0 else 1.)
		if distance>733.:bend*=1.88
		cord(pins[keys[0]],pins[keys[1]],col,bend,sealed,pull)
		if sealed:
			attach[keys[0]].append(col)
			attach[keys[1]].append(col)
		k0+=1
	if current>=0 and current<n and not g.keyboard:
		var target=g.mouse if peek<0 else pins[t.pool[peek]]
		if peek!=current:cord(pins[t.pool[current]],target,SUN,sin(clock()*2.8)*18.,true,.81,false)
		if peek<0:peg(target.x,target.y,8.)
	for i in n:
		var k=t.pool[i]
		var e=g.s.ev[k]
		var p=anchor[k]
		var pin=pins[k]
		var facing=(CENTER-p).normalized()
		var up=raised[i] if i<raised.size() else .0
		var sel=i==current or i==peek
		var pos=p+Vector2(0.,-7.*up)
		var color=SUN if i==current else LENS if i==peek else (BRONZE if attach[k].is_empty() else attach[k][0])
		var tail=pos+facing*44.
		g.draw_line(tail,pin,fade(DEEP,.79),5.,true)
		g.draw_line(tail,pin,color,1.9,true)
		if b.has("pairglass25") and (k in OPTICS.SCALES or k in OPTICS.DYE or k in OPTICS.PIER):
			if not reading_glass:reading_glass=OPTICS.new(g)
			reading_glass.photograph(k,pos,136.+up*18.,SKEW[i]*(1.-up))
		else:miniature(k,pos,sizes+up*22.,SKEW[i]*(1.-up))
		peg(pin.x,pin.y,11. if sel else 8.5,color)
		if not attach[k].is_empty():
			for j in attach[k].size():
				var a=-PI*.81+j*1.6
				g.draw_arc(pin,13.+j*2.,a,a+1.58,14,attach[k][j],3.,true)
		# Loose paper labels are oriented away from the connecting pin.
		var yy=p.y+(91. if n<=8 else 84.)
		if i in [4,9] and n==10:yy-=3.
		var w=clampf(measure(e.name,21,"bold")+51.,147.,245. if n>=9 else 297.)
		var sx=p.x-w*.5
		var points=cut(sx,yy-27.,w,39.,7.)
		poly(points,fade(BACK,.92))
		g.draw_line(Vector2(sx+15.,yy+11.),Vector2(sx+w-18.,yy+11.),fade(color,.76),1.75,true)
		fit(e.name,sx+7.,yy+1,w-13.,21,color if sel else SNOW,"bold",0)
	var note=t.memo
	var accent=(MINT if t.valid else SUN) if note!="" else PALE
	var cap=""
	var chosen=peek if peek>=0 else current
	if chosen>=0:
		var source=g.s.ev[t.pool[chosen]]
		cap=source.source+"    /    "+source.date
		note=source.note
		accent=SNOW
	else:
		cap="牵丝比对    /    依次点两件物证，或从一件拖到另一件"
		if note=="":note="移到物证上读原记录。实线表示已核实，虚线表示待证。再连一次可拆下虚线。"
	gradient(0,709,W,119,fade(DEEP,.0),fade(DEEP,.977))
	rect(0,828,W,72,fade(DEEP,.977))
	fit(cap,86,775,1080,18,BRONZE,"bold")
	para(note,85,799,1071,21,32,accent,"ui",3)
	if not t.checked.is_empty():
		pill("loose","撤下最近的虚线",1225,731,270,45,false,true,18)
	pill("submit","整理入卷    ›",1225,792,270,64,true,t.solution.size()==b.pairs.size(),22)
