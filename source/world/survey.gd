extends "res://world/reader_parts.gd"
# Physical trace work. All positions are in the coordinates of the actual plate.
# The two reticules are *observations*, never added as new independent sources.
# The presentation cue is separate from quotations, which remain verbatim.
const SIZE=Vector2(1586.,992.)
const GLASS=Rect2(45.,130.,1002.,626.72)
const RAMP=Rect2(39.,200.,1023.,465.56)
const GUARD=Vector2(1510.,206.)
const TOP=Vector2(301.,75.)
const FLOOR_PRINT=Vector2(412.,632.)
const SHIELD=[Vector2(530.,499.),Vector2(687.,321.),Vector2(804.,321.),Vector2(804.,691.),Vector2(530.,691.)]
const CASES={
	"052.after":{
		"plate":"wipetrace","mode":"交叉偏光    /    门槛内外","path":[2,3],
		"sites":[[940,145,139,91,"楼道旧痕","斜纹在门外。找门内那条经过水滴的横痕。"],[1007,504,67,46,"完整水滴","水滴的边还连着。找被另一道痕穿过的那一滴。"],[754,687,104,81,"横痕过水滴","先看同一条横线横跨水滴的地方。"],[1282,692,113,48,"留在门内","这里的细丝散开了，先顺着它往回看。"],[517,341,217,48,"门槛亮边","整条都在反光的是门槛。擦痕要从液滴上追。"]],
		"asks":["三颗小水滴的边是完整的。找出那一滴边缘被擦过的水。","贴着同一道横痕向右走，停在最后一丝断开的地方。","横痕越过了液滴，在门内收住。门外那组斜纹不接在它后面。"],
		"note":"压下反光只为看清痕迹。两处光泽不同，不能靠这幅偏光像判断清洁剂成分。"},
	"052.chair":{
		"plate":"threadtrace","mode":"掠光    /    弧形椅背","path":[1,0],
		"sites":[[1150,235,106,74,"末端附漆","先看这束细丝卡在哪里，才能区分椅背和坐面。"],[300,652,90,70,"夹在接缝","这是椅背的接缝。沿被夹住的细丝往外找。"],[1427,580,87,154,"弧脚外缘","外圈一整条是原有包边，和细丝没有接触。"],[773,453,145,77,"纤维中段","中段只是细丝，顺它找到两端。"]],
		"asks":["顺着椅背上绷紧的细丝，找出卡住它的那道缝。","沿细丝走向另一端。有什么东西是跟着丝一起留下的？","纤维卡在椅背缝里。另一端有漆片，是否匹配要看留检样本。"],
		"note":"掠光使凸起的纤维在旁边投下短影。椅背上的漆片不能单独说明有人推过椅子。"},
	"096a.fold":{
		"plate":"twocolor","mode":"缝口    /    工作衣里层","path":[1,3],
		"sites":[[440,298,87,45,"肘部磨毛","浅色处是反复接触造成的磨毛，和挑出的线头分开看。"],[591,367,93,55,"换线接头","蓝线接到绿线。再找能带去对照登记的部分。"],[897,596,125,67,"袖口折线","褶皱会跟着动作改变，找衣服上固定的标记。"],[1193,741,149,87,"袖口识别位","这里可以对照入馆表。先找到缝口上换线的接头。"]],
		"asks":["顺着肘补的针脚看。找到两种颜色的线相接的位置。","手缝习惯可以重复。找能单独和入馆记录核对的部位。","补过的地方有两色线。袖口的编号可以和入馆表复核，登记的对象是衣物。"],
		"note":"低温工衣把耐磨识别位压在袖口边，戴手套翻一面就能读。三个凹口用来定位，编号仍要回查原登记。"},
	"096a.brace":{
		"plate":"glovepair","mode":"左右对照    /    隔寒手套","path":[2,1],
		"sites":[[612,743,111,53,"腕口","两只腕口都有同样的三个扣位。找做过改动的一根指套。"],[857,380,46,128,"左手收窄线","这是左手的改缝。先用另一只同位置的指套作参照。"],[751,343,46,111,"右手小指","右手这一边没有改缝。对照另一只。"],[1211,435,83,71,"拇指","两只手套掌心朝上，拇指朝外，小指相对。"],[1000,534,99,72,"掌垫","掌垫是两只都有的隔寒层。注意两只小指外缘。"]],
		"asks":["两只手套掌心朝上。先把镜心落在没改过的右手小指上。","对着刚才的位置，在左手小指外缘找不同。","只有左手小指外缘多收了一道缝。能拿去核对旧伤，不能单凭它确认身份。"],
		"note":"看掌心时，佩戴者的左手套在画面右侧。先核对拇指方向，再看相对的两根小指，避免把左右认反。"},
	"R014.rkwheel":{
		"plate":"cottonloop","mode":"同车核验    /    床档","path":[3,0],
		"sites":[[716,442,108,95,"留在轮座的结","结系在轮座，先分辨地上单独掉下的那件。"],[583,680,119,112,"球形滚子","滚子可以更换。看固定在它上面的是什么。"],[847,707,79,108,"检修环下缘","下沿垂着，往上找它究竟系在什么地方。"],[1268,789,219,98,"单独落下的牌","这是能被拿走的牌。再看还固定在床架上的一处。"]],
		"asks":["同样一个床档号又过了一次门。先找能离开这张床、跟着人走的东西。","白棉环垂在轮子旁。找到它与床架实际相连的那一点。","绿牌可单独携带。白棉结系在轮座上，再去核对它是什么时候系上去的。"],
		"note":"这里只确认标记和载体能否分开。旧牌来自哪张床，不能靠它掉落的位置来判断。"},
	"R090.rlslope":{
		"plate":"slope","mode":"视线复核    /    门岗窗后","path":[1,2],
		"sites":[[1071,437,71,81,"空灯座","这里还留着灯座。要查灯是否在场，得另找搬动记录。"],[301,75,61,55,"窗后可见塔灯","这是门卫能看见的远处塔灯。再试坡脚。"],[412,632,100,66,"墙后滑印","先把视线从门岗小窗引到远处的塔灯，作为对照。"],[1510,206,99,64,"观察窗","起点已经固定在门岗玻璃后面。试着往外看。"],[716,349,79,58,"外折角","折角是遮住视线的物体。把视线引到想看的地方。"]],
		"asks":["站在门岗窗后，先把视线引向远处塔顶发亮的地方。","从同一个窗口向下，瞄准破盒旁工靴打滑处。看视线在哪里停下。","望向高处能看见塔灯，向下却撞上外折角。从窗里没法确定坡面当时的亮度。"],
		"note":"这是用现场轮廓复核的侧向视线。线碰到折角就停止。视线受阻不等于坡脚没光，环境亮度还要查本地灯。"},
	"004.strip":{
		"plate":"stamploom","mode":"检修机    /    事件冲孔","path":[2,0],
		"sites":[[1174,530,62,54,"关舱孔","关舱孔在后。找纸带上更早一次动作。"],[813,366,341,36,"走带边孔","间距相同的一排孔负责送进，开关动作另有冲孔。"],[408,530,62,54,"开舱孔","这是第一处冲孔。找同一排上余下的那一处。"],[409,440,131,35,"塔钟印字","印字来自塔钟。找舱门动作真正留下的孔。"],[1174,440,132,35,"塔钟印字","时标和动作是两个来源。只取机械痕。"],[794,625,451,37,"走带边孔","这是走带器的等距导孔，一排都不表示开关。"]],
		"asks":["纸带从左往右送。找到这次开舱真正打穿纸带的位置。","在同一排找出关舱留下的孔，注意中间有没有第三次动作。","两孔之间没有别的开关孔。核对两个钟印，但先别把它们当作独立时钟。"],
		"note":"中排是机件随舱门动作打出的孔。塔钟另印时标。副带两侧等距的小孔只负责走带，不是原件上的事件。"},
	"090a.loop":{
		"plate":"soundcomb","mode":"塔内    /    整段与识别音","path":[3,1],
		"sites":[[252,441,44,52,"整段起点","这里是声段开始处，要量到末端。"],[327,642,49,52,"识别音止点","这里是短轨的末端。先量上轨完整一段。"],[792,440,240,58,"正文中段","轨道还在往后走。找最后一枚有记录的齿。"],[1327,441,53,57,"完整声段止点","这是整段末端。看识别音那一路。"],[252,642,26,52,"识别音起点","两行都从零开始。找识别音的结束位置。"]],
		"asks":["上轨是塔内回听的完整记录。沿齿格量到它的尽头。","下轨只标开头的识别音。量出它在整段里占去的时间。","总共四十三秒。开头三秒已经包括在内，余下四十秒才是正文。"],
		"note":"一格一秒。上下都是这同一份回听单的时间刻度。声音提示读头越格，不补造通知录音。"},
	"090a.school":{
		"plate":"soundcomb","mode":"小学    /    广播与照明牌","path":[2,1],
		"sites":[[1327,440,56,52,"广播轨末端","上轨完整，照明牌用的是下轨。"],[777,642,54,56,"照明牌末端","这是转送中止的位置。先扣去开头不属于正文的部分。"],[327,642,48,54,"正文起点","正文在识别音之后。再找下轨最后一枚亮齿。"],[252,642,26,51,"识别音起点","这里还在放识别音。如果从这里开始量，会把它也算进去。"],[760,439,77,56,"广播轨中段","喇叭的声音没断。看下轨的照明牌。"]],
		"asks":["两路都先播识别音。在照明牌这一路找到正文开始的位置。","从刚才的分界量到下轨最后一枚亮齿，读出照明牌收到了多长的正文。","照明牌的二十一秒里有三秒识别音。扣掉它，正文只剩十八秒。"],
		"note":"上排是有声广播，下排是转给照明牌的内容。每格一秒，黄色标识别音，青色标正文。读头声只报刻度。"}
}

