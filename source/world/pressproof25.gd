extends "res://ui/ink.gd"

# Two independent magnifications. A match is a correspondence, never a
# biometric identification or a reconstruction of text hidden by the rollers.
const SOURCES=["jammed25","presswheel25"]
const VIEW=[Rect2(476.,695.,92.,61.),Rect2(468.,552.,188.,124.65)]
const POINTS=[Vector2(527,729),Vector2(533.5,721.2),Vector2(516.5,723.8),Vector2(504,707),
			  Vector2(543,614),Vector2(554.8,587.8),Vector2(489,588)]
const TERMS=["缺口尖端","深色墨点","淡斑","压轮边沿","缺口尖端","墨点","轮面亮线"]
const EMPTY=[0,-1]
var warning=""
var example=-1.
var paired_at=-1.
var last_pair=-1

func present(s,b):
	return s.get("chapter","")=="041" and s.get("mode","")=="talk" and s.get("after","")=="next" and s.get("line",-1)==3 and b.get("rim25",-1)==3 and s.get("dialogue",[])==b.get("lines",[])

func valid(s,b):
	if not s.get("temp",{}) is Dictionary:return false
	if not s.get("temp",{}).has("rim25"):return true
	if not present(s,b):return false
	var raw=s.temp.rim25
	if typeof(raw)!=TYPE_ARRAY or raw.size()!=2:return false
	for k in raw:
		if typeof(k) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(k) or k< -1 or k>6 or k!=floor(k):return false
	var fixed=int(raw[0])
	var start=int(raw[1])
	return fixed>=0 and fixed<=3 and start>=-1 and start<=6 and (start<0 or fixed!=3 and not pinned(start,fixed))

func pinned(idx,mask):
	return (idx in [0,4] and (mask & 1)!=0) or (idx in [1,5] and (mask & 2)!=0)

func ready():
	return g.s.temp.get("rim25",EMPTY)[0]==3

func reset_view():
	warning=""
	example=-1.
	paired_at=-1.
	last_pair=-1

func begin():
	reset_view()
	g.fast=false
	g.auto=false
	g.flow.visible=g.s.quote.length()
	g.reset_focus()

func position_of(i):
	var side=int(i>=4)
	return Vector2(800.*side,136.)+(POINTS[i]-VIEW[side].position)*Vector2(800.,530.)/VIEW[side].size

func instruct():
	var a=g.s.temp.get("rim25",EMPTY)
	if ready():return "纸边的缺口和墨点都对得上。要确认是哪次提交，还得核对正面的会话号。"
	if example>=0.:return "演示中    先点一张图里的缺口，再点另一张图里同一处。试一遍，演示不会代你填写。"
	if warning!="":return warning
	if a[1]>=0:return "已选「"+TERMS[int(a[1])]+"」。到另一张图里找同一个特征。再点原处可以取消。"
	if a[0]==1:return "缺口对上了。再找一处跟着纸走的痕迹。留意旧照里两个颜色深浅不同的点。"
	if a[0]==2:return "墨点的位置相符。再比一次纸边，看看哪一段有缺损。"
	return "在左右两张图里各点一次，配成一对。找出两处跟着纸走的特征。"

func tap(id):
	if not present(g.s,g.flow.active()) or g.text_hidden:return
	if id=="rim:demo":
		example=-1. if example>=0. else g.flow.char_time
		warning=""
		return
	example=-1.
	if id=="rim:reset":
		reset_view()
		g.s.temp.erase("rim25")
		g.checkpoint()
		return
	if ready():return
	if id=="rim:glass":
		warning="把光标移到纸边和墨迹附近。有细圈时点一下，再去另一边找相同的痕迹。"
		return
	if not id.begins_with("rim:") or not id.substr(4).is_valid_int():return
	var idx=int(id.substr(4))
	if idx<0 or idx>=POINTS.size():return
	var a=g.s.temp.get("rim25",EMPTY)
	var mask=int(a[0])
	var old=int(a[1])
	warning=""
	if pinned(idx,mask):
		warning="这一处已经记下了。请找另一处痕迹。"
		return
	if old<0 or (idx>=4)==(old>=4):
		g.s.temp.rim25=[mask,idx if idx!=old else -1]
	else:
		var left_idx=mini(old,idx)
		var right_idx=maxi(old,idx)
		if left_idx<2 and left_idx+4==right_idx:
			mask|=1<<left_idx
			g.s.temp.rim25=[mask,-1]
			paired_at=g.flow.char_time
			last_pair=left_idx
			g.sound.fx("scan",.36)
			g.reset_focus()
		else:
			if left_idx==3 or right_idx==6:
				warning="压轮上的亮边留在机器里，纸取走了它也还在。换一处纸上的痕迹。"
			elif left_idx==2:
				warning="这处浅斑在缺口左边。新取出的纸上，那一点在缺口的哪一边？"
			else:warning="一处在切边上，一处在纸面上。请比对相同的痕迹。"
			g.s.temp.rim25=[mask,-1]
	g.checkpoint()

