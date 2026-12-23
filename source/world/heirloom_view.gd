extends "res://world/binder.gd"
# Functional contact surfaces are drawn in prop coordinates. Registration,
# occlusion and player hit targets use the very same projection.
const ICE=Color("87edea")
const BRASS=Color("ffd28f")
const ORANGE=Color("ff9d52")
const NIGHT=Color("0e1834")
const FOLD=Rect2(77,260,539,191)
const PEARL=[Rect2(31,213,670,320),Rect2(744,212,685,324),Rect2(1536,160,133,416),Rect2(1727,160,116,416),Rect2(1864,239,273,330)]
const KEYS=[Rect2(196,18,419,686),Rect2(837,18,427,686),Rect2(1543,67,191,613),Rect2(1772,67,202,613)]
var tool
var b
var q
var k
var a
var elapsed
func sprite(name,src,pt,w,turn=.0,lift=5.,mod=Color.WHITE):
	var size=src.size*(w/src.size.x)
	place(pt+Vector2(.6*lift,lift),turn)
	image_part(name,src,Rect2(-size*.5,size),Color(.04,.03,.12,.64))
	place(pt,turn)
	image_part(name,src,Rect2(-size*.5,size),mod)
	restore()
func render(model):
	tool=model
	b=g.s.bag
	q=b.kept
	k=b.step
	a=model.pulse()
	elapsed=model.elapsed if g.cfg.motion else 0.
	match q.type:
		"plate":seat()
		"hand":casework()
		"shared":hallway()
	panel()
	# Views do not own the controller.
	tool=null
	b=null
	q=null
func mark(name,p,r=40.,tone=ICE,sx=0.,sy=0.,done=false):
	if tool.busy() or tool.held!="":return
	var w=r if sx==.0 else sx
	var h=r if sy==.0 else sy
	var hover=hit("kp:"+name,p.x-w,p.y-h,2.*w,2.*h)
	var u=(.5+.5*sin(g.time*3.47)) if g.cfg.motion else .34
	var d=r*(.77+.04*u)
	if done:
		optic_mark(p+Vector2(0.,-r*.74),11.,ICE,true)
		return
	if not hover and not g.cfg.help: return
	var ink=SNOW if hover else tone
	for j in [0.,PI]:
		g.draw_arc(p,d,j-.69,j+.69,22,fade(NIGHT,.92),6.,true)
		g.draw_arc(p,d,j-.69,j+.69,22,ink,2.35,true)
	if hover:circle(p.x,p.y,d+6.,fade(ink,.69),1.5)
func sight(p,v,tone=ICE):
	var u=v.normalized()
	var n=u.orthogonal()
	var to=p+v
	for i in 2:
		var col=BACK if i==0 else tone
		var w=5. if i==0 else 2.
		path([p,to,to-u*15.-n*9.],col,w)
		path([to,to-u*15.+n*9.],col,w)
func indicator(p,txt_,dir=1.,height=38.,w=155.):
	var y0=p.y+dir*height
	var x0=p.x-w*.5
	edge(x0,y0-18.,w,36.,9.,fade(NIGHT,.91),fade(ICE,.49))
	center(txt_,x0,y0+6.5,w,18,SNOW,"bold")
