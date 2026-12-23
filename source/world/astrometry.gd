extends "res://world/worktop.gd"
# One mechanical registration, one sighting record, one citation trail.
# Slot 31 never contributes to a count of physical exposures.
const CHART=preload("res://world/star_positions.gd")
const PIN=Vector2(865.,268.)
const SECOND=Vector2(296.,541.)
const PAN=[-73.,.0,73.]
const ROT=[-.094,.0,.094]
const CURE=Color("8ce6ff")
const CORAL=Color("ff9563")
const FILE_COLOR=Color("c34837")
const GLASS=Color("388297")
const AXES=["left","middle","right"]
const ANGLES=["lower","level","raise"]
const BOOKS=["index","flyby","source"]
const STRIPS=["sample0","sample1","sample2","sample3"]
const LINK=[Vector2(1331,356),Vector2(754,420),Vector2(552,592)]
const BAN=Color("a13e37")
const COUNTS=[1,2,4,8]
const RAKE=[0.,.262,.520,.711,1.]
const TRACK=Vector2(256.,297.)
const SIZE=Vector2(627.,272.)
func begin():
	return init_state({"laid":false,"pin":2,"angle":2,"fit":false,"sweep":-1,"mask":0,"elected":false,"chain":0,"bound":false})
func done(v):return v.bound
func number(mask):
	var count=0
	for key in COUNTS:
		if mask&key:count+=2
	return count
func receipt(_v):return "第六版沿用了第四版的八个拍摄号。新增的“皋兰”印在附页第 31 栏。第十一版引用这张附页，最终只能追到行政目录。"
func hint(v,deep):
	if done(v):return "底图、附图已分开保存。还要核对各地的签收记录。"
	if not v.laid:return "将右边的第六版拖到第四版上，对比两张图的钉孔。"
	if not v.fit:
		if deep:return "先把上孔拖到正中铜钉，再把左下的月牙拨到横线。纸边会有余量。按「落扣」确认。"
		return "右上孔横移，左下托臂转角。看两处基准能否合拢。也可用右边的微调位。"
	if v.mask!=15:
		if deep:return "从左往右拖动光带，或逐个点下面的四个刻度。看清哪些点有底片可查。"
		return "拖动光带，逐段比对拍摄号。注意区分远星和航标。"
	if not v.elected:return "新地名写在哪一层？点它在图上的位置，找出多出来的那个记号。"
	if v.chain==0:return "展开第十一版的分发签，找它引用的页号。"
	if v.chain==1:return "沿「六－31」的引文去找被引用的层。"
	if v.chain==2:
		if deep:return "点下方第三十一槽的纸舌。它原来是空位，后来写入的是行政地名。"
		return "附图还引了别处的资料。找找图下方的目录标签。"
	return "两个版本的引用都已对过。能从这些材料证实什么？"
func point(uv):return TRACK+SIZE*uv
func at_x(i):return TRACK.x+SIZE.x*(RAKE[i]+RAKE[i+1])*.5
func stripe(x):
	for i in 4:
		if x<TRACK.x+SIZE.x*RAKE[i+1]:return i
	return 3
func moving_pin(k):return k in AXES or k=="hinge"
func moving_angle(k):return k in ANGLES or k=="grip"
func see(k):return k in STRIPS or k=="veil"
func gesture(v,id,to,d,p):
	if id=="leaf":return "leaf" if p.x<1070. else ""
	if moving_pin(id):return AXES[clampi(roundi((p.x-PIN.x)/73.)+1,0,2)]
	if moving_angle(id):return ANGLES[clampi(1-roundi((p.y-SECOND.y)/54.),0,2)]
	if see(id):return STRIPS[stripe(p.x)]
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="hinge":return AXES[(v.pin+1)%3]
	if id=="grip":return ANGLES[(v.angle+1)%3]
	if id=="veil":return STRIPS[stripe(p.x)]
	return super.filter_click(v,id,p)
