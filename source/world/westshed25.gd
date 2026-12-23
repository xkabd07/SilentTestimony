extends "res://ui/ink.gd"
# Coordinates in the four cells of the observation plate. Values are obtained
# from the fitted surface scan, never from pixel distances in perspective.
const PLATE="rationcuts25"
const SLOT=Rect2(54,180,959,600)
const LABELS=[
	["落脚","托盘搁在台面上，哪两处最占地方？","两只脚的外沿相距 36 厘米。","盘扣悬在半空。台面只托住底下的脚。",[[74,377],[180,303],[616,303],[720,377]],9],
	["平放","花卷只能平放。找出盘底浅线的两端。","盘底能摆下 30 厘米宽的东西。","斜边上搁不稳。看看油印里那两道细线。",[[60,257],[172,204],[621,204],[734,257]],6],
	["外台","水从哪张台子上往下滴？沿台边从墙根找到外沿。","外台深 32 厘米，水顺着边往下滴。","别跨过道连线。外台的边上还挂着水珠。",[[104,323],[314,232],[413,279],[728,414]],12],
	["内台","再看看干的那张，沿着台边找出同一方向的两端。","内台深 40 厘米。门口净宽只有 44 厘米。","装着碗的那边没沾水。沿上表面找两端。",[[104,323],[314,232],[413,279],[728,414]],3],
	["过门","卸下提带时，底下那根硬撑臂会卡在哪两头？","撑臂连着端帽，一共 48 厘米。","钩子可以晃动。找硬撑臂两端的铜帽。",[[207,392],[275,361],[518,361],[584,392]],9],
	["试挂","撑臂卸掉了。两袋一样重的饭要分别挂在什么地方？","两边各挂一份，带子等长，试包停稳了。","铜帽随撑臂一起卸下了。试着用提带上的钩。",[[209,400],[275,361],[518,361],[584,400]],6],
	["一份","红绳这份要留给孩子。看它贴着台面的这一边有多宽。","一包的底边长 16 厘米。","蓝绳那份先不算。找红绳包底下的两个角。",[[106,365],[375,365],[517,297],[651,365]],3],
	["两份","饭包不能叠。并排摆好以后，合起来占多宽？","两包并排 32 厘米。实装后两份等重。","里头那条缝贴紧了。看两包最外边的角。",[[106,365],[375,365],[517,297],[651,365]],9]
]
func cell(i):
	return Rect2(2+793*(i%2),2+496*floori(i/2.),789,492)
func active():
	return g.s.get("partner",{}).get("src","")=="080"
func which(m):
	var p=g.s.partner
	return 2*p[p.actor]+m.index
func point(i,k):
	var v=LABELS[i][4][k]
	return SLOT.position+(Vector2(v[0],v[1])-Vector2(2,2))*SLOT.size/Vector2(789,492)
func valid(m):
	var mask=m.get("port",0)
	return typeof(mask)==TYPE_INT and mask>=0 and mask<16 and bits(mask)<=2 and (m.next<m.tasks.size() or mask==0)
func bits(mask):
	var count=0
	for k in 4:
		if mask&(1<<k):count+=1
	return count
func hint(m,deep):
	var a=LABELS[which(m)]
	if not deep:return a[1]+"  选两处，再让智核核对。"
	var points=[]
	for k in 4:
		if a[5]&(1<<k):points.append("ABCD"[k])
	return a[3]+"  试试 "+points[0]+" 和 "+points[1]+"。"
func choose(m,k):
	if k not in range(4):return
	var mask=m.get("port",0)
	if bits(mask)==2 and (mask&(1<<k))==0:mask=0
	m.port=mask^(1<<k)
	g.sound.fx("tick",.5,.89+.08*k)
func click(w,id):
	var m=w.meter()
	if w.ready():return false
	if id.begins_with("westray:"):
		choose(m,int(id.get_slice(":",1)))
		w.fade_fail=0.
		g.checkpoint()
		return true
	if id=="read_scale":
		if m.get("port",0)!=LABELS[which(m)][5]:
			m.attempts+=1
			w.fade_fail=6.
			g.sound.fx("fault",.45)
			return true
		m.erase("port")
		m.cursor=int(w.task().aim)
		g.sound.fx("scan",.6)
		return false
	return true
