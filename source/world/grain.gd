extends "res://world/worktop.gd"
# The control groove is part of the reusable frame, never part of a document.
# Its reversible relief must be visible before a missing impression is admitted.
const CENTER=Vector2(761,443)
const SAMPLES=[Vector2(1249,230),Vector2(1325,430),Vector2(1253,633)]
const NAMES=["同批第一份","同批第二份","舒芸归档件"]
const EDGE_WORD=["第一份，外缘已经磨圆。","第二份，外缘也磨圆了。","这一份是米白纸。折角还在，切边清晰，纸批不同。"]
func begin():return init_state({"leaf":0,"back":false,"ray":0,"checked":0,"front":false,"test":false,"rear":false,"narrow":false})
func done(v):return v.narrow
func receipt(_v):return "同批两件外缘磨圆。舒芸件纸批另记，墨在表面，背面未见对应笔压。仅据此不能判断本人意愿。"
func react(v,op):
	match op:
		"leaf0","leaf1","leaf2":
			v.leaf=int(op.right(1))
			v.back=false
			return set_msg(v,op,NAMES[v.leaf]+"放在照读座上。左边的灯可以降到纸面。")
		"skim","flat","cross":
			v.ray=["flat","skim","cross"].find(op)
			return set_msg(v,op,["顶光适合看墨色，凹处的阴影很浅。","从左边斜照。凸起处把阴影留在右边。","从右边斜照。核对沟边的明暗是否跟着换向。"][v.ray],"tick")
		"flip":
			v.back=not v.back
			return set_msg(v,op,"背面朝上。先验纸托上的短沟，确认这个角度能看清浅凹。" if v.back else "正面朝上。蓝黑墨在落款处。")
		"rim":
			if v.ray==0:return set_msg(v,op,"平光下分不清磨平与裁切。将左侧光柄往下移。","tick")
			v.checked|=1<<v.leaf
			return set_msg(v,op,EDGE_WORD[v.leaf],"pencil")
		"sample":
			if v.back and v.ray!=0:
				v.test=true
				return set_msg(v,op,"对照短沟显出明暗两边，浅压痕能在这里看清。它刻在纸托上。","scan")
			return set_msg(v,op,"短沟在托片背面，翻过去，沿纸面照。","tick")
		"ink":
			if v.leaf!=2:return set_msg(v,op,"先记这一份的纸缘。需要核对落款的是舒芸归档件。","tick")
			if not v.back:
				v.front=true
				return set_msg(v,op,"墨粒铺在纸面。透明别针固定了正反两面的同一位置。","scan")
			if not v.front:return set_msg(v,op,"先在正面找落款。翻回后别针才会对着同一个位置。","tick")
			if v.ray==0 or not v.test:return set_msg(v,op,"看不到痕迹，也可能是角度不对。用一侧的斜光再验短沟。","tick")
			v.rear=true
			return set_msg(v,op,"托片短沟仍可见。别针所指的纸背平整，没找到对应压痕。","pencil")
		"limit","deny":
			if v.checked!=7 or not v.rear or done(v):return false
			if op=="deny":return set_msg(v,op,"一张纸能说明制作痕迹。对方谈过什么、答应过什么，仍要另查。","fault")
			v.narrow=true
			return set_msg(v,op,receipt(v),"stamp")
	return false
func hint(v,deep):
	if done(v):return "光槽退回，可封回三份纸。"
	if v.back and not v.front and v.leaf==2:return "翻到正面，找出落款的墨，再回头验纸背。"
	if v.ray==0:return "下移光柄，或点左侧「斜」切换斜光。"
	if v.checked!=7:return "逐一取右手边的三份纸，点纸缘看磨损。"
	if not v.front:return "选舒芸那一页。"+("先翻回正面看署名的墨。" if deep or v.back else "找落款留下的墨。")
	if not v.rear:
		if deep:return "第三份翻背，先查左下托片上的短沟，再看别针里的纸背。"
		return "把第三份翻到背面，确认光能照出浅凹，再找落款背后的痕迹。"
	return "检视都做完了。选一句可以写入记录的话。"
func gesture(v,id,to,d,p):
	if id in ["flat","skim","cross","arm"]:
		return "cross" if p.y>591 else "skim" if p.y>424 else "flat"
	if id.begins_with("leaf") and p.x<1064:return id
	if id in ["flip","ink","rim"] and absf(d.x)>64:return "flip"
	return super.gesture(v,id,to,d,p)
func side_arm(v):
	var y=344.+tween_to("ray",v.ray)*158.
	if pressed in ["flat","skim","cross"] and absf(dragged.y)>5:y=clampf(from.y+dragged.y,344,660)
	tie(Vector2(401,282),Vector2(251,315),BRONZE,15.)
	ln(251,333,251,680,fade(BACK,.74),32.)
	ln(251,333,251,680,Color("526775"),17.)
	ln(246,333,246,678,SNOW,2.)
	for i in 3:
		var py=344+i*158.
		var key=["flat","skim","cross"][i]
		var p=Vector2(251,py)
		sigil(key,["平","斜","反"][i],p,i==v.ray,30.)
		var c=SUN if i==v.ray else PALE
		right(["顶光","左斜光","右斜光"][i],65,py+6,123,20,c,"bold")
		area(key,Vector2(154,py),131,47)
		ln(283,py,307,py,c,1.6)
	var tip=Vector2(323,y)
	place(tip)
	edge(-11,-26,26,52,7,BRONZE,SNOW)
	ln(-4,-16,-4,16,INK2,1.4)
	ln(3,-16,3,16,INK2,1.4)
	restore()
	area(["flat","skim","cross"][v.ray],tip,44,62)
	if v.ray:
		var start=Vector2(344,y) if v.ray==1 else Vector2(1136,387)
		var end=Vector2(853,460) if v.ray==1 else Vector2(692,480)
		poly([start,end+Vector2(0,-196),end+Vector2(0,196)],fade(SUN if v.ray==1 else MINT,.14))
