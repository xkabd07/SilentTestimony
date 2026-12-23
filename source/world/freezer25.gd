extends "res://ui/ink.gd"
# Ningchuan / 058. A diagram for testing the implication in the foreman's
# statement, never a measurement of the actual sealed container.
const BACK=Color("09162c")
const COOL=Color("a9d5ef")
const STEEL=Color("427695")
const LAMP=Color("76f3ac")
var press_t=-4.
var change_t=-4.

func reset():
	press_t=-4.
	change_t=-4.

# State = simulated spring, log of tests performed, result on display.
# Old saves opened halfway through the former paper reader keep their step,
# but do not acquire fictional tests in the evidence file.
func state(b):
	return b.rdg.get("empty_cabinet",[0,0,false] if b.step==0 else [1,3,true])

func valid(b):
	if b.rdg.key!="058.bolt":return false
	var a=state(b)
	if not a is Array or a.size()!=3 or not a[0] is int or not a[1] is int or typeof(a[2])!=TYPE_BOOL:return false
	if a[0]<0 or a[0]>1 or a[1]<0 or a[1]>3:return false
	if (a[1]==3)!=(b.step>0):return false
	return not a[2] or (a[1] & (1<<a[0]))!=0

func hint(b):
	var a=state(b)
	if b.step==1:return "观察灯的变化，找出给它送信号的部件。"
	if a[1] & (1<<a[0]):return "换另一种弹件，再从柜内试一次。"
	return "试压橙色内闩，看门和绿灯怎样变化。"

func act(p,d,b,part):
	if b.step==0 and part==d.current():part="test"
	if part in ["good","jam","test"]:
		var a=state(b)
		var k=1<<a[0]
		p.demo=-1.
		p.denied=-1
		b.note=""
		b.wrong=.0
		if part=="test":
			press_t=g.time
			change_t=-4.
			a[2]=true
			a[1]|=k
			if a[1]==3 and b.step==0:b.step=1
			g.sound.fx("knock" if a[0] else "shift",.67,.91 if a[0] else 1.12)
		else:
			change_t=g.time if a[2] and a[0]==0 else -4.
			press_t=-4.
			a[0]=int(part=="jam")
			a[2]=false
			g.sound.fx("feeclip",.46)
		b.rdg.empty_cabinet=a
		g.reset_focus()
		g.checkpoint()
		return true
	if b.step>=2:return false
	if b.step==1 and part==d.current():return false
	if part in ["readout0","readout1","readout2"]:
		p.demo=-1.
		b.wrong=2.2
		if b.step==0:b.note="光看灯还不够。换两种弹件，分别试压内闩。"
		elif part=="readout1":b.note="弹件卡死了，灯仍然亮着。还有哪一处一直贴着门？"
		else:b.note="灯只显示结果。沿着回路，找送出信号的地方。"
		g.sound.fx("fault",.34)
		return true
	return false

func panel(p,e,b):
	var k=b.rdg.key
	var a=p.SOURCES[k]
	var latch=k=="058.bolt"
	var x=1114.
	var review=b.rdg.view
	fit(e.name,x,158,418,31,PAPER,"heading")
	fit(e.source,x,202,418,21,COOL)
	for j in 2:ln(x+212*j,235,x+212*j+202,235,MINT if b.step>j else STEEL,2.7)
	txt("回看" if review else (["空柜试验","追查信号"][b.step] if latch else ["认手套纹","查指印"][b.step]),x,289,24,SUN,"bold")
	para(a[8] if review else a[6][b.step],x,340,419,25 if g.cfg.size==2 else 23,38,PAPER,"serif",4)
	if review:
		if latch:para("可以再试。改变模型不会改动已选好的摘录。",x,520,400,22,35,COOL)
		else:para("两处印纹都在盒盖外侧。盒内的检查另有记录。",x,520,400,22,35,COOL)
		pill("rc:item","回到摘录",x,697,221,55,true)
	elif p.demo>=.0 and not b.rdg.info:
		var u=fposmod(g.time-p.demo,6.) if g.cfg.motion else 4.6
		txt("操作演示    /    练习件",x,501,20,SUN,"bold")
		if latch:
			var r=smoothstep(1.,1.38,u)
			var dx=85.*smoothstep(1.47,1.96,u)
			rect(x+238,522,65,75,STEEL)
			rect(x+61-dx*.44,537,171,48,COOL)
			var yy=560+19*r
			ln(x+86-dx*.44,yy,x+169-dx*.44,yy,SUN,12.)
			disc(x+129-dx*.44,yy-18,7,PAPER)
			if u>3.:corner(x+267,619,124,41,SUN)
			else:dia(x+165,yy-15,6,SUN)
			txt("按闩" if u<1.38 else "看门缝" if u<3. else "换件再试",x+275 if u>3. else x+48,648,21,LIT)
		else:
			for j in 2:
				for i in 6:ln(x+47+190*j+i*12,545,x+23+190*j+i*12,586,COOL,3.)
			var dx=lerpf(x+67,x+257,smoothstep(.32,2.4,u))
			disc(dx,571,7,SUN)
			if u>2.4:corner(x+190,526,145,81,SUN)
			txt("把参照纹和盒盖上的痕迹对照。",x,650,21,COOL)
	else:
		var help=a[8] if b.rdg.info else a[7]
		if not b.rdg.info and p.denied<0:
			if latch:
				help="选一种弹件，再按橙色内闩。每次换件，模型都会把门重新合上。" if b.step==0 else "同样一盏绿灯，为什么有时能开门，有时却出不去？你可以再试几次。"
			else:help="左下是工作手套的外纹。比一比线条的方向和间距，直接点盒盖。 " if b.step==0 else "指印能看出是谁碰过盒盖。能看出他碰的是哪一次吗？"
		para(help,x,508,407,21,34,COOL,"ui",5)
	if not review:
		pill("rc:example","收起演示" if p.demo>=0. else "操作演示",x,709,177,49)
		pill("rc:info","收起注释" if b.rdg.info else ("试验范围" if latch else "掠光原理"),x+190,709,181,49)
	if b.note=="":txt("点选部件　　　方向键选择   /   确认键操作",305,847,19,PALE)

