extends "res://ui/ink.gd"
# Only the reader's working copy moves. Relative ticks never replace signed
# timestamps and every assertion must be grounded in an inspected source.
const EDGE=68.
const PITCH=76.
const SKY=Color("08132a")
const ICE=Color("9ebee7")
const HONEY=Color("ffc177")
var held=-1
var hand=Vector2.ZERO
var origin=Vector2.ZERO
var zero=.0
var paused=true
var frame_index=0

func active():
	return g.s.get("mode","")=="sort" and g.s.get("temp",{}).has("exposure25")

func init():
	held=-1
	zero=g.time
	paused=not g.cfg.motion
	frame_index=0
	if g.s.get("mode","")!="sort" or not g.flow.active().has("exposures"):return
	var t=g.s.temp
	if t.has("exposure25"):
		if t.exposure25.get("pause",-1)>=0:
			frame_index=t.exposure25.pause
			paused=true
		return
	# Carry partial pre-0.25 judgments forward. Ask for their sources once
	# the two missing frames have been recovered; do not invent citations.
	t.exposure25={"v":1,"picked":-1,"put":[-1,-1],"fixed":false,
			"view":-1,"links":[-1,-1,-1,-1,-1],"issue":-1}
	if t.selected<0:t.selected=int(t.order[0])
	t.memo=""

func gaps(a):
	var result=[]
	var present=[]
	for stamp in a.ticks.slice(0,-2):present.append(int(stamp))
	for i in a.ticks.size():
		if i not in present:result.append(i)
	return result

func solution(a):
	var holes=gaps(a)
	return [0,1] if int(a.ticks[-2])==holes[0] else [1,0]

func cited(a,i,source):
	for index in a.rows[i][1]:
		if int(index)==int(source):return true
	return false

func correct(a,m,t,i):
	return cited(a,i,m.links[i]) and int(t.slots[i])==int(g.flow.active().items[i][1])

func valid(s,b):
	if s.get("mode","")!="sort":return true
	var t=s.get("temp",{})
	if not b.has("exposures"):return not t.has("exposure25")
	var a=b.exposures
	if not t.get("order") is Array or not t.get("slots") is Array:return false
	if t.order.size()!=5 or t.slots.size()!=5 or t.get("selected",-2) not in range(-1,5):return false
	for i in 5:
		if i not in t.order or t.slots[i] not in [-1,0,1]:return false
	for key in a.sources:
		if not s.get("ev",{}).get(key,{}).get("note") is String:return false
	if not t.has("exposure25"):return true
	var m=t.exposure25
	if t.selected<0 or not m is Dictionary or m.get("v",0)!=1 or not m.get("fixed") is bool:return false
	if m.get("picked",-2) not in [-1,0,1] or m.get("view",-2) not in [-1,0,1,2]:return false
	if m.get("issue",-2) not in range(-1,5):return false
	if not m.get("pause",-1) is int or m.get("pause",-1) not in range(-1,12):return false
	if not m.get("put") is Array or m.put.size()!=2 or not m.get("links") is Array or m.links.size()!=5:return false
	for i in m.put:
		if i not in [-1,0,1] or (i>=0 and m.put.count(i)!=1):return false
	if m.fixed:
		if m.put!=solution(a) or m.picked!=-1:return false
	elif m.view!=-1 or m.issue!=-1 or m.links.count(-1)!=5:return false
	for i in 5:
		if m.links[i] not in [-1,0,1,2] or (m.links[i]!=-1 and t.slots[i]==-1):return false
	if m.issue>=0 and (m.issue!=t.selected or m.links[m.issue]<0):return false
	return true

func hint(deep=false):
	var t=g.s.temp
	var m=t.exposure25
	if not m.fixed:
		if deep:return "先找 +02 和 +04 之间空着的那格。拍摄时标是 +03 的那张该放在这里。另一格也按相邻的时标推。"
		return "最后收到的影像，拍摄时未必在最后。找到甲、乙各自的拍摄时标，把它们放回相邻两帧之间。点下方任一格可定格查看。"
	var a=g.flow.active().exposures
	var row=a.rows[t.selected]
	if deep:return "先查「"+a.tabs[int(row[1][0])]+"」。"+row[2]
	return "翻看右下角的原件。选能直接检验当前说法的那份，再判断现有证据是否足够。可以点上方序号回到前一问。"

func down(id,p):
	held=-1
	if id.begins_with("packet:") and not g.s.temp.exposure25.fixed:
		held=int(id.get_slice(":",1))
		origin=p
		hand=p

