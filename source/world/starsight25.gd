extends "res://ui/ink.gd"
# Two local plates with calibrated plate scale, from the same exposure
# window. The instrument removes pointing error only. It cannot name a star.
const C=Vector2(421,435)
const BLUE=Color("77dcff")
const GOLD=Color("ffd17a")
const START=3
const STEP=20
const RAY=Vector2(80,0)
const FIELD=[Vector2(-154,-42),Vector2(-89,-139),Vector2(-70,-25),Vector2(38,-119),Vector2(115,-37),Vector2(143,85),Vector2(21,149),Vector2(-104,87),Vector2(-20,40)]
const LIMIT=4
const TAGS=["甲","乙","丙","丁","戊","己","庚","辛","壬"]
const DELAYS=[4,8,8,12]
const RETURNS=[[1,1,3],[1,3,1],[1,1,3],[1,1,3]]
const SENT=[1,1,3]
var scratch=Vector2.ZERO
var origin=Vector2.ZERO
var dragging=false
var origin_time=-10.

func active():
	return g.s.get("mode","") in ["match","dial"] and g.s.temp.has("optical25") and g.flow.active().has("optical25")

func cancel():
	dragging=false
	origin_time=-10.

func reset(t,b):
	cancel()
	t.optical25={"shift_x":3,"shift_y":-2,"roll":START,"lock":false,"pick":-1} if b.type=="match" else {"echo":-1,"tested":false}

func valid(s,b):
	if s.get("mode","") not in ["match","dial"]:return true
	if not s.temp.has("optical25"):return true # 0.24 drafts stay on the original controls.
	if not b.has("optical25"):return false
	var v=s.temp.optical25
	if not v is Dictionary:return false
	if s.mode=="dial":
		if not v.get("tested") is bool or not v.get("echo") is int or v.echo not in range(-1,4):return false
		if not s.temp.get("n") is int or s.temp.n!=(0 if v.echo<0 else DELAYS[v.echo]):return false
		return not v.tested or correct(v.echo)
	for k in ["shift_x","shift_y","roll"]:
		if not v.get(k) is int or absi(v[k])>LIMIT:return false
	if not v.get("lock") is bool or not v.get("pick") is int or v.pick not in range(-1,9):return false
	if v.lock:return aligned(v)
	return v.pick==-1

func aligned(v):
	return v.roll==0 and v.shift_x==0 and v.shift_y==0

func correct(i):
	return i>=0 and i<RETURNS.size() and RETURNS[i]==SENT and DELAYS[i]==8

func hint(deep=false):
	var v=g.s.temp.optical25
	if v.has("echo"):
		if v.tested:return "核对右侧的发射和接收时刻。把这组记录存进调查日志。"
		if deep:return "找短、短、长的脉冲。去程 4 秒，还要留出 4 秒回来。"
		return "先比右上方发出的三段脉冲，再看哪组回波有足够时间走完来回。"
	if v.lock:
		if deep:return "看视野中心稍下方。左边的蓝圈与右边的金点还分着。"
		return "点一对仍然分开的蓝圈和金光。按方向键也能逐点检查。"
	if deep:
		if v.roll!=0:return "看外侧那排星。金点顺时针偏，就往左转，逆时针偏就往右转。先调到所有点都往同一边偏。"
		return "旋角合适了。把金点往%s%s移，让它们落进蓝圈。" % [("左" if v.shift_x>0 else "右") if v.shift_x else "",("上" if v.shift_y>0 else "下") if v.shift_y else ""] if not aligned(v) else "八颗星已经落进圈里，可以锁定。"
	return "用两端隔得最远的星定方向。拖动舟台的整张图，别把每颗星单独挪动。"

func offset(v):
	return Vector2(v.shift_x,v.shift_y)*STEP

func vector(i):
	return FIELD[i]+(RAY if i==8 else Vector2.ZERO)

func pt(i,v):
	return C+vector(i).rotated(deg_to_rad(v.roll*5.))+offset(v)

func down(id,p):
	dragging=id=="sky:plate" and p.distance_to(C)<=305.
	if dragging:
		origin=p
		scratch=offset(g.s.temp.optical25)

