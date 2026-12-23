extends "res://ui/ink.gd"
# Paired records share a reader across the tailoring and sunroom cases.
# All garment coordinates are tied to the art at the game's 1600x900
# reference size. The scanner performs the measurement. The player chooses
# homologous landmarks, then corroborates the finding in a batch log.
const PINS=[Vector2(201,169),Vector2(298,420),Vector2(287,791),Vector2(448,756),
			Vector2(601,169),Vector2(688,420),Vector2(691,718),Vector2(842,685)]
const NAMES=["肩扣","袋口","下摆","织标"]
const PAIRS=[0,2,3]
var held=-1
var pointer=Vector2.ZERO
var anchor=Vector2.ZERO
var demo=-10.
var lit=-10.

func recover():
	held=-1
	pointer=Vector2.ZERO
	demo=-10.
	lit=-10.

func init(t,b):
	t.cloth25=b.prefix
	t.initial=[]
	t.v=[]
	t.data=[]
	t.method="cloth25"

func expected(n):
	if n.get("tailor25","")=="a":return PAIRS
	var ids=[]
	for x in n.desk25.need:ids.append(int(x))
	return ids

func done(t,n):
	var target=expected(n)
	if t.v.size()!=target.size():return false
	for k in target:
		if k not in t.v:return false
	return true

func valid(s,b):
	if s.mode!="postal":return true
	if b.type!="postal":return false
	var t=s.temp
	if t.has("suntrace25"):return g.postal.sunlight().valid(s,b)
	if not t.has("cloth25"):return t.get("method","")==b.doc.method
	if b.get("letter","") in ["mail3","mail7"]:
		if b.prefix=="a" or not b.doc.has("desk25") or t.get("sel",-1)!=-1:return false
	elif b.get("letter","")!="mail2":return false
	if b.prefix!=t.cloth25 or t.get("method","")!="cloth25":return false
	if t.get("stage",-1) not in [0,1,2] or t.get("initial")!=[]:return false
	if not t.get("sel") is int or t.sel<-1 or t.sel>7:return false
	if not t.get("undo") is Array or t.undo.size()>40:return false
	if not t.get("failed") is Array or t.failed.size()>2 or not t.get("feedback") is String:return false
	if not t.get("moves") is int or not t.get("attempts") is int or not t.get("checked") is int:return false
	for f in t.failed:
		if not f is int or f not in [0,1,2] or f==int(b.doc.correct) or t.failed.count(f)>1:return false
	for row in [t.get("v")]+t.undo:
		if not row is Array or row.size()>expected(b.doc).size():return false
		for x in row:
			if not x is int or x<0 or x>3 or row.count(x)!=1 or t.cloth25=="a" and x==1:return false
	if t.stage==0:return t.failed.is_empty() and t.checked==-1
	if not done(t,b.doc) or t.sel!=-1 or not s.ev.has(b.id):return false
	if t.stage==1:return t.checked in t.failed or t.checked==-1 and t.failed.is_empty()
	return t.checked==int(b.doc.correct)

func hint(t,n,deep):
	if t.cloth25=="a":
		if not deep:return "选一处，再选另一条围裙的同一处。整件衣服要从同一个高度量到底。"
		for k in PAIRS:
			if k not in t.v:return ["对照两枚金色肩扣，确定起点。","","对照两条围裙的底边，确定长度。","看右下角两块橙色织标，核对批号。"][k]
	else:
		if not deep:return n.desk25.hint
		for k in expected(n):
			if k not in t.v:return "还要看一下「"+n.desk25.items[k][2]+"」。"
	return "现在可以交叉核对了。"

func reject(t,msg):
	t.feedback=msg
	t.attempts+=1
	g.sound.fx("fault",.43)
	g.checkpoint()

