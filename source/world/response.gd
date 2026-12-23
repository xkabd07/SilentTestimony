extends "res://world/binder.gd"
# A cut from the caller's point of view. Targets are attached to instruments
# in world space. A press alone never records a choice or updates the model.
const SIGN=preload("res://world/attest.gd")
const CORD="answer_loop"
const WRIST=Vector2(800,838)
const CEL=Vector2(1672,941)
const GLINT=Color("f6d88d")
const STONE=Color("9de7dc")
const FALL=Color("091531")
const ROSE=Color("ffc4a0")
const LOOK={
 "keeper":["recalllid20","w",Rect2(715,114,94,48),Rect2(869,101,98,54),Rect2(812,234,87,50)],
 "soup":["table23","x"]}
# Each eyelet connects to a different physical consequence of the answer.
# Rectangles bound the actual surfaces. Labels and the line ends are also valid.
const SET={
 "fee":["housecall20",false,
	[Vector2(642,546),Rect2(313,325,445,352),Vector2(396,744),"核工时","返工和往返，先算清楚"],
	[Vector2(1197,527),Rect2(1084,404,215,292),Vector2(1204,744),"查退单","问清前两位见过什么"]],
 "keeper":["reread20",true,
	[Vector2(336,668),Rect2(118,565,461,198),Vector2(316,420),"留声","原话和更正并排留存"],
	[Vector2(1182,704),Rect2(917,621,559,184),Vector2(1284,420),"借笔","在更正末尾留下日期和工号"]],
 "soup":["table23",true,
	[Vector2(314,661),Rect2(75,574,506,205),Vector2(294,382),"把汤推过去","让他照常值班，自己去查"],
	[Vector2(1245,582),Rect2(1062,469,329,289),Vector2(1310,351),"指向值班扣","请他查公开的停机公告"]],
 "permission":["treatyleaf20",false,
	[Vector2(475,440),Rect2(163,238,545,352),Vector2(398,736),"双栏","两人各自记录原件经手范围"],
	[Vector2(1322,421),Rect2(881,254,535,333),Vector2(1202,736),"限页","若需扩调，另起申请"]],
 "rpnotice":["subpoena20",false,
	[Vector2(612,491),Rect2(448,299,307,308),Vector2(421,732),"听证席","只报她同意公开的名字"],
	[Vector2(1253,523),Rect2(944,474,529,110),Vector2(1179,732),"封名夹","公开栏上只留规则"]],
 "rkstamp":["bayform20",false,
	[Vector2(469,576),Rect2(149,538,647,120),Vector2(394,762),"分持","一人记重量，一人记封号与见证"],
	[Vector2(1246,580),Rect2(1068,448,351,248),Vector2(1206,762),"回送","两联回到保管员手里"]],
 "rlmeal":["caller20",false,
	[Vector2(485,308),Rect2(192,207,411,358),Vector2(405,748),"上门","到楼梯口喊人，见面补签"],
	[Vector2(1171,457),Rect2(952,347,432,268),Vector2(1195,748),"寄饭","由她指定代领人和期限"]],
 "sign":["quietfile20",false,
	[Vector2(503,499),Rect2(115,287,568,280),Vector2(407,727),"同页","保全请求同署，现场身份留空"],
	[Vector2(1158,501),Rect2(890,256,554,362),Vector2(1193,727),"分夹","分别陈述，共同保全两份附件"]]}
const ISLES=[Vector2(288,504),Vector2(793,337),Vector2(1294,519)]
const DOCK=[Rect2(91,311,394,246),Rect2(526,177,525,230),Rect2(1111,277,399,292)]
const BANK=[Vector2(263,632),Vector2(801,590),Vector2(1338,641)]
var signature
var latch=""
var m_id=""
var warmth=[.0,.0,.0,.0]
var receipt_age=0.
var spool=.0
var blink=false
var speaking=false
var serial=0
var dropped=0
var rejected=0