func move_to(p):
	if not dragging:return
	var v=g.s.temp.optical25
	var step=((scratch+p-origin)/STEP).round().clamp(Vector2(-LIMIT,-LIMIT),Vector2(LIMIT,LIMIT))
	if offset(v)!=step*STEP:
		v.shift_x=int(step.x)
		v.shift_y=int(step.y)
		g.s.temp.memo=""
		g.sound.fx("tick",.26)

func release(id,dest,p):
	if dragging:
		move_to(p)
		dragging=false
		g.checkpoint()
	elif id==dest:click(id)

func key(code):
	var v=g.s.temp.optical25
	if code==KEY_HOME:
		g.activate("sky:reset")
		return true
	if v.has("echo"):
		if code in [KEY_LEFT,KEY_RIGHT]:
			g.activate("echo:"+str(posmod((0 if v.echo<0 and code==KEY_LEFT else v.echo)+(1 if code==KEY_RIGHT else -1),4)))
			return true
		return false
	var keys={KEY_LEFT:"w",KEY_UP:"n",KEY_RIGHT:"e",KEY_DOWN:"s",KEY_Q:"ccw",KEY_E:"cw"}
	if not keys.has(code):return false
	if v.lock:
		var back=code in [KEY_UP,KEY_LEFT,KEY_Q]
		g.activate("ref:"+str(posmod((0 if v.pick==-1 and back else v.pick)+(-1 if back else 1),9)))
	else:g.activate("sky:"+keys[code])
	return true

func click(id):
	var t=g.s.temp
	var v=t.optical25
	if id=="sky:reset":
		reset(t,g.flow.active())
		t.memo=""
		t.n=0
	elif v.has("echo"):
		if id in ["echo:0","echo:1","echo:2","echo:3"]:
			v.echo=int(id.right(1))
			v.tested=false
			t.n=DELAYS[v.echo]
			origin_time=g.time
			t.memo=""
		elif id=="submit":
			if v.echo<0:t.memo="点左边的一组接收记录，核对脉冲和时间。"
			elif RETURNS[v.echo]!=SENT:t.memo="时间接近，但中间那段太长。再看发射时的三段脉冲。"
			elif t.n<8:t.memo="信号刚到近标，来得及返回吗？"
			elif t.n>8:t.memo="按这次延迟，反射物得在 180 万千米外。再查同样波形的回波。"
			elif not v.tested:
				v.tested=true
				t.memo=""
				origin_time=g.time
			else:
				g.s.log.append(["仪器复核","北台发射，副天线接收。脉冲短、短、长，往返约 8 秒，单程约 120 万千米。",g.s.loc])
				g.cases.say_after(g.flow.active().done)
				return
		else:return
	elif id=="submit":
		if not v.lock:
			if aligned(v):
				v.lock=true
				t.memo=""
				g.reset_focus()
			elif v.roll!=0:t.memo="两端的星偏得不一样。把舟台图转一点，再看两头。"
			else:t.memo="几颗星都朝同一个方向偏了。拖动整张图，把金点送进蓝圈。"
		elif v.pick<0:t.memo="点一下叠不上的光点，看看它在两台之间偏了多少。"
		elif v.pick!=8:t.memo="这枚金点正好落在蓝圈里。换个角度看，哪一对还分着？"
		else:
			g.s.log.append(["双台叠图","八颗远星重合，余下一点向东偏约 0.29°。横向基线约六千公里，估距约 120 万千米。",g.s.loc])
			g.cases.say_after(g.flow.active().done)
			return
	elif id=="sky:free" and v.lock:
		v.lock=false
		v.pick=-1
		t.memo=""
	elif v.lock:
		if not id.begins_with("ref:") or id.get_slice(":",1) not in ["0","1","2","3","4","5","6","7","8"]:return
		v.pick=int(id.get_slice(":",1))
		t.memo=""
	else:
		match id:
			"sky:w":v.shift_x=maxi(-LIMIT,v.shift_x-1)
			"sky:e":v.shift_x=mini(LIMIT,v.shift_x+1)
			"sky:n":v.shift_y=maxi(-LIMIT,v.shift_y-1)
			"sky:s":v.shift_y=mini(LIMIT,v.shift_y+1)
			"sky:ccw":v.roll=maxi(-LIMIT,v.roll-1)
			"sky:cw":v.roll=mini(LIMIT,v.roll+1)
			_:return
		t.memo=""
	if t.memo!="":g.sound.fx("paper",.49)
	else:g.sound.fx("link" if id=="submit" else "tick",.54)
	g.checkpoint()

