extends "res://world/binder.gd"
# The two decisions are bound to the same returnable file. There is no field
# for declaring a person dead, and neither route fills in a name at the scene.
var extension
const PAPER_SIZE=Vector2(1672.,941.)
const PEN=Color("273653")
const RUBY=Color("8d3334")
const RULING=Color("b6a589")
const JADE_INK=Color("185357")
const NAVY=Color("11203e")
const DARKEN=Color(.032,.05,.148,.63)
const JI=Color("413d64")
const STROKES=[
	# 白序  /  short upright hand, two separated characters
	[[24,2,16,13],[8,14,6,46,6,57],[7,15,39,12,38,36,37,55],[8,33,35,30],[6,51,37,49,39,53],
	 [71,0,76,9],[49,15,97,10],[50,13,49,37,46,50,41,58],
	 [61,22,87,19,72,32],[66,27,76,33],[54,37,95,33,88,42],[75,34,75,52,72,59,64,54]],
	# 纪行舟  /  a low entry, broad angular strokes, lifting tail
	[[17,2,3,23,19,19],[23,10,3,38,18,33],[2,53,18,44],
	 [23,11,43,8,39,29,37,26],[23,26,36,24],[25,24,21,48,24,53,36,54,42,51,43,43],
	 [65,3,50,17],[66,17,48,36],[59,28,55,58],[76,10,97,6],[66,28,101,23],[88,25,82,52,78,60,70,54],
	 [126,2,120,13],[113,13,110,44,102,56],[113,15,143,11,139,53,136,59,126,54],
	 [122,20,128,28],[104,37,149,30],[120,40,126,47]]]
var fraction=.0
var tabs=0
var lodged=false

var tip_marker=Vector2.ZERO
var signature_contact=-1
var ink_atom=-1
var anchor_travel=0.
var hand_lift=0.
var pivot_contact=Vector2.ZERO
var pen_clock=0.
var covered=false

# Motion is measured in strokes. A short part of each stroke budget belongs
# to the air path to the next stroke, not to a fictitious line across the page.
func autograph(index,x,y,u,scale):
	if u<=.0:return
	var strokes=STROKES[index]
	var c=JADE_INK if index==0 else JI
	var origin=Vector2(x,y)
	var amount=strokes.size()*u
	var frame_tip=origin
	var lift=0.
	var writing=-1
	for i in strokes.size():
		if amount<i:break
		var a=strokes[i]
		var count=(a.size()>>1)-1
		var part=clampf(amount-i,.0,1.)
		var end=minf(1.,part/.76)*count
		writing=i
		for j in count:
			var f=clampf(end-j,.0,1.)
			var start=Vector2(a[2*j],a[2*j+1])
			var finish=Vector2(a[2*j+2],a[2*j+3])
			var pen=origin+start*scale
			var q=origin+start.lerp(finish,f)*scale
			frame_tip=q
			if f>0.:
				var radius=scale*(1.41 if j<count-1 else 1.26)
				var normal=(finish-start).normalized().orthogonal()
				var weight=(1.17 if finish.y>start.y else .94)*(1.01-.18*f)
				# At an exact stroke boundary the two ends can quantize to the same pixel.
				# The two pressure dots already cover the first fraction of a pixel.
				if pen.distance_squared_to(q)>.0025:
					poly([pen+radius*normal,pen-radius*normal,q-radius*weight*normal,q+radius*weight*normal],c)
				disc(pen.x,pen.y,radius*1.22,c)
				disc(q.x,q.y,radius*weight,c)
			if f<1.:break
		if i+1<strokes.size() and part>.76 and part<1.:
			var other=strokes[i+1]
			var fly=smoothstep(.76,1.,part)
			lift=sin(fly*PI)
			frame_tip=frame_tip.lerp(origin+Vector2(other[0],other[1])*scale,fly)
	if signature_contact==index:
		tip_marker=frame_tip
		hand_lift=lift
		ink_atom=writing

func stylus(which,p,nod,zoom,lift,cap):
	var art="baicanon20" if not which else "jicanon20"
	var apex=Vector2(91,525) if not which else Vector2(48,519)
	var low=which and tabs==2
	if low:
		art="jisign22"
		apex=Vector2(14.,606.)
		zoom*=.612
		nod-=.132
	var size=g.tex(art).get_size()
	var base=p-Vector2(.0,lift*4.)
	place(base+Vector2(5.+lift*1.9,9.+lift*3.),nod,zoom)
	if low:
		if not extension:extension=preload("res://world/court_cuff.gd").new(g)
		extension.extend(1,apex,.245)
	draw_tex(art,-apex.x,-apex.y,size.x,size.y,Color(.092,.062,.171,.245))
	place(base,nod,zoom)
	if low:extension.extend(1,apex)
	draw_tex(art,-apex.x,-apex.y,size.x,size.y)
	if low:
		if not g.stage.chronometer:g.stage.chronometer=preload("res://world/chronometer.gd").new(g)
		g.stage.chronometer.pen_pose(base,nod,zoom,apex,g.flow.char_time)
		return
	# A short captive hood closes over the gold point as the thumb turns.
	if cap>.01:
		var w=62.*cap
		var stem=Vector2(43.,-13.)
		var nose=stem-Vector2(w,-w*.29)
		var knot=Vector2(.285,.964)
		var hood=[nose+9.*knot,nose-9.*knot,stem-20.*knot,stem+14.*knot]
		poly(hood,Color("323566"))
		outline(hood,Color("d8ad7e"),2.95)
		g.draw_line(stem-knot*11.,nose-knot*3.,PAPER,3.3,true)
	restore()

