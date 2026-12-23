extends "res://ui/ink.gd"
# Dialogue-indexed directing. The cut and its timecodes remain independent of
# choice history, and the album never advances the reading position.
const TITLES={
	"dutykey25":"空着的挂钩",
	"stillroom25":"救援帘外",
	"firstslip25":"头一笔",
	"quaykey25":"钥匙挂在右手边",
	"foursleeves25":"四层袖口",
	"eastpair25":"过东堤",
	"shoeberth25":"靠泊前的失物",
	"oldanswer25":"来接我的人",
	"namecuff25":"第三条名签",
	"rememberlight25":"我记得光",
	"tomorrow25":"靠窗那边归我",
	"visitorpane25":"会见限时十分钟",
	"stepdown25":"等我一步",
	"twobowls25":"爷爷的碗",
	"coachcall25":"过弯时的鱼票",
	"staystep25":"隔着一道门",
	"supperfold25":"趁热",
	"homepass25":"来了敲一声",
	"jiangward25":"挪一把椅子",
	"lastballot25":"第一百四十五票",
	"stoneproof25":"碑的背面",
	"soupsettle25":"半碗面汤",
	"rainbrothers25":"再给我一小截",
	"sunfour25":"手心里的晚霞",
	"underpier25":"舷窗看不到的地方","testimony25":"洇开的字",
	"messpair25":"第三天的午餐","triage25":"货舱传来的闷响","carelook25":"出勤单",
	"librarypass25":"没还的书","deskpair25":"第九条第二款","arbiter25":"听证开始","courtesy25":"留给她的纸巾",
	"cabinpair25":"到站前的约定",
	"liftlevel25":"到九层以前",
	"bedtray25":"我听见了","bedgrip25":"先问过我",
	"thirdstep25":"交班前的十分钟",
	"coauthor20":"各自都能叫停","waterleaf20":"末页",
	"wellman20":"水箱旁的人",
	"passageguard30":"少了一颗扣子","lampside30":"灯背面",
	"caseheart":"轻轻摁回去","hookcouple":"门里这一边",
	"niboffer":"一指宽","draftiron":"依照船头方向","yellowline":"隔着一层玻璃",
	"freenote":"各留一联","spareseat":"留个座","heshift":"经手人的那一栏","mealhold":"温在铺里","mealwalk":"上两级楼",
	"twinprint":"各签一联","loaderhand":"黄线以内",
	"outerflap":"纸边","sockcorners":"最外一层","frozenpocket":"外兜","seamtogether":"左边给我","waxledge":"碑沿","cornerheavy":"透明档板","halfentry":"半个名字",
	"cg_blackharbor":"二十点","cg_firstrecord":"贴纸的背面","cg_lastmeal":"勺柄朝右","cg_threshold":"半空","cg_ashes":"朝东","cg_home":"两把钥匙",
	"wakecg":"窗上的雨","risecg":"临窗","papercg":"记事的空格","restlens":"留在原处","datumcg":"借窗光","watchcg":"相差的那一圈","jointcg":"三号接头","doorcg":"门口","soupcg":"两份饭","serving22":"换了只手","cufflight22":"蓝胶带","landing22":"两层之间","lastcall22":"忘了加盐","saltcg":"一撮盐","meetcg":"碰面","lucg":"两个陆原","bodycg":"白布下面","clamp":"椅边","bag":"随船物品","liaorecord":"老廖的证词","lurecord":"陆原的证词",
	"echocg1":"红肚皮","echocg2":"借一点光","echocg3":"练手的空托","watchlesson":"表背","catchsmile":"袖口留半寸","predawncg":"凌晨三点二十","proofcg":"同一张表","valvecg":"傍晚","decreecg":"裁断","rackcg":"余响","stonecg":"北区","outsidecg":"门外","fishcg":"回家","threadlight20":"大了一圈","halflinen":"一人一半"}
const DIRECTED=["cabinpair25","liftlevel25","bedtray25","bedgrip25","thirdstep25","coauthor20","waterleaf20","wellman20","threadlight20","passageguard30","lampside30","caseheart","hookcouple","draftiron","yellowline","niboffer","spareseat","mealwalk","mealhold","freenote","twinprint","loaderhand","outerflap","sockcorners","frozenpocket","seamtogether","waxledge","cornerheavy","halfentry","cg_blackharbor","cg_firstrecord","cg_lastmeal","cg_threshold","cg_ashes","cg_home"]
const BEGIN={"bedgrip25":5,"coauthor20":3,"threadlight20":3,"yellowline":1,"cg_lastmeal":4,"cg_ashes":3,"cg_home":7}
const REGULAR=["cg_threshold","cg_ashes","dutykey25","stillroom25"]
const REVEAL={"rainbrothers25":8,"underpier25":5,"cabinpair25":3,"liftlevel25":3,"bedtray25":3,"bedgrip25":6,"thirdstep25":7,"coauthor20":5,"waterleaf20":7,"cg_lastmeal":8,"cg_threshold":4,"cg_ashes":4,"cg_home":8,"cg_firstrecord":3}
var signatures
var kitchen_log
var galley
var homes
var cel_key=""
var loc=Rect2()
var now=.0

func cabinet(r,c=Color.WHITE):
	if not galley:galley=preload("res://world/galley25.gd").new(g)
	galley.surface(r,.0,g.s.get("ev",{}).has("homebook"),c)
func uses(id):return id in DIRECTED or id in ["deskpair25","librarypass25","triage25","carelook25","messpair25","testimony25","underpier25","sunfour25","rainbrothers25","soupsettle25"]

func valid_route(id):
	if id in REGULAR and g.s.get("director",{}).get("gate",false):return false
	return true

func available(id):
	if not uses(id):return true
	if not valid_route(id):return false
	return g.s.get("line",0)>=BEGIN.get(id,0)

func collect(id):
	if id=="testimony25" and g.s.line<1:return
	if id=="deskpair25" and g.s.line<8:return
	if available(id) and g.s.get("line",0)>=REVEAL.get(id,0): g.files.mark_cg(id)

func kept_cut(s):
	if s.get("mode","")!="talk":return ""
	if s.chapter=="097" and s.temp.get("pending","")=="hand" and s.flags.has("097.hand_fit"):return "caseheart"
	if s.chapter=="100" and s.temp.get("pending","")=="shared" and s.flags.has("100.shared_fit"):return "hookcouple"
	return ""
func recover():
	var s=g.s
	if s.mode!="talk":return
	if s.chapter=="001" and not ((s.key=="valve" and s.beat==3) or s.key=="desk"):return
	var beat=g.flow.active()
	if beat.get("type","")=="field" and kept_cut(s)!="":
		s.shot=kept_cut(s)
		collect(s.shot)
		return
	if s.chapter=="075" and beat.get("type","")=="field" and s.line==0 and "四张测量纸条" in s.quote:
		s.shot="draftiron"
		collect("draftiron")
		return
	if s.chapter=="008" and beat.get("type","")=="sort" and s.line==2 and "纪行舟的笔" in s.quote:
		s.shot="niboffer"
		collect("niboffer")
		return
	if beat.get("type","")!="talk" or beat.get("lines",[])!=s.dialogue:
		if s.shot in REGULAR and not valid_route(s.shot):s.shot=""
		return
	# Saves from an older cut may be in the middle of the same authored beat.
	var next=beat.get("cg","")
	for i in range(int(s.line)+1):
		next=beat.get("cuts",{}).get(str(i),next)
		if beat.get("until",-1)==i:next=""
	if not uses(next) and not uses(s.shot):return
	s.shot=next if available(next) and g.has_tex(next) else ""
	if s.shot!="":collect(s.shot)