func react(v,op):
	if v.bound:return false
	if op=="leaf" and not v.laid:
		v.laid=true
		return set_msg(v,op,"两张纸幅宽不同。找右上钉孔，再看左下准线。","paper")
	if not v.laid:return false
	if not v.fit:
		if op in AXES:
			v.pin=AXES.find(op)
			return set_msg(v,op,"右上孔穿过了铜钉。绕它微调左下托臂。" if v.pin==1 else "钉孔和纸边相距不同。沿横轨平移找旧孔。","tick")
		if op in ANGLES:
			v.angle=ANGLES.find(op)
			return set_msg(v,op,"两道准线同向。再核对右上角。" if v.angle==1 else "下方准线尚有偏转。对照两层的拍号环。","tick")
		if op=="bind":
			if v.pin!=1:return set_msg(v,op,"右上角的孔没套住铜钉。第六版借过钉孔的位置，纸边却重裁过。","fault")
			if v.angle!=1:return set_msg(v,op,"上孔套住了，左下的准线仍然分开。拨动下角。","fault")
			v.fit=true
			return set_msg(v,op,"孔对上了，第六版的纸边还多出一截。拖动光带，核对两版图上的拍摄号。","scan")
		return false
	if op in STRIPS and v.chain==0 and not v.elected:
		var j=STRIPS.find(op)
		v.sweep=j
		v.mask|=COUNTS[j]
		return set_msg(v,op,["两处拍号相合。左边这对星的右边才是航标层。","两处远星各有原拍号。菱形的北辰近标是航段标记。","上面一处，下面一处。红色曲线从两个拍号之间穿过。","又有两处远星带拍号。橙色的地名旁没有拍摄号。"][j],"scan")
	if v.mask!=15:return false
	if op in ["beacon","where","repeat"] and not v.elected:
		if op=="beacon":return set_msg(v,op,"北辰近标在第四版就有，属于航段标记。","fault")
		if op=="repeat":return set_msg(v,op,"这里仍是第四版原来的拍号。再找找附页上新增的地名。","fault")
		v.elected=true
		return set_msg(v,op,"“皋兰”印在第六版附图上。接着翻开第十一版，看看它引用了哪张图。","stamp")
	if not v.elected:return false
	if op in BOOKS and v.chain<3:
		if BOOKS[v.chain]!=op:return set_msg(v,op,["先核对最后分发的授权页。看看它引用了哪一版。","分发签上写的是“六－31”。先找第六版里标着 31 的地方。","附图的页脚指向航线目录。找一找下面的目录标签。"][v.chain],"fault")
		v.chain+=1
		return set_msg(v,op,["十一版标作已验证，引文只给「六－31」。","第六版附图上，地名和飞掠曲线印在一起。页脚注明“航线目录”。","航线目录的第 31 栏原先空着。用它登记一个地方，需要的是什么手续？"][v.chain-1],"paper")
	if v.chain==3 and op in ["ninth","absent","insert"]:
		if op=="ninth":return set_msg(v,op,"飞掠曲线属于演算。三处授权也不能变成三次独立拍摄。","fault")
		if op=="absent":return set_msg(v,op,"没找到独立拍号，只能说明这几版的来历，不能证明天体不存在。","fault")
		v.bound=true
		return set_msg(v,op,receipt(v),"stamp")
	return false
