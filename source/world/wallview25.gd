extends "res://ui/ink.gd"
# The map is a reconstruction from the two deposition sheets. No guessed
# event behind a wall is ever rendered, even when testing a wrong station.
const PAPER_BLUE=Color("0c203d")
const TEAL=Color("71eddd")
const HONEY=Color("ffcc7e")
const EDGE=Color("9dbde1")
const POSTS=[Vector2(931.,371.),Vector2(1224.,462.),Vector2(1432.,379.)]
const BAR=[Vector2(1105.,306.),Vector2(1105.,426.),Vector2(1344.,306.),Vector2(1344.,526.)]
const DOORS=[Vector2(820.,306.),Vector2(1520.,306.),Vector2(1520.,526.),Vector2(820.,526.)]
const NAMES=["湛楠","褚叶"]
const EVIDENCE=["我站在门外的黄线后，见她往回走。","我在教具间。孩子先走，我跟在后面。"]
const IDS=["writ:post0","writ:post1","writ:post2","writ:view0","writ:view1"]
const SIGNS=["甲","乙","丙"]
const BASIS=["站在黄线后，才看得见芙蕾从侧廊折返。","褚老师当时还在教具间，走到拐角就被墙挡住了。"]
const RULE=[1,0]
func state_ok(a):
	return a is Array and a.size()==3 and typeof(a[0])==TYPE_INT and typeof(a[1])==TYPE_INT and typeof(a[2])==TYPE_INT and a[0] in [-1,0,1,2] and a[1] in [-1,0,1,2] and a[2] in [0,1]
func next(t):
	var a=t.get("watch25",[-1,-1,0])
	for j in 2:
		if a[j]!=RULE[j]:return IDS[3+j] if j!=a[2] else IDS[RULE[j]]
	return ""
func ready(t):
	return -1 not in t.get("watch25",[-1,-1,0])
func issue(t):
	var a=t.get("watch25",[-1,-1,0])
	for j in 2:
		if a[j]<0:return "选「"+NAMES[j]+"」，再点图中甲、乙、丙之一，标出这位老师最初站的地方。"
	if a[0]==a[1]:return "两人分头带队，起初站在同一处吗？重新看两份证词。"
	if 2 in a.slice(0,2):return "丙在深门里面。哪位老师说过自己进了深门？"
	for j in 2:
		if a[j]!=RULE[j]:return BASIS[j]
	return ""
func tap(t,id):
	if id not in IDS:return false
	var n=IDS.find(id)
	var a=t.get("watch25",[-1,-1,0]).duplicate()
	if n>2:a[2]=n-3
	else:
		t.undo25={"which":int(t.selected),"slots":t.slots.duplicate(),"watch25":a.duplicate()}
		var j=int(a[2])
		a[j]=n
		if a[1-j]<0:a[2]=1-j
	t.watch25=a
	t.memo=""
	g.sound.fx("tick",.64)
	g.checkpoint()
	return true

func blocked(a,q):
	for i in [0,2]:
		if Geometry2D.segment_intersects_segment(a,q,BAR[i],BAR[i+1])!=null:return true
	return false
# Each visible region has one straight shadow edge from the jamb.
# Project it once. Use the actual wall endpoints, with no angular gaps.
var fields=[]
func view_field(index,col):
	if fields.is_empty():
		var l=BAR[1].direction_to(POSTS[0])
		var r=BAR[1].direction_to(POSTS[1])
		var a=BAR[1]+l*((BAR[2].x-BAR[1].x)/l.x)
		var b=BAR[1]+r*((DOORS[0].x-BAR[1].x)/r.x)
		fields=[
			PackedVector2Array([DOORS[0],BAR[0],BAR[1],a,BAR[3],DOORS[3]]),
			PackedVector2Array([b,BAR[1],BAR[0],BAR[2],BAR[3],DOORS[3]]),
			PackedVector2Array([BAR[2],DOORS[1],DOORS[2],BAR[3]])]
	g.draw_colored_polygon(fields[index],fade(col,.154))