func moving_hand(p,r,scale,n,elapsed,duration,record=false):
	var last=elapsed-duration
	if not g.cfg.motion or elapsed<.001 or last>(1.01 if record else .46):return
	var glide=smoothstep(.0,.26,elapsed)
	var away=smoothstep(.41 if record else .0,.97 if record else .42,last)
	var lift=.0
	if glide<1.:
		var x=181+(0 if tabs==2 else n*683)
		var a=STROKES[n][0]
		tip_marker=Vector2(x+(162 if n==0 else 141),583)+1.38*Vector2(a[0],a[1])
	var enter=1.-glide
	var off=away+enter
	lift=hand_lift+1.84*off
	var at=p+(tip_marker-PAPER_SIZE*.5).rotated(r)*scale
	pivot_contact=at
	var finish=smoothstep(0.,.36,last) if record else .0
	at+=Vector2(182.,551.)*off+Vector2(67.,-42.)*finish
	var sweep=sin((float(n)+.21)*PI+elapsed*3.2)*.028
	var nod=.185+sweep+.213*off+.06*finish
	var cap=smoothstep(.063,.353,last) if record else .0
	covered=cap>=.997
	stylus(n,at,nod,.485+.013*n+.025*off,lift+2.1*finish,cap)

func court_leaf(p,angle,scale,kind,u,v,sample=false,number=0):
	var origin=p-PAPER_SIZE.rotated(angle)*(.5*scale)
	place(origin+Vector2(8.,11.),angle,scale)
	draw_tex("courtcounter20",0,0,1672,941,DARKEN)
	place(origin,angle,scale)
	draw_tex("courtcounter20",0,0,1672,941)
	var joint=kind==0
	var title=["重建意见与程序意见","技术意见","程序保留"][kind]
	var hue=JADE_INK if kind==1 else JI if kind==2 else PEN
	txt(title,172,259,53 if sample else 45,hue,"heading")
	right("B–114    /    "+("01" if number==0 else "02"),938.,258.,538.,40 if sample else 32,hue,"bold")
	ln(169,291,1492,291,hue,2.8)
	if sample:
		if joint:
			txt("仅就异常登记和额外写入申请保全",173.,389.,50,PEN,"serif")
			txt("现场身份",174.,479.,40,PEN)
			ln(411,490,1012,490,RULING,2.8)
			for n in 2:
				var x=181+n*700
				txt(["重建","程序"][n],x,627.,46,PEN,"bold")
				ln(x+142,639,x+545,639,hue,3.)
				frame(x+582,592,39,39,RUBY,3.)
			txt("两栏独立退回",175.,722.,37,RUBY)
		else:
			txt(["","重建与齿科附件","保留意见与待调件"][kind],173.,399.,48,hue,"serif")
			txt("签名",173.,630.,43,hue)
			ln(338,648,907,648,hue,3.)
			frame(1142,571,317,104,RUBY,3.)
			center("各自退回",1142,643,317,45,RUBY,"bold")
	else:
		var statements=[
			["异常登记与两条额外写入，请求保全。","齿科附件限修复来源与检材号。"],
			["重建附件列两条额外写入。","齿科记录仅作来源比对。"],
			["待调原始读取，另附程序意见。","两份附件共同保全。"]][kind]
		for i in 2:
			txt(statements[i],177,363+i*65,36 if joint else 40,hue,"serif")
		txt("现场身份",178,515,31 if joint else 36,PEN)
		ln(361,524,795,524,RULING,2.)
		right("港历   11842.10.14",825,516,649,29 if joint else 34,PEN,"bold")
		ln(172,557,1489,557,RULING,2.)
		for j in (2 if joint else 1):
			var n=j if joint else kind-1
			var x=181+j*683
			txt(["重建","程序"][n],x,675,34 if joint else 40,hue,"bold")
			ln(x+105.,681.,x+439.,681.,PEN,2.)
			autograph(n,x+(162. if n==0 else 141.),583.,u if n==0 else v,1.38)
			frame(x+483.,605.,125.,76.,RUBY,2.5)
			center("退回",x+483,655,125,30,RUBY,"bold")
		if not joint:
			fit("共同保全    /    两份附件",979.,658.,488.,35,hue,"bold")
		ln(174.,729.,694.,729.,RULING,2.)
		ticks(1273.,718.,19,9.,RULING,2.4)
	restore()