func panel():
	gradient(1038.,0.,153.,900.,fade(NIGHT,.0),fade(NIGHT,.92),true)
	rect(1191.,0.,409.,900.,fade(NIGHT,.92))
	gradient(0.,713.,1600.,187.,fade(DEEP,.0),fade(DEEP,.98))
	gradient(.0,.0,1600.,109.,fade(DEEP,.81),fade(DEEP,.0))
	var meta={"plate":["槐安    /    长明厅","第七席铜牌"],"hand":["中继站    /    四十七号柜","家用工具箱"],"shared":["水泥巷    /    新住处","玄关木钩"]}[q.type]
	fit(meta[0],1162.,169.,337.,19,BRASS,"bold")
	fit(meta[1],1159.,232.,388.,35,PAPER,"heading")
	ln(1163.,266.,1524.,266.,fade(BRONZE,.84),1.7)
	for i in tool.LAST[q.type]:
		dia(1172.+i*23.,297.,5.,ICE if i<k else BRASS if i==k else PALE,i<=k)
	right("%02d   /   %02d"%[k,tool.LAST[q.type]],1354.,305.,170.,18,PALE,"mono")
	var row=tool.BOOK[q.type][k]
	fit(row[0],1162.,367.,366.,26,ICE,"bold")
	para(row[1],1162.,417.,365.,22,35.,SNOW,"ui",6)
	if q.type=="hand":
		var marks=["木楔","三棱头","分口头","扣环"]
		for i in 4:
			var y=628.+38.*i
			var ok=tool.counted(i)
			optic_mark(Vector2(1176.,y-6.),9.,ICE if ok else DIM,ok)
			txt(marks[i],1207.,y,19,ICE if ok else PALE,"ui")
			right("已点" if ok else "待点",1384.,y,137.,17,ICE if ok else DIM)
	elif q.type=="plate":
		fit("留存范围",1163.,645.,304.,19,BRASS,"bold")
		para("仅比对现有划线与席位登记。不得掀牌、取漆或破坏铆钉。",1163.,687.,362.,20,32,PALE,"ui",3)
	else:
		var l="门侧留给来客，尺放在靠书格的内边。"
		if g.s.flags.get("001.return_spring",false):
			l="还记得厨房里那道白线吗？这回左足收起，铜簧也会替你留住高度。"
		if k==5:l="先挂了"+("浅色那把。" if q.hang[0]=="pale" else "深色那把。")+"下一次出门，两人不用去窗台外找钥匙了。"
		fit("第一次试压" if k!=5 and g.s.flags.get("001.return_spring",false) else "手边",1162.,630.,350.,19,BRASS,"bold")
		para(l,1162.,675.,367.,20,31,PALE,"ui",4)
	if b.note=="":
		fit("可拖动，也可点按。用 Tab 选部件，回车操作。",245.,842.,925.,19,PALE)
