extends "res://ui/ink.gd"
# These scenes share controls (inspect a place, compare, record), but each
# has a different evidentiary question. All coordinates are viewport units.
const CH={"plate":"039","hand":"097","shared":"100"}
const LABELS={"plate":"登记席位","hand":"签收私物","shared":"进屋"}
const LAST={"plate":3,"hand":2,"shared":2}
const PLATE=[Vector2(587,405),Vector2(880,665),Vector2(257,186)]
const PARTS=[Vector2(262,434),Vector2(602,381),Vector2(602,530),Vector2(910,385),Vector2(904,576)]
const GRIPS=[Rect2(196,18,419,686),Rect2(837,18,427,686),Rect2(1543,67,191,613),Rect2(1772,67,202,613)]
const HOOKS=[Vector2(302,332),Vector2(770,332)]
const KEY_POS=[Vector2(293,634),Vector2(781,634)]
const KEY_IDS=["pale","deep"]
const PRIVATE=["紧固环扳手","三棱头","分口头","夹层木楔","灯罩扣"]
const MESSAGES=[
"握柄上有两道刻痕，扳手上没有机房的领用号。",
"三棱头的尾部也刻了两道弧线，没有领用号。",
"分口头上同样留着两道弧线，槽里没找到公用标签。",
"木楔挪回夹层后，在下面一格发现了备用扣件。",
"备用的灯罩扣，尺寸和箱盖内侧的卡口一致。"]
var held=""
var length_done=.0
var t=.0
var elapsed=.0
var mouse=Vector2.ZERO
var down=Vector2.ZERO
var active_item=-1
var demo=-1.
func reset():
	held=""
	length_done=.0
	t=.0
	elapsed=.0
	active_item=-1
	demo=-1.
func active():
	return g.s.get("mode","")=="bench" and g.s.bag.get("tool","")=="kept"
func prepare():
	reset()
	g.s.bag.kept={"type":g.s.temp.pending,"count":0,"hang":[],"level":0,"shelf":-1,"version":23}
func kind():return g.s.bag.kept.type
func busy():return false
func ready():return active() and g.s.bag.step==LAST[kind()] and held==""
func label():return LABELS[kind()]
func valid(s,field):
	var b=s.get("bag",{})
	if s.get("mode","")!="bench" or b.get("tool","")!="kept":return true
	if field.get("type","")!="field" or not b.get("kept") is Dictionary:return false
	var q=b.kept
	var id=s.temp.get("pending","")
	if id!=q.get("type","") or CH.get(id,"")!=s.chapter or id in s.temp.seen:return false
	if field.get("spots",[]).all(func(e):return e.id!=id or e.get("tool")!="kept"):return false
	if q.get("version")!=23 or not b.step is int or b.step<0 or b.step>LAST[id]:return false
	if not q.get("count") is int or not q.get("hang") is Array or q.get("level")!=0 or q.get("shelf")!=-1:return false
	if id!="shared" and not q.hang.is_empty():return false
	if id!="hand" and q.count!=0:return false
	if id=="hand":
		if q.count<0 or q.count>31 or ((q.count&16)!=0 and (q.count&8)==0):return false
		if (b.step>0)!=(q.count==31):return false
	if id=="shared":
		if q.hang.size()!=b.step:return false
		for i in q.hang.size():
			if q.hang[i] not in KEY_IDS or q.hang.find(q.hang[i])!=i:return false
	return true

func hint():
	var stage=g.s.bag.step
	match kind():
		"plate":
			return ["别碰漆。点选露出底色的地方，让智核从那里开始分层扫描。","沿着旧线看。它从下沿延伸到了铆钉内侧，哪一层图能核位置？","扫描结果和旧登记图重合。能确定的是席位，还是持卡人？","比对完成。票亭里还有持卡人的登记，得另查。"][stage]
		"hand":return ["点看箱里的五件物品。先挪开木楔，再看底下的扣件。","核对三件工具的刻记和领用号，决定它们该由谁签收。","私物领回联已备好。机房记录另存，不合并。"][stage]
	return "浅色钥匙靠门，深色靠鞋托盘。把两把钥匙各自挂好。" if stage<2 else "两把钥匙都挂好了。客人用的围巾钩空着。"