func move(p):
	if held>=0:hand=p

func drop(id,dest,p):
	var key=held
	held=-1
	if key>=0 and dest.begins_with("gap:") and not g.s.temp.exposure25.fixed:
		g.s.temp.exposure25.picked=key
		click(dest)
	elif id==dest:click(id)

func choose(t,m,i):
	t.selected=i
	m.view=int(m.links[i])
	m.issue=-1
	t.memo=""

func click(id):
	var t=g.s.temp
	var m=t.exposure25
	var b=g.flow.active()
	var a=b.exposures
	var kind=id.get_slice(":",0)
	var k=int(id.get_slice(":",1))
	if id=="explain25":
		g.guide.hint()
		return
	if kind=="inspectframe" and k in range(12):
		paused=true
		frame_index=k
		if not m.fixed and m.put==[-1,-1]:
			for idx in a.ticks.size():
				if int(a.ticks[idx])==k:frame_index=idx
		m.pause=frame_index
		return
	if id=="orbitplay":
		if paused:
			if not g.cfg.motion:frame_index=(frame_index+1)%12
			else:
				zero=g.time-frame_index*.48
				paused=false
		else:paused=true
		m.pause=frame_index if paused else -1
		return
	if id=="orbitrewind":
		zero=g.time
		frame_index=0
		paused=not g.cfg.motion
		m.pause=0 if paused else -1
		return
	if not m.fixed:
		if kind=="packet" and k in [0,1]:
			m.picked=k if m.picked!=k else -1
			t.memo=""
		elif kind=="gap" and k in [0,1]:
			if m.picked<0:
				if m.put[k]<0:t.memo="先选右边的补帧甲或乙，再点这个空位。"
				else:
					m.picked=m.put[k]
					m.put[k]=-1
					frame_index=0
					t.memo=""
			else:
				var old=m.put.find(m.picked)
				if old>=0:m.put[old]=m.put[k]
				m.put[k]=m.picked
				m.picked=-1
				t.memo=""
				paused=true
				frame_index=gaps(a)[k]
		elif id=="clear":
			m.picked=-1
			m.put.fill(-1)
			t.memo=""
			frame_index=0
			zero=g.time
			paused=not g.cfg.motion
		elif id=="submit":
			if -1 in m.put:t.memo="还有空位。两张补帧都放回去，才能按拍摄顺序回放。"
			elif m.put!=solution(a):
				paused=true
				frame_index=gaps(a)[0]
				m.pause=frame_index
				m.picked=-1
				g.cases.miss("光点在这一格跳了回去。比一比两边的时标，再交换甲、乙的位置。")
				return
			else:
				m.fixed=true
				m.picked=-1
				frame_index=0
				zero=g.time
				paused=not g.cfg.motion
				t.memo=""
				g.sound.fx("clue",.63)
		else:return
	elif kind=="item" and k in range(5):
		choose(t,m,k)
	elif kind=="leaf" and k in range(3):
		m.view=k
		if m.issue>=0:t.memo="已翻到另一份材料。请重新判断，确定后再提交。"
		else:t.memo=""
	elif kind=="judge" and k in [0,1] and m.view>=0:
		var j=t.selected
		m.links[j]=m.view
		t.slots[j]=k
		m.issue=-1
		t.memo=""
		for index in t.order:
			if int(m.links[index])<0:
				choose(t,m,int(index))
				break
	elif id=="submit":
		for index in t.order:
			var i=int(index)
			if m.links[i]<0:
				choose(t,m,i)
				t.memo="这句还缺依据。选一份原件，再决定它能不能支持这句话。"
				break
			if not correct(a,m,t,i):
				choose(t,m,i)
				m.issue=i
				g.cases.miss("换一份能直接检验这句话的材料。要查拍摄、姿态，还是时标？" if not cited(a,i,m.links[i]) else a.rows[i][2])
				return
		if -1 not in m.links:
			g.s.log.append(["原帧复核","已按拍摄时标还原十二帧。补发改变了接收顺序，钟差的原因仍需调查。",g.s.loc])
			g.cases.say_after(b.done)
			return
	else:return
	m.pause=frame_index if paused else -1
	g.sound.fx("tick",.44)
	g.reset_focus()
	g.checkpoint()

func pos(k):
	return Vector2(156.+65.9*k,460.-k*17.+.91*(k-5.5)*(k-5.5))