var previous_line=""
var sounds_hit={}
var ink_beats=0
var covered_count=0
var snaps=0

func if_due(id,position,volume,rate=1.,sequence=0):
	var uid=id+"_"+str(sequence)
	if g.flow.char_time<position or sounds_hit.has(uid):return
	sounds_hit[uid]=true
	if g.flow.char_time>position+.22 or g.fast:return
	g.sound.fx(id,volume,rate)
	if id.begins_with("nibmark"):ink_beats+=1
	if id=="nibcap":covered_count+=1
	if id=="filetwin":snaps+=1

func cue():
	if g.s.get("chapter","")!="001" or g.s.mode!="talk":
		previous_line=""
		return
	var s=g.s
	if s.key not in ["allow","sign_together","sign_separate","limit","permit"]:return
	var mark=s.key+str(int(s.line))
	if previous_line!=mark:
		sounds_hit={}
		previous_line=mark
	var dual=s.key=="sign_separate"
	if s.key=="allow":
		if s.line==0:if_due("workpetal",.42,.59)
		return
	if s.key in ["limit","permit"]:
		if s.line==2:if_due("filetwin" if s.key=="permit" else "workpetal",.54,.68)
		return
	if dual and s.line==2:
		if_due("paper",.18,.54,.84)
		if_due("filetwin",2.21,.86)
		return
	var actor=int(s.line) if dual else int(s.line)-2
	if actor<0:return
	var prefix=.0 if not dual or actor==1 else 1.
	var hits=[.263,.449,.72,.98,1.14,1.43,1.648] if not actor else [.266,.47,.65,.87,1.15,1.31,1.66,1.9,2.2,2.37]
	for n in hits.size():
		if_due("nibmark"+str(2*actor+n%2),prefix+hits[n],.63+.14*cos(n),1.+.092*sin(n*4.13),n)
	if not dual and actor==1:if_due("nibcap",2.729,.89)

func present():
	if g.screen!="play" or g.s.get("chapter","")!="001" or g.s.get("mode","") not in ["choice","route"]:return false
	return g.flow.active().get("id","") in SET or g.flow.active().get("id","")=="rr"

func accepts(id):
	if not present():return false
	return id.begins_with("choose:") if g.s.mode=="choice" else id.begins_with("route:")

func outcome():
	if g.s.get("chapter","")!="001" or g.s.mode!="talk":return false
	var b=g.flow.active()
	if b.get("type","")!="choice" or not SET.has(b.id):return false
	var n=int(g.s.line)
	if b.id=="sign":return n!=1 or g.s.key=="sign_separate"
	if b.id in LOOK:return n==0 or n==1
	return n==0 or (b.id=="permission" and n==2)

func up(id,dest,p):
	if id!=CORD or not present():return false
	if accepts(dest):
		dropped+=1
		g.activate(dest,p)
	else:
		rejected+=1
		g.sound.fx("paper",.36)
		spool=.41
	return true

func step(dt):
	cue()
	if not present():
		latch=""
		return
	var b=g.flow.active()
	if b.id!=latch:
		latch=b.id
		m_id=""
		warmth=[.0,.0,.0,.0]
		spool=.0
		serial+=1
	var h=g.focus_id if g.keyboard else g.hover
	if not accepts(h):h=""
	if m_id!=h and h!="" and g.flow.timer>.19:
		g.sound.fx("move",.24)
	m_id=h
	for i in 4:
		var q=1. if h!="" and i==int(h.get_slice(":",1)) else .0
		warmth[i]=move_toward(warmth[i],q,dt*5.4 if g.cfg.motion else 1.)
	spool=maxf(.0,spool-dt)

func choose_key(code):
	# A map has permanent positions even when the director recommends another pier.
	if code not in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN] or not present():return false
	var top=4 if g.s.mode=="route" else 2
	var pointing=g.keyboard and accepts(g.focus_id)
	if g.keyboard and not pointing:return false
	var n=int(g.focus_id.get_slice(":",1)) if pointing else -1
	if n<0:n=0 if code in [KEY_LEFT,KEY_DOWN] else top-1
	else:n=posmod(n+(1 if code in [KEY_RIGHT,KEY_DOWN] else -1),top)
	g.keyboard=true
	g.focus_id=("route:" if top==4 else "choose:")+str(n)
	g.hover=""
	return true