func two_samples(a,b):
	court_leaf(Vector2(404.,428.-11.*a),-.045-.026*a,.443,0,.0,.0,true)
	court_leaf(Vector2(1158.,330.-12.*b),.021,.41,1,.0,.0,true)
	court_leaf(Vector2(1203.,504.+13.*b),.064+.016*b,.413,2,.0,.0,true,1)

func crossed(p,t,angle,scale):
	# Finger tracks the short edge of the second sheet as it enters its clasp.
	if t>=.99:return
	var pressure=1.-smoothstep(.65,.98,t)
	var corner=p+Vector2(578.,-38.).rotated(angle)*scale
	var finger=corner+Vector2(351.,-121.)*(1.-pressure)
	var pivot=Vector2(-90.,-567.)
	place(finger+Vector2(6.,8.),angle+.042,.342)
	draw_tex("pagetouch20",pivot.x,pivot.y,1672,941,Color(.072,.06,.101,.21*pressure))
	place(finger,angle+.042,.342)
	draw_tex("pagetouch20",pivot.x,pivot.y,1672,941,Color(1.,1.,1.,pressure))
	restore()

func display(reply,pick,t,a,b):
	draw_tex("quietfile20",0,0,1600,900)
	tabs=0
	signature_contact=-1
	fraction=.0
	lodged=false
	if not reply:
		two_samples(a,b)
		gradient(0,0,W,196,fade(NAVY,.89),fade(NAVY,.0))
		gradient(0,542,W,295,fade(FALLBACK,.0),fade(FALLBACK,.94))
		rect(0,837,W,63,fade(FALLBACK,.94))
		return
	var line=int(g.s.line)
	var time=t if g.cfg.motion else 6.
	var close=smoothstep(.02,.95,time)
	var alone=(pick==1)
	tabs=2 if alone else 1
	var first_line=0 if alone else 2
	var second_line=1 if alone else 3
	var run1=time-(1. if alone else .0)
	var run2=time
	var one=(clampf((run1-.26)/1.64,.0,1.) if line==first_line else 1. if line>first_line else .0)
	var two=(clampf((run2-.26)/2.22,.0,1.) if line==second_line else 1. if line>second_line else .0)
	covered=false
	tip_marker=Vector2.ZERO
	ink_atom=-1
	signature_contact=0 if line==first_line else 1 if line==second_line else -1
	fraction=two
	if not alone:
		var rider=1. if line>0 else close
		var p=Vector2(404.,425.).lerp(Vector2(802.,411.),rider)
		var rotation=lerpf(-.045,.006,rider)
		var scale=lerpf(.443,.827,rider)
		court_leaf(p,rotation,scale,0,one,two)
		if line==0 and rider<.99:
			court_leaf(Vector2(1214.+837.*rider,329.-247.*rider),.026+.32*rider,.41,1,.0,.0,true)
			court_leaf(Vector2(1210.+821.*rider,501.+279.*rider),.064+.16*rider,.411,2,.0,.0,true,1)
		if line==first_line:moving_hand(p,rotation,scale,0,run1,1.90)
		if line==second_line:moving_hand(p,rotation,scale,1,run2,2.48,true)
		lodged=line==second_line and two>=.999
	else:
		var l=Vector2(427.,373.)
		var r=Vector2(1173.,439.)
		var left=.484
		var right_scale=.488
		var angle=.015
		if line==2:
			var glide=smoothstep(.15,1.54,time)
			var stop=smoothstep(1.54,2.02,time)
			r+=Vector2(457.,-288.)*(1.-glide)+Vector2(-17.,14.)*(1.-stop)
			angle+=.24*(1.-glide)
			court_leaf(l,-.048,left,1,1.,.0)
			court_leaf(r,angle,right_scale,2,1.,1.,false,1)
			crossed(r,smoothstep(.05,2.18,time),angle,right_scale)
			lodged=time>=2.24
			if lodged:
				var stamp=smoothstep(2.24,2.58,time)
				place(Vector2(797,380),-.06,stamp+.001)
				peg(23,0,14.)
				tie(Vector2(-23,1),Vector2(23,2),RUBY,12.)
				peg(-23,1,14.)
				restore()
		else:
			var show=1. if line==1 else close
			if show<.999:court_leaf(Vector2(402.-857.*close,427.+147.*close),-.04-.27*close,.443,0,.0,.0,true)
			court_leaf(Vector2(1158.,330.).lerp(l,show),lerpf(.021,-.048,show),lerpf(.41,left,show),1,one,.0)
			var lift_edge=smoothstep(2.85,3.62,time) if line==1 else 0.
			r+=Vector2(440.,-274.)*lift_edge
			angle+=.24*lift_edge
			court_leaf(Vector2(1203.,504.).lerp(r,show),lerpf(.064,angle,show),lerpf(.413,right_scale,show),2,.0,two,false,1)
			if line==0:moving_hand(l,-.048,left,0,run1,1.90)
			if line==1:
				moving_hand(r,angle,right_scale,1,run2,2.48)
				if time>2.9:crossed(r,1.-lift_edge,angle,right_scale)

const FALLBACK=Color("08142b")