func stencil(v):
	var k=progress()
	var lighting=v.fit and not v.elected
	var idx=v.sweep if v.sweep>=0 else 0
	var prev=maxi(old.get("sweep",-1),0)
	var x=lerpf(at_x(prev),at_x(idx),k)
	if see(pressed) and dragged.length()>8:x=clampf(from.x+dragged.x,TRACK.x,TRACK.x+SIZE.x)
	# Parchment blue. Strong outlines carry meaning even without colour.
	edge(226,244,694,376,28,fade(BACK,.81),fade(CURE,.27))
	edge(220.,236.,696.,375.,33.,Color("1e3d72"),CURE)
	edge(233,248,670,350,28,Color("142d54"),fade(CURE,.6))
	for j in 19:
		var h=sin(float(j)*.163)*.36
		g.draw_arc(Vector2(583.,1132.),568.+j*16.,-1.915+h*.069,-1.214,72,fade(CURE,.128 if j%3==0 else .067),1.4,true)
	for j in 15:
		var y=293.+j*18.
		var l=50.*sin(float(j)*.32)
		ln(266.+l,y,895.-l,y,fade(CURE,.047),1.)
	for i in 2:
		var m=1 if i==0 else -1
		for j in 6:
			var x0=571.+(j*29.+129.)*m
			ln(x0,564.-i*264,x0,561.-i*258,fade(PALE,.42),1.35)
	txt("第四版   /   实测底图",279,281,17,LIT,"bold")
	if lighting:
		var reach=SIZE.x*(RAKE[stripe(x)+1]-RAKE[stripe(x)])*.5
		var a=maxf(x-reach,TRACK.x-12.)
		var b=minf(x+reach,TRACK.x+SIZE.x+12.)
		gradient(a,292.,x-a,290.,fade(LENS,.025),fade(LENS,.18),true)
		gradient(x,292.,b-x,290.,fade(LENS,.18),fade(LENS,.025),true)
		ln(a,290.,a,585.,fade(MINT,.41),1.2)
		ln(b,290.,b,585.,fade(MINT,.41),1.2)
		for j in 4:
			if v.mask&COUNTS[j]:
				var sw=(RAKE[j+1]-RAKE[j])*SIZE.x
				ln(at_x(j)-sw*.5+7,585,at_x(j)+sw*.5-7,585,MINT,2.)
	for j in 8:
		var p=point(CHART.FAR[j])
		var on=v.mask&COUNTS[floori(j/2.)]
		var c=LIT if on else CURE
		if lighting and floori(j/2.)==stripe(x):c=SUN
		disc(p.x,p.y,19.,fade(c,.112))
		disc(p.x,p.y,9.,fade(c,.23))
		disc(p.x,p.y,4.7,PAPER)
		ln(p.x-12.,p.y,p.x+12.,p.y,PAPER,1.55)
		ln(p.x,p.y-11.,p.x,p.y+11.,PAPER,1.62)
		for z in [-1,1]:
			for u in range(3):
				var b=17.+u*3.
				ln(p.x+z*b,p.y-4.+u,p.x+z*b,p.y+5.-u,fade(c,.78),1.2)
		if on:optic_mark(p+Vector2(22,-19),7.5,MINT,true)
	var near=point(CHART.BEACON)
	dia(near.x,near.y,10.,SUN,false)
	dia(near.x,near.y,3.,SUN)
	txt("北辰近标",near.x-48,near.y+41,17,SUN,"bold")
	peg(PIN.x,PIN.y,14.,BRONZE)
	ln(SECOND.x-45,SECOND.y,SECOND.x+104,SECOND.y,PALE,1.35)
	dia(SECOND.x,SECOND.y,8.,PALE,false)
	if lighting:
		ln(x,291.,x,587.,fade(SNOW,.47),1.4)
		edge(x-23,570,46,23,7,BRONZE,BACK)
		ln(x-8,581,x+8,581,SNOW,2.)
		for i in 4:
			var ok=(v.mask&COUNTS[i])!=0
			var w=SIZE.x*(RAKE[i+1]-RAKE[i])*.97
			var pos=Vector2(at_x(i),686.)
			var h=area(STRIPS[i],pos,w,79.)
			edge(pos.x-w/2.+4.,663.,w-8.,46.,12.,fade(GLASS,.82 if h else .43),MINT if ok else DIM)
			for n in 7:
				var z=pos.x+(n-3)*9.
				ln(z,672.,z,688.-4.*(n%2),fade(CURE,.73),1.7)
			for n in [-1,1]:disc(pos.x+n*22.,698.,4.,SUN if ok else LINE)
		area("veil",Vector2(566.,437.),658.,304.)
func spot(dx,a,p):
	return PIN+Vector2(dx,0.)+(p-PIN).rotated(a)