func register(id,p,surface,label,width):
	# First point is the end of the light pipe. Accessible by D-pad or a tap.
	hit(id,p.x-50,p.y-50,100,100)
	hit(id,surface.position.x,surface.position.y,surface.size.x,surface.size.y)
	hit(id,label.x-width*.5,label.y-46,width,86)
	return over(id)

func halation(p,amount,tone):
	for j in range(3,0,-1):disc(p.x,p.y,(j*9.+10.)*amount,fade(tone,.07))
	disc(p.x,p.y,2.95*amount,fade(SNOW,.78))

func aperture(p,amount,tone,r=43.):
	var t=clock()
	var size=r+amount*7.+1.82*sin(t*2.33)
	var c=tone.lerp(SNOW,amount*.6)
	for j in 3:
		var a=TAU*j/3.-.785+amount*.23
		g.draw_arc(p,size,a,a+1.53,23,fade(BACK,.77),5.4,true)
		g.draw_arc(p,size,a,a+1.53,23,c,2.,true)
		var star=p+Vector2.from_angle(a-.21)*size
		disc(star.x,star.y,4.4,fade(INK,.82))
		dia(star.x,star.y,3.88,c)
	if amount>.0:
		g.draw_arc(p,size+7.2,-PI*.5,TAU*amount-PI*.5,51,fade(SNOW,amount),1.72,true)
		halation(p,amount*1.17,c)

func fog(x,y,w,h,k):
	var core=Vector2(x,y)
	for j in 12:
		var r=1.-.072*j
		var size=Vector2(w*.5*r,h*.5*r)
		var band=PackedVector2Array()
		for i in 42:band.append(core+Vector2.from_angle(TAU*i/42.)*size)
		poly(band,fade(FALL,k*.175))
func shadow(t,x,y,w,sz,c,f="ui"):
	for d in [Vector2(-1.,-1.),Vector2(1.,2.)]:fit(t,x+d.x,y+d.y,w,sz,fade(BACK,.94),f,0)
	fit(t,x,y,w,sz,c,f,0)

func leading(p,label,tone,lift,above):
	var way=1. if above else -1.
	var z=label+Vector2(0.,(65. if above else 65.)*way)
	var a=p+(z-p).normalized()*(46.+lift*6.)
	if (p-z).length()<52.:return
	var bend=Vector2(z.x,z.y+(a.y-z.y)*.41)
	path([a,bend,z],fade(BACK,.68),4.)
	path([a,bend,z],fade(tone,.78+lift*.2),1.66+lift*.7)
	dia(z.x,z.y,5,tone)
	var u=smoothstep(.0,1.,fposmod(clock()*.39,.999))
	var q=z.lerp(bend,u*2.) if u<.5 else bend.lerp(a,(u-.5)*2.)
	if lift>.1:halation(q,lift*.64,SNOW)