func seat():
	env("seating")
	# In the source art the lacquer ends at 979,626. The reference plate
	# locates the seat, and never asserts that anyone voted.
	if k==0:
		mark("blue",tool.LEAF,57.,BRASS,84.,61.)
		mark("fern",Vector2(575.,397.),70.,SNOW,230.,125.)
		mark("cloth",Vector2(104.,480.),44.,SNOW,41.,180.)
		return
	if k==1:
		var u=tool.t if tool.held=="trace" else .0
		var y=tool.TAIL.y-168.*u
		var ang=.197
		var tip=Vector2(934.,y)
		var pos=tip-Vector2(211.,.0).rotated(ang)
		if tool.anim=="find":pos+=Vector2(-104.,-57.)*(1.-a)
		sprite("gauge",FOLD,pos,435.,ang,13.)
		if u>.005:
			g.draw_dashed_line(tool.TAIL,tip,ICE,3.,6.)
			circle(tip.x,tip.y,10.,SNOW,1.7)
			var lens=Vector2(431.,345.)
			var src=Rect2(tip*1.045-Vector2(72.,76.),Vector2(144.,152.))
			var area=Rect2(lens-Vector2(144.,152.),Vector2(288.,304.))
			edge(area.position.x-11.,area.position.y-12.,310.,328.,7.,NIGHT,BRASS)
			image_part("seating",src,area)
			ln(lens.x-109.,lens.y,lens.x-17.,lens.y,NIGHT,4.)
			ln(lens.x-109.,lens.y,lens.x-17.,lens.y,ICE,2.)
			indicator(lens,"尺尾指向的地方",1.,200.,177.)
		else:
			sight(Vector2(900.,695.),Vector2(.0,-90.))
			mark("trace",pos,69.,ICE,202.,64.)
			mark("stud",Vector2(963.,738.),29.,BRASS)
			if not tool.busy():hit("kp:trace",891.,753.,66.,43.)
		return
	var x=499.
	if k==2 and tool.held=="map":x+=clampf(tool.delta.x,-39.,508.)
	if k==3:x+=lerpf(tool.endpoint.x,451.,a)
	if k==2 and tool.anim=="trace":x-=559.*(1.-a)
	var dx=x-950.
	var pt=Vector2(x,452.)
	var tone=Color("173a56")
	edge(x-418.,127.,474.,657.,34.,fade(tone,.84),SNOW)
	edge(x-411.,135.,459.,642.,28.,fade(Color("1b5261"),.42),fade(ICE,.5))
	for j in 8:
		var c=Vector2(x-391.,271.+j*38.)
		var v=Vector2(265.,.0)
		path([c,c+v,c+v+Vector2(43.,-26.)],fade(ICE,.56),2.)
		for i in 7:dia(c.x+i*43.,c.y,6.,SUN if j==4 and i==5 else fade(SNOW,.82),j==4 and i==5)
	fit("长明厅    /    席位登记图",x-386.,191.,322.,21,SNOW,"bold")
	ln(x-386.,219.,x-87.,219.,SNOW)
	fit("第七墓园选区",x-387.,611.,248.,26,BRASS,"heading")
	fit("末次确认   /   当地票亭",x-386.,652.,255.,19,PAPER,"ui")
	fit("选区旧界   ›",x-218.,712.,156.,18,PALE,"bold")
	path([Vector2(x-62.,704.),Vector2(x-27.,704.),Vector2(x-13.,687.)],BRASS,2.)
	# A clear section in the acetate shows the old blue layer at full
	# saturation. The etched guide STOPS at the window, so the original
	# white line must complete the alignment with no synthetic extension.
	var win=Rect2(839.+dx,562.,159.,139.)
	image_part("seating",Rect2(win.position*1.045,win.size*1.045),win)
	frame(win.position.x,win.position.y,win.size.x,win.size.y,BRASS,2.)
	ln(936.+dx,224.,936.+dx,561.,SNOW,2.1)
	ln(936.+dx,702.,936.+dx,767.,SNOW,2.1)
	for dir_ in [-1.,1.]:
		var joint_pt=Vector2(936.+dx,561. if dir_<0. else 702.)
		var m=Vector2(.0,dir_*13.)
		poly([joint_pt,joint_pt+m+Vector2(-8.,.0),joint_pt+m+Vector2(8.,.0)],ICE)
	for p in [Vector2(950.+dx,168.),Vector2(963.+dx,738.)]:
		# Registration holes are transparent apertures. Display the actual
		# underlying brass or empty space, never a made-up vote or seal.
		var v=Vector2(36.,36.)
		image_part("seating",Rect2((p-v*.5)*1.045,v*1.045),Rect2(p-v*.5,v))
		circle(p.x,p.y,28.,NIGHT,14.)
		circle(p.x,p.y,22.,BRASS if absf(dx)>8. else ICE,3.)
	if k==2:
		mark("map",pt-Vector2(144.,.0),71.,ICE,198.,245.)
		if tool.held=="":
			sight(Vector2(532.,376.),Vector2(202.,.0))
			mark("voter",Vector2(757.,461.),54.,SNOW)
			for p in [Vector2(950.,168.),Vector2(963.,738.)]:circle(p.x,p.y,36.,ICE,2.4)
	elif k==3:indicator(Vector2(316.,451.),"两孔就位，旧界相接",1.,32.,233.)