func stamp(c):
	var s=g.s
	var id=kind()
	var msg=""
	s.flags[s.chapter+"."+id+"_fit"]=true
	if id=="plate":msg="旧漆下的界线和原钉位置对应第七席。仍需核对持卡人。"
	if id=="hand":
		msg="三件带刻痕的工具没有机构领用号。夹层另有一枚木楔和一个灯罩扣。"
		g.files.earn("padded")
	if id=="shared":
		s.flags["100.inner_first"]=s.bag.kept.hang[0]=="deep"
		msg="纪行舟进门能顺手挂起自己的钥匙。下面留了一格放湿鞋。"
		s.log.append(["家中",msg,s.loc])
		if s.flags.has("001.return_net") and s.flags.has("097.hand_fit") and s.flags.has("039.plate_fit"):g.files.earn("lintel")
	c.observed_fit=msg
	c.note+="\n\n经手记录　"+msg

func begin(id,p):
	if not active() or kind()!="shared" or not id.begins_with("kp:"):return
	var item=id.trim_prefix("kp:")
	if item not in KEY_IDS or item in g.s.bag.kept.hang:return
	held=item
	length_done=.0
	mouse=p
	down=p
func move(id,p):
	if held=="":return
	mouse=p
	length_done=maxf(length_done,mouse.distance_to(down))
	t=clampf(length_done/300.,.0,1.)
func release(id,p):
	if held=="":return false
	move(id,p)
	var item=held
	held=""
	if length_done>13. and (p-HOOKS[KEY_IDS.find(item)]-Vector2(0,76)).length()>135.:
		wrong("这里挂不稳。对准木钩下的金属扣再松开，也可以点一下钥匙。")
	else:click("kp:"+item)
	return true
func wrong(msg):
	g.s.bag.note=msg
	g.s.bag.wrong=.85
	g.sound.fx("tick",.59)
func click(id):
	if not active() or not id.begins_with("kp:"):return
	var k=id.trim_prefix("kp:")
	if k=="demo":demo=.0;return
	var b=g.s.bag
	var q=b.kept
	b.wrong=.0
	b.note=""
	demo=-1.
	if ready():return
	match kind():
		"plate":
			if k!=["blue","map","seat"][b.step]:
				wrong(["这里是表面花纹，找右下角露出的蓝底。","身份根册没有席背结构，拿席位登记图比一比。","铜牌可以一直留在这里。谁刷了卡，还得找别的证据。"][b.step])
				return
			b.step+=1
		"hand":
			if k.begins_with("part"):
				var i=int(k.right(1))
				if i<0 or i>4:return
				if i==4 and not (q.count&8):wrong("扣件被木楔压住了，先查看夹层。");return
				q.count|=1<<i
				active_item=i
				b.note=MESSAGES[i]
				if q.count==31:b.step=1
			elif k=="personal" and q.count==31:b.step=2
			else:wrong("机构借用件有领用号。再看一眼这三件工具上的记号。");return
		"shared":
			if k not in KEY_IDS or k in q.hang:return
			q.hang.append(k)
			b.step+=1
			g.sound.fx("ivorychime" if k=="pale" else "indigochime",.83)
	elapsed=.0
	g.sound.fx("focus",.52)
	g.reset_focus()
	g.checkpoint()
func update(dt):
	elapsed+=dt
	if demo>=0.:
		demo+=dt
		if demo>3.2:demo=-1.
	if held!="" and g.down=="":held=""
func marker(key,pt,rad,did=false):
	var live=hit("kp:"+key,pt.x-rad,pt.y-rad,rad*2.,rad*2.)
	var c=MINT if did else PAPER if live else SUN
	circle(pt.x,pt.y,rad*.62,c,2.)
	dia(pt.x,pt.y,6,c,did)
	if live or demo>=0:circle(pt.x,pt.y,rad*.75,c,1)