func spool_pin():
	var dragging=g.down==CORD
	var guided=over(CORD)
	var p=WRIST
	if spool>0 and g.cfg.motion:p+=Vector2(sin(spool*30.),cos(spool*36.))*spool*9.
	hit(CORD,744,786,112,104)
	if dragging:
		p=g.mouse
		for j in [-1,1]:
			tie(WRIST+Vector2(13.*j,0),p+Vector2(13.*j,0),STONE if j<0 else GLINT,10.+18.*j)
	else:
		for j in [-1,1]:
			var origin=p+Vector2(43.*j,.0)
			var q=origin+Vector2(103.*j,.0)
			ln(origin.x,origin.y,q.x,q.y,fade(BRONZE,.73))
			dia(q.x,q.y,3.,BRONZE)
	disc(WRIST.x,WRIST.y,35,fade(DEEP,.8))
	circle(WRIST.x,WRIST.y,37,BRONZE,1.8)
	var rad=31. if dragging or guided else 27.
	place(p,-.20 if dragging else .0)
	var q=[Vector2(-1.32,0.)*rad,Vector2(-.72,-.61)*rad,Vector2(0.,-.97)*rad,Vector2(.72,-.61)*rad,Vector2(1.32,.0)*rad,Vector2(.72,.61)*rad,Vector2(.0,.97)*rad,Vector2(-.72,.61)*rad]
	poly(q,FALL)
	outline(q,SNOW if dragging else GLINT,2.)
	g.draw_arc(Vector2(-rad*.213,0.),rad*.51,1.19,6.97,32,STONE,3.,true)
	g.draw_arc(Vector2(rad*.213,0.),rad*.51,-2.04,3.368,32,GLINT,3.,true)
	dia(0,0,4.,SNOW)
	restore()

func material(base,k,t,m,s):
	# Motion stays local to the water, glass and charged beads. No floating
	# answer cards, and no extra information beyond the human witness.
	if not g.cfg.motion:return
	match k:
		"fee":
			for i in 3:
				var z=fposmod(.539*t+.365*i,1.)
				var pt=Vector2(101.+i*26.,449.+119.*z*z)
				if z<.82:
					g.draw_line(pt,pt+Vector2(.0,-8.*z),fade(SNOW,.69),1.2,true)
					disc(pt.x,pt.y,2.,fade(PAPER,.54))
				else:
					place(Vector2(pt.x,529.),0.,1.)
					g.draw_set_transform(Vector2(pt.x,529.),0.,Vector2(1.,.35))
					circle(0,0,5.+(z-.82)*79.,fade(SNOW,3.2*(1.-z)))
					restore()
			var a=fposmod(t*.285,.99)
			halation(Vector2(636.+166.*a*a,560.-206.*a),.38+.51*m,GLINT)
			for n in 2:
				var pt=Vector2(1168.+62.*n,516.+6.*n)
				halation(pt,s*(.67+.23*sin(t*4.1+n)),STONE)
		"keeper":
			var q=Vector2(343.,667.)
			var x=lerpf(205.,479.,fposmod(t*.42,1.))
			var falloff=sqrt(maxf(.0,1.-pow((x-q.x)/139.,2)))
			ln(x,q.y-58.*falloff,x,q.y+58.*falloff,fade(GLINT,.22+.68*m),1.8)
			if m>.01:
				for i in 2:
					g.draw_set_transform(q,.0,Vector2(1.,.51))
					var z=fposmod(t*.79+.5*i,1.)
					circle(.0,.0,155.+z*31.,fade(SUN,.72*m*(1.-z)),1.64)
					restore()
			halation(Vector2(1022,759),s,GLINT)
		"soup":
			for i in 3:
				var wave=fposmod(t*.39+.32*i,1.)
				var mist=PackedVector2Array()
				for j in 19:
					var pos=j/18.
					mist.append(Vector2(180.+i*78.+19.*sin(t*1.84+pos*4.2+i),589.-102.*wave-pos*106.))
				path(mist,fade(PAPER,.147*sin(PI*wave)*(1.+.5*m)),4.3)
			for i in 3:
				var pt=[Vector2(1168,583),Vector2(1246,539),Vector2(1320,559)][i]
				var alpha=fposmod(t*(.51+s*.441)-.33*i,1.)
				g.draw_arc(pt,22.,-PI*.5,TAU*alpha-PI*.5,22,fade(STONE,(.34+.65*s)*(1.-alpha)),2.1,true)
				halation(pt,(.51+.41*s)*(1.-alpha),LIT)
			for j in 31:
				var p=Vector2(1288.+fposmod(j*183.9,296.),fposmod(t*(226.+j*1.9)+j*257.,397.))
				g.draw_line(p,p+Vector2(-2.,32.),fade(MINT,.21),1.2,true)
		"permission":
			for i in 2:
				var z=fposmod(t*.47+.53*i,1.)
				var p=Vector2((412. if not i else 573.)-z*16.,260.+262.*z)
				halation(p,(.35+m)*sin(PI*z),SUN)
			var a=fposmod(t*.325,1.)
			ln(886,569.+12.*a,1405,569.+12.*a,fade(STONE,s),2.)
		"rpnotice":
			var v=Vector2(615,488)
			for j in 3:
				var r=fposmod(t*.449+j/3.,1.)
				g.draw_arc(v,r*103.+25.,-2.43,-.621,39,fade(GLINT,(1.-r)*(.15+m*.77)),2.1,true)
			if s>.01:
				for j in 5:
					var y=516.+12.*j
					ln(1266.-7.*j,y,1386.-j*7.,y,fade(TINT,.47*s),2.)
		"rkstamp":
			for i in 2:
				var z=fposmod(t*.434,1.)
				halation(Vector2(469.+(-1.+2.*i)*(21.+287.*z),581.),m*(1.-z),GLINT)
				halation(Vector2(1117.+148.*i+43.*z,465.+157.*z),s*sin(PI*z),GLINT)
		"rlmeal":
			for j in 6:
				var p=Vector2(197.+42.*j,638.-51.*j)
				var z=fposmod(t*.346-.135*j,1.)
				ln(p.x-49.,p.y,p.x+39.,p.y-9.,fade(LIT,m*(1.-z)),3.)
			halation(Vector2(1174.,479.),s,GLINT)
			for i in 3:
				var z=fposmod(t*.321+.39*i,1.)
				var dot=Vector2(1374.+18.*sin(t*2.+i*1.35),255.-210.*z)
				halation(dot,.5*(1.-z),PAPER)
		"rr":
			for i in 3:
				var q=ISLES[i]
				var r=fposmod(t*.4+i*.337,1.)
				g.draw_set_transform(q,.0,Vector2(1.0,.51))
				circle(.0,.0,42.+r*21.,fade(GLINT,(1.-r)*.51),2.)
				restore()