func armature(v):
	var dx=PAN[v.pin]
	var a=ROT[v.angle]
	var h=progress()
	if v.laid:
		dx=lerpf(PAN[old.get("pin",v.pin)],dx,h)
		a=lerpf(ROT[old.get("angle",v.angle)],a,h)
	if moving_pin(pressed):dx=clampf(from.x+dragged.x-PIN.x,-83.,83.)
	if moving_angle(pressed):a=clampf((SECOND.y-from.y-dragged.y)/569.,-.125,.125)
	var s=1. if v.laid else .335
	var c=PIN+Vector2(dx,0)
	var ref=Vector2(1446.,295.)
	if not v.laid:c=ref+delta("leaf")
	elif old.has("laid") and not old.laid:
		c=ref.lerp(c,h)
		s=lerpf(.335,1.,h)
	place(c,a,s)
	var top=Vector2(155.,211.)-PIN
	var col=fade(GLASS,.136 if v.fit else .30)
	edge(top.x,top.y,822.,420.,35.,col,fade(LENS,.91))
	# Edge of the reprint. The binding follows the old hole, not this edge.
	outline(cut(top.x+11,top.y+10,800,400,31),fade(CURE,.31),1.1)
	for i in 8:
		var u=point(CHART.FAR[i])-PIN
		circle(u.x,u.y,14.8,fade(LIT,.61 if v.mask&(1<<floori(i/2.)) else .88),1.4)
	for j in range(6):
		var y=-35.+j*33.
		ln(91.,y,99.,y,fade(CURE,.5),1.5)
	var seg=PackedVector2Array()
	for t in 70:
		var f=float(t)/69.
		seg.append(Vector2(229.+f*606.,507.-129.*smoothstep(.0,.79,f)+16.*sin(f*5.6))-PIN)
	path(seg,fade(BACK,.48),5.)
	path(seg,CORAL,2.1)
	var addr=point(CHART.FILE)-PIN
	ln(-54.,100.,addr.x,addr.y,CORAL,1.2)
	edge(addr.x-13,addr.y-13,26,26,4,fade(BAN,.85),CORAL)
	dia(addr.x,addr.y,6.,SNOW)
	if v.laid:
		rect(addr.x-94,addr.y+28,136,35,fade(DEEP,.86))
		center("皋兰    /    31",addr.x-94,addr.y+53,136,19,CORAL,"bold")
		txt("第六版    /    附图",top.x+49,top.y+395,17,SUN,"bold")
		ln(59,top.y+79,89,top.y+78,CURE,1.55)
	circle(.0,.0,19.,SUN,3.8)
	circle(.0,.0,23.5,NIB,2.)
	g.draw_arc(Vector2.ZERO,28.,-1.91,-.22,34,SNOW,2.,true)
	var b=SECOND-PIN
	ln(b.x-44.,b.y,b.x+66.,b.y,CORAL,2.)
	ln(b.x,b.y-9.,b.x,b.y+9.,CORAL,1.9)
	g.draw_arc(b,24.,PI*.5,1.52*PI,44,BRONZE,8.,true)
	g.draw_arc(b,28.,PI*.5,1.52*PI,44,SNOW,1.5,true)
	restore()
	if not v.laid:
		var hot=area("leaf",Vector2(1341.,336.),292.,187.)
		if hot:corner(1195.,253.,301.,180.,CURE)
	elif not v.fit:
		var u=spot(PAN[v.pin],ROT[v.angle],SECOND)
		var z=PIN+Vector2(PAN[v.pin],.0)
		if area("hinge",z,92,83):circle(c.x,c.y,38,LIT,2.1)
		if area("grip",u,104.,78.):orbit(u,47.,SUN,.87)