func part(i,at,w):
	var src=GRIPS[i]
	var sz=src.size*w/src.size.x
	image_part("hookpart",src,Rect2(at-sz*.5,sz))
func draw():
	var b=g.s.bag
	var q=b.kept
	var id=kind()
	var age=elapsed if g.cfg.motion else 4.
	draw_tex({"plate":"seating","hand":"pocket23","shared":"hookfield"}[id],0,0,W,H)
	gradient(0,0,W,186,fade(DEEP,.82),fade(DEEP,0))
	gradient(0,692,W,190,fade(DEEP,0),fade(DEEP,.98))
	rect(0,812,W,88,fade(DEEP,.86))
	rect(1104,102,448,678,fade(DEEP,.94))
	var title={"plate":"对准旧界","hand":"核对领用记录","shared":"两把钥匙"}[id]
	txt(title,1147,182,32,PAPER,"heading")
	ln(1149,212,1497,212,LINE)
	para(hint(),1148,263,345,22,35,PALE)
	var pt=Vector2(890,666)
	if id=="plate":
		if b.step==0:
			marker("blue",PLATE[1],79.)
			marker("pattern",PLATE[0],127.)
		else:
			var dx=804.-339.*smoothstep(0.,.91,age) if b.step==1 else 465.
			ln(464,158,464,750,fade(LIT,.96),3)
			ln(dx,117,dx,737,MINT,2)
			if b.step>=2:
				frame(237,126,731,610,TEAL,2)
				for x in [274,932]:
					for y in [168,708]:circle(x,y,27,TEAL,2)
				txt("07",289,312,76,LIT,"mono")
			if b.step<3:
				pt=Vector2(1309,472)
				pill("kp:"+("map" if b.step==1 else "seat"),"叠合席位登记图" if b.step==1 else "只能确认席位",1146,442,353,60)
				pill("kp:other","叠合身份根册" if b.step==1 else "能确定持卡人",1146,521,353,60)
	else:
		if id=="hand":
			var active_count=0
			if not (q.count&8):
				# In-situ packing insert covers the clip until the wedge is inspected.
				rect(814,491,187,170,Color("202954"))
				frame(818,495,179,162,Color("7284aa"),2)
				center("夹层",819,593,178,19,DIM)
			for i in 5:
				var done=(q.count&(1<<i))!=0
				if done:active_count+=1
				if i==4 and not (q.count&8):continue
				if not ready():marker("part"+str(i),PARTS[i],66.,done)
				if not done:pt=PARTS[i]
			if active_item>=0:txt(PRIVATE[active_item],1147,403,24,SUN,"bold")
			if b.step==0:txt("已检查   %d   /   5"%active_count,1150,500,22,MINT)
			if b.step==1:
				pill("kp:station","并入机房领用册",1144,462,351,59)
				pill("kp:personal","另开私物领回联",1144,538,351,59)
				pt=Vector2(1320,560)
		else:
			for i in range(2):
				var pos=HOOKS[i]
				part(i,pos,173)
				var done=KEY_IDS[i] in q.hang
				var dest=pos+Vector2(18,172)
				var at=dest if done else KEY_POS[i]
				if held==KEY_IDS[i]:at=mouse+Vector2(0,79)
				elif done and q.hang.back()==KEY_IDS[i]:at=KEY_POS[i].lerp(dest,smoothstep(.0,.265,age))
				part(i+2,at,52)
				if not done:
					pt=KEY_POS[i]
					hit("kp:"+KEY_IDS[i],at.x-74,at.y-95,148,190)
					circle(pos.x+18,pos.y+100,27,SUN,1.8)
			txt("拖向同色木钩或轻点钥匙",1146,450,21,MINT)
	if not ready():
		pill("kp:demo","看操作演示",1143,668,348,54)
		if demo>=0.:
			if id=="shared":pt=pt.lerp(pt-Vector2(0,205),smoothstep(.0,1.5,fposmod(demo,1.6)))
			circle(pt.x,pt.y,35+11.*sin(demo*6.),LIT,3)
			dia(pt.x,pt.y,7,SUN)
const TEAL=Color("7af7ff")