func check(t,n):
	if done(t,n):return true
	if t.cloth25=="a":reject(t,hint(t,n,true))
	elif t.v.size()<2:reject(t,"先在现场选出两处可以互相印证的记录。")
	else:
		for i in t.v:
			var conflict=n.desk25.items[i][4]
			if conflict!="":
				reject(t,conflict)
				break
	return false

func begin(id,pos):
	if not id.begins_with("fabric:"):return
	held=int(id.get_slice(":",1))
	pointer=pos
	anchor=pos
	demo=-10.

func move(pos):
	if held>=0:pointer=pos

func drop(id,dest,pos):
	var from=held
	held=-1
	if id==dest:
		g.activate(id,pos)
	elif from>=0 and dest.begins_with("fabric:"):
		g.s.temp.sel=from
		click(dest,g.s.temp,g.flow.active().doc)

func click(id,t,n):
	var key=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	demo=-10.
	if id=="tailor_demo":
		demo=g.time
		g.sound.fx("scan",.38)
		return
	if id=="mailundo":
		if not t.undo.is_empty():
			t.v=t.undo.pop_back()
			t.moves+=1
		t.sel=-1
	elif id=="restartpost":
		g.postal.remember(t)
		t.v=[]
		t.sel=-1
	elif key=="fabric" and i in range(8) and t.cloth25=="a":
		if t.sel<0 or t.sel==i:
			t.sel=i if t.sel<0 else -1
			t.feedback=""
			g.sound.fx("tick",.54)
			g.checkpoint()
			return
		if (i<4)==(t.sel<4):
			t.sel=i
			t.feedback=""
			g.sound.fx("tick",.54)
			g.checkpoint()
			return
		if i%4!=t.sel%4:
			reject(t,"一个是"+NAMES[t.sel%4]+"，另一个是"+NAMES[i%4]+"。要比同一处。")
			return
		t.sel=-1
		if i%4==1:
			reject(t,"两只袋口一样高。可口袋缝在半腰，下面那一截还没量。")
			return
		if i%4 not in t.v:
			g.postal.remember(t)
			t.v.append(i%4)
	elif key=="source25" and i in range(4) and t.cloth25!="a":
		if i not in t.v and t.v.size()>=2:
			reject(t,"只能留下两份记录。再点一次取消原来的选择。")
			return
		g.postal.remember(t)
		if i in t.v:t.v.erase(i)
		else:t.v.append(i)
		if n.desk25.get("sound",false) and i in t.v:g.sound.fx("bell" if t.cloth25=="a1" and i==0 else "tick",.53,.8+.09*i)
	else:return
	t.feedback=""
	lit=g.time
	g.sound.fx("scan" if t.cloth25=="a" else "paper",.5)
	if done(t,n):g.sound.fx("confirm",.53)
	g.checkpoint()

func pin(p,k,selected,hot):
	var col=SUN if hot else MINT if selected else PAPER
	disc(p.x,p.y,19,fade(DEEP,.93))
	circle(p.x,p.y,17,col,2.1)
	if selected:
		ln(p.x-8,p.y,p.x-2,p.y+6,col,2.4)
		ln(p.x-2,p.y+6,p.x+9,p.y-6,col,2.4)
	else:
		circle(p.x,p.y,5,col,2.)
	if hot:
		var d=6.+(2.*sin(g.time*5.) if g.cfg.motion else 0.)
		circle(p.x,p.y,17+d,fade(SUN,.76),2.)
	elif not selected:disc(p.x,p.y,2,col)

func pair_line(k,col):
	var a=PINS[k]
	var b=PINS[4+k]
	var start=a+Vector2(23,0)
	var end=b-Vector2(23,0)
	for i in 25:
		var p=start.lerp(end,i/25.)
		var q=start.lerp(end,(i+.51)/25.)
		ln(p.x,p.y,q.x,q.y,fade(col,.82),1.75)