var active_key=""
var held=false
var pos=Vector2.INF
var previous=-1
var trace_time=.0
var tone_index=-1

func reset():
	active_key=""
	pos=Vector2.INF
	held=false
	tone_index=-1
	trace_time=.0
	previous=-1

func prepare(r):
	if r.key in CASES:
		r.trace=[]
		r.readout=false

func valid(r,step_):
	if not r.has("trace") and not r.has("readout"):return true # pre-0.19
	if not CASES.has(r.key) or not r.get("trace") is Array or typeof(r.get("readout"))!=TYPE_BOOL:return false
	var path_=CASES[r.key].path
	if r.trace.size()>path_.size():return false
	for j in r.trace.size():
		if not r.trace[j] is int or r.trace[j]!=path_[j]:return false
	if step_<2 and r.trace.size()>0:return false
	if r.trace.size()<path_.size() and r.readout:return false
	if not r.readout and (r.view or step_>2 or not r.quoted.is_empty() or not r.miss.is_empty()):return false
	return true

func required(b):
	return b.step>=2 and b.rdg.has("trace") and not b.rdg.readout

func showing(b):
	return b.step>=2 and b.rdg.has("trace") and (not b.rdg.readout or b.rdg.view)

func caption(r):
	return CASES[r.key].asks[mini(r.trace.size(),2)]

