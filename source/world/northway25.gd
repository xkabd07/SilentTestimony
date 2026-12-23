extends "res://ui/ink.gd"

# Public fixtures 14..27 seen in 039. The two unserved stops are chosen by
# the player. Neither the hidden-route budget nor the transit fund is spent.
const WORKING=[14,19,27]
const CRITICAL={15:"坡口",18:"接驳点",20:"转弯",23:"接驳点",26:"坡口"}
const LAMP=Color("ffde9e")
const BRASS=Color("cb9270")
const INSET=Color("123045")
const A=14
const Z=27
const STOCK=9
var test_started=-1.
var test_mode=false

func active():
	return g.s.get("mode","")=="argue" and g.flow.active().has("north25")

func reset():
	test_started=-1.
	test_mode=false

func valid(s,b):
	if s.get("mode","") not in ["talk","argue"]:return true
	var t=s.get("temp",{})
	if not t is Dictionary:return false
	if not b.has("north25"):return not t.has("lamps25")
	var lamps=t.get("lamps25",[])
	if not lamps is Array or lamps.size()>STOCK:return false
	var used=WORKING.duplicate()
	for j in lamps:
		if not j is int or j<A or j>Z or j in used:return false
		used.append(j)
	return t.get("memo","") is String

func lit(arr,n):
	return n in WORKING or n in arr

func missing(arr):
	var no=[]
	for j in range(A,Z+1):
		if not lit(arr,j):no.append(j)
	return no

func protected(arr,n):
	return lit(arr,n) or (not CRITICAL.has(n) and lit(arr,n-1) and lit(arr,n+1))

func reason(arr):
	for j in CRITICAL:
		if not lit(arr,j):return "%d 号是%s，侧面来的光照不到脚下。这里得装一盏。"%[j,CRITICAL[j]]
	for n in range(A+1,Z):
		if not lit(arr,n) and not lit(arr,n+1):
			return "%d 和 %d 号之间太暗了。直路可以借光，但不能让两盏挨着熄。"%[n,n+1]
	if arr.size()<STOCK:return "还有 %d 个灯芯。能再照亮一截路，别把今天的活全留给下一班。"%(STOCK-arr.size())
	return ""

func description(no):
	return "北道 %d、%d 号灯列入下批。五处坡口、转弯和接驳点已安排换灯。"%[no[0],no[1]]

func hint(deep):
	if deep:return "一种排法是让 16 和 24 号等下一批。14、19、27 号本来就亮着，其余都装上。"
	return "先看橙色地标。剩下的直路上，想让一盏灯停着，得让它两边都亮。"

func click(id):
	var t=g.s.temp
	if not t.has("lamps25"):t.lamps25=[]
	var arr=t.lamps25
	var b=g.flow.active()
	if id.begins_with("bulb:"):
		var j=int(id.get_slice(":",1))
		if j<A or j>Z:return
		t.memo=""
		reset()
		if j in WORKING:t.memo="%d 号已经修好，不占这一批灯芯。"%j
		elif j in arr:
			arr.erase(j)
			g.sound.fx("tick",.54)
		elif arr.size()>=STOCK:t.memo="九个灯芯都用上了。先点一盏刚装的灯，把灯芯取回来。"
		else:
			arr.append(j)
			g.sound.fx("link",.47,1.+(j-A)*.018)
	elif id=="wayclear":
		reset()
		t.memo=""
		arr.clear()
	elif id=="waytest":
		test_mode=not test_mode
		test_started=g.time
		t.memo=""
		g.sound.fx("scan",.43)
	elif id=="arg:2":
		t.memo=reason(arr)
		if t.memo=="":
			var no=missing(arr)
			g.s.log.append(["工务回执",description(no),g.s.loc])
			g.s.flags["050.north_wait25"]=no[0]*100+no[1]
			reset()
			g.cases.say_after(b.options[b.answer].lines)
			return
		test_mode=true
		test_started=g.time
		g.sound.fx("fault",.45)
	elif id in ["arg:0","arg:1"]:
		# Let the player query alternative funding without silently removing
		# repairs or adding a strike against a later judicial request.
		var i=int(id.right(1))
		if i not in t.used:t.used.append(i)
		t.memo=""
		reset()
		g.flow.talk(b.options[i].lines,"cases")
	else:return
	g.checkpoint()

func key(code):
	if code==KEY_R:g.activate("waytest")
	elif code==KEY_HOME:g.activate("wayclear")
	elif code in [KEY_1,KEY_2,KEY_3,KEY_4]:return true
	else:return false
	return true

func point(j):
	var x=122.+(j-A)*104.
	var y=465.-61.*sin((j-A)*PI/6.5)-23.*cos((j-A)*PI/3.25)
	return Vector2(x,y)