func grant(reply,pick,age):
	var point=g.s.line==2 and reply
	var ready=point and pick==0
	# Each tube is a separate local impression line and return path. The seal
	# changes between a proposed scope and the signed receipt, never before.
	for i in 2:
		var x=311.+365.*i
		var hue=JADE if not i else INK2
		var ys=313.+2.*i
		for j in 4: center(["经手一栏","经手二栏"][i].substr(j,1),x-24,ys+27.*j,48.,22,hue,"serif")
		ln(x-26.,413.,x+26.,413.,fade(hue,.64),1.72)
		if not i and ready:
			for j in 3:center("纪行舟".substr(j,1),x-23,448.+31.*j,46.,24,hue,"heading")
		else:
			ln(x+14,438.,x+14,525.,fade(hue,.43),1.4)
	# On the right, the physical fan edge frames the extract as a field,
	# not a free-floating HUD. Depth of field reveals only the permitted leaf.
	if reply and pick==1:
		var progress=smoothstep(.0,.78,age) if g.cfg.motion and not point else 1.
		# Only the top leaf resolves ink. The exposed page edges start at 482.
		# Keep the impression in the turquoise aperture for the entire reveal.
		var y=447.-17.*progress
		var tone=fade(Color("11323f"),.25+.75*progress)
		center("调阅范围",1009,y-25,280,21,tone,"serif")
		ln(1011,y-13,1287,y-13,tone,1.56)
		center("身份页   /   本案适用条款",958,y+21.,382.,24,tone,"bold")
		if point:
			var surge=smoothstep(.04,1.41,age) if g.cfg.motion else 1.
			var p=Vector2(1443.,641.).lerp(Vector2(1308.,451.),surge)
			var apex=Vector2(48.,519.)
			var size=g.tex("jicanon20").get_size()
			for j in [1,0]:
				place(p+Vector2(6.,9.)*j,-.037+.21*(1.-surge),.48)
				draw_tex("jicanon20",-apex.x,-apex.y,size.x,size.y,Color(.072,.063,.22,.33) if j else Color.WHITE)
			restore()