func bibliography(v):
	if v.chain==0:
		center("第十一版  /  分发签",1152.,227.,346.,22,SUN,"heading")
	else:center("引用所及",1152.,227.,346.,23,SUN,"heading")
	if v.chain>1:
		var d=LINK[1]
		for z in range(9):
			var p=d.lerp(LINK[2],z/9.)
			var q=d.lerp(LINK[2],(z+.62)/9.)
			ln(p.x,p.y,q.x,q.y,SUN,1.75)
		if v.chain<=2:
			route_tag("source","目录    /    第 31 槽",LINK[2],236.)
		else:
			ticket(416.,511.,293.,94.,"航线目录",FILE_COLOR)
			txt("行政母本   ·   原留空位",434,578,21,TINT,"bold")
	if v.chain>=1:
		var p=Vector2(777.,393.)
		for j in 17:
			var a=Vector2(1197,345).lerp(p,j/17.)
			var b=Vector2(1197,345).lerp(p,(j+.51)/17.)
			ln(a.x,a.y,b.x,b.y,CORAL,2.2)
	ticket(1185.,282.,285.,174.,"十一版获准分发",FILE_COLOR)
	txt("已验证",1211,367,25,TINT,"heading")
	txt("引用    六－31",1211,415,21,TINT,"bold")
	seal_brand(1410.,354.,35.,"准",BAN)
	if v.chain<3:
		optic_mark(LINK[0]+Vector2(21,19),11.,LIT if clicked("index") else SEA,v.chain>=1)
		area("index",Vector2(1327,371),291,177)
		optic_mark(LINK[1]-Vector2(30,-12),12.,LIT if clicked("flyby") else SUN,v.chain>=2)
		area("flyby",LINK[1]+Vector2(-9,24),168.,108.)
		if v.chain<2:
			mark("source",LINK[2],28.,false)
			note_on(LINK[2]+Vector2(0,59),"航线目录",161)
		optic_mark(Vector2(1215.,521.),11.,MINT,v.chain>0)
		optic_mark(Vector2(1325.,521.),11.,MINT,v.chain>1)
		optic_mark(Vector2(1435.,521.),11.,MINT,v.chain>2)
		for j in 2:ln(1231+j*110.,521.,1307+j*110.,521.,MINT,1.1)
		center("沿引文倒查",1160.,591.,316.,21,PALE)
	if v.chain>=3:
		over_text("ninth","实拍多出第九颗远星",1150.,507.,359.,false,not v.bound)
		over_text("absent","证明那颗星不存在",1150.,575.,359.,false,not v.bound)
		over_text("insert","新增的是行政地名",1150.,643.,337.,v.bound,not v.bound)
func draw_state(v):
	env("pinbed20",.11)
	stencil(v)
	if not v.elected:center("三合口    /    智核透照    ·    星位与拍摄号示意",195,192,770,17,PALE)
	else:center("从第十一版的引文往回找",186,192,790,22,SUN,"heading")
	armature(v)
	if not v.laid:
		center("第六版    /    附图",1145,225,352,22,SUN,"heading")
		center("←   放到左页上",1150,484,334,19,SUN,"bold")
		para("圆圈标出远星的拍摄位置。菱形是航段图上的北辰近标。",1193,551,253,19,30,PALE,"ui",3)
	elif not v.fit:
		center("托臂微调",1145,235,352,22,SUN,"heading")
		center("上孔     /     横移",1146,300,350,19,MINT,"bold")
		center("下臂     /     转角",1146,456,350,19,MINT,"bold")
		for j in 3:
			sigil(AXES[j],["左","中","右"][j],Vector2(1210.+108.*j,361.),v.pin==j)
			sigil(ANGLES[j],["下","平","上"][j],Vector2(1210.+108.*j,517.),v.angle==j)
		route_tag("bind","落扣",Vector2(1314.,634.),181.)
	elif v.elected:bibliography(v)
	else:
		center("透照拍号",1145,243,352,24,SUN,"heading")
		center(str(number(v.mask))+"   /   8",1145.,341.,352.,38,LIT,"mono")
		center("已核对的原始拍号",1145,388,353,18,PALE)
		if v.mask!=15:
			para("拖动光带，或点底下的四个刻度。看看每一段的拍摄号能不能对上。",1186,477,267,20,32,PALE,"ui",4)
		else:
			para("找到后来加印的地名，点一下它在图上的位置。",1186,470,267,21,33,SUN,"bold",3)
			for k in ["beacon","where","repeat"]:
				var p=point({"beacon":CHART.BEACON,"where":CHART.FILE,"repeat":CHART.FAR[4]}[k])
				area(k,p+Vector2(.0,10.),96.,86.)
				corner(p.x-34,p.y-27.,68.,54.,LIT if clicked(k) else SUN,12.,2.)
func key_action(v,id):
	if id=="veil":return STRIPS[(v.sweep+1)%4]
	return super.key_action(v,id)