func plate(v,tm):
	var count=0
	if not v.lock:hit("sky:plate",126,140,590,590)
	for j in 3:circle(C.x,C.y,76.+j*84.,fade(BLUE,.13),1.2)
	for j in 48:
		var vec=Vector2.RIGHT.rotated(j*TAU/48.)
		var a=C+vec*292.
		var b=C+vec*(281. if j%4==0 else 287.)
		ln(a.x,a.y,b.x,b.y,fade(BLUE,.6 if j%4==0 else .34),1.7)
	for j in 99:
		var pos=C+Vector2(277.*sqrt(fposmod(j*.731,.996)),0).rotated(j*3.913)
		disc(pos.x,pos.y,1.2+.37*cos(j*.47),fade(BLUE,.38+.15*sin(tm+j)))
	if v.lock and v.pick>=0:
		var a=C+FIELD[v.pick]
		var b=pt(v.pick,v)
		ln(a.x,a.y,b.x,b.y,PAPER,1.7)
		corner(a.x-27,a.y-27,54.+b.x-a.x,54.,MINT,10.,2.1)
	for i in 9:
		var a=C+FIELD[i]
		var p=pt(i,v)
		var close=p.distance_to(a)<3.5
		if close:count+=1
		if v.lock:
			if hit("ref:"+str(i),a.x-31,a.y-31,p.x-a.x+62,62):circle(a.x,a.y,24.,SUN)
			txt(TAGS[i],a.x-8,a.y+49,17,PALE)
		circle(a.x,a.y,14.,MINT if close else BLUE,2.25)
		for x in [-1,1]:ln(a.x+x*15.,a.y,a.x+x*21.,a.y,BLUE,1.6)
		disc(a.x,a.y,2.7,BLUE)
		var r=5.+1.4*cos(i)
		disc(p.x,p.y,r+7.,fade(GOLD,.15+.04*sin(tm+i)))
		dia(p.x,p.y,r+1.5,GOLD)
		ln(p.x,p.y-r-4.,p.x,p.y+r+4.,GOLD,2.1)
		disc(p.x,p.y,2.5,PAPER)
	txt("01   /   双台叠图",915,194,24,BLUE,"bold")
	right("北台  +  舟台     21:16:00",1112,194,348,20,PALE)
	ln(915,214,1460,214,LINE)
	circle(931,256,10.,BLUE,2.)
	txt("北台  ·  固定",957,264,22,BLUE)
	dia(1206,256,8.,GOLD)
	txt("舟台  ·  "+("已锁定" if v.lock else "可移动"),1232,264,22,GOLD)
	if not v.lock:
		txt("重合",916,339,20,PALE)
		for j in 8:
			dia(1031+31*j,331,9.,MINT if j<count else LINE,j<count)
		right("%d  /  8"%count,1304,344,154,32,PAPER,"bold")
		txt("转动舟台图",915,414,22,PALE)
		pill("sky:ccw","Q   左转",1100,376,166,56,false,v.roll>-4,21)
		pill("sky:cw","E   右转",1284,376,166,56,false,v.roll<4,21)
		txt("平移",915,494,22,PALE)
		for j in 4:
			pill("sky:"+["w","e","n","s"][j],["左","右","上","下"][j],1100+j*90,456,80,55,false,[v.shift_x>-4,v.shift_x<4,v.shift_y>-4,v.shift_y<4][j],22)
		txt("拖动左侧星图，或用方向键微调。",916,558,20,MINT)
	else:
		txt("八颗参照星已重合",916,344,29,PAPER,"bold")
		if v.pick<0:
			para("找到还分开的蓝圈和金点。点一下它们，量量相差多少。",916,415,539,23,38,MINT)
		else:
			var angle=pt(v.pick,v).distance_to(C+FIELD[v.pick])*.29/80.
			txt("光点   "+TAGS[v.pick],916,407,23,BLUE)
			right("偏移   %.2f°"%angle,1160,407,290,25,GOLD,"bold")
			if angle>.01:
				txt("两台横向间隔约 6,000 千米",916,467,22,PALE)
				txt("智核估距     约 120 万千米",916,514,26,MINT,"bold")
			else:txt("在误差范围内，两台看到的位置相同。",916,467,22,PALE)
		txt("方向键逐点检查    /    也可直接点选",916,560,20,DIM)
	foot("重新调图" if v.lock else "复位","sky:free" if v.lock else "sky:reset","记录偏移" if v.lock else "锁定参照",("再查同一方向的回波，检验这个距离。" if v.pick==8 else "选中你想量的光点。") if v.lock else "先看几颗星连成的形状。若两端偏向不同的方向，先旋转。")