func map_display(t):
	var m=t.get("watch25",[-1,-1,0])
	var selected=int(m[2])
	var station=int(m[selected])
	var tt=g.time if g.cfg.motion else .0
	var c=[TEAL,HONEY][selected]
	var temporary=-1
	for ix in 2:
		var x=819+219*ix
		var color=[TEAL,HONEY][ix]
		var who=NAMES[ix]+"   "+(SIGNS[int(m[ix])] if m[ix]>=0 else "未定位")
		pill(IDS[ix+3],who,x,202.,199.,58.,selected==ix,true,23)
		if selected==ix:ln(x+22,269,x+173,269,color,2.2)
	pill("writ:review","翻看原件",1327.,202.,191.,57.)
	rect(804,287,735,326,fade(PAPER_BLUE,.96))
	for i in 24:
		ln(820+30*i,306,820+30*i,526,fade(EDGE,.126))
	for i in 8:ln(820,306+30*i,1520,306+30*i,fade(EDGE,.126))
	for k in 3:
		var p=POSTS[k]
		if hit(IDS[k],p.x-52,p.y-37,104,74):temporary=k
	if temporary>=0:station=temporary
	if station<0:station=int(m[1-selected]);c=[HONEY,TEAL][selected]
	if station>=0:view_field(station,c)
	for j in 4:g.draw_line(DOORS[j],DOORS[(j+1)%4],fade(EDGE,.86),2.,true)
	for j in [0,2]:
		g.draw_line(BAR[j],BAR[j+1],PAPER_BLUE,14.,true)
		g.draw_line(BAR[j],BAR[j+1],PAPER if j==0 else Color("ffc4b5"),7.,true)
	for k in 10:ln(1181+13*k,425,1190+13*k,425,HONEY,3.)
	for k in 4:ln(843.,444+19*k,883.,444+19*k,fade(EDGE,.53),2.)
	txt("教具间",847,335,19,PAPER,"bold")
	txt("侧廊",1119,335,19,PAPER,"bold")
	txt("深门内",1387,493,19,PAPER,"bold")
	txt("黄线",1221,411,18,HONEY,"bold")
	var turn=Vector2(1267,353)
	g.draw_line(turn+Vector2(33,0),turn-Vector2(35,0),PAPER,2.,true)
	ln(1290,346,1300,353,PAPER,2.)
	ln(1290,360,1300,353,PAPER,2.)
	txt("折返处",1126,383,18,PAPER,"bold")
	if station>=0:
		var p=POSTS[station]
		var dark=blocked(p,turn)
		var goal=turn
		if dark:
			for ix in [0,2]:
				var cp=Geometry2D.segment_intersects_segment(p,goal,BAR[ix],BAR[ix+1])
				if cp!=null:goal=cp
		g.draw_line(p,goal,fade(c,.84),2.,true)
		disc(goal.x,goal.y,5.,HONEY if dark else TEAL)
		circle(goal.x,goal.y,9.+2.*sin(4.*tt),c,1.7)
		var preview="预览" if temporary>=0 and temporary!=m[selected] else "站位"
		txt(preview+" "+SIGNS[station]+("    视线被挡" if dark else "    看见折返处"),846,559,19,c,"bold")
	else:txt("点甲、乙、丙中任一处，试试能看见哪儿。",844,559,19,EDGE)
	for k in 3:
		var p=POSTS[k]
		var col=TEAL if m[0]==k else HONEY if m[1]==k else EDGE
		disc(p.x,p.y,24.,PAPER_BLUE)
		circle(p.x,p.y,25.,col,3.2 if k==temporary else 1.73)
		if k==temporary:circle(p.x,p.y,30.,col,1.)
		center(SIGNS[k],p.x-19.,p.y+7.,38.,22,col,"bold")
		var word="两人" if m[0]==k and m[1]==k else NAMES[0] if m[0]==k else NAMES[1] if m[1]==k else ""
		if word!="":txt(word,p.x+32.,p.y+8.,17,col,"bold")
	fit(NAMES[selected]+"   “"+EVIDENCE[selected]+"”",824,602,694,22,[TEAL,HONEY][selected],"bold",0)

func show_demo(start):
	var age=fposmod(g.time-start,7.) if g.cfg.motion else 5.
	rect(0,76,1600,824,fade(PAPER_BLUE,.965))
	txt("示范    /    谁看见走廊里的灯？",180,219,33,PAPER,"heading")
	txt("先选一个人，再点他当时站的地方。亮起的部分就是他能看见的范围。",182,277,24,EDGE)
	var x=391+636*smoothstep(1.,3.2,age)
	ln(778.,334.,778.,562.,PAPER,9.)
	disc(1302.,423.,22.,HONEY)
	circle(1302.,423.,37.,HONEY,1.6)
	txt("走廊灯",1263.,502.,23,HONEY,"bold")
	disc(x,423.,19.,TEAL)
	ln(x,423.,778. if x<778 else 1279.,423.,TEAL,2.)
	center("试放",x-80,494,160,22,TEAL,"bold")
	txt("隔着墙，他看不见灯，不能证明灯亮着。" if x<778 else "换到墙这边，才看得见灯亮。",184.,643.,29,TEAL,"bold")
	txt("两人都定位后，再逐句判断谁能作证、哪儿看不见、哪些得查登记。",182.,710.,23,PAPER)
	pill("writ:close","回到现场",1181.,172.,212.,58.,true)