func track(a,m):
	if not m.fixed and m.put==[-1,-1]:return a.ticks
	var ticks=range(12)
	var holes=gaps(a)
	for i in 2:
		ticks[holes[i]]=int(a.ticks[10+m.put[i]]) if m.put[i]>=0 else -1
	return ticks

func orbit(a,m):
	if g.cfg.motion and not paused:frame_index=floori((g.time-zero)/.48)%12
	var sequence=track(a,m)
	var raw=not m.fixed and m.put==[-1,-1]
	var focus_=int(sequence[frame_index])
	gradient(EDGE,191,908,383,SKY,Color("17345a"))
	for n in 113:
		var x=84+fposmod(n*728.327,877.)
		var y=207+fposmod(n*n*73.17,351.)
		var z=.34+.64*fposmod(n*1.2734,1.)
		disc(x,y,z*1.45,fade(ICE,z*.76))
	# The common star field is stabilized. Independent attitude data is
	# still needed to test the attribution of the images.
	for p in [Vector2(208,267),Vector2(476,508),Vector2(742,397)]:
		ln(p.x-9,p.y,p.x+9,p.y,ICE)
		ln(p.x,p.y-9,p.x,p.y+9,ICE)
		disc(p.x,p.y,2.8,PAPER)
		circle(p.x,p.y,13,fade(ICE,.43))
	ln(112,519,939,519,fade(ICE,.4))
	for i in 12:
		var tick=int(sequence[i])
		if tick<0:continue
		var p=pos(tick)
		if i>0 and sequence[i-1]>=0:
			var prev=pos(int(sequence[i-1]))
			var back=sequence[i-1]>tick
			var c=RED if back else MINT
			g.draw_line(prev,p,fade(c,.94 if i<=frame_index else .26),2.1 if back else 1.4,true)
			if back:
				var mid=prev.lerp(p,.54)
				g.draw_line(mid,mid+Vector2(11,-9),c,2.,true)
				g.draw_line(mid,mid+Vector2(13,5),c,2.,true)
		var fill=HONEY if tick==int(a.ticks[10]) or tick==int(a.ticks[11]) else LIT
		disc(p.x,p.y,3.4,fill)
		if frame_index==i:
			ln(p.x,244,p.x,519,fade(fill,.28))
			ln(108,p.y,940,p.y,fade(fill,.21))
			circle(p.x,p.y,24,fade(fill,.39),1.)
			circle(p.x,p.y,14,fill,1.5)
			disc(p.x,p.y,6,PAPER)
			txt("+%02d"%tick,p.x-55 if tick>=9 else p.x+18,p.y-34,19,fill,"mono")
	corner(EDGE,191,908,383,ICE,16)
	txt("智核  /  星点对齐后的轨迹示意",95,231,18,ICE)
	right("收件顺序" if raw else "拍摄顺序" if m.fixed else "试排回放",732,231,209,19,HONEY if raw else MINT,"bold")
	txt("第 %02d 帧   /   "%(frame_index+1)+("等待补帧" if focus_<0 else "拍摄时标  +%02d"%focus_),99,554,19,PAPER,"bold")
	right("交叉标记为固定星点",622,554,314,17,ICE)
	var holes=gaps(a)
	for i in 12:
		var x=EDGE+i*PITCH
		var k=holes.find(i)
		var packet=int(m.put[k]) if k!=-1 else -1
		var blank=k!=-1 and packet==-1
		var chosen=k!=-1 and not m.fixed
		var slot=int(a.ticks[packet+10]) if packet!=-1 else i
		var hot=hit("gap:"+str(k) if chosen else "inspectframe:"+str(i),x,597,73,104)
		var col=HONEY if k!=-1 else ICE
		var pointed=(i==frame_index and not raw) or (raw and focus_==i and not blank)
		rect(x,597,72,104,fade(col,.23 if hot or pointed else .07))
		if hot or chosen or pointed:corner(x,597,72,104,col,11.,2.)
		if blank:
			center("?",x,645,72,29,HONEY,"bold")
			center("空位",x,685,72,17,HONEY)
		else:
			center(("甲" if packet==0 else "乙") if packet!=-1 else "%02d"%(i+1),x,626,72,17,col,"bold")
			disc(x+12+slot*4.4,662-slot*2.,3.1,col)
			center("+%02d"%slot,x,688,72,19,PAPER,"mono")
			if pointed:rect(x,696,72,4,col)
	tag("orbitrewind","从头看",EDGE,718,123,43,false,18)
	tag("orbitplay","下一帧" if not g.cfg.motion else ("继续" if paused else "暂停"),202,718,110,43,paused,18)
	fit("时标相对第一帧。每格代表一个拍摄间隔。",335,746,618,18,PALE)