func relief(center_,w):
	var pts=[]
	var lower=[]
	for j in 41:
		var u=j/20.-1.
		var x=center_.x+w*.5*u
		var y=pow(maxf(0.,1.-u*u),.83)*w*.24
		pts.append(Vector2(x,center_.y-y))
		lower.append(Vector2(x,center_.y+y))
	lower.reverse()
	lower.remove_at(0)
	lower.pop_back()
	pts.append_array(lower)
	poly(pts,Color("090d25"))
	outline(pts,Color("344178"),8.)
	outline(pts,NIGHT,3.)
	var cutout=[Vector2(224.,477.),Vector2(267.,417.),Vector2(342.,406.),Vector2(299.,465.)]
	poly(cutout,Color("0a0c26"))
	path([cutout[0],cutout[1],cutout[2]],BRONZE,4.)
	for i in 3:
		var p=Vector2(263.+21.*i,438.-4.*i)
		path([p,p+Vector2(14.,-16.)],Color("bb7350"),4.)
	for j in [-1.,1.]:
		var p=center_+Vector2(j*132.,7.)
		var m=[p+Vector2(-79.,-9.),p+Vector2(0.,-21.),p+Vector2(79.,-9.),p+Vector2(79.,14.),p+Vector2(0.,20.),p+Vector2(-79.,14.)]
		poly(m,Color("232746"))
		outline(m,Color("4b4867"),2.25)
		path([m[5],m[4],m[3]],Color("68627d"),2.5)
func scratch(p):
	for i in 2:
		var at=p+Vector2(.0,i*6.)
		var y=[at,at+Vector2(12.,-4.),at+Vector2(20.,-10.)]
		path(y,Color("071f34"),3.4)
		path(y,Color("eec89c"),1.1)
func continued_amount():
	return lerpf(tool.remainder,1.,a)
func casework():
	env("smallcase")
	var c=tool.CRADLE
	relief(c,567.)
	var bits=[Vector2(986.,253.),Vector2(780.,410.),Vector2(918.,409.),Vector2(858.,631.)]
	for i in [1,2,3]:
		var p=bits[i]
		var src=PEARL[i+1]
		var width=[.0,64.,58.,128.][i]
		var dim=src.size*(width/src.size.x)
		image_part("pearls",src,Rect2(p-dim*.581,dim*1.162),Color("040c24"))
		image_part("pearls",src,Rect2(p-dim*.575,dim*1.15),Color("384879"))
		image_part("pearls",src,Rect2(p-dim*.558,dim*1.116),Color("070c27"))
		var lifted=tool.selected==tool.ITEMS[i] and b.note!=""
		if lifted:p.y-=5.
		sprite("pearls",src,p,width,.0,11. if lifted else 4.)
		if i<3:scratch(p+Vector2(-10.,76.))
	for i in 4:
		var done=tool.counted(i)
		var rr=[36.,40.,40.,50.][i]
		mark(tool.ITEMS[i],bits[i],rr,BRASS if i==0 else ICE,60.,62. if i in [0,3] else 86.,done)
	var lift=tool.t if k==0 and tool.held=="lift" else continued_amount() if k==1 and tool.anim=="lift" else 0. if k==0 else 1.
	var drop=tool.t if k==2 and tool.held=="lower" else continued_amount() if k==3 and tool.anim=="lower" else 1. if k>=3 else .0
	var alpha=tool.t if k==1 and tool.held=="flip" else continued_amount() if k==2 and tool.anim=="flip" else 1. if k>=2 else .0
	var p=c.lerp(tool.LIFTED,lift*(1.-drop))
	if tool.anim in ["lift","lower"]:p.x+=clampf(tool.endpoint.x,-92.,92.)*(1.-a)
	if k==0:p.y-=17.*(1.-lift)
	if tool.held in ["lift","lower"]:
		p.x+=clampf(tool.delta.x,-92.,92.)
		if tool.held=="lower" and absf(tool.delta.x)<46. and drop>.76:
			g.draw_arc(c,72.,1.19,1.94,18,ICE,3.,true)
	var w=538.
	if alpha>.048 and alpha<.95:
		tool.spin.display(p-Vector2(.0,sin(PI*alpha)*17.),w,(1.-alpha)*PI*.5,true)
	else:
		sprite("pearls",PEARL[0 if alpha>.5 else 1],p,w,-.067*(1.-lift),8.+18.*lift*(1.-drop))
	if k==0:
		sight(Vector2(412.,355.),Vector2(.0,-77.))
		mark("lift",p,51.,ICE,222.,88.)
		if tool.held=="":indicator(Vector2(407.,662.),"两只陶足朝上",1.,39.,218.)
	elif k in [1,2]:
		var key="flip" if k==1 else "lower"
		var spot=p+Vector2(-151.,94.) if k==1 else p
		mark(key,spot,51.,BRASS if k==1 else ICE,101. if k==1 else 224.,51. if k==1 else 89.)
		if not tool.busy() and tool.held=="":
			mark("slot",c+Vector2(.0,29.),47.,ICE,219.,77.)
			if k==1:
				sight(Vector2(212.,386.),Vector2(.0,-107.))
				indicator(c,"橙肋缺口在左上",1.,174.,234.)
			else:
				sight(Vector2(555.,397.),Vector2(.0,95.))
				indicator(c,"两足收回槽中",1.,174.,216.)
	elif k==3:
		mark("notch",p+Vector2(187.,39.),43.,BRASS,51.,45.)
		if q.count==tool.LO:indicator(c,"对照两道刻痕",1.,175.,175.)
	else:
		var joint=Vector2(631.,569.)
		for mark_ in [Vector2(778.,484.),Vector2(917.,481.)]:
			var top=Vector2(mark_.x,533.)
			path([joint,Vector2(705.,533.),top,mark_],BRASS,1.7)
			circle(mark_.x,mark_.y,18.,ICE,1.8)
		circle(joint.x,joint.y,27.,BRASS,2.2)
		indicator(c,"一把尺    /    两种头    /    备用环",1.,171.,355.)

