extends "res://ui/ink.gd"
# The paper order has not been authorized. Only a local simulation changes
# the rate. The scheduled departure lives in the existing save field t.n.
var demo_left=0.
var compare=false
const NAVY=Color("091b2c")
const ICE=Color("76e2ef")
const OIL=Color("ffb850")

func active():
	return g.s.get("mode","")=="dial" and g.flow.active().has("reserve25")

func clear():
	demo_left=0.
	compare=false

func update(dt):
	if demo_left>0.:demo_left=maxf(0.,demo_left-dt)

func preview():
	return 3 if not g.cfg.motion else roundi(3.*smoothstep(.3,1.98,3.45-demo_left))

func change(id):
	if not active():return false
	if id in ["inc","dec","dial"]:
		demo_left=0.
		g.s.temp.memo=""
		return false
	if id=="oil:try":
		demo_left=3.45 if demo_left<=0. else .0
		compare=false
	elif id=="oil:rate":
		compare=not compare
		demo_left=0.
	elif id=="submit" and (demo_left>0. or compare):
		clear()
		g.s.temp.memo="已回到现行油耗。请核对自己的排班，再签发。"
		return true
	else:return false
	g.s.temp.memo=""
	g.sound.fx("tick")
	return true

func hint(deep):
	if deep:return "十班的油里得留一班转运，最晚等九班。把起运标记拖到 9。"
	return "先看每班烧多少升。你选的班数只算等待，装箱和转运还要让冷机再跑一班。"

func reject(n):
	if n>=10:return "第十班结束时油已用完，开门装箱时冷机会停。把起运时间往前挪。"
	return "这样来得及，但还多留了 %d 班的油。法院需要尽量多的时间，能再等多久？"%(9-n)

func tick_label(n):
	if n==0:return "立即起运"
	return "等 %d 天"%[n/2] if n%2==0 else ("等半天" if n==1 else "等 %d 天半"%[n/2])

func draw(b,t):
	var demo=demo_left>0.
	var n=preview() if demo else int(t.n)
	var plan=b.reserve25
	var rate=int(plan.high if compare else plan.rate)
	var stock=int(plan.tank)
	var off=n*rate
	var usable=stock-off
	var finish=usable-rate
	var bad=finish<0
	var tone=RED if bad else MINT
	var light=g.time if g.cfg.motion else 0.
	var d=g.stage.directing
	d.draw_cel("coldgate20",.293,.47,1.626,.457)
	gradient(0,0,W,900,fade(NAVY,.46),fade(NAVY,.98),true)
	gradient(0,302,W,430,fade(NAVY,0.),NAVY)
	rect(0,725,W,175,NAVY)
	gradient(0,0,W,248,fade(NAVY,.96),fade(NAVY,0.))
	txt("冷备外廊     /     机组本地推演",94,156,20,ICE,"bold")
	txt("封检令还没到，最晚能等几班再起运？",91,207,34,PAPER,"heading")
	pill("oil:try","收起示范" if demo else "看一遍示范",1090,139,187,54,false,true,21)
	pill("oil:rate","回到现行" if compare else "试算升档",1290,139,209,54,false,true,21)
	var x=530
	rect(x-21,236,1013,253,fade(NAVY,.84))
	ln(x-21,237,1522,237,fade(ICE,.46))
	var state="未签发   /   升档模拟" if compare else ("练习   /   假设等三班" if demo else "现行   /   库门关闭")
	txt(state,x+10,281,21,RED if compare else ICE,"bold")
	right("每班 12 小时    ·    耗油 %d 升    ·    转运另占 1 班"%rate,861,282,619,21,PAPER,"bold")
	txt("库存  %d L"%stock,x+11,343,27,OIL,"heading")
	txt("等待用油  %d L"%off,x+315,343,24,PAPER,"bold")
	right("还差 %d L"%(-finish) if bad else "转运后余油  %d L"%finish,x+598,343,345,25,tone,"bold")
	# Width measures litres. When the plan runs dry, show the missing
	# portion distinctly instead of clamping the plan to a full shift.
	var width=928.
	var scale_=width/maxf(100.,off+rate)
	var start=x+13.
	rect(start,373,stock*scale_,48,fade(OIL,.72))
	for j in n:
		var step=start+scale_*rate*j
		rect(step,373,rate*scale_-3,48,Color("386887") if step<start+stock*scale_ else fade(RED,.73))
	rect(start+off*scale_,373,rate*scale_,48,ICE)
	if bad:
		var a=start+scale_*stock
		rect(a,373,-finish*scale_,48,Color("8b3a34"))
		for j in range(0,ceili(-finish*scale_)-7,11):ln(a+j,421,a+j+7,373,RED,2.)
	ln(start+stock*scale_,363,start+stock*scale_,431,PAPER,2.)
	if n:txt("等候",start+9,405,17,PAPER,"bold")
	center("转运",start+off*scale_,405,rate*scale_,18,INK,"bold")
	txt("开门前还剩  %d 升"%usable if usable>=0 else "尚未开门，冷机就会停转",x+12,465,22,tone,"bold")
	right("模拟不会改变实际档位" if compare else "一格半天   /   "+tick_label(n),831,465,646,22,PAPER,"bold")
	# Rail deliberately shares the established mouse, gamepad and
	# keyboard positions with other chapter clocks.
	var pos=240.+n*112.
	var hot=hit("dial",201,534,1196,137)
	pill("dec","−",87,550,90,74,false,t.n>0 or demo,38)
	pill("inc","＋",1421,550,90,74,false,t.n<10 or demo,38)
	for j in 10:
		var xx=240.+112*j
		var c=Color("386887") if j<n else ICE if j==n else fade(OIL,.28)
		rect(xx+2,569,108,47,c)
		center("转运" if j==n else "等候" if j<n else "·",xx,600,112,20,INK if j==n else PAPER,"bold")
	for j in 11:
		var xx=240.+112*j
		ln(xx,618,xx,628,LINE,2.)
		center(str(j),xx-43,656,86,22,SUN if j==n else PALE,"mono")
	ln(pos,531,pos,622,OIL,3.)
	dia(pos,541,15. if hot else 11.,OIL)
	if demo:
		var ghost=240.+336.*smoothstep(.3,1.98,3.45-demo_left) if g.cfg.motion else 576.
		circle(ghost,541,21.+2.*sin(7.*light),PAPER,2.1)
		ln(ghost+15,557,ghost+27,571,PAPER,4.)
	var text="拖动起运标记，或用左右键调一班。再看冷机能否撑到验装结束。"
	if demo:text="例子里等三班用 30 升，另留 10 升转运。示范结束后恢复你的排班。"
	elif compare:text="升档只是一份通知。比较两种油耗，回到现行档位再决定。"
	elif n==10:text="等到第十班结束，转运就要多占一班。"
	center(text,109,724,1382,23,tone if bad else PALE,"bold")
	if t.memo=="":fit("调度只算现有燃料。未到的调油车不能算进库存。",92,824,925,21,DIM)
	pill("submit","确认起运时间    ›",1176,775,326,67,true,not demo and not compare,22)