func panel(r):
	return RAMP if r.key=="R090.rlslope" else GLASS
func span(r):
	return Vector2(1859.,846.) if r.key=="R090.rlslope" else SIZE
func from_world(r,vector):
	var a=panel(r)
	return a.position+vector*a.size/span(r)
func to_world(r,vector):
	var a=panel(r)
	return (vector-a.position)*span(r)/a.size
func bounds(r,i):
	var a=CASES[r.key].sites[i]
	var p=from_world(r,Vector2(a[0],a[1]))
	var h=panel(r).size*Vector2(a[2],a[3])/span(r)
	return Rect2(p-h,h*2.)
func nearest(r,p):
	var best=INF
	var result=-1
	for i in CASES[r.key].sites.size():
		var a=bounds(r,i)
		if not a.has_point(p):continue
		var d=((p-a.get_center())/a.size).length()
		if d<best:
			best=d
			result=i
	return result

func start(part,p):
	if part=="field" or part.begins_with("locus"):
		held=true
		g.s.bag.note=""
		g.s.bag.wrong=.0
		pos=p
		trace_time=.0
		tone_index=-1

func motion(p):
	if not held:return
	pos=p
	var r=g.s.bag.rdg
	if not panel(r).has_point(p):return
	var ix=nearest(r,p)
	var pulse=ix
	if r.key in ["090a.loop","090a.school"]:
		pulse=second(to_world(r,p).x)
		if pulse!=tone_index:
			if pulse in [3,43] or (r.key=="090a.school" and pulse==21):g.sound.fx("ink",.42,1.21)
			elif pulse%5==0:g.sound.fx("tick",.31,1.02)
	elif pulse>=0 and pulse!=tone_index:g.sound.fx("tick",.32,1.14)
	tone_index=pulse