func board(p,d,e,b):
	var v=state(b)
	var jam=v[0]==1
	var log_=v[1]
	var pressed=v[2]
	var t=g.time-press_t if g.cfg.motion else 4.
	var off=g.time-change_t if g.cfg.motion else 4.
	var down=smoothstep(0.,.14,t) if pressed else .0
	if jam:down*=.12+.13*sin(minf(.37,t)*47.)*maxf(0.,1.-t*2.7)
	var gap=smoothstep(.145,.56,t) if pressed and not jam else 1.-smoothstep(.0,.29,off)
	var retreat=down*93.
	var lit=gap<.023
	var bright=LAMP if lit else STEEL
	var active=b.step==1
	var both=b.step>0
	rect(0,0,W,H,BACK)
	photo("frostbench25",Rect2(0,0,1120,900),Color(.135,.21,.32),1.2,Vector2(.5,.6))
	gradient(883,0,247,900,fade(BACK,0.),BACK,true)
	gradient(0,590,1103,238,fade(BACK,.0),BACK)
	txt("智核    /    三号柜同型剖面",79,142,23,LIT,"bold")
	right("空柜模拟    ·    不接通实柜",606,142,425,21,COOL)
	ln(79,165,1033,165,STEEL)
	# At the frame, the contact closes only when the door is flush.
	# Neither the latch nor the test pad can energise this lead.
	var post=746.
	var lx=post-gap*138.
	var pts=PackedVector2Array([Vector2(post,338),Vector2(855,338),Vector2(855,260),Vector2(939,260)])
	g.draw_polyline(pts,fade(bright,.65),3.4,true)
	if lit and g.cfg.motion:
		var s=fposmod(g.time*.75,1.)*271.
		var pt=Vector2(post+s,338) if s<109. else Vector2(855,447-s) if s<187. else Vector2(668+s,260)
		disc(pt.x,pt.y,4,LAMP)
	disc(948,260,35,Color("19334b"))
	circle(948,260,36,bright,2.8)
	disc(948,260,24,bright)
	if lit:disc(948,260,17,Color("bcffdb"))
	center("亮   /   门关" if lit else "灭   /   门开",848,331,205,22,bright if lit else PAPER,"bold")
	var lh=hit("rc:readout2",877,199,145,141,not b.rdg.view)
	if lh:corner(882,203,134,135,SUN,13,2.3)
	rect(post+3,300,70,278,Color("2a4966"))
	rect(post+4,300,14,278,COOL)
	rect(post+3,427,71,69,BACK)
	rect(post+1,325,35,26,bright)
	ln(760,321,760,269,COOL,1.4)
	ln(760,269,722,237,COOL,1.4)
	center("门框触点",604,219,203,23,LIT,"bold")
	var fh=hit("rc:"+d.current(),674,227,151,154,active)
	if fh or b.rdg.view:corner(674,228,151,154,SUN,15,2.6)
	rect(lx-396,301,391,277,Color("255272"))
	rect(lx-391,306,384,267,Color("0e2945"))
	gradient(lx-391,306,384,32,Color("406485"),Color("284863"))
	rect(lx-28,324,28,29,COOL)
	# Bolt, guide shoe, spring and the inner release bar move on distinct axes.
	rect(lx-274,440,341-retreat,42,STEEL)
	rect(lx-274,440,341-retreat,9,LIT)
	rect(lx-176,428,37,66,COOL)
	rect(lx-207,425,19,72,COOL)
	for k in 13:
		var w=(116.-retreat)/13.
		var x=lx-138.+k*w
		ln(x,461+(12 if k%2 else -12),x+w,461+(-12 if k%2 else 12),RED if jam else MINT,3.2)
	rect(lx-22-retreat,430,14,62,SUN)
	if jam:
		ln(lx-56,420,lx-27,448,RED,6.)
		ln(lx-49,420,lx-65,420,RED,4.)
	ln(lx-184-retreat,458,lx-319,385+37.*down,COOL,11.)
	circle(lx-184-retreat,458,11,LIT,2.5)
	rect(lx-370,373+37*down,129,32,Color("bc582f"))
	rect(lx-371,372+37*down,127,22,SUN)
	for k in 5:ln(lx-351+k*20,376+37*down,lx-356+k*20,391+37*down,Color("90431e"),2.4)
	txt("柜内",98,330,20,COOL)
	ln(101,349,lx-401,349,COOL)
	txt("试压内闩",91,406,24,SUN,"bold")
	ln(111,425,lx-362,425+37*down,SUN,1.6)
	var press_id=d.current() if b.step==0 else "test"
	var ph=hit("rc:"+press_id,83,358,429,85)
	if ph:corner(lx-380,363+37*down,153,50,SUN,12.,2.6)
	var sh=hit("rc:readout1",lx-187,443,185,122,active)
	if sh:corner(lx-184,427,176,85,SUN,13.,2.4)
	center("弹件卡住" if jam else "弹件完好",lx-207,542,208,23,RED if jam else MINT)
	ln(104,613,1020,613,STEEL)
	for k in 2:
		var x=125.+456.*k
		var check=(log_ & (1<<k))!=0
		var selected=k==v[0]
		var over_=hit("rc:good" if k==0 else "rc:jam",x-27,632,397,118)
		var c=SUN if over_ else MINT if selected else COOL
		circle(x+8,667,13,c,2.)
		if selected:disc(x+8,667,7,c)
		txt("装上完好的弹件" if k==0 else "模拟报修的卡阻",x+42,677,23,c,"bold")
		var msg="还没试压"
		if check:msg="绿灯亮   →   闩没动，灯还亮着" if k else "绿灯亮   →   门开，灯灭"
		txt(msg,x+42,725,21,PAPER if check else STEEL)
		if over_:ln(x+42,741,x+340,741,c,2.)
	if not both and log_!=0:fit(hint(b),147,788,825,21,SUN)
	panel(p,e,b)