func slider(p,raised):
	var x=p.x
	var y=p.y
	edge(x-17.,y-57.,34.,193.,15.,Color("917772"),Color("623b3d"))
	edge(x-8.,y-52.,16.,182.,7.,Color("4d3342"),Color("f9ce9b"))
	for i in range(15):
		var u=y-40.+10.*i
		ln(x+19.,u,x+(34. if i%5==0 else 26.),u,Color("4f3347"),2.1)
	if raised:ln(x+18.,y,x+42.,y,Color("745830"),4.5)
func arm_assembly(root,to,side,open):
	# Two rigid links hinge at the shoulder. The cast end swivels as the
	# guide unfolds. Both shoes are seats for registering the hook bosses.
	var d=to-root
	var elbow=(root+to)*.5+Vector2(-d.y,d.x).normalized()*side*sqrt(maxf(1.,89.*89.-d.length_squared()*.25))
	for link in [[root,elbow],[elbow,to]]:
		path(link,Color("3b2b46"),18.)
		path(link,Color("c9bdd3"),13.)
		path(link,SNOW,7.)
		var patch=link[0].lerp(link[1],.62)
		ln(link[0].x,link[0].y,patch.x,patch.y,BRONZE,3.7)
	peg(elbow.x,elbow.y,6.5)
	peg(root.x,root.y,7.1)
	var a1=to-Vector2(14.,.0)
	var a2=to+Vector2(14.,.0)
	path([a1-Vector2(.0,7.),a1+Vector2(.0,6.),a2+Vector2(.0,6.),a2-Vector2(.0,7.)],DARK,8.1)
	path([a1-Vector2(.0,7.),a1+Vector2(.0,6.),a2+Vector2(.0,6.),a2-Vector2(.0,7.)],GOLD_,4.4)
	# The gilded frame carries the load. The ground porcelain, which is
	# proud of that frame, is the only part resting against the silver boss.
	edge(to.x-12.,to.y-1.,24.,11.5,3.2,Color("403656"),Color("2d2741"))
	edge(to.x-10.5,to.y,21.,8.,2.,Color("d8d9ea"))
	ln(to.x-8.,to.y+1.,to.x+8.,to.y+1.,SNOW,2.4)
	if side<0. and open>.96:
		var x=elbow.x
		var y=elbow.y
		g.draw_arc(elbow,14.,-PI,.04,20,Color("683728"),9.,true)
		g.draw_arc(elbow,14.,-PI,.04,20,Color("e3a55e"),5.,true)