func release(p):
	if not held:return false
	held=false
	var b=g.s.bag
	if not showing(b) or not panel(b.rdg).has_point(p):return true
	pos=p
	seek(b,nearest(b.rdg,p))
	return true

func seek(b,i):
	var r=b.rdg
	var c=CASES[r.key]
	if i>=c.sites.size():return
	b.note=""
	b.wrong=.0
	if i>=0:pos=bounds(r,i).get_center()
	if r.trace.size()>=2:
		if i>=0:b.note=c.sites[i][4]
		return
	if i in r.trace:
		b.note="这一处已定位。沿痕迹继续检查。"
		return
	if i<0:
		b.note="镜心没有对上。按住移动可以细看，松手留点。"
		return
	if c.path[r.trace.size()]!=i:
		b.note=c.sites[i][5]
		b.wrong=1.46
		g.sound.fx("fault",.24,1.13)
		return
	r.trace.append(i)
	trace_time=.0
	previous=i
	g.sound.fx("feeclip",.73,1.1 if r.trace.size()==2 else .97)
	g.reset_focus()
	g.checkpoint()

func click(b,part):
	var r=b.rdg
	if part=="item" and r.trace.size()==2:
		b.note=""
		b.wrong=.0
		r.readout=true
		r.view=false
		g.sound.fx("paper",.77)
		g.reset_focus()
		g.checkpoint()
	elif part.begins_with("locus") and part.substr(5).is_valid_int():
		seek(b,int(part.substr(5)))
	elif part=="field":
		seek(b,nearest(r,g.mouse))

func update(dt):
	trace_time+=dt
	if held and g.down=="":held=false

func first_hit(a,to):
	var best=to
	for i in SHIELD.size():
		var at=Geometry2D.segment_intersects_segment(a,to,SHIELD[i],SHIELD[(i+1)%SHIELD.size()])
		if at!=null and (at-a).length_squared()<(best-a).length_squared():best=at
	return best

func sight(r,aim,finished,exam=false):
	var point=to_world(r,aim)
	var block=first_hit(GUARD,point)
	var clear=(block-point).length()<.1
	var end=from_world(r,block)
	var begin=from_world(r,GUARD)
	var hue=MINT if clear else Color("ffb264")
	var q=end if not finished or not g.cfg.motion else begin.lerp(end,smoothstep(.0,.38,trace_time))
	g.draw_line(begin,q,fade(BACK,.69),6.,true)
	g.draw_line(begin,q,hue,2.,true)
	if not clear:
		g.draw_dashed_line(end,aim,fade(SNOW,.69),1.8,6.)
		circle(end.x,end.y,9.,BACK,5.)
		circle(end.x,end.y,9.,hue,2.)
		if not exam and finished:
			var c=Vector2(end.x+30.,end.y+40.)
			ln(end.x,end.y+9.,c.x,c.y,hue,2.)
			edge(c.x-5.,c.y-20.,116.,38.,9.,fade(BACK,.92))
			center("外折角",c.x-5.,c.y+7.,116.,19,hue,"bold")
	if not exam:
		var msg="该方向无遮挡" if clear else "视线止于折角"
		fit(msg,735.,719.,306.,22,hue,"bold")
		fit("实线为可见段   /   虚线为延长线",62.,719.,631.,20,CHALK,"ui")
	return clear

func focus_glass(r,plate,cursor):
	var center_=cursor
	var rad=77.
	# The centre stays under the finger. UVs are taken from the same original
	# plate, never from the UI, another snapshot or an interpolated invention.
	var z=2.42
	var half=Vector2.ONE*rad/(panel(r).size*z)
	var uv=(center_-panel(r).position)/panel(r).size
	var points=PackedVector2Array()
	var texcoords=PackedVector2Array()
	var colors=PackedColorArray()
	for i in 60:
		var vec=Vector2.from_angle(TAU*i/60.)
		points.append(center_+vec*rad)
		texcoords.append((uv+vec*half).clamp(Vector2.ZERO,Vector2.ONE))
		colors.append(Color.WHITE)
	g.draw_polygon(points,colors,texcoords,g.tex(plate))
	circle(center_.x,center_.y,rad+2.,fade(BACK,.92),8.)
	circle(center_.x,center_.y,rad+1.,SNOW,1.8)
	for j in 4:
		g.draw_arc(center_,rad+5.,j*PI*.5-.33,j*PI*.5+.29,22,GOLD,3.,true)
		var d=Vector2.from_angle(j*PI*.5)
		g.draw_line(center_+d*(rad-12.),center_+d*(rad+1.),SNOW,1.8,true)
	circle(center_.x,center_.y,5.,fade(BACK,.88),3.5)
	circle(center_.x,center_.y,5.,LENS,1.4)
