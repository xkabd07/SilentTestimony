extends "res://ui/ink.gd"
# In-place demonstration for the field manual. Miniatures use synthetic
# examples. They never read the answer, touch a save or dispatch case actions.
const LIGHT=Color("a9ece9")
const FROST=Color("86b0ca")
const BRASS=Color("ffc386")
const NIGHT=Color("081c31")
const SETS={
	"pulses25":["duplicate25","示例有三帧。看第一个槽","再看另一个槽，01 收到两遍","02 只有上轮的记录，标记 02"],
	"westshed25":["rimscan","假设要查盒底，先点左下角","再点另一头，连出底边","核对两点，智核会报出底宽"],
	"scores25":["precision","点四位，观察副屏小数","再点留空，看哪行没了数字","把芯片拖到你的判断上"],
	"berth25":["pier25","顺着箭头，把货车开出舱门","看车头向哪边转，补水口在哪一侧","点亮所有可能的泊位，再查运单"],
	"index25":["folio","点页签，先看左页的来源","拖到右页的一行，松开归档","页签上出现字母，点它能改"],
	"interval25":["timebands","两面钟都换成同一地的时间","两条色带各向前后留一格","从最早一端量到最晚一端"],
	"notice25":["folio","点右页的条款","左页立刻出现公示文字","再点一次就能撤下"],
	"flyby25":["range25","沿时间轴拖动读针，跟着信号走","读针停在信号刚到近台的位置","第二步把青色尺拖到橙色带左端"],
	"sky25":["sky","用两端的星判断要往哪边转","水平拖动金图，直到参照星重合","锁定后，点仍然分开的光点"],
	"echo25":["pulse25","看发出的几段脉冲，记住长短顺序","在接收记录里挑出同样的波形","用往返时间复核，记得算上回程"],
	"cash25":["counting","选票角，看两张票的完整收款号","两联同号，签收时间也相同","先印的一张入账，补打的附后"],
	"quorum25":["seats","点代投席，试着改变总席数","拖到一盏灯，前面的灯一起亮","减去一票，检查是否仍能通过"],
	"north25":["way","有橙色路标的地方得先装灯","再亮一盏，看看两边的光","两边都亮，中间这一盏可以等"],
	"ballots25":["ballots","点选材料，查看背面的登记","拖到槽口，也可以直接点槽口","想改结果，重新选卡再换槽"],
	"crossing25":["passage","先看队伍多宽、何时到门","选中队伍，拖到能走的路口","核对时段，排好后试走"],
	"tablelens25":["micro25","拖动找到纸上的小字","滚轮向上，或按 R 放大","点原件或按 E 检查"],
	"linkup":["remote","在病区接入现场镜头","按 D 向右平移","对准后按 E 调阅原件"],
	"cotdesk":["cot","点桌上的一件实物","检查后会留下青色标记","用 D 换一件，按 E 查看"],
	"flight":["twoleg","从本站发出，单程走三格","向右数三格，点下方轨道","再数三格，点上方轨道"],
	"exposures":["missing","看补帧里的时标  +2","把它拖到 +1 和 +3 之间","沿着光点再看一遍"],
	"dispatch":["proofread","选待核消息","查看能核实它的记录","时间对不上，选择相反"],
	"minutes":["proofread","选底稿里的一句","翻到能查这件事的原件","原件写得更晚，落印为相反"],
	"clinic":["plates","看影像下方的拍摄方式","同一拍法的拖进片槽","只改副本，跟原档比对"],
	"chronometry":["clock","点亮与问题有关的读数","按要求再选一项或校正","核对出处，选能成立的判断"],
	"interior":["walk","点地面走近","按 Q 找细节","靠近后按 E 查看"],
	"field":["walk","选一处落脚点","按 Q 扫视","点物件自动走近"],
	"seek":["walk","走向相邻街区","找到能使用的物品","靠近后看操作提示"],
	"valve":["pipe","先在模拟中试","点圆环改变水路","看箭头，判断水从哪儿来"],
	"registry":["slide","观察断开的细纹","左右移透明层","纹路接上，再看背面"],
	"writes":["slide","认出两排的年份","分别移向中央","同月才能扣合"],
	"reports":["slide","选中一份报告","移动透光片","对准三角后看页脚"],
	"overlap":["slide","认清上下两层","拖动一层对位","固定后再查多余的印"],
	"trace":["waves","找一对相邻的峰","拖动下排","对齐后比较间隔"],
	"specimen":["angle","正面先看一遍","拖动边缘换角度","换个方向再看一次"],
	"body":["angle","先看外置影像","转动检视镜","停在要留影的细节上"],
	"link":["pair","点选第一件证物","再点第二件","连线后核对依据"],
	"cross":["pair","先选一句证词","再选相关物证","点出示，等对方答复"],
	"verdict":["pair","拿起一联意见","拖到相应的行","放稳后再查下联"],
	"match":["pair","选左边一项","找出右边的对应项","再检查配对依据"],
	"dental":["teeth","正对患者看","从门牙往后数","患者的左侧在你的右边"],
	"path":["route","从起点沿箭头拖动，或逐站点选","保留这条路，对比全程用时","在右侧引用原件，再提交路线"],
	"grid":["grid","看行尾的总数","这一行需要三枚印","只有三格，都要标上"]
}
var page=-1
var start=.0
func restart():
	page=-1
	start=g.shell.age