func during_lines(id,n,t):
	match id:
		"loaderhand":return "loaderbefore" if n==0 and t<.86 else id
		"cg_blackharbor":return "lastflood" if n==0 and t<1.03 else id
		"cg_threshold":
			if n in [2,3]:return "leadingpalm"
			if n==4 and t>.46 and t<1.59:return "liftfingers"
			if n>4 or (n==4 and t>=1.59):return "laystill"
	return id

func gallery(id,age):
	if id=="dutykey25":
		var a=fposmod(age,12.) if g.cfg.motion else 10.
		g.stage.homecoming().hang_key(int(a/3.),fposmod(a,3.))
		return
	if id=="stillroom25":
		var a=fposmod(age,12.) if g.cfg.motion else 4.
		g.stage.homecoming().panel(id,int(a/3.),1.035+.024*smoothstep(.0,3.,fposmod(a,3.)))
		if a<3.:g.stage.homecoming().interval_dial()
		return
	if id=="oldanswer25":
		var t=fposmod(age,7.) if g.cfg.motion else 5.
		g.stage.dock().old_man(t>=3.,t-3. if t>=3. else t,true)
		return
	if id=="rememberlight25":
		g.stage.dock().remember(age,true)
		return
	if id=="namecuff25":
		if g.cfg.motion:g.stage.dock().sleeves(age)
		else:draw_cel(id)
		return
	if id=="quaykey25":
		var time=age if g.cfg.motion else 12.
		var n=clampi(floori(time/2.6),0,3)
		exhibit25(id,n,Rect2(0,0,W,H),1.+.016*smoothstep(.0,2.6,time-2.6*n))
		return
	if id=="firstslip25":
		g.stage.shore().relay_room().handback(age if g.cfg.motion else 3.,true)
		return
	# Tableaux drawn as a complete cut have no V22 hand/face overlay.
	if id in ["coauthor20","caseheart","hookcouple"]:
		photo(id,Rect2(0,0,W,H))
		return
	# Hold on the last pose until the player leaves. Never loop a bereavement.
	var n=BEGIN.get(id,0)
	var rel=age
	var stages=[]
	match id:
		"soupsettle25":stages=[[.0,5]]
		"rainbrothers25":stages=[[.0,0],[2.70,2],[4.66,3],[7.52,4],[9.81,5],[13.02,8],[16.66,9]]
		"underpier25":stages=[[0.,3],[2.95,4],[6.16,5],[10.02,6],[13.72,7]]
		"testimony25":stages=[[.0,0],[2.7,1],[5.94,2],[8.65,3],[12.04,4],[15.83,5]]
		"messpair25":stages=[[0.,7],[4.55,8],[8.25,9]]
		"triage25":stages=[[.0,2],[3.2,3]]
		"carelook25":stages=[[.0,4]]
		"librarypass25":stages=[[3.4,1],[7.28,4],[10.32,5],[13.39,0]]
		"deskpair25":stages=[[.0,4],[3.3,6],[6.1,7],[9.4,8],[12.1,9],[15.7,10]]
		"cabinpair25":stages=[[2.88,1],[5.63,2],[8.34,3],[12.3,4]]
		"liftlevel25":stages=[[2.46,1],[5.27,2],[8.48,3],[11.26,4],[14.37,5],[16.83,6]]
		"bedtray25":stages=[[4.55,3],[7.86,5],[11.76,6]]
		"bedgrip25":stages=[[2.54,6],[8.,7]]
		"thirdstep25":stages=[[3.1,2],[5.87,4],[8.22,5],[10.04,7],[14.7,9]]
		"coauthor20":stages=[[2.49,4],[7.17,5],[10.67,6]]
		"waterleaf20":stages=[[3.49,1],[8.46,7]]
		"wellman20":stages=[[4.12,1],[7.94,2],[11.83,3]]
		"threadlight20":stages=[[3.22,4]]
		"passageguard30":stages=[[2.51,1],[4.55,2],[6.93,3]]
		"lampside30":stages=[[2.44,1],[3.97,2],[6.74,3],[9.05,4],[11.52,8]]
		"yellowline":stages=[[1.73,2],[3.35,3],[5.28,4],[6.73,5],[8.51,6]]
		"twinprint":stages=[[3.17,1],[5.15,2]]
		"seamtogether":stages=[[.0,5],[4.78,6],[7.48,7],[10.16,8]]
		"cg_blackharbor":stages=[[2.1,1],[3.7,2]]
		"cg_firstrecord":stages=[[2.91,3]]
		"cg_lastmeal":stages=[[.0,4],[2.37,8]]
		"cg_threshold":stages=[[1.6,1],[3.33,2],[5.04,4],[7.5,5]]
		"cg_ashes":stages=[[2.,4],[4.,6]]
		"caseheart","hookcouple":stages=[[3.2,1]]
		"cg_home":stages=[[.0,7],[4.2,8]]
		"sockcorners":stages=[[2.66,1]]
	for pair in stages:
		if age>=pair[0]:n=pair[1];rel=age-pair[0]
	if not g.cfg.motion:n=REVEAL.get(id,n);rel=3.
	if id=="messpair25" and not g.cfg.motion:n=7
	if id=="deskpair25" and not g.cfg.motion:n=9
	scene(id,n,rel,age)

func settle(t,d=1.):
	return smoothstep(.0,1.,clampf(t/d,.0,1.)) if g.cfg.motion else 1.

func draw_cel(id,x=.5,y=.5,zoom=1.0,target_y=.435):
	var tx=g.tex(id)
	if not tx:return
	cel_key=id
	var wh=tx.get_size()
	wh*=maxf(W/wh.x,H/wh.y)*maxf(1.,zoom)
	var p=(Vector2(W*.5,H*target_y)-Vector2(x,y)*wh).clamp(Vector2(W,H)-wh,Vector2.ZERO)
	loc=Rect2(p,wh)
	draw_tex(id,p.x,p.y,wh.x,wh.y)

func at(x,y):
	return loc.position+loc.size*Vector2(x,y)

func shine(x,y,c,level=.14):
	if not g.cfg.motion:return
	var q=at(x,y)
	var a=pow(maxf(.0,sin(now*1.29+.31)),8.)
	g.draw_set_transform(q,.0,Vector2(1.48,.76))
	for k in 5:
		disc(0,0,(3.+k*6.)*a,fade(c,level*a*(1.-k*.18)))
	g.draw_set_transform(Vector2.ZERO)

func ripple(x,y,t,s=.0):
	if t<.0 or t>1.68 or not g.cfg.motion:return
	var origin=at(x,y)
	g.draw_set_transform(origin,s,Vector2(1.,.115))
	for j in [0.,.15]:
		if t>j:
			var a=(t-j)/1.68
			g.draw_arc(Vector2.ZERO,19.+a*162.,-.08,PI+.44,48,fade(Color("b7dcff"),.57*(1.-a)*(1.-a)),1.7,true)
	g.draw_set_transform(Vector2.ZERO)