func second(u):
	return clampi(roundi((u-252.)/25.),0,43)

func playhead(r,cursor):
	var pupil=to_world(r,cursor)
	var is_school=r.key=="090a.school"
	var limit=21 if is_school else 3
	var index_=second(pupil.x)
	var cursor_row=0 if pupil.y<550 else 1
	var head=from_world(r,Vector2(252.+index_*25.,0.))
	var line0=from_world(r,Vector2(252.,442.))
	var line1=from_world(r,Vector2(252.,643.))
	var tick=GLASS.size.x/SIZE.x*25.
	var width=43.*tick
	for i in 2:
		var point=line0 if i==0 else line1
		var count=43 if i==0 else limit
		var col=CHALK if i==0 else SKYBLUE
		var label=["有声广播","照明牌"][i] if is_school else ["塔内回听","识别音"][i]
		txt(label,point.x,point.y-49.,21,col,"bold")
		right("每格  1 s" if i==0 else "与上轨同起点",point.x+width-238.,point.y-49.,241.,17,OPAL,"ui")
		for n in 43:
			var x=point.x+tick*n
			var lit=n<count
			var rgb=GOLD if n<3 else LENS
			var fill=rgb if lit else Color("346076")
			var h=26. if n%5==4 else 20.
			if n==2 or n==count-1:h=31.
			if cursor_row==i and n<index_ and lit:fill=fill.lightened(.35)
			edge(x+1.5,point.y-h*.5,tick-3.,h,2.5,fill)
			if lit:ln(x+3.,point.y-h*.5+1.,x+tick-3.,point.y-h*.5+1.,SNOW,1.3)
		ln(point.x+tick*count,point.y-21.,point.x+tick*count,point.y+21.,PAPER,2.)
		if i==1 and is_school:ln(point.x+tick*3.,point.y-21.,point.x+tick*3.,point.y+21.,PAPER,2.)
		if i==1:
			for j in [0,5,10,15,20,25,30,35,40,43]:
				center("%02d"%j,point.x+tick*j-19.,point.y+63.,38.,17,OPAL,"mono")
	var fixed=r.trace.size()==2
	if fixed and not GLASS.has_point(g.mouse) and not g.keyboard:
		var idx=r.trace[1]
		head=bounds(r,idx).get_center()
		index_=second(to_world(r,head).x)
		cursor_row=1
	ln(head.x,line0.y-23.,head.x,line1.y+23.,BACK,5.)
	ln(head.x,line0.y-23.,head.x,line1.y+23.,MINT,2.)
	var y=(line0 if cursor_row==0 else line1).y
	dia(head.x,y-23.,9.,BONE,true)
	dia(head.x,y+23.,9.,GOLD,true)
	if is_school and not r.trace.is_empty():
		var p=Vector2(line1.x+tick*3.,line1.y+24.)
		ln(p.x,p.y,line1.x+mini(limit,maxi(index_,3))*tick,p.y,LIT,3.)
	var phrase="读头   %02d s"%index_
	if is_school and not r.trace.is_empty():
		phrase+="     /     牌上正文   %02d s"%clampi(index_-3,0,limit-3)
	elif fixed and not GLASS.has_point(g.mouse):
		phrase="完整   43 s     /     识别   03 s"
	edge(331.,664.,430.,55.,20.,fade(BACK,.92),BRONZE)
	center(phrase,332.,699.,428.,21,BONE,"bold")