func choose(n):
	page=n
	start=g.shell.age
func cursor(p,held):
	if held:disc(p.x,p.y,13,fade(BRASS,.34))
	circle(p.x,p.y,held_radius(held),BRASS,2)
	disc(p.x,p.y,3.7,PAPER)
func held_radius(down):return 9 if down else 12
func paint(key,x,y):
	var words=SETS[key]
	var t=maxf(.0,g.shell.age-start)
	var n=page if page>=0 else floori(t/2.05)%3 if g.cfg.motion else 0
	var u=smoothstep(.10,.78,fposmod(t,2.05)/2.05) if page<0 and g.cfg.motion else 1.
	var v=(float(n)+u)/3.
	var h=Vector2(x+187.,y+75.)
	var a=h-Vector2(112,0)
	var b=h+Vector2(112,0)
	var q=clampf(n-1.+u,.0,1.)
	rect(x,y,832,145,NIGHT)
	ln(x+376,y+18,x+376,y+126,fade(FROST,.32),1)
	match words[0]:
		"rimscan":
			var lo=h+Vector2(-91,16)
			var hi=h+Vector2(91,16)
			frame(lo.x,lo.y-62,182.,62.,FROST,3.)
			if n>1 or n==1 and u>.54:ln(lo.x,lo.y,hi.x,hi.y,LIGHT,4.)
			for j in 3:
				var spot=[lo,hi,h+Vector2(-91,-46)][j]
				var tint_=BRASS if n>j or n==j and u>.54 and j!=2 else FROST
				disc(spot.x,spot.y,13,INK)
				circle(spot.x,spot.y,13,tint_,2.)
			center("示例     24 厘米" if n==2 and u>.53 else "核对标记",h.x-109.,h.y+53,218,18,LIGHT,"bold")
			cursor(h.lerp(lo,u) if n==0 else lo.lerp(hi,u) if n==1 else hi.lerp(h+Vector2(20,47),u),u>.58)
		"duplicate25":
			circle(h.x-75,h.y-3,51,BRASS,2.)
			for j in 3:
				var p=h+Vector2(-75,-3)+Vector2.UP.rotated(j*TAU/3.)*45.
				disc(p.x,p.y,18,BRASS if n==2 and j==1 else LIGHT)
				center("0"+str(j+1),p.x-24,p.y+6,48,16,INK,"mono")
			var other=n>=1 and (n==2 or u>.42)
			center("乙槽" if other else "甲槽",h.x+5,h.y-27,157,18,LIGHT)
			center("01    本轮",h.x+5,h.y+5,157,18,FROST)
			center("03    本轮" if other else "02    上轮",h.x+5,h.y+35,157,18,FROST if other else BRASS)
			cursor(h+Vector2(65.-(107.*u if n==2 else 0.),26. if n==2 else -30.),u>.56)
		"counting":
			for j in 2:
				var p=h+Vector2(-82.+156.*j,0)
				var color_=LIGHT if j==0 else BRASS
				rect(p.x-70.,p.y-46.,139.,82.,FROST)
				center("东  06",p.x-70.,p.y-20.,139.,18,INK,"bold")
				if n>0 or j==0 or u>.55:
					center("签收 09:15",p.x-70.,p.y+3.,139.,16,INK)
					center(["印 09:15","印 10:20"][j],p.x-70.,p.y+25.,139.,16,INK)
				if n==2 and (not j or u>.54):center(["入账","附后"][j],p.x-70.,p.y+57.,139.,16,color_,"bold")
			cursor(h+Vector2(lerpf(-37.,143.,u) if n!=1 else lerpf(139.,-33.,u),-24.+30.*n),u>.5)
		"way":
			var mid=h+Vector2(.0,6.)
			ln(mid.x-144,mid.y+25,mid.x+144,mid.y+25,LINE,12.)
			for j in 3:
				var pos=mid+Vector2(93.*(j-1),0)
				var on=j==0 and (n>0 or u>.56) or j==2 and (n==2 or n==1 and u>.53)
				if j==0:dia(pos.x,pos.y-51,7,BRASS)
				if on:poly([pos+Vector2(0,-20),pos+Vector2(-92,32),pos+Vector2(92,32)],fade(BRASS,.36))
				ln(pos.x,pos.y-18,pos.x,pos.y+24,FROST,2.)
				disc(pos.x,pos.y-21,9,LIGHT if on else LINE)
			if n==2:center("借光",mid.x-40,mid.y+48,80,17,LIGHT)
			cursor(mid+Vector2(-93 if n==0 else lerpf(-93,93,u) if n==1 else 93-93*u,-22),n<2 and u>.57)
		"precision":
			var turn=n>0 or u>.53
			var open=n>1 or n==1 and u>.56
			center("四位",a.x-30,a.y-36,84,18,LIGHT if turn else FROST)
			center("留空",b.x-54,b.y-36,84,18,LIGHT if open else FROST)
			center("0.0012" if turn else "0.00",a.x-55,h.y+5,135,23,FROST,"mono")
			center("—" if open else "0.0000" if turn else "0.00",b.x-78,h.y+5,135,23,FROST,"mono")
			var p=a+Vector2(10,34)
			var dest=b+Vector2(-28,34)
			center("标记",dest.x-50,dest.y+7,100,18,BRASS)
			var loc=p.lerp(dest,u if n==2 else .0)
			disc(loc.x,loc.y,18,LIGHT)
			cursor(loc if n==2 else Vector2(a.x+30 if n==0 else b.x+2,h.y-33),n==2 or u>.53)
		"ballots":
			var left_slot=h+Vector2(-83,-32)
			var right_slot=h+Vector2(83,-32)
			var base=h+Vector2(0,35)
			for j in 2:
				var pos=[left_slot,right_slot][j]
				var col=LIGHT if j else BRASS
				center(["另存","计入"][j],pos.x-55,pos.y-4,110,18,col)
				rect(pos.x-51,pos.y+4,102,6,col)
			var fp=base.lerp([left_slot,right_slot][maxi(0,n-1)],u) if n else base
			rect(fp.x-32,fp.y-22,64,44,FROST)
			center("凭证",fp.x-32,fp.y+6,64,16,INK)
			cursor(fp+Vector2(21.,8.),n>0 or u>.57)
		"pier25":
			var tip=h-Vector2(8.,32.)
			var end=tip+Vector2(0,76.)
			var origin=tip-Vector2(111.,0.)
			var route=origin.lerp(tip,u) if n==0 else tip.lerp(end,u) if n==1 else end
			ln(origin.x,origin.y,tip.x,tip.y,FROST,4.)
			ln(tip.x,tip.y,end.x,end.y,FROST,4.)
			ln(tip.x+17,tip.y-16,tip.x+17,tip.y+10,PAPER,4.)
			arrow(origin.x+46,origin.y,BRASS)
			g.cases.berth.drop(tip+Vector2(32,50),8.)
			disc(route.x,route.y,7.,BRASS)
			if n==2:
				circle(origin.x,origin.y,17.,BRASS,3.)
				cursor(route.lerp(origin,u),u>.8)
		"folio":
			var sign_page=key=="notice25"
			rect(h.x-140,h.y-44,132,96,FROST)
			var tab=h+Vector2(-104,35)
			var end=h+Vector2(70,-17)
			for k in 2:
				var row_y=h.y-17+45*k
				txt("A" if not k else "B",h.x+15,row_y+5,17,BRASS,"bold")
				ln(h.x+40,row_y,h.x+132,row_y,LINE if k or not n else LIGHT,4.)
			for j in (3 if not sign_page or n==1 else 0):ln(h.x-124,h.y-25+18*j,h.x-34,h.y-25+18*j,NIGHT,3.)
			if not sign_page:
				var pos=tab.lerp(end,u if n==1 else .0)
				rect(pos.x-19,pos.y-15,40,28,BRASS)
				center("A" if n==2 else "1",pos.x-19,pos.y+6,40,17,NIGHT,"bold")
				cursor(pos,n==1 or u>.52)
			else:cursor(end,n!=1 and u>.52)
		"timebands":
			for j in 2:
				var row_y=h.y-34+42*j
				var move_x=h.x-53+j*91+(1.-u)*38 if n==0 else h.x-53+j*91
				var w=32.*(1. if n==2 else u if n==1 else .0)
				ln(h.x-135,row_y,h.x+135,row_y,LINE,2.)
				rect(move_x-w,row_y-11,w*2,22,fade(BRASS if j else LIGHT,.61))
				dia(move_x,row_y,7,PAPER)
				if not n and j:cursor(Vector2(move_x,row_y),true)
			if n==2:
				ln(h.x-85,h.y+44,h.x-85+155*u,h.y+44,BRASS,3.)
				cursor(Vector2(h.x-85+155*u,h.y+44),true)
		"range25":
			var tip=h+Vector2(76,-28)
			if n<2:
				var span=1. if n else u
				var loc=a.lerp(tip,span)
				ln(a.x,a.y,tip.x,tip.y,FROST,2.)
				circle(tip.x,tip.y,12,LIGHT,2.)
				ln(loc.x,loc.y-19.,loc.x,h.y+44.,BRASS,2.)
				disc(loc.x,loc.y,6.,LIGHT)
				cursor(Vector2(loc.x,h.y+26.),true)
			else:
				rect(h.x-18,h.y-25,149,18,BRASS)
				for j in roundi(5.*u):rect(a.x+j*18.8,a.y+8,16,16,LIGHT)
				cursor(a+Vector2(94*u,16),true)
		"sky":
			for j in 4:
				var pos=Vector2(-102+64*j,[-21,21,-23,4][j])
				var anchor=h+pos
				var dot=h+(pos+Vector2(53 if j==3 else 0,0)).rotated(.29*(1.-u) if n==0 else 0.)+Vector2(34.*(1.-q),0)
				circle(anchor.x,anchor.y,12,FROST,1.9)
				dia(dot.x,dot.y,6,BRASS)
				if n==2 and j==3:ln(anchor.x+12,anchor.y,dot.x,dot.y,LIGHT,1.7)
			cursor(h+Vector2(107.,36.*(1.-u)) if n==0 else h+Vector2(34.*(1.-u),0) if n==1 else h+Vector2(143.*u,4),n<2 or u>.7)
		"pulse25":
			for j in 2:
				for k in 3:
					var loc=h+Vector2(-124+39*k,-31+j*64)
					rect(loc.x,loc.y-10,27 if k==2 else 13,20,BRASS if j==0 else (FROST if n==0 else LIGHT))
			ln(h.x+22,h.y-30,h.x+129,h.y-30,LINE,2.)
			ln(h.x+129,h.y-30,h.x+129,h.y+30,LINE,2.)
			ln(h.x+129,h.y+30,h.x+22,h.y+30,LINE,2.)
			if n==2:disc(h.x+22+107*minf(1.,minf(u,1.-u)*2.5),h.y+clampf(300.*(u-.5),-30.,30.),7.,LIGHT)
			cursor(h+Vector2(-119.+u*79.,-31.+64.*minf(n,1)),n==1 and u>.7)
		"seats":
			var pick=h+Vector2(79,-37)
			var yes=6 if n==2 and u>.64 else roundi(7.*q)
			var left=h+Vector2(-137,15)
			var dec=h+Vector2(138,39)
			var proxy=n>0 or u>.68
			txt("席位试排",h.x-141,h.y-29,20,FROST)
			center("代投席",pick.x-42,pick.y+7,84,19,BRASS if proxy else FROST)
			frame(pick.x-48,pick.y-20,96,40,BRASS if proxy else FROST,1.7)
			for j in 10:
				var loc=left+Vector2(27*j,14.*sin(j*PI/9))
				if j>6:dia(loc.x,loc.y,9,BRASS if proxy else LINE,false)
				else:circle(loc.x,loc.y,8,FROST,1.4)
				if j<yes:disc(loc.x,loc.y,6,LIGHT)
			circle(dec.x,dec.y,16,FROST,1.3)
			ln(dec.x-7,dec.y,dec.x+7,dec.y,FROST,2.)
			var last=left+Vector2(162,12)
			cursor(a.lerp(pick,u) if n==0 else left.lerp(last,u) if n==1 else last.lerp(dec,u),n==1 or u>.68)
		"passage":
			var start_at=h+Vector2(-78,36)
			var end_at=h+Vector2(78,-32)
			for x_ in [a.x,b.x-88]:
				frame(x_,h.y-51,91,44,FROST,1.6)
			center("0.8 米",a.x,h.y-21,91,18,FROST)
			center("1.6 米",b.x-88,h.y-21,91,18,LIGHT)
			var p_=start_at.lerp(end_at,q)
			rect(p_.x-44,p_.y-17,88,36,INK)
			center("1.1 米",p_.x-44,p_.y+7,88,18,BRASS)
			cursor(p_+Vector2(24,15),n==1)
			if n==2:frame(b.x-89,h.y-52,94,47,LIGHT,3.)
		"twoleg":
			var from_=h+Vector2(-139,-28)
			var station=h+Vector2(-19,30)
			var reply=h+Vector2(101,-28)
			for k in 2:
				var y_=from_.y+k*58
				ln(from_.x-13,y_,from_.x+293,y_,FROST,1.)
				for i in 8:ln(from_.x+i*40,y_-6,from_.x+i*40,y_+6,FROST,1.6)
			disc(from_.x,from_.y,6,LIGHT)
			var out_=from_.lerp(station,q)
			var back_=station.lerp(reply,clampf(n-2.+u,0.,1.))
			if n>0:
				ln(from_.x,from_.y,out_.x,out_.y,LIGHT,2.)
				dia(out_.x,out_.y,8,LIGHT)
			if n>1:
				ln(station.x,station.y,back_.x,back_.y,BRASS,2.)
				dia(back_.x,back_.y,8,BRASS)
			cursor((back_ if n==2 else out_)+Vector2(4,0),n>0)
		"missing":
			var src=h+Vector2(111,-37)
			var dst=h+Vector2(0,25)
			for i in 5:
				var p=h+Vector2((i-2)*63,25)
				frame(p.x-28,p.y-30,56,60,FROST)
				if i==2:continue
				center("+"+str(i),p.x-27,p.y+22,54,15,PALE,"mono")
				disc(p.x,p.y-i*5,4,LIGHT)
			var tile=src.lerp(dst,q)
			rect(tile.x-27,tile.y-29,54,58,Color("4b3126"))
			frame(tile.x-27,tile.y-29,54,58,BRASS)
			center("+2",tile.x-27,tile.y+22,54,15,BRASS,"mono")
			disc(tile.x,tile.y-10,4,BRASS)
			if n==2:
				var pos=h+Vector2((u-.5)*252,25-20*u)
				circle(pos.x,pos.y,10,BRASS,2)
			else:cursor(tile+Vector2(9,8),n==1)
		"proofread":
			var word=h+Vector2(-81,-8)
			var tab=h+Vector2(73,-39)
			var stamp=h+Vector2(75,42)
			rect(h.x-151,h.y-51,137,104,Color("f7ecde"))
			center("开门 8 点",h.x-149,h.y-3,133,18,NIGHT,"serif")
			ln(h.x-137,h.y+6,h.x-31,h.y+6,Color("b35f34"),2.)
			center("甲   值班簿",tab.x-62,tab.y+10,139,17,LIGHT)
			if n>0:
				center("开门 9 点",tab.x-55,h.y+4,126,18,PAPER)
				center("与原件相反",tab.x-55,h.y+47,126,17,BRASS)
			if n==2 and u>.7:circle(word.x,h.y+28,14.,Color("a44131"),2.)
			cursor(a.lerp(word,u) if n==0 else word.lerp(tab,u) if n==1 else tab.lerp(stamp,u),u>.86)
		"plates":
			var pick=h+Vector2(-80,-24)
			var dest=h+Vector2(-78,41)
			for j in 3:
				var p=pick+Vector2(j*80,0)
				circle(p.x,p.y,19.,FROST,2.)
				disc(p.x+4,p.y,4.+j*2.,LIGHT)
				center("甲" if j<2 else "乙",p.x-21,p.y+36,42,15,PALE)
			ln(h.x-121,h.y+43,h.x+121,h.y+43,LIGHT,2.)
			var p=pick.lerp(dest,q)
			if n>0:dia(p.x,p.y,8.,BRASS)
			if n>=2:
				dia(h.x,h.y+41,8.,BRASS)
				dia(h.x+132,h.y-17,9.,BRASS,u>.8)
			cursor(a.lerp(pick,u) if n==0 else p if n==1 else dest.lerp(h+Vector2(132,-17),u),n==1 or u>.85)
		"clock":
			var ctr=h-Vector2(63,0)
			var start1=ctr+Vector2(-44,0)
			var end1=ctr+Vector2(44,0)
			circle(ctr.x,ctr.y,45,FROST,2.)
			for k in 12:
				var p=ctr+Vector2.RIGHT.rotated(k*PI/6.)*45.
				disc(p.x,p.y,2.,FROST)
			if n>=1:g.draw_arc(ctr,45,PI,PI+PI*q,40,BRASS,4.,true)
			dia(start1.x,start1.y,8,LIGHT)
			dia(end1.x,end1.y,8,BRASS,n>0)
			center("07:10",ctr.x-43,ctr.y+6,86,16,PALE,"mono")
			for i in 3:
				circle(h.x+48,h.y-25+i*25,7,LIGHT)
				ln(h.x+62,h.y-25+i*25,h.x+133,h.y-25+i*25,FROST,2.)
			var pick=h+Vector2(48,0)
			cursor(a.lerp(start1,u) if n==0 else (start1.lerp(end1,u) if n==1 else end1.lerp(pick,u)),u>.85)
		"micro25":
			var mag=1.+q*.64
			var p=h+Vector2(92.*(1.-u) if n==0 else 0.,.0)
			var edge=p-Vector2(63,34)*mag
			rect(edge.x,edge.y,126.*mag,68.*mag,FROST)
			for j in range(4):
				ln(p.x-48.*mag,p.y-17.*mag+11.*j*mag,p.x-10.*mag,p.y-17.*mag+11.*j*mag,INK,1.44)
			var a1=p+Vector2(26,0)*mag
			frame(a1.x-17.*mag,a1.y-16.*mag,34.*mag,32.*mag,INK,1.65)
			center("收",a1.x-17.*mag,a1.y+6.*mag,34.*mag,int(17*mag),INK,"serif")
			cursor(a1+Vector2(6,13),n==0 or n==2 and u>.43)
			if n==2:corner(a1.x-36,a1.y-34,72,68,LIGHT,11,2)
		"remote":
			var focus=h.lerp(b,clampf(n-1.+u,0.,1.))
			ln(a.x-24,h.y+43,b.x+24,h.y+43,LINE,1.5)
			for k in [a,h,b]:dia(k.x,k.y,8,BRASS,k==b)
			corner(focus.x-36,focus.y-31,72,62,LIGHT,12,2)
			if n==2:center("E",b.x-21,b.y-13,42,17,LIGHT,"mono")
			cursor(focus+Vector2(26.,29.),n==2)
		"cot":
			ln(a.x-34,h.y+39,b.x+34,h.y+39,FROST,2.)
			for k in 3:
				var p=Vector2(a.x+k*112,h.y)
				var ink=LIGHT if k==0 and n>=1 else BRASS
				if k==1:
					circle(p.x,p.y,21,FROST,4.)
					circle(p.x,p.y,9,FROST,1.8)
				else:
					frame(p.x-27,p.y-14,54,34,FROST,2.)
					ln(p.x-21,p.y-4,p.x+6,p.y-4,FROST,2.)
				dia(p.x,p.y-36,7.,ink,k==(1 if n==2 else 0))
			cursor(a+Vector2(-28.,34.).lerp(Vector2.ZERO,u) if n==0 else a.lerp(h,u if n==2 else .0),u>.8)
		"walk":
			ln(a.x,a.y+22,b.x+34,a.y+22,FROST,2)
			var x1=lerpf(a.x,b.x-49,clampf(v*2.65,0.,1.))
			disc(x1,a.y-18,8,LIGHT)
			var stride=sin(PI*8.*u)*8. if n==0 else .0
			ln(x1,a.y-8,x1,a.y+4,LIGHT,5)
			for d in [-1,1]:ln(x1,a.y+4,x1+(7.+stride)*d,a.y+22,LIGHT,3)
			if n==1:circle(x1,h.y,25.+u*86.,fade(LIGHT,1.-u*.75),1.6)
			dia(b.x,b.y,12,BRASS if n>0 else DIM,n>0)
			if n==2:center("E",b.x-22,b.y-25,44,20,LIGHT,"mono")
			cursor(b+Vector2(-32.,18.).lerp(Vector2.ZERO,v),n==2)
		"pipe":
			var up=h-Vector2(0,37)
			for j in [a,b]:ln(j.x,j.y,j.x,up.y,FROST,5)
			ln(a.x,up.y,b.x,up.y,LIGHT if q>.5 else DIM,6)
			ln(a.x,h.y,b.x,h.y,FROST,6)
			for i in 4:
				var dx=a.x+fposmod(v*2.+.25*i,1.)*224
				var dy=up.y if q>.5 else h.y
				for d in [-1,1]:ln(dx,dy,dx-8,dy+d*6,BRASS,2.4)
			disc(up.x,up.y,16,NIGHT)
			circle(up.x,up.y,16,BRASS,2)
			var arm=Vector2.UP.rotated(q*PI*.5)*10.
			g.draw_line(up-arm,up+arm,LIGHT,3.,true)
			center("切换通断",x+35,h.y+43,300,17,FROST)
			cursor(h.lerp(up,q),n==1)
		"slide","waves":
			var delta=(1.-q)*53.
			for row in 2:
				var col=BRASS if row==0 else LIGHT
				var base=h.y-23+row*51
				var dx=delta*row
				ln(a.x-31,base,b.x+31,base,fade(col,.72),1.8)
				if words[0]=="waves":
					for i in range(62):
						var l=-91.+i*3.
						var amp=4.+20.*exp(-pow((l+42.)/7.,2))+16.*exp(-pow((l-19.)/9.,2))
						ln(h.x+dx+l,base-amp,h.x+dx+l,base+amp,col,1.8)
				else:
					for i in range(-5,6):ln(h.x+dx+i*16.,base-7,h.x+dx+i*16.,base+8,col,1.6)
					dia(h.x+dx,base,10,col)
			ln(h.x,h.y-52,h.x,h.y+50,fade(PAPER,.57),1.3)
			cursor(h+Vector2(delta,27.),n==1)
		"teeth":
			for i in range(-7,7):
				var theta=(i+.5)*.204
				var p=h+Vector2(142.*sin(theta),84.*cos(theta)-47.)
				var c=LIGHT if i>=0 and i<=floori(v*7) else FROST
				circle(p.x,p.y,9,c,2.)
				if i>=0 and i<=floori(v*7):disc(p.x,p.y,5,c)
			var theta=(.5+6.*v)*.204
			cursor(h+Vector2(142.*sin(theta),84.*cos(theta)-47.),false)
			center("患者左侧  →",h.x-73,h.y-13,137,17,LIGHT)
		"angle":
			var u1=(1.-.64*v)*82.
			poly([h+Vector2(-u1,-29),h+Vector2(u1,-44),h+Vector2(u1,29),h+Vector2(-u1,44)],Color("527493"))
			ln(h.x+u1,h.y-44,h.x+u1,h.y+29,LIGHT,5.)
			if n>0:g.draw_arc(h,22,-1.4,1.5,21,fade(BRASS,q),3.,true)
			cursor(h+Vector2(u1,0.),n==1)
		"route":
			for i in [-1,1]:
				var mid=h+Vector2(0.,34.*i)
				var c=LIGHT if i<0 else FROST
				for pt in [a,b]:g.draw_line(pt,mid,c,2.4,true)
				disc(mid.x,mid.y,7,c)
				center("2 + 3" if i<0 else "4 + 3",h.x-50,mid.y+26,100,15,c,"mono")
			cursor(a.lerp(h+Vector2(0,-34),1.-absf(2.*v-1.)),true)
		"grid":
			for j in 3:
				var cx=h.x-104+j*69
				frame(cx,h.y-25,52,52,FROST,1.8)
				if j<=n:dia(cx+26,h.y,11,LIGHT)
			center("3",b.x+4,h.y+7,48,22,BRASS,"mono")
			cursor(h+Vector2(-78.+138.*v,0),true)
		_:
			var p=a.lerp(b,q)
			for pt in [a,b]:
				rect(pt.x-29,pt.y-34,58,68,Color("24445c"))
				for j in range(4):ln(pt.x-16,pt.y-15+j*9,pt.x+16,pt.y-15+j*9,PALE,1.5)
			ln(a.x,h.y,p.x,p.y,LIGHT,3)
			dia(a.x,h.y,8,BRASS)
			if n==2:dia(b.x,h.y,8,BRASS)
			cursor(p,n!=2)
	fit(words[n+1],x+408,y+54,405,23,PAPER,"bold")
	for i in range(3):
		pill("preview_step:"+str(i),str(i+1),x+408+i*66,y+82,57,40,n==i,true,17)
	if g.cfg.motion:pill("preview_step:-1","重播" if page>=0 else "自动演示",x+618,y+82,160,40,false,true,17)