func lines(x,y,c):
	for k in 8:ln(x+k*11,y,x-34+k*11,y+54,c,4.2)

func traces(p,d,e,b):
	var row=p.SOURCES[b.rdg.key]
	p.exposure(row)
	txt("智核    /    控制盒封存影像　　掠光增强",71,150,22,LIT,"bold")
	# Two ROIs on the orange lid and a separate inner-surface report.
	lines(393,322,Color("73432d"))
	for k in 2:
		for j in 9:
			g.draw_arc(Vector2(619+35*k,368-10*k),7.+j*4.,-3.15+k*.55,.76+k*.68,34,Color("763622"),1.85,true)
	for j in 3:
		var id="rc:"+d.current() if b.step==j and j<2 else "rc:readout"+str(j)
		var x=[329.,554.,772.][j]
		var y=[292.,292.,633.][j]
		var size=Vector2(184,121) if j!=2 else Vector2(242,77)
		var lock_=j<2 and b.step>j
		var hi=hit(id,x,y,size.x,size.y,not lock_ and not b.rdg.view)
		var col=MINT if lock_ else SUN if hi else PALE
		if j!=2:
			corner(x,y,size.x,size.y,BACK,14.,4.)
			corner(x,y,size.x,size.y,col,14.,2.)
			rect(x+24,236,136,39,fade(BACK,.89))
			center(["甲区","乙区"][j]+("   ✓" if lock_ else ""),x+24,264,136,21,col,"bold")
		else:
			ln(x,y+67,x+231,y+67,col,1.6)
			center("丙区    /    盒内报告",x,y+31,231,21,col,"bold")
			center("无可测的新印",x,y+59,231,18,COOL)
	lines(133,637,COOL)
	txt("手套外纹   /   参照",248,672,22,LIT,"bold")
	txt("盒盖上的纹理来自掠光图。原物仍在封存。",103,755,20,COOL)
	panel(p,e,b)