func carrier(r,cursor):
	var ox=GLASS.position.x
	var f=GLASS.size.x/SIZE.x
	var oy=GLASS.position.y
	var lens=to_world(r,cursor)
	for i in 37:
		for y in [366.,625.]:
			var p=from_world(r,Vector2(196.+33.*i,y))
			disc(p.x,p.y+1.4,4.25,Color("c39974"))
			disc(p.x,p.y,3.96,BACK)
	for i in 2:
		var at=from_world(r,Vector2(408.+766.*i,530.))
		var printed=from_world(r,Vector2(408.+766.*i,440.))
		var stamp=["13:06:31","13:09:04"][i]
		center(stamp,printed.x-100.,printed.y+7.,200.,23,CARDINAL,"mono")
		center(["开舱","关舱"][i],at.x-132.,at.y+7.,92.,19,SEA,"bold")
		disc(at.x,at.y+2.,19.,SNOW)
		disc(at.x,at.y-1.,18.75,Color("b48058"))
		disc(at.x,at.y,17.45,Color("15183e"))
		g.draw_arc(at,15.9,3.,6.,17,Color("070c1e"),4.5,true)
		if absf(lens.x-408.-766.*i)<60. and absf(lens.y-530.)<59.:
			g.draw_arc(at,23.,.43,2.77,19,COPPER,3.,true)
			disc(at.x,at.y,13.7,LENS)
	var top=ox+clampf(lens.x,210.,1376.)*f
	ln(top,oy+395.*f,top,oy+591.*f,fade(INK2,.55),1.55)
	for k in [1.,-1.]:
		var t=oy+495.*f+k*96.*f
		poly([Vector2(top,t),Vector2(top+8.,t+k*9.),Vector2(top-8.,t+k*9.)],SEA)
	center("副带    /    事件行",361.,266.,391.,22,CHALK,"bold")
	var caption_="  边孔     ·     导带  " if lens.y<399. or lens.y>589. else ("   塔钟印时   " if lens.y<478. else "   动作孔位   ")
	edge(371.,660.,351.,58.,19.,fade(INDIGO,.97),BRONZE)
	center(caption_,371.,697.,351.,20,CHALK,"bold")
func sight_points(r,rect_,cursor):
	var mast=from_world(r,TOP)
	var source=from_world(r,GUARD)
	var below=from_world(r,FLOOR_PRINT)
	var fixed=r.trace.size()==2
	var ref=not r.trace.is_empty()
	if g.cfg.motion:
		for j in 52:
			var rain=Vector2(fposmod(21.+977.*j-19.*g.time,rect_.size.x-6.)+4.,fposmod(383.*j+144.*g.time,rect_.size.y-16.)+4.)+rect_.position
			if rain.x>rect_.end.x-297. and rain.y<rect_.position.y+127.:continue
			g.draw_line(rain,rain+Vector2(-2.,11.),fade(SKYBLUE,.23),1.,true)
	if ref:sight(r,mast,true,true)
	var point=below if fixed and not (held or rect_.has_point(g.mouse) or g.keyboard and g.focus_id.begins_with("rc:locus")) else cursor
	sight(r,point,fixed)
	for p in [source,mast,below]:
		circle(p.x,p.y,13.,BACK,3.)
		circle(p.x,p.y,13.,BONE,1.35)
		dia(p.x,p.y,3.,GOLD,true)
	# Upper and lower viewfinders come from distinct portions of the same plate.
	if ref and (not rect_.has_point(g.mouse) or fixed and point.distance_to(below)<56.):
		var inspect=FLOOR_PRINT if fixed else TOP
		var corner_=Vector2(73.,301.) if fixed else Vector2(697.,496.)
		var src=Rect2(inspect-Vector2(101.,64.),Vector2(202.,127.))
		src.position.y=minf(src.position.y,846.-src.size.y)
		var box=Rect2(corner_,Vector2(243.,153.))
		g.draw_rect(box.grow(4.),BACK)
		image_part("slope",src,box)
		g.draw_rect(box,CHALK,false,1.6)
		rect(box.position.x,box.end.y-30.,box.size.x,30.,fade(BACK,.87))
		center("坡脚近看   /   滑印" if fixed else "从门岗望向塔顶",box.position.x,box.end.y-9.,box.size.x,16,BONE,"bold")