func draw():
	var a=g.s.temp.get("rim25",EMPTY)
	var mask=int(a[0])
	var first=int(a[1])
	var dt=g.flow.char_time
	rect(0,0,W,H,DEEP)
	for j in 2:
		image_part(SOURCES[j],VIEW[j],Rect2(j*800.,136,800,530))
		gradient(800*j,136,800,110,fade(DEEP,.81),fade(DEEP,.0))
		gradient(800*j,601,800,65,fade(DEEP,.0),fade(DEEP,.51))
		if not g.text_hidden:txt("封箱次晨    /    保洁员原照" if not j else "取件现场    /    回执背面",72+j*800,191,24,PAPER,"bold")
	ln(800,136,800,666,DEEP,5.)
	if g.text_hidden:return
	var d=dt-example if example>=.0 else -1.
	if d>4.8:example=-1.;d=-1.
	rect(0,76,W,61,DEEP)
	txt("纸边比对",97,116,25,SUN,"heading")
	txt("两幅图分别放大，只比较痕迹的位置和形状。",283,115,20,PALE)
	right("已核对    %d / 2"%[int(mask>0)+int(mask==3)],1099,116,407,21,MINT,"bold")
	hit("rim:glass",0,136,W,530)
	for idx in POINTS.size():
		var p=position_of(idx)
		var token="rim:"+str(idx)
		var hover=hit(token,p.x-33,p.y-33,66,66)
		var keep=pinned(idx,mask)
		var demo=(idx==0 or idx==4 and (not g.cfg.motion or d>1.68)) and d>=.0
		var c=MINT if keep else SUN if demo or idx==first else PAPER
		var r=30. if keep or demo or hover or first==idx else 24.
		if hover or first==idx or demo or keep or g.cfg.help:
			circle(p.x,p.y,r,fade(DEEP,.83),4.)
			circle(p.x,p.y,r,fade(c,.97 if hover or keep or demo or first==idx else .56),2.1)
		if keep:
			disc(p.x+22,p.y+21,12.,INK)
			ln(p.x+16,p.y+21,p.x+21,p.y+26,c,2.)
			ln(p.x+21,p.y+26,p.x+28,p.y+16,c,2.)
		if hover:
			rect(p.x-93,p.y+39,186,40,fade(DEEP,.95))
			center(TERMS[idx],p.x-93,p.y+67,186,20,c)
	# Superimpose a reticle from the old photograph onto each corresponding
	# point of the recovered sheet, without bending either of the images.
	if d>=0. or last_pair>=0 and paired_at>=.0 and dt-paired_at<1.25:
		var which=0 if d>=0 else last_pair
		var u=smoothstep(.57,1.68,d) if d>=0 else smoothstep(.0,.71,dt-paired_at)
		var c=SUN if d>=0. else MINT
		var p=position_of(which).lerp(position_of(which+4),u if g.cfg.motion else 1.)
		circle(p.x,p.y,37.,DEEP,4.)
		circle(p.x,p.y,37.,c,2.)
		dia(p.x,p.y-45.,7.,c)
	var sz=[20,23,26][int(g.cfg.size)]
	fit("白序",96,716,119,23,MINT,"heading")
	fit(g.s.quote,220,716,1260,sz,PAPER,"serif")
	para(instruct(),96,765,1394,sz,36,SUN if warning!="" else LIT,"ui",2)
	tag("rim:reset","重选",94,828,111,46,false,20)
	if not ready():tag("rim:demo","收起演示" if d>=0 else "操作演示",217,828,161,46,d>=0,20)
	tag("log","回顾  L",991,828,128,46)
	tag("hide","隐去  H",1131,828,129,46)
	if ready():tag("next","核对票面    ›",1272,828,222,46,true,22)
	else:fit("方向键选择    回车确认",1272,858,222,18,PALE,"ui",0)