func imprint(v):
	var u=progress()
	var flipping=old.get("back",v.back)!=v.back and v.last=="flip"
	var face=old.back if flipping and u<.5 else v.back
	var squeeze=absf(cos(PI*u)) if flipping else 1.
	if pressed=="flip":squeeze=1.-.56*clampf(absf(dragged.x)/224.,0.,1.)
	var light=1 if v.ray==1 else -1 if v.ray==2 else 0
	var insertion=(1.-u)*169. if old.get("leaf",v.leaf)!=v.leaf else .0
	var mid=CENTER+Vector2(insertion,0.)
	piece("oblique18",v.leaf,mid,743,0.,Color("efe6dc") if face else Color.WHITE,Vector2(-squeeze if face else squeeze,1.))
	if squeeze<.59:return
	g.draw_set_transform(mid,0.,Vector2(squeeze,1.))
	var ink=TINT if not face else INK2
	center(NAMES[v.leaf]+"   /   "+("背" if face else "正"),-163,-181,326,24,ink,"serif")
	if not face:
		ln(-151,-151,149,-151,INK2,1.8)
		for j in 5:ln(-146,-113+j*26,122-(j%3)*25,-113+j*26,fade(INK2,.21),1.3)
		txt("落款",-158,103,17,INK2)
		var pts=[[-72,95],[-38,69],[-53,100],[-61,107],[-14,80],[-18,100],[0,89],[12,60],[6,95],[29,71],[24,104],[58,78],[49,94],[87,85]]
		for i in range(1,pts.size()):
			ln(pts[i-1][0],pts[i-1][1],pts[i][0],pts[i][1],TINT,2.72)
	else:
		for k in 4:
			var y=164.-k*8.
			ln(-161,y,-115,y,fade(INK2,.15 if light==0 else .66),2.)
			if light!=0:ln(-161,y+light*2.,-115,y+light*2.,SNOW,1.5)
		txt("托片短沟",-177,193,15,TINT)
		if v.front and v.leaf==2:
			corner(-102,43,199,85,SEA,12.,2.)
			weave(-103,41,202,92,INK)
	if light:
		var x=179.
		var n=1. if v.leaf==2 else .31
		for j in 26:
			var y=-119.+9.*j
			var k=2.1+3.*n
			var d=cos(j*.53)*.6 if v.leaf<2 else .0
			ln(x+d,y,x+d,y+9,fade(EDGE,.26+.44*n),k)
			ln(x+d-light*2.,y,x+d-light*2.,y+9,fade(SNOW,n),2.)
		gradient(-166,-151,341,296,fade(Color("fff4d2"),.18 if light==1 else .0),fade(SNOW,.15 if light==-1 else .0),true)
	if v.checked&(1<<v.leaf):
		center(("清晰的裁边" if v.leaf==2 else "已磨圆的纸缘"),-110,-97,220,19,SEA,"bold")
	if v.front and v.leaf==2:
		ln(-22,206,-22,137,BRONZE,8.)
		peg(-22,135,7.)
		if face and v.rear: center("无对应背凹",-91,93,182,18,SEA,"bold")
	restore()
func draw_state(v):
	env("cellgrain18",.14)
	side_arm(v)
	area("flip",CENTER,435,502)
	imprint(v)
	mark("rim",CENTER+Vector2(177,-42),38,bool(v.checked&(1<<v.leaf)))
	note_on(CENTER+Vector2(219,-97),"纸缘",80)
	mark("ink",CENTER+Vector2(112,86),36,(v.rear if v.back else v.front) and v.leaf==2)
	if v.back:mark("sample",CENTER+Vector2(-175,149),36,v.test)
	route_tag("flip","翻到正面" if v.back else "翻到背面",Vector2(757,744),216)
	for i in 3:
		var p=SAMPLES[i]
		var k="leaf"+str(i)
		var h=area(k,p,253,173)
		var loc=p+delta(k).limit_length(261.)
		piece("oblique18",i,loc,217. if i==v.leaf or h else 194.,[.09,-.076,.136][i])
		center(["壹","贰","叁"][i],loc.x-46,loc.y+13,92,34,TINT,"serif")
		optic_mark(loc+Vector2(62,46),14,LIT if i==v.leaf else SUN,bool(v.checked&(1<<i)))
	if v.checked==7 and v.rear and not done(v):
		rect(1034,498,566,263,fade(BACK,.946))
		txt("能签下哪一句？",1083,558,25,SUN,"heading")
		over_text("deny","她生前没有同意",1071,622,422)
		over_text("limit","这份落款未见手写背凹",1071,698,422)