func gust(x,y,left,right,wind=1.):
	if not g.cfg.motion:return
	var span=loc.size*Vector2(left,right)
	var origin=at(x,y)
	for i in 9:
		var sec=now*(.071+fmod(i*.61,.068))
		var f=fposmod(sec+i*.314,1.)
		var p=origin+Vector2(fposmod(i*.37+wind*f*.57+.048*sin(21.*f+i),1.),f)*span
		var a=sin(11.*f+i)
		var b=Vector2.from_angle(a-.73)
		var n=b.orthogonal()
		var length=6.+(i%3)*4.
		# A turning leaf is edge-on twice per rotation. At zero projected
		# width all four vertices are collinear, so draw its edge instead.
		var ink=fade(Color("f7cd79"),.87*sin(PI*f))
		if absf(a)<.085:
			g.draw_line(p-b*length,p+b*length,ink,.72,true)
		else:
			poly([p-b*length,p+n*3.2*a,p+b*length,p-n*4.5*a],ink)

# Eye and mouth cels are exposed independently. Reflection is an optical
# counterpart, never a second animation running on its own counter.
const MASKS={
	"老许":[[Rect2(391,108,96,64),Rect2(496,151,55,63),Rect2(322,754,100,53)],[Rect2(413,219,83,59),Rect2(355,720,52,29)]],
	"b":[[Rect2(885,302,81,64),Rect2(963,345,47,55),Rect2(834,752,96,54)],[Rect2(906,397,61,45),Rect2(855,732,44,28)]],
	"j":[[Rect2(1306,391,96,89),Rect2(1298,753,98,59)],[Rect2(1361,468,55,43),Rect2(1331,726,51,28)]]}

func below_glass(pic,n,t):
	var album=g.shell.panel!=""
	var focus=settle(now,6.2)
	var drift=.0
	if n>=3:
		if n==3:drift=-.046*settle(t,1.81)
		if n==4:drift=-.046*(1.-settle(t,2.48))
		if n==5:drift=.023*settle(t,2.27)
		if n==6:drift=.023+.031*settle(t,2.82)
	draw_cel(pic,.539+drift,.453-.032*focus,1.136-.115*focus+absf(drift)*2.13,.398)
	if not g.cfg.motion:return
	var alt=g.tex("yellowlinespeech")
	if not alt:return
	var ratio=loc.size/alt.get_size()
	var index=0
	for actor in MASKS:
		var close=g.stage.acting.blink_at(actor)
		if album:
			var at_=1.84+1.33*index
			close=now>at_ and now<at_+.157
		for i in 2:
			if i==0 and not close:continue
			if i==1 and (album or not (g.stage.acting.utter(actor) or (actor=="老许" and g.stage.acting.utter("许其安")))):continue
			for area in MASKS[actor][i]:
				g.stage.acting.composite(alt,area,Rect2(loc.position+area.position*ratio,area.size*ratio),Color.WHITE,false)
		index+=1
	# Thin smoke stays on this side of the enclosure. The visible line never
	# migrates over the characters as the camera moves.
	if n>=2 and n<5:
		var a=settle(t,1.71) if n==2 else 1.
		if n==4:a*=1.-settle(t,1.68)
		for j in 4:
			var stem=PackedVector2Array()
			for k in 42:
				var u=k/41.
				var f=u*7.2+now*1.86+j*.14
				stem.append(at(.466+.051*j+u*(.024*sin(f)+.063),.876-u*(.144+.011*j)*a))
			if a>.03:path_haze(stem,fade(OPAL_CEL,.115*a),2.6)
	var gleam=at(.36,.317)
	disc(gleam.x,gleam.y,29.,fade(SUN,.071+.045*cos(now*1.93)))
	shine(.637,.633,PAPER,.094)

const OPAL_CEL=Color("fff1da")
func path_haze(line,c,stroke):
	g.draw_polyline(line,c,stroke,true)

func desk_pair(n,t):
	# Same axis on the reaction cuts. Cut away to the face before the
	# right hand switches from pointing to writing, with no hand morph.
	var page="deskread25" if n<=7 else "deskpair25"
	var focus=Vector2(.5,.5)
	var zoom=1.
	var u=settle(t,2.2)
	match n:
		4,5:pass
		6:
			zoom=1.64+.031*u
			focus=Vector2(.038,.203)
		7:
			zoom=1.554+.036*u
			focus=Vector2(.924,.18)
		8:
			zoom=1.94+.064*u
			focus=Vector2(.392,1.)
		10:
			zoom=1.375+.022*u
			focus=Vector2(.971,.122)
		_:pass
	photo(page,Rect2(0,0,W,H),Color.WHITE,zoom,focus)
	g.stage.acting.in_shot(page,zoom,focus,t,g.shell.panel!="")
	var sz=g.tex(page).get_size()
	sz*=maxf(W/sz.x,H/sz.y)*zoom
	loc=Rect2((Vector2(W,H)-sz)*focus,sz)
	if n in [4,5] and g.cfg.motion:
		var bar=at(.581,.872)
		var k=settle(t,.54) if n==4 else 1.
		ln(bar.x,bar.y,bar.x+.059*sz.x*k,bar.y,fade(Color("ff7955"),.78),2.5)
	if g.cfg.motion:
		g.stage.layer.wavelets(loc,now,Vector2(.436,.386),Vector2(.13,.055),Color("ffd19c"),17)

func library_pass(n,t):
	var u=settle(t,2.4)
	if n in [2,3,6]:
		var yard=g.stage.inquiry().picture("hollycourt25",1.62 if n!=6 else 1.19,Vector2(.96 if n!=6 else .81,.4))
		g.stage.inquiry().court_light(yard,true)
		if n!=6:
			gradient(0,0,W,H,fade(DEEP,.04),fade(DEEP,.33))
			g.stage.portrait("b",g.s.mood,496,true,1.044,916)
		return
	var bias=Vector2(.5,.5)
	var z=1.
	match n:
		1:
			z=1.569+.048*u
			bias=Vector2(.249,.19)
		4:
			z=2.05+.063*u
			bias=Vector2(.484,1.)
		5:
			z=1.36+.026*u
			bias=Vector2(.975,.0)
	photo("librarypass25",Rect2(0,0,W,H),Color.WHITE,z,bias)
	g.stage.acting.in_shot("librarypass25",z,bias,t,g.shell.panel!="")