func inspect_cloth(t):
	draw_tex("needlebench25",0,0,W,H)
	var stage=t.stage
	var sample=g.time-demo
	var show=sample<3.86 and stage==0
	if 0 in t.v and 2 in t.v:
		for k in 2:
			var x=122.+k*426.
			var y=PINS[2+k*4].y
			ln(x,170,x,y,MINT,1.95)
			for h in [170.,y]:ln(x-9,h,x+9,h,MINT,2.4)
			rect(x-49,487,98,45,fade(DEEP,.94))
			center("84 cm" if k==0 else "74 cm",x-46,517,92,21,LIT,"mono")
	if 3 in t.v:
		for k in 2:
			var p=PINS[3+k*4]
			rect(p.x-53,p.y-71,103,39,fade(DEEP,.93))
			center("A  /  08" if k==0 else "B  /  17",p.x-51,p.y-43,99,19,SUN,"mono")
	for k in t.v:pair_line(k,MINT)
	if held!=-1 and anchor.distance_to(pointer)>8.:
		var p=PINS[held]
		ln(p.x,p.y,pointer.x,pointer.y,SUN,2.2)
	var hover=-1
	for i in 8:
		var p=PINS[i]
		var hot=false
		if stage==0:
			var span=[180,222,202,92][i%4]
			hot=hit("fabric:"+str(i),p.x-span*.5,p.y-42,span,84)
			if hot:hover=i
		pin(p,i,i%4 in t.v,hot or t.sel==i or held==i)
	if stage!=0:return
	if show:
		var a=PINS[0]
		var b=PINS[4]
		var frac=smoothstep(.52,2.37,sample) if g.cfg.motion else 1.
		var tip=a.lerp(b,frac)
		ln(a.x,a.y,tip.x,tip.y,SUN,3.)
		disc(tip.x,tip.y,10.,SUN)
		circle(tip.x,tip.y,27.,SUN,1.75)
		center("示范     /     从一条的肩扣拖到另一条的肩扣",102,112,738,20,SUN,"bold")
	elif hover>=0 or t.sel!=-1:
		var k=hover if hover>=0 else t.sel
		fit(("左样  " if k<4 else "右样  ")+NAMES[k%4]+"    /    "+("再选另一条围裙的同一处" if t.sel>=0 else "点击，或拖向另一条围裙"),139,116,683,20,SUN,"bold",0)
	if g.cfg.motion and g.time-lit<.58:
		var u=smoothstep(0.,.58,g.time-lit)
		ln(71,139+679*u,893,139+679*u,fade(MINT,sin(PI*u)),2.4)