func scene(k,reply=false):
	var set_data=SET.get(k,[])
	var source="mapinlet20" if k=="rr" else set_data[0]
	var pick=int(g.s.flags.get("001."+k,0)) if reply else -1
	var age=g.flow.char_time if reply else g.flow.timer
	var t=clock()
	var pushing=smoothstep(.0,2.8,age) if reply and g.cfg.motion else .0
	blink=false
	speaking=false
	var a=1. if pick==0 else .0 if reply else warmth[0]
	var b=1. if pick==1 else .0 if reply else warmth[1]
	if k=="sign":
		if not signature:signature=SIGN.new(g)
		signature.display(reply,pick,age,a,b)
		return
	var pivot=Vector2(800,411)
	var magnification=1.
	if reply:
		var witness=k in LOOK and int(g.s.line)==1
		pivot=set_data[2+pick][0]
		if witness:
			pivot=Vector2(786,232) if k=="keeper" else Vector2(736,309)
			magnification=1.235+pushing*.074
		else:
			magnification=1.+.16*pushing
			if k=="permission" and g.s.line==2:magnification=1.184+pushing*.04
			if k=="keeper":pivot.y-=245.
	place(pivot*(1.-magnification),.0,magnification)
	draw_tex(source,0,0,W,H)
	if k=="keeper" and g.cfg.motion:
		var c=LOOK[k]
		blink=g.stage.acting.blink_at(c[1])
		speaking=reply and g.stage.acting.utter(c[1])
		if blink or speaking:
			for j in 3:
				if not (speaking if j==2 else blink):continue
				var q=c[j+2]
				var ratio=Vector2(W,H)/CEL
				g.stage.acting.composite(g.tex(c[0]),q,Rect2(q.position*ratio,q.size*ratio),Color.WHITE,false)
	material(source,k,t,a,b)
	if k=="permission":grant(reply,pick,age)
	restore()
	if reply:
		if g.s.line==0:
			var mark=set_data[2+pick][0]
			mark=pivot+(mark-pivot)*magnification
			var amt=smoothstep(.0,.61,age) if g.cfg.motion else 1.
			if k=="permission":
				if pick==0:
					for j in 2:
						var foot=pivot+(Vector2(396.+164.*j,571.)-pivot)*magnification
						circle(foot.x,foot.y,27.,fade(STONE,.82*amt),2.)
			if g.cfg.motion and age<1.:
				g.draw_arc(mark,56.+amt*66.,-PI*.63,-PI*.63+TAU*amt,72,fade(GLINT,.84*(1.-age)),2.75,true)
	else:
		gradient(0,0,W,213,fade(FALL,.83 if k not in LOOK else .38),fade(FALL,.0))
		gradient(0,561,W,218,fade(FALL,0),fade(FALL,.91))
		rect(0,779,W,121,fade(FALL,.91))

func take(b):
	if g.s.chapter!="001" or b.get("id","") not in SET:return false
	var k=b.id
	var row=SET[k]
	var high=row[1]
	scene(k)
	if high:
		fog(800,759,1150,153,.9)
		shadow(b.ask,295,763,1010,32,SNOW,"heading")
	else:
		fog(800,123,1211,166,.69)
		shadow(b.ask,268,141,1064,32,SNOW,"heading")
	for i in 2:
		var target=row[2+i]
		var hook=target[0]
		var spot=target[2]
		var id="choose:"+str(i)
		var hot=register(id,hook,target[1],spot,485.)
		var value=warmth[i]
		var c=GLINT if not i else STONE
		var y=spot.y-(3.*value if g.cfg.motion else .0)
		leading(hook,spot,c,value,high)
		aperture(hook,value,c)
		fog(spot.x,y+2.,603,164,1. if high or g.cfg.contrast else .60)
		shadow("%02d   /   "%(i+1)+target[3],spot.x-221,y-38,442,18,c,"bold")
		shadow(b.options[i].label,spot.x-251.,y,502,29 if not g.cfg.size==2 else 31,c if hot else SNOW,"heading")
		shadow(target[4],spot.x-236.,y+34,472,19,PAPER if hot or high else PALE)
		if hot:
			for j in [-1.,1.]:
				var dx=minf(246.,measure(b.options[i].label,30,"heading")*.5+27.)
				dia(spot.x+j*dx,y-10,6,c)
	instructions()
	return true