func scene(id,n,elapsed,age):
	cel_key=""
	now=age if g.cfg.motion else 4.
	var t=elapsed if g.cfg.motion else 3.
	var k=settle(t,3.8)
	var m=settle(now,15.)
	var pic=during_lines(id,n,t)
	if not g.has_tex(pic):pic=id
	match id:
		"soupsettle25":
			g.stage.mend().supper(self,t)
			return
		"rainbrothers25":
			g.stage.mend().memory(self,n,t)
			return
		"sunfour25":
			g.stage.day().palm(t)
			return
		"underpier25":
			underpier(n,t)
			return
		"testimony25":
			declaration(n,t)
			return
		"messpair25":
			ferry_meal(n,t)
			return
		"triage25","carelook25":
			if id=="triage25" and n==3:
				draw_cel(id,.295,.35,1.52+.025*k,.407)
			else:
				draw_cel(id,.50,.50,1.+.022*k,.50)
			return
		"librarypass25":
			library_pass(n,t)
			return
		"deskpair25":
			desk_pair(n,t)
			return
		"cabinpair25":cabin(n,t)
		"liftlevel25":lift(n,t)
		"bedtray25","bedgrip25":patient(id,n,t)
		"thirdstep25":
			# The cut is indexed by the testimony. Hand and package are in
			# one cel. Never composite the earlier open packet over a fold.
			if n<4:
				var push=settle(now,8.7)
				draw_cel(pic,.597,.413,1.+.078*push,.441)
				shine(.089,.211,Color("ffce99"),.093)
			elif n<7:
				draw_cel("thirdwrap25",.478,.494,1.087+.039*settle(now,18.),.412)
			elif n<9:
				draw_cel("thirdeyes25",.501,.462,1.018+.034*settle(now,29.),.418)
			else:
				draw_cel("thirdlanding25",.608,.362,1.093-.072*settle(t,3.4),.406)
				shine(.581,.097,Color("ffce99"),.11)
		"coauthor20":
			if not signatures:signatures=preload("res://world/two_signatures.gd").new(g)
			signatures.shot(self,n,t,g.shell.panel!="")
		"waterleaf20":
			if not kitchen_log:kitchen_log=preload("res://world/kitchen_log.gd").new(g)
			kitchen_log.draw_log(n,t,now,g.shell.panel!="")
			cel_key=pic
		"wellman20":
			# Begin on the knee brace. Let the matte pull back to include
			# the whole print. The man never moves in the photograph.
			var k0=settle(now,4.25)
			var k1=settle(now-7.88,4.68)
			var z=lerpf(1.98,1.,k0)
			var margin=lerpf(.0,118.,k0)-k1*43.
			var h=(H-margin*2.)*z
			var w=h*1672./941.
			var p=Vector2(W*.5-w*lerpf(.465,.5,k0),lerpf(H*.45-h*.619,margin-52.,k0))
			rect(0,0,W,H,Color("121834"))
			gradient(0,0,W,H,Color("472746"),Color("0c1533"))
			rect(p.x-19.,p.y-17.,w+38.,h+43.,PAPER)
			rect(p.x-2.,p.y-2.,w+4.,h+4.,Color("aa7743"))
			draw_tex(pic,p.x,p.y,w,h)
			cel_key=pic
			loc=Rect2(p,Vector2(w,h))
		"threadlight20":
			var t0=settle(now,4.75)
			draw_cel(pic,lerpf(.539,.455,t0),lerpf(.495,.404,t0),lerpf(1.96,1.025,t0),.462)
			shine(.519,.484,SUN,.092)
			if g.cfg.motion:
				var review=g.shell.panel!=""
				var blink=g.stage.acting.blink_at("周荻") if not review else now>3.76 and now<3.90
				if blink and g.has_tex("threadvoice20"):
					pose_layer("threadvoice20",Rect2(326,221,178,100))
					pose_layer("threadvoice20",Rect2(566,111,132,108))
				if n==4 and not review and g.stage.acting.utter("周荻") and g.has_tex("threadvoice20"):
					pose_layer("threadvoice20",Rect2(472,362,106,62))
				# Echo the reflected water on the polished edge of the box.
				for j in 5:
					var u=at(.826+j*.012,.737+j*.008)
					var a=.08+.07*sin(3.2*now-j*.8)
					ln(u.x,u.y,u.x+16,u.y+4,fade(LIT,a),2.7)
		"passageguard30","lampside30":bedside_clock(id,n,t)
		"caseheart","hookcouple":
			var pace=settle(now,5.4)
			if id=="caseheart":
				draw_cel(id,lerpf(.734,.53,pace),lerpf(.738,.462,pace),lerpf(1.57,1.039,pace),.46)
				shine(.623,.75,SUN,.11)
			else:
				draw_cel(id,lerpf(.417,.554,pace),lerpf(.487,.342,pace),lerpf(1.015,1.175,pace),.434)
				shine(.469,.446,OPAL_CEL,.08)
				g.stage.dust(Rect2(63.,94.,438.,563.),SUN,15)
			var z=loc.size.x/W
			var bias=loc.position/(Vector2(W,H)-loc.size)
			g.stage.acting.in_shot(pic,z,bias,now,g.shell.panel!="")
		"draftiron":
			var close=settle(t,3.54)
			draw_cel(pic,.579+.016*close,.632+.049*close,1.259+.292*close,.363)
			var blink=g.stage.acting.blink_at("b") if g.shell.panel=="" else (t>1.16 and t<1.32)
			if blink and g.cfg.motion:
				var cel=g.tex("ironeye")
				if cel:
					var ratio=loc.size/cel.get_size()
					for area in [Rect2(785,295,113,61),Rect2(948,229,123,88)]:
						g.stage.acting.composite(cel,area,Rect2(loc.position+area.position*ratio,area.size*ratio),Color.WHITE,false)
			shine(.594,.75,PAPER,.084)
			# The paper order is the position around the base, not the order
			# in which the user took readings. It is fixed across saves.
			for i in 4:
				var p=at([.494,.549,.604,.663][i],.853)
				g.draw_set_transform(p,-.03,Vector2(loc.size.x/1672.,loc.size.y/1672.*1.38))
				center(["1.8","2.3","1.9","1.7"][i],-26.,1.,52.,19,Color("573d50"),"mono")
				g.draw_set_transform(Vector2.ZERO)
		"yellowline":below_glass(pic,n,t)
		"niboffer":
			var reach=settle(t,2.95)
			draw_cel(pic,.556-.055*reach,.537-.092*reach,1.242-.21*reach)
			if g.cfg.motion:
				var blink=g.tex("reedeyes")
				if blink:
					for actor in ["b","j"]:
						var closed=g.stage.acting.blink_at(actor)
						if g.shell.panel!="":closed=(age>1.66 and age<1.81) if actor=="b" else (age>2.26 and age<2.39)
						if closed:
							var regions=[Rect2(538,205,126,90),Rect2(654,263,75,67)] if actor=="b" else [Rect2(1164,215,73,63),Rect2(1225,130,120,92)]
							for area in regions:
								var ratio=loc.size/blink.get_size()
								g.stage.acting.composite(blink,area,Rect2(loc.position+area.position*ratio,area.size*ratio),Color.WHITE,false)
			shine(.663,.568,Color("a2dafa"),.11)
		"spareseat":
			draw_cel(pic,.342+k*.042,.471,1.08-.055*k)
			g.stage.drizzle(Rect2(691,0,343,320),31,.75)
			shine(.218,.268,Color("8fdfa5"),.09)
		"freenote":
			draw_cel(pic,.555+.022*k,.433,1.155-.121*k)
			g.stage.drizzle(Rect2(689,64,212,318),31,.77)
			shine(.731,.288,PAPER,.084)
		"mealwalk":
			draw_cel(pic,.505+.024*k,.487-.097*k,1.173-.15*k)
			g.stage.drizzle(Rect2(0,0,501,811),75,.84,1.07)
			g.stage.drizzle(Rect2(733,0,212,316),42,.61,.95)
			shine(.536,.506,SUN,.123)
			ripple(.706,.897,fposmod(now,1.85),-.02)
			ripple(.591,.925,fposmod(now+.826,2.04),.01)
		"mealhold":
			draw_cel(pic,.483+.072*k,.452,1.233-.137*k)
			g.stage.steam(at(.099,.497))
			g.stage.drizzle(Rect2(91,0,410,284),30,.71)
			shine(.491,.532,SUN,.16)
		"cg_blackharbor":
			var u=.032*m
			draw_cel(pic,.5,.42,1.022+u)
			g.stage.drizzle(Rect2(0,0,W,H),179,.82,1.44)
			if pic==id:
				for p in [[.519,.631],[.827,.631],[.542,.809],[.805,.809]]:
					shine(p[0],p[1],RED,.28)
				for i in 5:
					ripple(.471+.099*i,.91+.042*cos(i),fposmod(now+i*.44,1.36),-.015)
			if n==2:
				var a=settle(t,.67)
				gradient(0,552,W,193,fade(DEEP,.0),fade(DEEP,.29*a))
		"cg_firstrecord":
			if n==1:
				draw_cel("starboy25",.482,.442,1.008+.028*k)
				if g.cfg.motion and g.shell.panel=="":
					var actor=g.stage.acting
					if actor.last_stamp!=g.time:
						actor.last_stamp=g.time
						actor.evidence.clear()
					if actor.utter("阿湛"):
						pose_layer("starboy25speech",Rect2(755,541,94,56))
						actor.evidence["speech_starboy25_阿湛"]=true
					if actor.blink_at("阿湛"):
						pose_layer("starboy25speech",Rect2(546,363,159,138))
						pose_layer("starboy25speech",Rect2(798,302,117,134))
						actor.evidence["blink_starboy25_阿湛"]=true
			elif n==3:
				draw_cel(pic,.472+.03*k,.431,2.16-.26*k)
				shine(.476,.408,SUN,.09)
			else:draw_cel(pic,.524,.412,1.026+.131*m)
			g.stage.dust(Rect2(0,30,839,400),SUN,21)
		"cg_lastmeal","cg_home":
			if not homes:homes=preload("res://world/homes25.gd").new(g)
			homes.scene(id,n,t)
			cel_key=id+"_"+str(n)
		"cg_threshold":
			if pic=="leadingpalm":
				draw_cel(pic,.356,.47,1.19+settle(t,2.4)*.12)
				if n==2:ripple(.523,.742,t-.2,-.057)
				shine(.912,.079,RED)
			elif n==1:
				draw_cel(pic,.691,.493,1.33+.072*k)
			elif n==0:
				draw_cel(pic,.294,.326,1.33-.23*settle(t,2.6))
			else:
				draw_cel(pic,.652,.57,1.06+.014*m,.51)
				if n==4:ripple(.808,.832,t-1.59,-.04)
			if pic!="leadingpalm":shine(.535,.085,RED,.11)
		"cg_ashes":
			if n==3:draw_cel(pic,.67,.645,2.44-.23*k,.5)
			elif n==6:draw_cel(pic,.659,.546,1.41+.029*k,.49)
			else:draw_cel(pic,.517,.404,1.102-.09*m)
			gust(.01,.0,.52,.94)
		"frozenpocket":
			draw_cel(pic,.572,.482,1.11+.19*k)
			shine(.729,.41,LIT,.078)
			g.stage.dust(Rect2(0,0,358,583),MINT,23)
		"twinprint":
			if n==1:draw_cel(id,.268,.395,1.72+.051*k,.487)
			elif n==2:draw_cel(id,.699,.339,1.51-.044*k,.491)
			else:
				draw_cel(id,.50,.451,1.011+.048*k,.48)
				var p=at(.223,.596)
				ln(p.x+2,p.y,p.x+26*settle(t,1.6),p.y+.62,Color("205069"),1.5)
			g.stage.dust(Rect2(65,132,633,226),PAPER,12)
		"loaderhand":
			draw_cel(pic,.419,.398,1.048-.043*k,.427)
			if pic=="loaderhand":shine(.321,.119,SUN,.18)
			g.stage.dust(Rect2(1071,119,474,391),PAPER,10)
		"outerflap":
			draw_cel(pic,.461,.493,1.067+.21*k)
			g.stage.dust(Rect2(0,0,641,360),SUN,15)
		"sockcorners":
			if n==0:draw_cel(pic,.424,.475,1.012+.033*k)
			else:draw_cel(pic,.652,.43,1.41+.057*k)
			shine(.544,.456,LIT,.065)
		"seamtogether":
			# Hold the screen direction established from inside the booth.
			# The active grip, the device and the door are on the same diagonal.
			match n:
				6:draw_cel(pic,.293,.298,1.573+.054*k)
				7:draw_cel(pic,.603,.396,1.835+.044*k)
				8:draw_cel(pic,.386,.342,1.211-.068*k)
				_:draw_cel(pic,.463,.516,1.035-.034*k,.511)
			if n in [0,5]:
				var q=at(.417,.921)
				for delta in [.0,.37]:
					var a=smoothstep(.29,1.94,t-delta) if g.cfg.motion else 1.
					g.draw_set_transform(q,0.,Vector2(1.,.115))
					g.draw_arc(Vector2.ZERO,39.+a*110.,-.13,3.35,60,fade(MINT,sin(a*PI)*.87),3.,true)
					g.draw_set_transform(Vector2.ZERO)
			shine(.186,.406,SUN,.056)
		"waxledge":
			draw_cel(pic,.52,.513,1.012+.084*k)
			gust(.042,.0,.845,.75,.53)
		"cornerheavy":
			draw_cel(pic,.542,.438,1.086-.079*k,.47)
			g.stage.dust(Rect2(300,0,934,381),SUN,15)
		"halfentry":
			draw_cel(pic,.49,.484,1.161-.126*k)
			registration(n)
			g.stage.dust(Rect2(300,0,934,381),SUN,15)
		_:draw_cel(pic)


