extends "res://ui/ink.gd"
# Simulate the *then-current* rights at the maintenance terminal, with no
# live destination. The file only contains a bit for each tested station key.
const NAVY=Color("0c203b")
const GLOW=Color("9edfea")
const GOLD=Color("ffd083")
const CUR=Vector2(1494,451)

func valid(b):
	var v=b.rdg.get("shifts",0)
	if not v is int or b.rdg.key!="061.oldpass":return false
	if b.step==0:return v==0
	if b.step==1:return v in [1,3,5]
	return v==7

func hint(b):
	if b.step==0:return "选一项操作，试试看这台机子能不能签发证明。"
	return "点柜上的白签，把剩下的签也试过。"

func act(p,d,b,part):
	if b.step>=2:return false
	if part in ["readout0","readout1","readout2"]:
		p.demo=-1.
		b.note="转交已有附件和开具证明，试验的是两项不同权限。" if part=="readout0" else "签发权限和查阅身份分开授予。"
		if b.step==1:b.note="这枚已经测过了。找柜上还没亮的那枚签。"
		b.wrong=2.
		g.sound.fx("fault",.36)
		return true
	if part!=d.current() and not (b.step==1 and part=="otherpass" and b.rdg.shifts==1):return false
	var mask=b.rdg.get("shifts",0)
	# The leftmost untested key takes focus for keyboard and controller.
	# The player can still start from the right, or save between the tests.
	if b.step==0:
		mask=1
		b.step=1
	elif part=="otherpass" or mask==3:mask|=4
	else:mask|=2
	b.rdg.shifts=mask
	if mask==7:b.step=2
	b.note=""
	b.wrong=.0
	b.rdg.info=false
	p.reset()
	g.sound.fx("scan",.52,.92+.093*b.step)
	g.reset_focus()
	g.checkpoint()
	return true

func bench(p,d,e,b):
	var a=p.SOURCES["061.oldpass"]
	var r=p.origin(a)
	p.exposure(a)
	var scale_=r.size/Vector2(1858.,846.)
	var machine=r.position+Vector2(1494,331)*scale_
	var key0=r.position+CUR*scale_
	var review=b.rdg.view
	var mask=int(b.rdg.get("shifts",0))
	var x=machine.x
	var y=machine.y
	var inspect=b.step==0
	center("权限试验     /     断开发信口",x-155,y-69,310,18,GLOW,"bold")
	ln(x-132,y-49,x+132,y-49,fade(GLOW,.6),1.4)
	if inspect:
		center("工位签  1",x-142,y-1,284,31,PAPER,"heading")
		center("等候选择操作",x-145,y+62,290,21,GOLD)
	else:
		center("转交外封      允许",x-146,y-6,292,25,MINT,"bold")
		center("签发证明      禁止",x-146,y+45,292,25,GOLD,"bold")
		center("已核对  %d / 3"%[3 if mask==7 else 1 if mask==1 else 2],x-142,y+87,284,17,PALE)
	var used=false
	for i in 3:
		var pos=key0+Vector2(54.*(i-1)*scale_.x,0.)
		var tested=(mask & (1<<i))!=0
		var selected=inspect and i==0
		if b.step==1:
			var id="rc:readout2" if tested else "rc:otherpass" if used else "rc:"+d.current()
			var over=hit(id,pos.x-39,pos.y-48,78,96)
			if over or not tested:corner(pos.x-38,pos.y-47,76.,94.,GOLD if over else GLOW,11.,2.)
			if not tested:used=true
		if tested or selected:disc(pos.x,pos.y,22.,MINT if tested else GOLD)
		center(str(i+1),pos.x-26,pos.y+9,52,26,NAVY,"bold")
	fit("南岸    /    工位签权限试验",76,134,490,22,GLOW,"bold")
	if inspect:
		for q in 3:
			var id="rc:"+d.current() if q==1 else "rc:readout"+str(q)
			pill(id,["转交外封","签发证明","查阅证件号"][q],115+q*292,655,258,67,false,true,24)
	else:
		for q in 3:
			var done=(mask & (1<<q))!=0
			var tx=115+q*292
			ln(tx,641,tx+238,641,MINT if done else PALE,2.2)
			center("工位签   "+str(q+1),tx,680,238,21,PAPER,"bold")
			center("未授权签发" if done else "待试",tx,725,238,25,MINT if done else PALE)
	var right_x=1118.
	fit(e.name,right_x,164.,420.,31,PAPER,"heading")
	fit(e.source,right_x,207.,420.,20,GLOW)
	for q in 2:ln(right_x+215*q,241,right_x+215*q+200,241,MINT if b.step>q else LINE,2.7)
	txt("已核对三枚" if review else "换签复测" if b.step else "一号签已就位",right_x,295,23,GOLD,"bold")
	var prompt=a[8] if review else a[6][b.step]
	if mask in [3,5]:prompt="还剩%s号签。再试一次，看看三枚签的权限是否相同。"%("三" if mask==3 else "二")
	para(prompt,right_x,351,418,25 if g.cfg.size==2 else 23,38,PAPER,"serif",4)
	if review:
		pill("rc:item","回到摘录",right_x,706,226,55,true)
	elif p.demo>=.0 and not b.rdg.info:
		var dx=right_x+6.
		var demo_age=fposmod(g.time-p.demo,3.) if g.cfg.motion else 2.7
		para("示范用的是空签。点选要试的操作，再换一枚，比较两次结果。",dx,506,395,21,33,GLOW,"ui",3)
		for j in 2:
			var k=demo_age>=.57+j*1.19
			var tx=dx+66+j*185.
			circle(tx,629,29,MINT if k else LINE,2.3)
			center("乙" if j else "甲",tx-37,638,74,23,MINT if k else PALE,"bold")
		ln(dx+110,629,dx+205,629,PALE,1.8)
		if g.cfg.motion:
			var h=dx+66.+smoothstep(.83,1.63,demo_age)*185.
			circle(h,629,41,GOLD,1.9)
	else:
		para("这里只有当班工位的授权记录。哪怕三枚签都试过，也查不出当时握着签的是谁。" if b.rdg.info else a[7] if b.wrong>.0 else "试验柜按当班的设置回答。每次换签，试的都得是同一项操作。",right_x,533.,415,21,32,GLOW,"ui",5)
	if not review:
		pill("rc:example","收起演示" if p.demo>=.0 else "操作演示",right_x,715,172,47)
		pill("rc:info","收起注释" if b.rdg.info else "权限范围",right_x+190,715,181,47)
	if b.note=="":txt("试验记录已经封存。" if review else hint(b),255,846,19,PALE)