func hud(b,c,e):
	var r=b.rdg
	var n=r.trace.size()
	var final=n==2
	gradient(1055.,76.,61.,711.,fade(BACK,.0),fade(BACK,.974),true)
	rect(1116.,76.,62.,711.,fade(BACK,.974))
	rect(1178.,76.,422.,711.,fade(BACK,.964))
	gradient(1088.,787.,512.,59.,fade(BACK,.945),fade(BACK,.0))
	gradient(1092.,52.,508.,24.,fade(BACK,.0),fade(BACK,.925))
	var x=1114.
	var w=409.
	fit(e.source,x,161.,324.,21,GOLD,"bold")
	right("%02d / 02"%n,x+275.,161.,w-275.,18,OPAL,"mono")
	ln(x,185.,x+w,185.,LINE,1.35)
	for i in n:ln(x+i*206.,185.,x+i*206.+201.,185.,MINT,3.35)
	fit(c.mode,x,237.,w,27,PAPER,"heading")
	para(c.asks[n],x,287.,w,21,34,OPAL,"ui",4)
	if r.info:
		ln(x,410.,x+w,410.,fade(GOLD,.46),1.5)
		para(c.note,x,453.,w,20,32,CHALK,"ui",5)
	else:
		var y=447.
		for j in 2:
			var done=j<n
			var cur=j==n
			var tone=MINT if done else (GOLD if cur else PALE)
			var p=Vector2(x+17.,y+74.*j)
			if j==0:ln(p.x,p.y+17.,p.x,p.y+57.,fade(MINT,.55),1.7)
			circle(p.x,p.y,16.,tone,1.5)
			center(str(j+1),p.x-16.,p.y+6.,32.,17,tone,"mono")
			if done:fit(c.sites[r.trace[j]][4],x+52.,p.y+7.,340.,21,tone,"bold")
			else:fit(("移动读头" if r.key in ["090a.loop","090a.school"] else "正在取景") if cur else "等待比对",x+52.,p.y+7.,337.,19,tone,"ui")
	if final:
		pill("rc:item",("显示测点" if bare else "隐去测点") if not document.is_empty() else "回到摘录" if r.view else "留取原词   ›",x,602.,w,57.,true,true,21)
	else:
		fit("按住细看，松手定位。也可直接点选。",x,640.,w,18,LIT,"ui")
	dia(x+9.,714.,6.,MINT,r.info)
	if hit("rc:info",x,678.,w,63.):ln(x,739.,x+w-13.,739.,MINT,2.)
	fit("合上注释" if r.info else "这次检视能证明什么",x+31.,721.,w-41.,20,MINT,"bold")
	if b.note=="" and document.is_empty():
		var line="位置记在副本上，回看不会更改原件。" if final else "方向键可以切换取景位置，按确认键留点。移错可以再试。"
		fit(line,252.,844.,931.,19,PALE,"ui")