func registration(n):
	# Only the covered edge of the old name is in the camera's field. Showing
	# a complete surname or a birthday would invent a new biographical detail.
	var scale=loc.size.y/941.
	g.draw_set_transform(at(.498,.652),.0,Vector2.ONE*scale)
	var ink=Color("3e5450")
	txt("补 发 登 记     /     存 根",-328,6,23,ink,"serif")
	ln(-332,23,308,23,fade(ink,.43),1.6)
	txt("姓   名",-329,77,23,ink,"serif")
	var marks=[[-178,39,-178,80],[-196,55,-156,55],[-188,57,-197,77],[-188,67,-163,74],[-126,46,-102,44],[-108,58,-108,75]]
	for mark in marks:ln(mark[0],mark[1],mark[2],mark[3],fade(ink,.82),3.)
	# A return fold leaves only the outer strokes visible.
	poly([Vector2(-214,30),Vector2(-82,30),Vector2(-81,69),Vector2(-216,48)],Color("d1c1ae"))
	poly([Vector2(-213,30),Vector2(-89,30),Vector2(-81,63),Vector2(-215,44)],Color("eee1c7"))
	if n>=7:
		g.draw_set_transform(at(.612,.68),-.074,Vector2.ONE*scale)
		frame(-91,-34,185,68,Color("984c45"),2.6)
		center("已 注 销",-80,12,160,30,Color("984c45"),"serif")
	g.draw_set_transform(Vector2.ZERO)