func scan_entries(t,n):
	var set=n.desk25
	var voiced=set.get("sound",false)
	var listening=g.cfg.motion and g.time-lit<1.3 and voiced
	var stage=t.stage
	var hover=-1
	var example=g.time-demo
	var showing=example<3.86 and stage==0
	var item=-1
	var pts=[]
	var width=1164.
	var height=530.
	var x0=0.
	var base=113.
	if set.has("plate"):
		# The handheld tray is 16:9. Keep the two circular light chips round.
		width=975.
		height=549.
	if set.get("pieces",false):
		g.stage.night_shift().cloth_parts(Rect2(x0,base,width,height),set.get("outline",false))
	else:draw_tex(set.get("plate",n.bg),x0,base,width,height,Color(.845,.855,.88))
	gradient(0,base,width,131,DEEP,fade(DEEP,0.))
	gradient(0,489,width,154,fade(DEEP,0.),DEEP)
	if base+height>643.:rect(0,643,width,base+height-642.,DEEP)
	gradient(876,base,118,height,fade(DEEP,0.),DEEP,true)
	if width>994:rect(994,base,width-994,height,DEEP)
	if voiced:
		# The tape is a timestamped transcription. No synthesized speaker
		# is needed, and quiet play yields precisely the same evidence.
		rect(54,213,857,266,fade(DEEP,.79))
		ln(82,352,890,352,fade(PALE,.34))
		for i in 4:
			var x=172.+i*205.
			pts.append(Vector2(x,352))
			var row=set.items[i]
			center(str(row[3]).split("　")[0],x-91,268,182,18,LIT,"bold")
			var peaking=i in t.v and listening and i==t.v.back()
			for j in 41:
				var u=j/40.
				var height_bar=2.+sin(PI*u)*(10.+34.*absf(sin(j*2.73+i*.78)*sin(i+j*.478))) 
				var col=MINT if i in t.v else DIM
				if peaking and u<=(g.time-lit)/1.3:col=SUN
				ln(x-81.+j*4.,352-height_bar,x-81.+j*4.,352+height_bar,col,2.)
	else:
		for row in set.items:pts.append(Vector2(clampf(x0+row[0]*width,95.,892.),base+row[1]*height))
	for i in 4:
		var p=pts[i]
		var row=set.items[i]
		var hot=stage==0 and hit("source25:"+str(i),p.x-82,p.y-47,164,122)
		if hot:hover=i
		if showing and i==0:hot=true
		var chosen=i in t.v
		var ink=SUN if hot else MINT if chosen else PAPER
		pin(p,i,chosen,hot)
		var ty=p.y+(79. if voiced else 51.)
		rect(p.x-79,ty-26,158,37,fade(DEEP,.92))
		center(row[2],p.x-76,ty,152,20,ink,"bold")
	if showing:item=0
	elif hover>=0:item=hover
	elif not t.v.is_empty():item=t.v.back()
	if stage==0 and item>=0:
		var row=set.items[item]
		var p=pts[item]
		var start=p+Vector2(0,99 if voiced else 71)
		if start.y<604:
			ln(start.x,start.y,start.x,604,fade(SUN,.79),1.4)
			dia(start.x,604,4,SUN)
		if showing:
			var u=smoothstep(.0,1.15,example) if g.cfg.motion else 1.
			var spot=Vector2(485.,615.).lerp(p,u)
			disc(spot.x,spot.y,10.,SUN)
			circle(spot.x,spot.y,27.,SUN,1.6)
			fit("示范    /    移到光点上先读记录，点击保留，再点取消。",69,159,837,21,SUN,"bold")
		draw_text(item,row[2],row[3],true)
	elif stage==0:
		draw_text(-1,"声轨转写" if voiced else "智核取样","把指针移到现场的光点上，或按 Tab 查看内容。点击选择，再点一次取消。",false)
	else:
		draw_text(-1,"两份记录核对完毕",n.reveal,false)

func draw_text(i,label,value,live):
	var ink=SUN if live else MINT
	ln(70,615,907,615,fade(ink,.68),1.6)
	fit(("0"+str(i+1)+"   /   " if i>=0 else "")+label,75,665,767,24,ink,"heading")
	para(value,76,718,807,23,37,PAPER,"serif",4)
	
func batch(t):
	var reference=0 in t.v
	var length_ok=reference and 2 in t.v
	var tags=3 in t.v
	if t.stage==0:
		fit("两条留样    /    同一张纸样",1012,338,510,22,SUN,"bold")
		var notices=["两枚肩扣等高" if reference else "从哪儿开始量？",
		"左 84 厘米，右 74 厘米" if length_ok else "已找到下摆，还缺起点" if 2 in t.v else "两条在哪里结束？",
		"左 A 批，右 B 批" if tags else "哪处能读出布号？"]
		for r in 3:
			var y=387+r*45
			var done_now=PAIRS[r] in t.v
			dia(1020,y-7,6,MINT if done_now else LINE,done_now)
			fit(notices[r],1043,y,476,22,MINT if done_now else PALE)
	if tags and length_ok:
		var y=519. if t.stage==0 else 283.
		ln(1014,y,1525,y,LINE,1.6)
		fit("洗衣舱    /    全批 24 条",1015,y+36,298,20,SUN,"bold")
		right("洗前   →   洗后",1322,y+36,198,19,PALE)
		for k in 2:
			var dy=y+75+k*37
			fit(["A 批    01 – 16","B 批    17 – 24"][k],1014,dy,209,20,PAPER,"bold")
			right("84   →   84  cm" if k==0 else "84   →   74  cm",1255,dy,265,21,LIT if k==0 else SUN,"mono")