const GOLD_=Color("f2be75")
func household(pos,w,level):
	# The left claw folds away last. The other foot stays beside the right
	# peg until its level has been set. Withdrawing the tool releases both
	# contacts BEFORE the shell can leave the narrow ledge.
	var deploy=0.
	if k==1 and tool.held=="set":deploy=tool.t
	elif k==2 and tool.anim=="set":deploy=continued_amount()
	elif k in [2,3]:deploy=1.
	var travel=0.
	if k==3 and tool.held=="rack":travel=tool.t
	if k==4 and tool.anim=="rack":travel=continued_amount()
	if travel>0.:deploy=1.-smoothstep(.04,.35,travel)
	if deploy>.001:
		var left_open=smoothstep(.0,.62,deploy)
		var right_open=smoothstep(.59,1.,deploy)
		var engaged=1. if k>=3 else .0
		if k==3 and tool.anim=="move":engaged=smoothstep(.62,1.,a)
		if travel>0.:engaged=1.-smoothstep(.0,.14,travel)
		var l0=pos+Vector2(-104.,.0)
		var r0=pos+Vector2(104.,.0)
		var l=l0+Vector2(0.,22.).lerp(Vector2(-108.,-96.),left_open)
		var r=r0+Vector2(0.,22.).lerp(Vector2(138.-30.*engaged,-96.),right_open)
		if left_open>.01:arm_assembly(l0,l,-1.,left_open)
		if right_open>.01:arm_assembly(r0,r,1.,right_open)
		if left_open>.99:
			var from=l-Vector2(.0,10.)
			var to=r-Vector2(.0,10.)
			var loose=(1.-right_open)*45.
			tie(from,to,Color("fffdf0"),loose)
			peg(from.x,from.y,4.5)
			if right_open>.96:
				if engaged>.99:peg(to.x,to.y,4.5)
				elif k==2:
					var mark_=tool.RIGHT_HOOK
					var near_=absf(level)<=6.
					circle(mark_.x,mark_.y,15.,ICE if near_ else SNOW,2.)
					if not near_:
						var s=signf(level)
						ln(mark_.x-24.,mark_.y,mark_.x-24.,mark_.y+level,BRASS,2.)
						for h in [.0,level]:ln(mark_.x-30.,mark_.y+h,mark_.x-18.,mark_.y+h,BRASS,2.)
						if absf(level)>28.:
							var h1=mark_+Vector2(-24.,level*.46)
							path([h1+Vector2(-5.,6.*s),h1,h1+Vector2(5.,6.*s)],BRASS,2.3)
	# Same rounded amber window, asymmetric orange ridge and tool marks
	# as the one placed back into the household case in chapter 097.
	sprite("pearls",PEARL[0],pos,w,.0,8.)
func fob(p,index,angle):
	var src=KEYS[2+index]
	var width=52.
	var h=src.size.y*width/src.size.x
	var at=p+Vector2(.0,h*.308).rotated(angle)
	sprite("hookpart",src,at,width,angle,7.)