func pulses(x,y,seq,col,size):
	var pos=x
	for width in seq:
		ln(pos-9.*size,y,pos,y,fade(col,.75),2.)
		ln(pos,y,pos,y-23*size,col,2.)
		ln(pos,y-23*size,pos+width*15.*size,y-23*size,col,2.5)
		pos+=width*15.*size
		ln(pos,y-23*size,pos,y,col,2.)
		pos+=9.*size
	ln(pos-9.*size,y,pos+12.*size,y,fade(col,.75),2.)

func show_echo(v,tm):
	center("副天线   /   分频接收",205,245,433,22,BLUE,"bold")
	for j in 4:
		var y=299.+84.*j
		var select=v.echo==j
		var hot=hit("echo:"+str(j),188,y-37,465,74)
		var color=GOLD if select else (PAPER if hot else BLUE)
		if select or hot:
			rect(194,y-34,453,68,fade(color,.11))
			corner(194,y-34,453,68,color)
		txt(TAGS[j],213,y+8,22,color,"bold")
		pulses(279,y+14,RETURNS[j],color,1.43)
		txt("21:16:%02d"%DELAYS[j],475,y+7,24,color,"mono")
	center("校时误差   ± 0.2 秒",250,637,342,20,PALE)
	txt("02   /   检验回波",916,194,24,BLUE,"bold")
	right("北台发射     21:16:00",1130,194,330,20,PALE)
	ln(916,215,1460,215,LINE)
	txt("发射波形",916,280,22,PALE)
	pulses(1110,282,SENT,GOLD,1.65)
	right("短  短  长",1290,280,170,21,GOLD)
	txt("视差估距  ≈  120 万千米",916,354,23,PAPER)
	txt("光速  ≈  30 万千米 / 秒",916,397,22,PALE)
	var left=942.
	var w=481.
	ln(left,462,left+w,462,LINE,2.)
	ln(left,484,left+w,484,LINE,2.)
	arrow(left+w*.59,462,BLUE,.82)
	arrow(left+w*.41,484,GOLD,.82,true)
	for j in 2:
		circle(left+w*j,473,16,BLUE if j==0 else GOLD,1.8)
		disc(left+w*j,473,5,PAPER)
		center(["北台","近标"][j],left+w*j-39,528,78,18,PALE)
	if v.echo>=0:
		var elapsed=minf(float(DELAYS[v.echo]),fposmod(maxf(.0,g.time-origin_time)*3.,maxf(8.,DELAYS[v.echo])+2.)) if g.cfg.motion and origin_time>=0. else float(DELAYS[v.echo])
		var here=clampf(elapsed/4.,.0,2.)
		for j in 2:
			var start=left+w*j
			var y=462+22*j
			var edge=start+w*(1.-2.*j)*clampf(here-j,.0,1.)
			var col=BLUE if j==0 else GOLD
			ln(start,y,edge,y,col,2.5)
			if here>=j and here<=j+1:disc(edge,y,6.,PAPER)
		center("记录 %s    /    延迟  %d  秒"%[TAGS[v.echo],DELAYS[v.echo]],1008,550,358,22,LIT,"bold")
	foot("清除","sky:reset","保存测量" if v.tested else "检验回波","波形和往返时间都吻合。测距与双台观测相符。" if v.tested else "点选一组接收记录。先看脉冲长短，再算光走一个来回要多久。")

func foot(left,id,label,help):
	var t=g.s.temp
	ln(916,581,1460,581,LINE)
	para(t.memo if t.memo!="" else help,916,619,543,21,31,SUN if t.memo!="" else PAPER,"ui",2)
	pill(id,left,916,678,191,57,false,true,20)
	pill("submit",label,1134,678,327,57,true,true,22)

func draw():
	draw_tex("porteyepiece25",0,0,W,H)
	var v=g.s.temp.optical25
	if v.has("echo"):show_echo(v,g.time)
	else:plate(v,g.time if g.cfg.motion else 0.)
