extends "res://world/worktop.gd"
# The plate is an illustrative local comparison, not a live interstellar feed.
# Register background stars before looking at the near field. Motion, a
# replacement serial and an old relay each answer a different question.
const PORT=Vector2(534,439)
const POINTS=[Vector2(-138,-134),Vector2(49,-167),Vector2(-63,174),Vector2(170,44),Vector2(-80,36),Vector2(69,3)]
const NAMES=["旧壳","替换灯","转发联"]
const NOTES=[
	"旧壳仍在维护留存里，按轮换单应退役。登记没有跟着换。",
	"新夹留有替换标记。枯灯号和另一条船都见到同类灯号，后一条船没有用争议广播校正。",
	"展开后两条转发线并回同一旧批。转发时刻各异，原始采测只有一处。"]
const CLAIM=["谁能证明看见了新灯","旧号办过退役手续吗","两次转发算几次测量"]
const MARKS=[1,0,2]
func begin():
	return init_state({"offset":0,"locked":false,"picked":0,"found":false,"seen":0,"which":-1,"checked":0})
func done(v):return v.checked==3
func receipt(_v):return "远星对齐后，近处灯位有相对位移。双船实见支持灯具在场，轮换单未入登记，转发的两份广播同出旧批。"
func effect(v,i):
	return (34 if i<4 else -44 if i==4 else 75)-v.offset*17
func react(v,op):
	match op:
		"west","east","stop0","stop1","stop2","stop3","stop4","stop5":
			if v.locked:return false
			v.offset=clampi(v.offset+(-1 if op=="west" else 1),0,5) if op in ["west","east"] else int(op.right(1))
			var msg="两次观测里的远星圈对齐了。先固定镜框，再点会移动的光。" if v.offset==2 else "远星轮廓仍有重影。按远处四颗星作基准，不要盯着近处的灯。"
			return set_msg(v,op,msg,"tick")
		"lock":
			if v.locked:return false
			if v.offset!=2:return set_msg(v,op,"四个远星圈没有同时合拢。观测台本身的偏移也会带动整片星空。","tick")
			v.locked=true
			return set_msg(v,op,"镜框固定。同一盏灯两次所见有位移，选两帧中节拍相同的灯位。","scan")
		"point0","point1","point2","point3","point4","point5":
			if not v.locked or v.found:return false
			var j=int(op.right(1))
			if j<4:return set_msg(v,op,"这是校准的远星，第二班的外圈已经套住了第一班。找未重合的两处。","fault")
			v.picked|=1<<(j-4)
			if v.picked==3:v.found=true
			return set_msg(v,op,"两班实体灯的节拍相同，和屏里报的周期不合。另查灯具的标记和广播来处。" if v.found else "这是灯位之一。按下面留存的亮暗间隔，在另一帧找同一盏。","pencil")
		"asset0","asset1","asset2":
			if not v.found:return false
			var j=int(op.right(1))
			v.which=j
			v.seen|=1<<j
			return set_msg(v,op,NOTES[j],"paper" if j==2 else "tick")
		"admit":
			if v.seen!=7 or done(v) or v.which<0:return false
			if v.which!=MARKS[v.checked]:
				return set_msg(v,op,["有旧壳可以查轮换，不能证明眼前亮的是哪一只。","见到灯光可以证明实物在场，不能推断编号何时更改。","两份旧转发都没有独立瞭望。它们只能追到同一条广播记录。"][v.which],"fault")
			v.checked+=1
			return set_msg(v,op,"已复核「"+CLAIM[v.checked-1]+"」。"+("留存旧广播，改正现场备注。" if done(v) else "下一步核「"+CLAIM[v.checked]+"」。"),"link")
	return false
func hint(v,deep):
	if done(v):return "收起三份资料。由引航站另行更正通报。"
	if not v.locked:return "拖星图或点两边铜轮，重合远星再固定。" if not deep else "点右轮两次使下方游针停在第三点，四处远星圈均合拢后固定。"
	if not v.found:return "点内侧分开的两个位置。即使关闭动画，也可以对照下面的灯号记录。"
	if v.seen!=7:return "逐一翻看右边的旧壳、新灯和转发联。"
	if deep:return "这一项查看「"+NAMES[MARKS[v.checked]]+"」的随附记录，再按引用。"
	return "在上方三件里找能支持右下问题的材料，按「引用这组记录」。"
func gesture(v,id,to,d,p):
	if id=="pane":return "stop"+str(clampi(roundi(v.offset-d.x/43.),0,5))
	if id in ["west","east"]:return "east" if d.y>0 else "west"
	if id.begins_with("asset"):return id
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="pane":return "east" if v.offset<2 else "west" if v.offset>2 else "lock"
	return super.filter_click(v,id,p)
func star(at0,col,size,ring=false):
	if ring:
		circle(at0.x,at0.y,size,col,1.65)
	else:
		disc(at0.x,at0.y,size*.42,col)
		ln(at0.x-size,at0.y,at0.x+size,at0.y,col,1.4)
		ln(at0.x,at0.y-size,at0.x,at0.y+size,col,1.4)
func cadence(x,y,official):
	var marks=[1,0,0,0,1,0,0,0,1,0,0,0] if official else [1,1,0,1,0,0,1,1,0,1,0,0]
	for n in 12:
		var on=marks[n]==1
		rect(x+n*18.,y-(10. if on else 1.),12.,12. if on else 3.,(RED if official else MINT) if on else LINE)
func wheel(id,p,j):
	var hover=area(id,p,84,150)
	var width=4.1
	var k=sin(elapsed*2.2)*2. if g.cfg.motion else .0
	var c=INK if not hover else LIT
	arrow(p.x+k*j,p.y,c,1.37,j<0)
	if hover:circle(p.x,p.y,35,LIT,width*.51)