func hallway():
	env("hookfield")
	var d=float(q.level)
	if k==2 and tool.held=="move":d=tool.dowel
	elif k==3 and tool.anim=="move":d=tool.rise*(1.-a)
	var left=tool.LEFT_HOOK
	var right_=tool.RIGHT_HOOK
	var p=right_+Vector2(.0,d)
	var dark=Color("3c2838")
	slider(right_,k>=2)
	for i in 2:
		var h=left if i==0 else p
		sprite("hookpart",KEYS[i],h-Vector2(2.,64.),141.,0.,17.)
		peg(h.x,h.y,10.,Color("dfd2cb"))
		if k<4:indicator(h,"门侧" if i==0 else "屋里", -1.,211.,91.)
	var shelf=tool.RACK
	var work=tool.WORK
	var rackpos=shelf-Vector2(160.,23.)
	edge(rackpos.x,shelf.y-65.,321.,134.,26.,dark,Color("ffdbb7"))
	edge(rackpos.x+12.,shelf.y-58.,297.,119.,21.,NIGHT,Color("a97b62"))
	var cleat=shelf+Vector2(-66.,-45.)
	edge(cleat.x-9.,cleat.y-12.,22.,13.,3.,ORANGE)
	ln(cleat.x-4.,cleat.y-10.,cleat.x-2.,cleat.y-3.,NIGHT,3.)
	if k<=3 or (k==4 and tool.anim=="rack" and a<1.):
		var op=tool.t if tool.held=="take" else a if tool.anim=="take" and k==1 else 0. if k==0 else 1.
		var folded=smoothstep(.35,1.,tool.t) if tool.held=="rack" else smoothstep(.35,1.,continued_amount()) if k==4 else .0
		var v=op*(1.-folded)
		var pos=work.lerp(shelf,1.-v)
		if k==1 and tool.anim=="take":pos=(shelf+tool.endpoint).lerp(work,a)
		if k==4 and tool.anim=="rack":
			var start=work+tool.endpoint*smoothstep(.35,.80,tool.remainder)
			pos=start.lerp(shelf,smoothstep(.35,1.,continued_amount()) if tool.remainder<.35 else a)
		if tool.held in ["take","rack"]:
			pos=shelf+tool.delta if tool.held=="take" else work+tool.delta*smoothstep(.35,.80,tool.t)
			pos=pos.clamp(Vector2(171.,203.),Vector2(1023.,718.))
		household(pos,244.,d)
	else:household(shelf,244.,d)
	match k:
		0:
			mark("take",shelf,46.,ICE,136.,59.)
			var p_guide=work+Vector2(.0,10.)
			g.draw_arc(p_guide,148.,1.13,2.02,44,dark,3.,true)
			g.draw_arc(p_guide,143.,1.13,2.02,44,BRASS,3.,true)
			sight(shelf-Vector2(110.,53.),Vector2(-107.,-64.))
		1:
			var l=Vector2(474.,528.)
			mark("set",l,42.,ICE,62.,51.)
			mark("other",p,47.,SNOW)
			if tool.held=="":sight(l+Vector2(-11.,-34.),Vector2(-31.,-48.))
		2:
			mark("move",p,55.,ICE,78.,65.)
			if not tool.busy() and tool.held=="":
				ringtab("kp:up","＋",951.,394.,29.)
				ringtab("kp:down","−",951.,488.,29.)
			if absf(d)<=6.:indicator(Vector2(600.,628.),"白线相合",1.,.0,154.)
			elif tool.held=="move":
				indicator(Vector2(601.,621.),"右边低了" if d>.0 else "抬过了",1.,.0,153.)
		3:
			mark("rack",work,58.,BRASS,151.,59.)
			sight(Vector2(697.,601.),Vector2(81.,43.))
			indicator(Vector2(369.,642.),"铜簧已定住左边的高度",1.,47.,252.)
		4,5:
			for i in 2:
				var name=["pale","deep"][i]
				var dock=left if i==0 else right_
				var start=Vector2(469. if i==0 else 692.,650.)
				var here=start
				var theta=.0
				if name in q.hang:
					here=dock
					if tool.anim=="key" and tool.part==name:
						here=(start+tool.endpoint).lerp(dock,a)
						var time_=maxf(.0,elapsed-tool.duration*.86)
						if g.cfg.motion:theta=clampf(tool.endpoint.x*.00095,-.27,.27)*(1.-a)+.27*exp(-1.8*time_)*sin(11.*time_)*(-1. if i==1 else 1.)
				elif tool.held==name:
					here=tool.mouse_key(name).clamp(Vector2(68.,154.),Vector2(988.,721.))
					theta=clampf(tool.delta.x*.00095,-.27,.27)
				else:
					mark(name,start+Vector2(.0,26.),50.,BRASS if i==0 else ICE,58.,85.)
					circle(dock.x,dock.y,25.,dark,2.)
				fob(here,i,theta)
			if k==5:indicator(Vector2(533.,672.),"门侧与屋里    /    同高",1.,.0,259.)