func draw(w):
	var m=w.meter()
	var i=which(m)
	var idx=floori(i/2.)
	var a=LABELS[i]
	var ready=w.ready()
	var mask=a[5] if ready else m.get("port",0)
	var c=g.partners.SHADE[g.s.partner.actor]
	var bad=w.fade_fail>0. and bits(mask)==2
	var phase=fposmod(w.seconds*.43,1.) if g.cfg.motion else .5
	var shade=RED if bad else SUN if not ready else MINT
	fit("西棚     /     "+g.partners.site().title,55,151,619,31,PAPER,"heading")
	right("智核侧扫     ·     "+g.partners.TEAM[g.s.partner.actor],683,149,330,19,c,"bold")
	image_part(PLATE,cell(idx),SLOT)
	if i==5:
		# Lift the removable bar out of the optical overlay before testing hooks.
		rect(269,633,535,100,fade(DEEP,.91))
		center("撑臂已卸下   ·   等重试挂",269,704,535,18,PALE)
	if g.cfg.motion and not ready:
		var y=182+592*phase
		gradient(55,y-minf(y-180,53.),956,minf(y-180,53.),fade(MINT,0),fade(MINT,.16))
		ln(55,y,1010,y,fade(MINT,.41),1.5)
	var selected=[]
	for k in 4:
		if mask&(1<<k):selected.append(point(i,k))
	if selected.size()==2:
		var x=selected[0]
		var z=selected[1]
		ln(x.x,x.y,z.x,z.y,fade(DEEP,.81),8.)
		ln(x.x,x.y,z.x,z.y,shade,3.)
		if i==5 and mask==6:
			for pt in selected:
				var dy=(1.-smoothstep(.0,.62,phase))*sin(phase*17.)*10. if g.cfg.motion else 0.
				ln(pt.x,pt.y,pt.x,pt.y+47+dy,SUN,3.)
				dia(pt.x,pt.y+48+dy,9,SUN)
	for k in 4:
		var v=point(i,k)
		var on=mask&(1<<k)
		if ready and not on:continue
		var hot=hit("westray:"+str(k),v.x-37,v.y-37,74,74,not ready)
		var col=shade if on else PAPER if hot else LIT
		disc(v.x,v.y,25 if hot else 20,fade(DEEP,.92))
		circle(v.x,v.y,23 if hot else 20,col,2.4)
		center("ABCD"[k],v.x-22,v.y+7,44,20,col,"bold")
		if on:circle(v.x,v.y,28,col,1.8)
	corner(54,180,959,600,c,24,2.)
	fit("选两处做标记    ·    再点一次撤回    /    方向键选点，回车确认",59,830,922,19,DIM)
	fit("换班前     /     "+("交接记录" if ready else "第 %d 处，共两处"%(m.index+1)),1072,163,442,19,c,"bold")
	fit(a[0],1069,235,439,37,PAPER,"heading")
	para(g.partners.site().note if ready else a[1],1073,291,447,23,36,PAPER,"ui",5)
	for j in 2:
		var y=467+96*j
		var record=LABELS[2*idx+j]
		var done=j<m.next
		var hot=hit("ws_view:"+str(j),1069,y-37,456,90,ready)
		var ink=c if done or j==m.index else DIM
		ln(1071,y-30,1514,y-30,ink if hot or m.index==j else LINE)
		fit(record[0],1073,y,407,18,ink,"bold")
		fit(record[2] if done else "等你选好两处" if j==m.index else "待查",1073,y+35,441,19,PAPER if done else DIM)
	if ready:
		fit("点上面的记录，可以重看标记。",1073,698,444,19,c)
		pill("accept_record","收好记录     ›",1070,767,446,67,true,true,22)
	else:
		var msg=a[3] if bad else "选两处才能看出距离。" if w.fade_fail>0 else "已标记 %d / 2"%bits(mask)
		para(msg,1073,666,441,20,29,RED if w.fade_fail>0 else c,"ui",3)
		pill("read_scale","试挂两包" if i==5 else "核对标记",1070,767,446,67,true,true,22)