func stars(v):
	var p=PORT
	var offset=tween_to("offset",v.offset)
	if pressed=="pane":offset=clampf(v.offset-dragged.x/43.,0.,5.)
	var displacement=34.-offset*17.
	field_stars(v,displacement)
	beams(v,displacement)
	if not v.locked:
		wheel("west",Vector2(52,437),-1)
		wheel("east",Vector2(1010,437),1)
		for n in 6:
			var q=p+Vector2(-105.+42.*n,241.)
			var h=area("stop"+str(n),q,41,39)
			disc(q.x,q.y,8. if h else 4.5,PALE)
		dia(p.x-105.+offset*42.,p.y+241.,10.,SUN)
	if v.found:
		tie(p+POINTS[4],p+POINTS[5],BRONZE,29.)
		note_on(p+Vector2(0,238),"星场重合   /   灯位有变化",288,MINT)
func field_stars(v,displacement):
	var p=PORT
	if not v.locked:area("pane",PORT,512,432)
	for i in 137:
		var a=TAU*fposmod(i*.618034,1.)
		var r=sqrt(fposmod(i*.3674102,1.))*267.
		var pos=p+Vector2.from_angle(a)*r
		var color=fade(PAPER,.32+sin(i*2.7)*.19)
		disc(pos.x,pos.y,.8+i%3*.4,color)
		disc(pos.x+displacement,pos.y,1.18,fade(LIT,.25))
	for n in 4:
		var a=p+POINTS[n]
		var b=a+Vector2(displacement,0.)
		star(a,PAPER,11.)
		star(b,LIT,16.,true)
		if v.locked and not v.found:
			var hot=area("point"+str(n),a,58,58)
			if hot:circle(a.x,a.y,24,SUN)
func beams(v,displacement):
	var p=PORT
	for i in 2:
		var e=p+POINTS[4] if i==0 else p+POINTS[5]+Vector2(displacement,0.)
		var lit=bool(v.picked&(1<<i))
		var col=SUN if i==0 else LIT
		var duty=fposmod(elapsed+float(i)*.246,1.82)
		var bright=1. if not g.cfg.motion or duty<.57 or (duty>=.90 and duty<1.17) else .47
		for j in 5:disc(e.x,e.y,8.+j*4.9,fade(col,.078*bright))
		disc(e.x,e.y,6.4,fade(SNOW,bright))
		star(e,col,17.,true)
		if v.locked:
			var h=area("point"+str(i+4),e,68,68,not v.found)
			orbit(e,24. if h else 20.,col,.89 if h else .44)
			if lit:optic_mark(e+Vector2(21,-24),12,MINT,true)
			center(["初班","次班"][i],e.x-48,e.y+47,96,16,col,"bold")
func evidence(v):
	var x=1110.
	for i in range(3):
		var pt=Vector2(x+i*171.,224.)
		var id="asset"+str(i)
		var h=area(id,pt,157,215)
		var pos=pt+Vector2(0,-12 if h or i==v.which else 0.)
		piece("beacons32",i,pos,174. if v.which==i else 155.,.083*sin(elapsed*2.7) if g.cfg.motion and h else 0.)
		optic_mark(pos+Vector2(-49.,57.),12,MINT if v.seen&(1<<i) else SUN,bool(v.seen&(1<<i)))
		center(NAMES[i],pt.x-78,327,156,20,SUN if i==v.which else PALE,"bold")
	if v.which>=0:
		para(NOTES[v.which],1070,391,416,20,30,PAPER,"ui",3)
		var p=Vector2(1280,498)
		if v.which==2:
			for i in [-1,1]:
				var a=p+Vector2(128*i,42)
				tie(p,a,BRONZE,5.)
				center("转发",a.x-43,a.y+27,86,17,MINT)
			note_on(p,"同一旧批",123,SUN)
		else:
			for i in range(3):
				ln(1149+i*83,528,1197+i*83,528,BRONZE,3.)
				peg(1171+i*83,528,8.,BRONZE if v.which==0 else MINT)
			note_on(p,"退役栏待补" if v.which==0 else "新夹标记与双船记录",260,MINT)
	if done(v):fit("三项均已核对",1071,649,373,23,MINT,"bold")
	elif v.seen==7:
		fit("%d / 3   %s？"%[v.checked+1,CLAIM[v.checked]],1065,641,438,23,SUN,"bold")
		route_tag("admit","引用这组记录",Vector2(1264,708),305)
	else:txt("每一件都夹着一份记录",1072,664,19,DIM)
func draw_state(v):
	env("nearfar32",.012)
	gradient(1006,60,594,703,fade(BACK,.12),fade(BACK,.40),true)
	stars(v)
	if v.found:
		evidence(v)
		return
	txt("枯灯号    /    观测副本",1081,174,21,LIT,"bold")
	fit("哪一点在近处？" if v.locked else "先把星空对齐",1079,240,431,32,PAPER,"heading")
	para("两班相隔一段时间。只取窗霜没有遮住的两帧，先消除取景差异。",1083,298,407,20,31,PALE,"ui",3)
	for i in 3:
		txt(["初班","次班","屏报"][i],1103,434+50*i,18,SUN if i==2 else MINT,"bold")
		cadence(1206.,430.+50.*i,i==2)
	txt("亮暗节拍示意   /   不计绝对时间",1104,591,16,DIM)
	if not v.locked:route_tag("lock","固定镜框",Vector2(1263,678),276)
	else:txt("依次点出两班所见的灯",1083,680,22,SUN,"bold")