func packet_card(k,x,y,stamp,selected,placed):
	rect(x,y,218,139,Color("102842"))
	if selected:rect(x,y,218,139,fade(HONEY,.16))
	corner(x,y,218,139,HONEY if selected else ICE,13,1.7)
	txt("补帧"+("甲" if k==0 else "乙"),x+16,y+31,19,HONEY,"bold")
	right("已放入" if placed else "待复位",x+103,y+30,99,16,PALE)
	for p in [Vector2(39,57),Vector2(94,98),Vector2(137,69)]:
		ln(x+p.x-5,y+p.y,x+p.x+5,y+p.y,ICE)
		ln(x+p.x,y+p.y-5,x+p.x,y+p.y+5,ICE)
	var pt=Vector2(x+27+stamp*14.,y+92-stamp*4.3)
	disc(pt.x,pt.y,4,HONEY)
	circle(pt.x,pt.y,10,fade(HONEY,.6))
	center("拍摄时标   +%02d"%stamp,x,y+126,218,19,PAPER,"bold")

func draw():
	var t=g.s.temp
	var m=t.exposure25
	var a=g.flow.active().exposures
	rect(0,84,W,816,fade(DEEP,.93))
	var sz=[20,22,24][int(g.cfg.size)]
	txt("26    /    观测复核",69,131,20,MINT,"bold")
	fit("画面恢复了。现在能确定什么？" if m.fixed else "回放里，光点为什么突然折返？",68,171,720,29,PAPER,"heading")
	pill("explain25","看示范",822,121,154,48,false,true,19)
	orbit(a,m)
	ln(1011,131,1011,752,LINE)
	var x=1045.
	if not m.fixed:
		txt("01    /    按拍摄时标复原",x,164,25,LIT,"bold")
		para("青隼发来十二帧影像。镇岳收到的最后两帧是补发的。它们原来是哪两格？",x,226,475,sz,35,PAPER,"ui",4)
		for k in 2:
			var xx=x+k*243.
			var hot=hit("packet:"+str(k),xx,365,218,139)
			packet_card(k,xx,365,a.ticks[10+k],m.picked==k or hot,k in m.put)
		para("拖到下方的空位，或先点一张，再点空位。点已放入的帧可以取回。",x,559,470,sz,34,PALE,"ui",4)
		para("原件已封存。这里移动的只是回放副本。",x,711,463,18,31,DIM,"ui",2)
		pill("clear","重排",x,795,147,60,false,true,20)
		pill("submit","核对顺序",x+167,795,295,60,true,true,21)
	else:
		var j=int(t.selected)
		txt("02    /    签发前复核",x,148,24,LIT,"bold")
		for k in 5:
			var index=int(t.order[k])
			var xx=x+94*k
			tag("item:"+str(index),"%02d"%(k+1),xx,176,82,42,index==j,19)
			if m.links[index]>=0:rect(xx,220,82,3,MINT if t.slots[index]==0 else HONEY)
		para(a.rows[j][0],x,268,476,sz+1,35,PAPER,"bold",3)
		txt("选一份依据",x,379,18,MINT,"bold")
		for i in 3:tag("leaf:"+str(i),a.tabs[i],x+i*156,396,146,44,m.view==i,18)
		if m.view>=0:
			var doc=g.s.ev[a.sources[m.view]]
			para(doc.note,x,483,471,sz-1,31,PAPER,"ui",5)
		else:para("翻看这三份材料，找出哪一份能检验上面的说法。",x,484,460,sz,34,PALE,"ui",3)
		for i in 2:
			var chosen=m.links[j]>=0 and m.links[j]==m.view and t.slots[j]==i
			pill("judge:"+str(i),["证据足够","尚不能确定"][i],x+i*237,668,224,58,chosen,m.view>=0,19)
		txt("已复核  %d / 5"%(5-m.links.count(-1)),x,833,19,PALE)
		pill("submit","提交复核",x+180,795,282,60,true,true,21)
	if t.memo!="":para(t.memo,EDGE,815,900,20,32,RED,"ui",2)
	else:fit("点下方各格能单独看一帧。需要帮助可随时看示范。" if not m.fixed else "已保留补发顺序和原始时标。点右上方的序号，可以重查某一问。",EDGE,833,907,19,DIM)
	if held>=0 and g.down!="" and origin.distance_to(hand)>7.:
		packet_card(held,hand.x-109,hand.y-70,a.ticks[10+held],true,false)