func pose_layer(plate,patch,amount=1.):
	var cel=g.tex(plate)
	if not cel:return
	var factor=loc.size/cel.get_size()
	var where=Rect2(loc.position+patch.position*factor,patch.size*factor)
	g.stage.acting.composite(cel,patch,where,fade(Color.WHITE,amount),false)

# Upper and lower decks do not share a sight line. The gallery unlocks
# only after the camera has cut to the observer on the lower level.
func underpier(n,t):
	var progress=settle(t,2.68)
	if n==3:
		draw_cel("cavernpier25",.55+.061*progress,.568,1.402+.076*progress,.405)
		# Pillars break some of the light strips into two visible pieces.
		# Darken just the insets and preserve the edges of those pillars.
		var strips=[[531,589],[622,646],[661,673],[696,757],[798,806],[821,855],[880,940],[986,1044],[1068,1128],[1154,1198],[1220,1229],[1241,1261]]
		for k in strips.size():
			var p=at(strips[k][0]/1672.,504./941.)
			var end=at(strips[k][1]/1672.,504./941.)
			var dark=settle(t-.161*k,.245)
			var height=loc.size.y*8./941.
			g.draw_line(p,end,fade(Color("455678"),dark*.97),height,true)
			g.draw_line(p,end,fade(Color("142d4f"),dark*.73),.56*height,true)
		return
	if n==4:
		draw_cel("cavernpier25",.794,.559+.107*progress,2.051+.113*progress,.411)
		gradient(0,0,W,H,fade(DEEP,.12),fade(DEEP,.38+.52*progress))
		return
	if n>=7:
		draw_cel("underbrim25",.536,.451,1.083-.08*progress,.403)
		if g.cfg.motion and t>3.22:rect(0,0,W,H,fade(DEEP,.62*settle(t-3.22,1.38)))
		return
	if n==5:
		draw_cel("underpier25",.747,.331,1.621-.121*progress,.395)
	else:
		draw_cel("underpier25",.5,.5,1.,.5)
		# The empty rock plate removes the baked-in shuttle. The distant
		# lights have their own trajectory, independent of dialogue speed.
		pose_layer("undershadow25",Rect2(208.,262.,258.,72.))
		var u=settle(t,3.32)
		var front=at(.15-.244*u,.305-.038*u)
		var dir=Vector2(1.,.151)
		var radius=1.-.34*u
		var tail=front+dir*56.*radius
		g.draw_line(front,tail,Color("08152d"),9.*radius,true)
		g.draw_line(front-Vector2(0.,3.),front+Vector2(14.,-7.)*radius,PAPER,1.5,true)
		for i in 4:
			var p=front+dir*((19.+i*9.8)*radius)
			disc(p.x,p.y,1.64*radius,Color("ffe3ab"))
		for j in 24:
			g.draw_line(tail+dir*(j*4.),tail+dir*(j*4.+4.),fade(SUN,(1.-j/24.)*.41),1.,true)
	var blink=(n==5 and t>1.13 and t<1.29) or (n==6 and t>2.96)
	if blink and g.cfg.motion:
		pose_layer("undershadow25",Rect2(1122,304,87,52))
		pose_layer("undershadow25",Rect2(1243,274,107,51))

func declaration(n,t):
	var review=g.shell.panel=="picture"
	var actor=g.stage.acting
	# Negative indices are reactions at the witness table before the
	# private exchange. Do not show the open pad before the clerk has left.
	var move=settle(t,3.25)
	match n:
		-3:draw_cel("testimony25",.405,.289,1.917,.401)
		-2,3:draw_cel("testimony25",.778,.292,1.912+.024*move,.418)
		-1,4:draw_cel("testimony25",.308,.298,1.817+.013*move,.432)
		1:draw_cel("testimony25",.315,.266,2.268+.082*move,.45)
		2:draw_cel("testimony25",.351,.733,1.957+.087*move,.492)
		_:draw_cel("testimony25",.5,.50,1.0,.50)
	if n!=2:
		for k in 2:
			var who="j" if k==1 else "b"
			var lid=[Rect2(430,213,179,46),Rect2(1231,226,115,45)][k]
			var lips=[Rect2(491,311,73,32),Rect2(1281,304,53,30)][k]
			var blink=actor.blink_at(who) if not review else fposmod(now+k*1.66,4.65)<.126
			if n==1 and k==0:blink=t>1.08 and t<1.65
			if g.cfg.motion and blink:pose_layer("testimonyrest25",lid)
			var speaking=g.cfg.motion and not review and actor.utter(who)
			if (k==0 and not speaking) or (k==1 and speaking):
				pose_layer("testimonyrest25",lips)
	if n in [1,2,3,4]:
		var ink=Color("302345")
		var bleed=settle(t-.18,1.5) if n==2 else (1. if n>2 else 0.)
		var scale_=loc.size.x/1672.
		var tip=at(423./1672.,713./941.)
		for i in 6:
			disc(tip.x,tip.y,(1.+bleed*(6.-i*.8))*scale_,fade(ink,.125))

func ferry_meal(n,t):
	# The insert ends before the wide shot. Hand and foil have separate
	# contact shadows. At release the foil travels under its own momentum.
	if n==7 and g.cfg.motion and t<2.48 and g.has_tex("offercel25"):
		if g.has_tex("messtable25"):
			draw_cel("messtable25",.50,.50,1.0,.5)
		else:
			image_part("messpair25",Rect2(872,672,476,267.75),Rect2(0,0,W,H))
		var packet=Rect2(44,345,538,219)
		var arm=Rect2(767,183,1115,414)
		var push=settle(t-.62,.91)
		var coast=clampf((t-1.39)/.24,0.,1.)
		var lift=settle(t-1.39,.32)
		var away=settle(t-1.54,.74)
		var x=908.-410.*push
		var foil_x=x
		if t>=1.39:
			# Match the speed at the end of the push, then decelerate to rest.
			var u=.77/.91
			var v=410.*6.*u*(1.-u)/.91
			foil_x=908.-410.*smoothstep(.0,1.,u)-v*.24*(coast-.5*coast*coast)
		var box=Rect2(Vector2(foil_x,321.),packet.size*.87)
		var grip=Rect2(Vector2(x+361.+232.*(1.-settle(t-.075,.545))+845.*away,135.-65.*lift-61.*away-51.*(1.-settle(t-.14,.455))),arm.size*.975)
		image_part("offercel25",packet,Rect2(box.position+Vector2(2,11),box.size),Color(.03,.055,.14,.60))
		image_part("offercel25",packet,box)
		image_part("offercel25",arm,Rect2(grip.position+Vector2(4,22+46*lift),grip.size),Color(.04,.035,.13,.36-.23*lift))
		image_part("offercel25",arm,grip)
		return
	if n==9:
		draw_cel("messpair25",.53,.413,1.105+.018*settle(t,4.),.437)
	else:
		draw_cel("messpair25",.5,.50,1.,.50)
	if not g.cfg.motion:return
	var act=g.stage.acting
	for who in ["b","j"]:
		if act.blink_at(who):
			var eyes=[Rect2(531,205,74,37),Rect2(610,209,43,36)] if who=="b" else [Rect2(1088,202,57,48),Rect2(1163,216,69,45)]
			for patch in eyes:pose_layer("messbreath25",patch)
		if g.shell.panel=="" and act.utter(who):
			pose_layer("messbreath25",Rect2(580,278,47,36) if who=="b" else Rect2(1121,281,51,36))