func beam(p,on,color):
	var x=p.x
	var y=p.y
	if on:
		var a=fade(color,.28)
		var b=fade(color,.03)
		g.draw_polygon(PackedVector2Array([Vector2(x-12,y-76),Vector2(x+12,y-76),Vector2(x+117,y+8),Vector2(x-117,y+8)]),PackedColorArray([a,a,b,b]))
	disc(x,y-76,30,fade(color,.09 if on else 0.))
	ln(x,y-74,x,y-9,INSET,8.)
	ln(x,y-74,x,y-9,BRASS,2.)
	for side in [-1,1]:
		var end=Vector2(x+22*side,y-100)
		poly([Vector2(x,y-77),Vector2(x+20*side,y-84),end,Vector2(x+9*side,y-96)],color if on else INSET)
		ln(x,y-78,end.x,end.y,color,1.8)
		ln(end.x,end.y,x+20*side,y-83,color,1.3)
	dia(x,y-96,7,color,on)
	ln(x-18,y-74,x+18,y-74,color,3.)
	disc(x,y-74,4,LIT if on else DIM)

func draw():
	var t=g.s.temp
	var arr=t.get("lamps25",[])
	var night=test_mode
	var shade=Color("505989") if night else Color("9195ab")
	photo("northroad25",Rect2(0,0,W,H),shade,1.016)
	gradient(0,0,W,333,fade(DEEP,.99),fade(DEEP,.15))
	gradient(0,260,W,471,fade(DEEP,.17),fade(DEEP,.94))
	txt("北道    /    夜班车试行" if night else "北道    /    排灯",85,146,30,PAPER,"heading")
	txt("橙色标记处必须有灯。直路缺一盏，两边都亮就能借光。",85,191,22,PALE)
	right("剩余灯芯   %d  /  9"%(9-arr.size()),1166,144,334,23,LAMP,"bold")
	for i in 9:
		dia(1241.+i*30,181,9,LAMP if i<9-arr.size() else DIM,i<9-arr.size())
	var path=PackedVector2Array()
	for j in range(A,Z+1):path.append(point(j))
	g.draw_polyline(path,Color("09111f"),60.,true)
	g.draw_polyline(path,Color("294054"),55.,true)
	for j in range(A,Z):
		var a=point(j)
		var b=point(j+1)
		var tint_a=fade(LAMP,.5) if lit(arr,j) else fade(LAMP,.14)
		var tint_b=fade(LAMP,.5) if lit(arr,j+1) else fade(LAMP,.14)
		if not lit(arr,j) and not lit(arr,j+1):
			tint_a=fade(RED,.37) if night else fade(DEEP,.66)
			tint_b=tint_a
		var d=Vector2(0,25)
		g.draw_polygon(PackedVector2Array([a-d,b-d,b+d,a+d]),PackedColorArray([tint_a,tint_b,tint_b,tint_a]))
		g.draw_dashed_line(a,b,fade(PALE,.61),2.,8.)
	for j in range(A,Z+1):
		var p=point(j)
		var on=lit(arr,j)
		var fixed=j in WORKING
		var c=MINT if fixed else LAMP if on else PALE
		var ok=protected(arr,j)
		var hot=hit("bulb:"+str(j),p.x-46,p.y-117,92,211)
		if hot:corner(p.x-44,p.y-118,88,210,PAPER,13.,2.)
		beam(p,on,c)
		if CRITICAL.has(j):
			poly([p+Vector2(0,-152),p+Vector2(-7,-165),p+Vector2(7,-165)],SUN)
			center(CRITICAL[j],p.x-47,p.y-125,94,20,SUN,"bold")
		disc(p.x,p.y,8,c if on else DEEP)
		circle(p.x,p.y,9,c,1.6)
		center(str(j),p.x-44,p.y+57,88,24,c,"mono")
		var label="原有" if fixed else "已装" if on else "借光" if ok else "过暗" if night else "待修"
		center(label,p.x-46,p.y+86,92,18,RED if night and not ok else c)
	if night:
		var f=fposmod((g.time-test_started)*2.25,14.) if g.cfg.motion else 13.
		var ix=mini(12,floori(f))
		var pos=point(A+ix).lerp(point(A+ix+1),minf(1.,f-ix))
		var bearing=(point(A+ix+1)-point(A+ix)).angle()
		g.draw_set_transform(pos,bearing)
		rect(-28,-13,56,26,PAPER)
		rect(-18,-10,28,20,INSET)
		rect(15,-10,7,20,INSET)
		for dy in [-8,8]:disc(27,dy,3,SUN)
		g.draw_set_transform(Vector2.ZERO)
	rect(0,639,W,261,fade(DEEP,.94))
	var gaps=missing(arr)
	var msg="点灯号装灯芯，再点一次取回。青色的三盏已修好，不占预算。"
	if night:msg=reason(arr)
	if not night and arr.size()==9:msg="本次暂缓    %d、%d 号。按 R 试车，看路上还有没有暗段。"%[gaps[0],gaps[1]]
	if msg=="" and gaps.size()==2:msg="夜班车可以全程通行。候修单留给 %d、%d 号。"%[gaps[0],gaps[1]]
	if t.memo!="":msg=t.memo
	para(msg,88,687,942,21,32,RED if t.memo!="" else PALE,"ui",2)
	pill("waytest","R   回到傍晚" if night else "R   试跑夜班车",1077,658,236,61,night)
	pill("wayclear","取回全部",1330,658,182,61)
	ln(89,746,1511,746,LINE)
	txt("另问会计",90,809,19,DIM)
	pill("arg:0","按墓主人数拨款？",225,770,237,62)
	pill("arg:1","能借托管费吗？",476,770,228,62)
	pill("arg:2","提交北道安排",1150,770,363,62,true,true,22)