func reply(t,n):
	var x=1010.
	if t.cloth25=="a":
		batch(t)
	else:
		for j in 2:
			fit(n.desk25.items[t.v[j]][2],x+54,328+j*49,405,22,MINT,"heading")
			dia(x+25,320+j*49,7,MINT)
		ln(x+25,320,x+25,369,MINT,1.5)
	for j in 3:
		var y=443.+j*78.
		var hot=hit("interpret:"+str(j),x,y,514,67,t.stage==1 and not j in t.failed)
		var ink=RED if j in t.failed else MINT if t.stage==2 and t.checked==j else SUN if hot else PALE
		if hot or (t.checked==j and t.stage==2):gradient(x,y,504,67,fade(ink,.205),fade(ink,0.),true)
		ln(x,y+67,x+510,y+67,fade(ink,.36))
		txt(String.chr(65+j),x+8,y+41,19,ink,"mono")
		fit(n.answers[j],x+47,y+43,459,22,ink,"bold")
		if j in t.failed:ln(x+47,y+34,x+499,y+34,ink)
	if t.feedback!="":para(t.feedback,x+3,725,509,20,31,MINT if t.stage==2 else RED,"ui",3)
	elif t.stage==1:fit("哪一项有证据支持？",x+3,738,497,21,DIM)
	if t.stage==2:pill("mailpass","回复当事人    ›",x,811,514,57,true,true,21)

func draw(b,t):
	var n=b.doc
	var first=t.cloth25=="a"
	rect(0,0,W,H,DEEP)
	if first:inspect_cloth(t)
	else:scan_entries(t,n)
	var x=1012.
	var col=MINT
	fit("留港信箱    /    "+g.letters.rows[b.letter].title+"     ·     0%d"%[int(b.step)+1],x,138,514,19,col,"bold")
	fit(n.heading if t.stage==0 else "核对意见",x-2,192,529,34,PAPER,"heading")
	if t.stage>0:
		para(n.prompt,x,242,514,23,32,PAPER,"ui",2)
		reply(t,n)
		return
	var goal="在两条围裙上找相同部位，依次点选或拖线配对。比出衣长，再查织标。" if first else n.desk25.goal
	para(goal,x,239,506,21,32,PALE,"ui",3)
	var full=t.v.size()==expected(n).size()
	if first:batch(t)
	else:
		for j in 2:
			var y=350+j*147
			ln(x,y-33,x+517,y-33,LINE)
			if t.v.size()>j:
				var k=t.v[j]
				var record=n.desk25.items[k]
				txt("0%d  /  "%[j+1]+record[2],x,y,22,SUN,"heading")
				para(record[3],x,y+44.,498,20,32,PAPER,"serif",3)
			else:txt("0%d  /  选择一份记录"%[j+1],x,y,20,DIM)
	var tip="可以核对了。" if full else ("还缺一组比对。" if t.v.size()==2 else "选定一处后，点另一条围裙的同一处。") if first else "挑出能一起回答问题的两份记录。"
	if g.time-demo<3.86:tip="示范不会改变你的记录。"
	elif t.feedback!="":tip=t.feedback
	para(tip,x,685,514,20,30,RED if t.feedback!="" and g.time-demo>=3.86 else MINT,"ui",3)
	tag("tailor_demo","操作示范",x,759,143,43,g.time-demo<3.86,19)
	pill("mailundo","撤销",x+170,759,152,43,false,not t.undo.is_empty() or t.sel!=-1,19)
	pill("restartpost","重新核对",x+342,759,169,43,false,true,19)
	pill("readpost","调阅全批记录    ›" if first and not full else "核对证据    ›",x,815,511,57,full,true,22)