# Draw the two keys on the foreshortened contact surface, in cel coordinates.
# A pending invitation stays open. A grant closes the second contact.
func wrist_pass25(n,t,at_supper=false):
	var pos=at(814.5/1672.,705.8/941.) if at_supper else at(1038.4/1672.,755.1/941.)
	if not Rect2(-70,-70,W+140,H+140).has_point(pos):return
	var unit=loc.size.x/1672.
	var linked=n==6
	var idle=n in [0,7,-1]
	var tone=MINT if linked or idle else SUN
	var u=settle(t,.66) if n in [1,6] else 1.
	var aspect=.509 if at_supper else .539
	var angle=.058 if at_supper else -.145
	g.draw_set_transform(pos,angle,Vector2(unit,unit*aspect))
	disc(0,0,25.8,Color("0f1625"))
	circle(0,0,24.4,Color("41455b"),1.25)
	disc(0,0,20.5,Color("152d3b"))
	g.draw_arc(Vector2.ZERO,18.,2.51,5.32,32,fade(MINT,.91),2.2,true)
	g.draw_arc(Vector2.ZERO,18.,-.61,.32+1.8*u,32,fade(tone,.84),2.2,true)
	if idle:
		dia(0,0,8,MINT,false)
		disc(0,0,2.5,PAPER)
	else:
		var gap=8.-3.5*u*int(linked)
		dia(-gap,0,5.6,MINT,true)
		dia(gap,0,5.6,tone,linked)
		if not linked:disc(0,0,1.4,SUN)
	g.draw_set_transform(Vector2.ZERO)

func homepass(n,t):
	# Left seat by the gangway window. Keep both shoulders on the same
	# axis. The close insert is centered on the wrist and its projection.
	var f=settle(t,3.38)
	match n:
		1,6,-1:draw_cel("homepass25",.562,.844,1.88+.027*f,.52)
		2:draw_cel("homepass25",.721,.326,1.969+.026*f,.409)
		3:draw_cel("homepass25",.339,.319,1.845+.024*f,.424)
		4:draw_cel("homepass25",.535,.386,1.228+.011*f,.442)
		5:draw_cel("homepass25",.367,.32,2.107+.018*f,.419)
		_:draw_cel("homepass25",.503,.5,1.+.018*f,.5)
	wrist_pass25(n,t)
	if n in [1,6,-1] or not g.cfg.motion or g.shell.panel!="":return
	var act=g.stage.acting
	for who in ["b","j"]:
		if act.blink_at(who):
			var eyes=[Rect2(554,285,67,32),Rect2(646,266,51,35)] if who=="b" else [Rect2(1083,292,65,30),Rect2(1178,254,74,47)]
			for patch in eyes:pose_layer("homepass25speech",patch)
		if act.utter(who):
			pose_layer("homepass25speech",Rect2(611,342,65,33) if who=="b" else Rect2(1158,354,74,36))

func cabin(n,t):
	# Two echo replies also happen inside the west gate pod. Use coverage
	# from the same side of the aisle. We see the grip only after the cut.
	var push=settle(t,4.08)
	if n==0 or n==4:
		draw_cel("westdock25",.558,.477,1.024+.041*push if n==0 else 1.18+.028*push,.45)
		if n==0 and g.cfg.motion:
			for i in 3:
				var p=at(.589-.0565*i,.927)
				disc(p.x,p.y,4.3,fade(MINT,.9*settle(t-.25*i,.19)))
		return
	if n<0:
		if n==-4:draw_cel("cabinpair25",.5,.49,1.0+.034*push,.45)
		elif n==-3:draw_cel("cabinpair25",.296,.328,1.713+.034*push,.393)
		else:draw_cel("cabinpair25",.5,.413,1.108,.45)
	elif n==1:draw_cel("cabinpair25",.715,.35,1.677+.032*push,.415)
	elif n==2:draw_cel("cabinpair25",.306,.345,1.605+.032*push,.411)
	else:draw_cel("cabinglance25",.496,.5,1.,.5)
	if not g.cfg.motion:return
	var act=g.stage.acting
	for who in ["b","j"]:
		if n==3 and who=="b":continue
		if act.blink_at(who):
			var eyes=[Rect2(384,292,65,30),Rect2(477,291,55,33)] if who=="b" else [Rect2(1179,265,61,39),Rect2(1268,272,68,37)]
			for patch in eyes:pose_layer("cabinpair25speech",patch)
		if g.shell.panel=="" and act.utter(who):
			pose_layer("cabinpair25speech",Rect2(428,369,62,33) if who=="b" else Rect2(1222,345,64,35))

func lift(n,t,decision=false):
	# Change eyelines on cuts, never shear the neck. The two speakers
	# share one focal plane and are framed together until the split filing.
	var actor=g.stage.acting
	var replay=g.shell.panel=="picture"
	var quiet=decision or replay
	var f=settle(t,3.8)
	if decision:draw_cel("liftlevel25",.353,.346,1.453,.375)
	elif n==1 or n==5:draw_cel("liftlevel25",.288,.333,1.558+.036*f,.419)
	elif n==2 or n==4:draw_cel("liftlevel25",.745,.301,1.549+.032*f,.389)
	else:draw_cel("liftlevel25",.495,.474,1.+.026*settle(now,9.1),.45)
	var looking=n==0 and not decision
	if looking:
		# Only the downward glance and mantle of the left actor.
		pose_layer("liftpair25",Rect2(207,32,411,406))
	for who in ["b","j"]:
		if looking and who=="b":continue
		if g.cfg.motion and actor.blink_at(who):
			var eyes=[Rect2(414,209,69,36),Rect2(497,217,38,38)] if who=="b" else [Rect2(1247,202,65,41),Rect2(1325,198,67,48)]
			for patch in eyes:pose_layer("liftlevel25speech",patch)
		if g.cfg.motion and not quiet and actor.utter(who):
			pose_layer("liftlevel25speech",Rect2(459,276,49,32) if who=="b" else Rect2(1292,272,58,34))
	var floor_n=9 if decision else mini(9,3+n)
	var v=9. if decision else maxf(3.,float(floor_n)-1.+settle(t,.88))
	if n==6:v=9.
	var base=at(.497,.0)
	var k=loc.size.x/1672.
	if base.x>0. and base.x<W:
		g.draw_set_transform(base,.0,Vector2(k,k))
		center("%02d"%floor_n,-34,206,68,31,LIT,"mono")
		for j in 7:
			var y=535-j*41
			ln(-13,y,13,y,fade(MINT,.19+.76*clampf(v-(j+2),0.,1.)),3.)
		if floor_n<9:
			ln(-10,154,0,144,MINT,2.)
			ln(0,144,10,154,MINT,2.)
		g.draw_set_transform(Vector2.ZERO)