func draw(b,e):
	var r=b.rdg
	var c=CASES[r.key]
	var area=panel(r)
	if active_key!=r.key:
		reset()
		active_key=r.key
	var slope=r.key=="R090.rlslope"
	var track=r.key in ["090a.loop","090a.school"]
	var paper=r.key=="004.strip"
	var final=r.trace.size()==2
	var plate=c.plate
	var resting=area.get_center()
	if not r.trace.is_empty():resting=bounds(r,r.trace.back()).get_center()
	elif track:resting=from_world(r,Vector2(252.,441.))
	var pointer=pos if pos.is_finite() else resting
	if area.has_point(g.mouse) and not g.keyboard:pointer=g.mouse
	if g.keyboard and g.focus_id.begins_with("rc:locus"):
		var nm=g.focus_id.trim_prefix("rc:locus")
		if nm.is_valid_int() and int(nm)>=0 and int(nm)<c.sites.size():pointer=bounds(r,int(nm)).get_center()
	pointer=pointer.clamp(area.position,area.end)
	if slope and not held and not area.has_point(g.mouse) and not g.keyboard:
		pointer=from_world(r,GUARD+Vector2(-91.,.0)) if r.trace.is_empty() else from_world(r,TOP)
	if slope:
		rect(20.,128.,1050.,623.,fade(BACK,.94))
		fit("东塘坡口    /    侧向视线复核",61.,171.,762.,22,SNOW,"bold")
		right("不测量照度",758.,171.,276.,18,OPAL,"ui")
	g.draw_rect(area.grow(4.),BACK)
	image_part(plate,Rect2(Vector2.ZERO,g.tex(plate).get_size()),area)
	g.draw_rect(area.grow(1.),BRONZE,false,2.2)
	hit("rc:field",area.position.x,area.position.y,area.size.x,area.size.y)
	if slope:
		if not bare:sight_points(r,area,pointer)
	elif track:playhead(r,pointer)
	elif paper:carrier(r,pointer)
	elif held or area.has_point(g.mouse) and not g.keyboard or g.keyboard and g.focus_id.begins_with("rc:locus"):
		focus_glass(r,plate,pointer)
	for i in c.sites.size():
		var bb=bounds(r,i)
		var center_=bb.get_center()
		var k=r.trace.find(i)
		if bare:continue
		var hover=hit("rc:locus"+str(i),bb.position.x,bb.position.y,bb.size.x,bb.size.y)
		if k>=0:
			var q=center_+Vector2(-27.,-32.)
			if q.y<area.position.y+14.:q.y=center_.y+26.
			ln(q.x,q.y,center_.x,center_.y,fade(BACK,.96),3.8)
			ln(q.x,q.y,center_.x,center_.y,MINT,1.6)
			disc(q.x,q.y,15.,BACK)
			circle(q.x,q.y,14.,MINT,1.9)
			center(str(k+1),q.x-15.,q.y+6.,30.,17,MINT,"mono")
			if g.cfg.motion and previous==i and trace_time<.51:circle(center_.x,center_.y,16.+trace_time*111.,fade(SNOW,1.-trace_time/.51),1.8)
		elif not final and (hover or g.cfg.help):
			var color=MINT if hover else CHALK
			for j in 2:
				var a=PI*j
				var radius=minf(32.,bb.size.x*.45)
				g.draw_arc(center_,radius,a-.41,a+.41,12,fade(BACK,.9),4.6,true)
				g.draw_arc(center_,radius,a-.41,a+.41,12,fade(color,.92),2.1,true)
	hud(b,c,e)


# A separate instance is used by the notebook. Only verified material which was
# actually collected can enter here. The active bench, even mid-inspection, is
# untouched. The two saved targets are the same targets from the case table.
var facsimile={}
var document={}
var bare=false
func present(e,ch):
	var seen_key=e.get("survey","")
	if not seen_key is String or not CASES.has(seen_key):return false
	var book=g.bench.reading
	if not book.entries.has(seen_key) or book.mark_for(ch,e.get("id",""))!=seen_key:return false
	var v=book.entries[seen_key]
	if v.digest!=e.get("note","").sha256_text().left(16):return false
	if not e.get("citations") is Array or e.citations.size()!=v.need.size():return false
	for i in v.need.size():
		if e.citations[i]!=v.anchors[v.need[i]]:return false
	return true

func facsimile_start(e,ch):
	if not present(e,ch):return false
	reset()
	document=e.duplicate(true)
	facsimile={"step":2,"note":"","wrong":.0,"rdg":{"view":true,"readout":true,"info":false,"key":e.survey,"trace":CASES[e.survey].path.duplicate()}}
	return true

func revisit():
	var r=facsimile.rdg
	var pic=CASES[r.key].plate
	env("mirrorcase" if pic in ["glovepair","twocolor","threadtrace","wipetrace"] else "parallaxrack",.17)
	draw(facsimile,document)
	rect(.0,.0,W,95.,fade(BACK,.83))
	txt("证物手册    /    原取景",64.,60.,22,MINT,"bold")
	fit(document.name,380.,62.,646.,29,PAPER,"heading")
	pill("back","返回手册    ›",1306.,24.,229.,54.,true,true,21)
	fit("摘录      "+"    ›    ".join(document.citations),244.,841.,1028.,21,CHALK,"bold")

func review_click(id):
	if id=="rc:item":
		bare=not bare
		g.sound.fx("tick",.62)
		return
	if id=="back":
		g.shell.back()
		return
	if id=="rc:info":
		facsimile.rdg.info=not facsimile.rdg.info
		g.sound.fx("tick",.47)
	elif id.begins_with("rc:locus"):
		var i=int(id.trim_prefix("rc:locus"))
		if i>=0 and i<CASES[facsimile.rdg.key].sites.size():
			pos=bounds(facsimile.rdg,i).get_center()
			g.sound.fx("feeclip",.32)