func instructions():
	var msg="点选物件，或把回环牵过去" if g.down!=CORD else "移到物件上松开"
	if g.keyboard:msg="方向键选物件，确认键回应"
	var detail="松手时避开物件可收回" if g.down==CORD else "决定会留在决策树里    T"
	if spool>.01:detail="已收回，还可以改主意"
	right(msg,64,848,547,19,PALE)
	txt(detail,989,848,19,PALE)
	spool_pin()

func inlet(b):
	if g.s.chapter!="001" or b.id!="rr":return false
	scene("rr")
	gradient(0,410,1600,354,fade(FALL,.0),fade(FALL,.64))
	fog(800,115,1489,129,.69)
	shadow(b.ask,115,128,1370,27,SNOW,"heading")
	var preferred=int(g.s.temp.rank[0])
	for i in 3:
		var ring=ISLES[i]
		var c=g.routes.route_colors[i]
		var lab=BANK[i]
		var idx="route:"+str(i)
		var q=lab+Vector2(0,11.)
		var hot=register(idx,ring,DOCK[i],q,436.)
		hit(idx,lab.x-220.,lab.y-65.,440.,167.)
		var f=warmth[i]
		var o=b.options[i]
		var y=lab.y-f*4.
		var x=lab.x
		var centre=Vector2(804,742)
		if hot or f>.0:
			var bend=Vector2(x,ring.y+104.)
			var line=PackedVector2Array()
			for j in 29:line.append(centre.bezier_interpolate(centre+Vector2((x-centre.x)*.5,-118.),bend,ring,float(j)/28.))
			path(line,fade(FALL,.75*f),6.)
			path(line,fade(c,.87*f),2.)
			var pg=line[roundi(28.*f)]
			halation(pg,f,c)
		aperture(ring,f,c,39.)
		fog(x,y+10,613,287,1.)
		shadow("0"+str(i+1)+"    /    "+["第三殡仪馆","锚检站","旧港"][i],x-206.,y-42,412,19,c,"bold")
		shadow(o.title,x-218.,y,436,31,c if hot else SNOW,"heading")
		var lines=text_lines(o.lead,416,20)
		var stop=o.lead.find("。")+1
		if stop>0 and stop<o.lead.length() and measure(o.lead.left(stop),20)<=426 and measure(o.lead.substr(stop),20)<=426:
			lines=[o.lead.left(stop),o.lead.substr(stop)]
		for j in lines.size():shadow(lines[j],x-212.,y+37.+j*28.,424.,20,PALE)
		if i==preferred:
			shadow("依此前做法推荐",x-154.,y+116.,308.,17,c,"bold")
		disc(ring.x,ring.y,23,fade(FALL,.82))
		center("0"+str(i+1),ring.x-34.,ring.y+8.,68.,21,c,"mono")
	var rest=hit("route:3",1110,806,409,69)
	var read=hit("tree",62,808,246,66)
	shadow("T    /    查看决策树",52,855,245,20,SUN if read else PALE,"bold")
	shadow("04   /   不接委托，回案桌",1111,855,391,22,GLINT if rest else PAPER,"bold")
	if rest:ln(1138,868,1478,868,GLINT,2.)
	center("只够接一份",359,852,290,20,PALE)
	center("点选或牵到码头",926,852,193,19,PALE)
	spool_pin()
	return true