func patient(id,n,t):
	var act=g.stage.acting
	var review=g.shell.panel!=""
	var slow=settle(now,8.5)
	var eyes=g.cfg.motion and (act.blink_at("向国洲") if not review else fposmod(now,5.47)<.151)
	var speaking=g.cfg.motion and not review and act.utter("向国洲")
	if id=="bedgrip25":
		if n==5:draw_cel(id,.49,.729,1.61+.03*settle(t,3.1),.50)
		else:draw_cel(id,.456,.467,1.+.029*slow,.435)
		if eyes:pose_layer("bedgrip25speech",Rect2(626,225,218,42))
		if speaking:pose_layer("bedgrip25speech",Rect2(694,330,112,58))
		return
	if n in [1,3]:
		draw_cel(id,.226,.392,1.847+.035*settle(t,4.3),.444)
	elif n==6:
		draw_cel(id,.743,.404,1.53+.041*settle(t,3.37),.426)
	else:
		draw_cel(id,.51,.464,1.+.041*slow,.447)
	if eyes:
		pose_layer("bedpause25",Rect2(318,336,99,51))
		pose_layer("bedpause25",Rect2(428,310,53,48))
	if g.cfg.motion and (act.blink_at("向荔") if not review else fposmod(now+1.944,4.87)<.144):
		pose_layer("bedpause25",Rect2(1082,317,58,50))
		pose_layer("bedpause25",Rect2(1155,333,102,54))
	# Only the lower face in the earlier take is registered. Never reveal
	# its conflicting prop pose. Her rest frame comes from the blink cel.
	if speaking:pose_layer("bedside25",Rect2(386,424,98,70))
	if review or not g.cfg.motion or not act.utter("向荔"):
		pose_layer("bedpause25",Rect2(1119,425,64,51))

func bedside_clock(id,n,t):
	# Retain the public CG keys for existing albums. Both story playback
	# and the album now use the same blocking and the same drawing.
	var review=g.shell.panel=="picture"
	var acting=g.stage.acting
	var camera=settle(now,7.83)
	if id=="passageguard30":
		var scale=1.035+.057*camera
		if n==2 or n==5:
			draw_cel("doorway25",.315,.419,1.83+.038*settle(t,3.2),.439)
		elif n==1 or n==3:
			draw_cel("doorway25",.771,.31,1.64+.025*camera,.394)
		else:
			draw_cel("doorway25",.50,.43,scale,.455)
		# Small patches register to the native 1672 x 941 art. The eyes
		# and mouth tracks are independent, including during long holds.
		for k in 2:
			var actor=["b","j"][k]
			var eyelid=[Rect2(452,344,200,78),Rect2(1151,214,208,62)][k]
			var mouth=[Rect2(538,453,78,46),Rect2(1215,327,86,45)][k]
			var blink=acting.blink_at(actor) if not review else fposmod(now+.77*k,5.78)<.138
			if g.cfg.motion and (blink or (n in [0,7] and k==0 and t>.90 and t<1.77)):
				pose_layer("doorrest25",eyelid)
			if review or not g.cfg.motion or not acting.utter(actor):
				pose_layer("doorrest25",mouth)
		# Falling ice remains on the exterior side of the doorway.
		if g.cfg.motion:
			for k in 6:
				var u=fposmod(now*.38+.343*k,1.)
				var pt=at(.294+.117*k+.022*sin(k+u),.149*u*u)
				if k in [2,3] or pt.y<0:continue
				ln(pt.x-1.,pt.y-9.*u,pt.x,pt.y,fade(LIT,(1.-u)*.84),2.)
		return
	var close=settle(t,2.63)
	if n in [1,3,5,6]:
		draw_cel("shelter25",.221,.502,1.66+.039*close,.438)
	elif n in [2,4,7]:
		draw_cel("shelter25",.795,.429,1.568+.04*close,.407)
	else:draw_cel("shelter25",.50,.50,1.01+.026*camera,.50)
	if g.cfg.motion:
		for index in 2:
			var actor=["b","j"][index]
			var closed=acting.blink_at(actor) if not review else fposmod(now+(1.62 if index==0 else .0),5.59)<.15
			var lid=[Rect2(291,425,111,64),Rect2(1279,373,124,54)][index]
			var lips=[Rect2(315,508,55,36),Rect2(1303,442,55,42)][index]
			if closed or (index==0 and n==8 and t>.48 and t<2.18):
				pose_layer("sheltercel25",lid)
			if not review and acting.utter(actor):
				pose_layer("sheltercel25",lips)
	# The reading rail illuminates only the file side of the room.
	var quiet=n in [5,8,11]
	var power=1.-.69*settle(t,1.6) if quiet else .91
	var left=at(.344,.4525)
	var last=at(.688,.4525)
	var line_width=loc.size.y/941.
	for i in 6:
		ln(left.x,left.y,last.x,last.y,fade(SUN,.058*power),(4.+i*5.)*line_width)
	if quiet:rect(0,0,W,H,fade(Color("051934"),.21*(1.-power)))

func choose_stay(beat):
	# The two decisions use props that were already visible in the
	# previous shot. Hovering or focusing only previews the choice.
	var files=hit("choose:0",801,475,782,392)
	var water=hit("choose:1",30,475,746,392)
	draw_cel("shelter25",.50,.50,1.,.50)
	var anchors=[Vector2(891,634),Vector2(746,601)]
	var active=[files,water]
	gradient(0,0,W,225,fade(DEEP,.94),fade(DEEP,0.))
	gradient(0,663,W,220,fade(DEEP,0.),fade(DEEP,.98))
	rect(0,883,W,17,DEEP)
	center("纪行舟回来了。你想先让他做什么？",80,150,1440,31,PAPER,"heading")
	for idx in 2:
		var c=SUN if active[idx] else LIT
		var x=1142 if idx==0 else 463
		var end=anchors[idx]
		var side=1 if idx==0 else -1
		var plate=Rect2(810,598,173,81) if idx==0 else Rect2(700,542,91,135)
		if active[idx]:
			corner(plate.position.x,plate.position.y,plate.size.x,plate.size.y,c,13.,2.7)
		ln(x,742,x,711,c,2.)
		ln(x,711,end.x+side*29.,711,c,1.7)
		ln(end.x+side*29.,711,end.x,680,c,1.7)
		dia(end.x,680,6,c,active[idx])
		center(str(idx+1)+"    "+beat.options[idx].label,x-313,790,626,29 if g.cfg.size==2 else 26,c,"bold")
	center("选水杯或记录夹    /    也可按 1、2 选择",65,856,1470,19,PALE)
	if water or files:
		var u=1. if not g.cfg.motion else .94+.06*sin(g.time*2.)
		var a=746. if water else 905.
		for j in 8:
			ln(a-65,408,a+65,408,fade(SUN,u*.094),4.+j*3.7)
