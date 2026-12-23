extends "res://world/binder.gd"
# Sightlines and moving parts are in room coordinates, not screen coordinates.
# The same functions serve both the wide walkable room and framed close shots.
var archives
const WATER={
	"pulpbend20":[0.205,0.683,0.042,0.032,7],
	"wellprint20":[0.121,0.287,0.204,0.037,18],
	"riveratlas20":[0.097,0.335,0.194,0.041,17],
	"sourcepair20":[0.316,0.377,0.269,0.036,16],
	"starplate20":[0.582,0.447,0.253,0.033,19],
	"signalbooth20":[0.117,0.489,0.105,0.054,9],
	"rinsearc20":[0.41,0.439,0.176,0.051,19],
	"newsloop20":[.008,.505,.105,.045,11],
	"portfilm20":[.031,.393,.143,.057,12],
	"folio20":[.211,.432,.246,.029,16],
	"phonotheque20":[.782,.443,.197,.041,11],
	"higharray":[.337,.443,.441,.056,27],
	"medoffice":[.204,.479,.571,.045,23],
	"rivercare":[.282,.394,.331,.022,13],
	"wafermail":[.388,.393,.237,.022,11],
	"innlobby":[.243,.415,.341,.035,18],
	"staylobby":[.235,.420,.334,.032,13],
	"winterinn":[.195,.390,.245,.019,12],
	"guestroom":[.154,.385,.257,.021,9],
	"carebridge":[.316,.439,.461,.047,24],
	"irismed":[.764,.517,.091,.022,7],
	"oathsilk":[.558,.551,.135,.023,8],
	"pearlchair":[.428,.508,.217,.019,12],
	"coveward":[.315,.486,.253,.023,11],
	"nightbay":[.266,.526,.132,.018,9],
	"signedpalm":[.285,.487,.32,.043,19],
	"returnward":[.293,.476,.294,.037,14],
	"harbormedic":[.675,.403,.19,.03,12],
	"protective":[.043,.432,.302,.032,13],
	"silverbook":[.327,.401,.409,.031,17],
	"mandatewing":[.474,.414,.109,.037,11],
	"northticket":[.369,.425,.301,.025,14],
	"relaylobby":[.302,.429,.216,.021,12],
	"councilrepair":[.315,.412,.356,.024,13],
	"voicecascade":[.294,.418,.322,.044,17],
	"misprint":[.821,.386,.181,.017,11],
	"rivernotes":[.503,.323,.114,.025,12],
	"slope":[.012,.684,.243,.119,28]}
const VESSELS={
	"crossdesk20":[0.364,0.586,0.89,16.6,0.89],
	"tare20":[0.205,0.38,0.689,11.9,1.04],
	"rolltest20":[0.31,0.517,0.892,18,0.86],
	"folio20":[.298,.249,.523,13.1,1.34],
	"portfilm20":[.181,.359,.111,16.8,1.56],
	"newsloop20":[.354,.005,.171,13.3,1.57],
	"higharray":[.323,.408,.581,13.,.95],
	"misprint":[.278,.991,.806,12.,1.25],
	"nightbay":[.324,.242,.591,19.,1.42],
	"returnward":[.285,.576,.407,18.,1.16],
	"voicecascade":[.361,.271,.474,14.,1.68],
	"carebridge":[.37,.703,.546,16.,1.4],
	"coveward":[.348,.167,.402,18.,1.08],
	"relaylobby":[.19,.133,.377,11.,1.27],
	"rivercare":[.23,.728,.522,13.,1.3],
	"harbormedic":[.354,.651,.787,12.,1.52],
	"silverbook":[.345,.707,.577,18.,1.48],
	"oathsilk":[.394,.661,.791,17.,1.15],
	"dualwills":[.228,.883,.984,19.,1.3],
	"mandateseats":[.297,.695,.53,12.,1.57],
	"protective":[.351,.108,.325,15.,1.12],
	"winterinn":[.288,.407,.222,14.,1.28],
	"guestroom":[.307,.366,.132,18.,1.27],
	"councilrepair":[.302,.344,.547,14.,1.34],
	"innlobby":[.321,.226,.558,21.,1.11],
	"staylobby":[.328,.588,.354,16.,1.31]}
const PETALS={"concord20":[.088,.097,.256],"irismed":[.204,.327,.198],"pearlchair":[.792,.353,.229],"returnward":[.084,.041,.265],"signedpalm":[.209,.112,.395],"coveward":[.151,.21,.23],"northticket":[.463,.203,.322],"shaftglass":[.132,.262,.203]}
const A=Color("ffe3b4")
const B=Color("9edcf5")
const ROSE=Color("ffa696")
const VAPOUR=Color("d2e8f8")
const CHECK=Color("97f2d8")
const FROST=Color("acebff")

func to_scene(r,x,y):return r.position+r.size*Vector2(x,y)
func fit_rect(r,x,y,w,h):return Rect2(to_scene(r,x,y),r.size*Vector2(w,h))

func drifting(r,t,base):
	for i in range(8):
		var u=fposmod(t*(.096+.011*(i%2))+i*.289,1.)
		var phase=(i*4.1+t*2.1)
		var p=to_scene(r,base[0]+.047*sin(i*2.3)+.017*sin(phase*.6)+.067*u,base[1]+base[2]*u)
		var dir=Vector2.from_angle(phase*.73)*r.size.y*(.0024+.0034*(i%3)*.5)
		var turn=dir.orthogonal()*(.08+.47*absf(sin(phase*1.31)))
		var f=.94*sin(PI*u)
		poly([p-dir,p+turn,p+dir,p-.59*turn],fade(ROSE if i%3!=1 else A,f))
		g.draw_line(p-dir*.32,p+dir,fade(PAPER,.68*f),1.15,true)

func ventilate(r,t,x,y,k):
	var origin=to_scene(r,x,y)
	for j in 3:
		var u=fposmod(t*.412+.307*j,1.)
		var a=origin
		for n in 7:
			var v=(n*.025+u)*k
			var q=origin+Vector2(.004*sin(v*9.+1.1*t+j)+.0021*(j-1),-.059*v)*r.size
			if n>0:
				g.draw_line(a,q,fade(VAPOUR,.24*(1.-u)*sin(n*.427)),r.size.y*(.0017+.0012*u),true)
			a=q

func flash_glass(r,t,u,v,w,h,travel):
	var p=to_scene(r,u,v)
	var d=r.size*Vector2(w,h)
	var f=fposmod(t/travel,1.)
	if f>.28:return
	f/= .28
	var top=p+Vector2(d.x*f,.0)
	var low=top+Vector2(-d.y*.159,d.y)
	var width=Vector2(.059*d.x,.0)
	poly([top,top+width,low+width,low],fade(PAPER,.36*sin(PI*f)))
	g.draw_line(top+width*2.,low+width*2.,fade(PAPER,.42*sin(PI*f)),1.2,true)

func aperture(r,t,x,y,rx,ry):
	var p=to_scene(r,x,y)
	var a=sin(t*1.12)*.193
	for j in 9:
		var v=a+TAU*j/9.
		var start=p+Vector2(rx*cos(v),ry*sin(v))*r.size
		var stop=p+Vector2(rx*cos(v+.512),ry*sin(v+.512))*r.size*.46
		g.draw_line(start,stop,fade(A,.214+.14*sin(2.*v)),1.84,true)

func rainline(r,t):
	# Roof above the check-in booth keeps the lamp and work mat dry.
	g.stage.drizzle(fit_rect(r,.002,.01,.369,.835),92,.57,1.16)
	g.stage.drizzle(fit_rect(r,.365,.24,.38,.267),44,.35,1.)
	var a=to_scene(r,.282,.612)
	var b=to_scene(r,.376,.386)
	for k in 5:
		var h=fposmod(t*.36+k*.27,1.)
		var p=a.lerp(b,1.-h)
		g.draw_line(p,p+(a-b)*.063,fade(B,.62*sin(h*PI)),2.25,true)
	for i in range(9):
		var pos=to_scene(r,.031+.02*i,.799+.019*sin(i*12.09))
		var f=fposmod(t*.68+i*.735,1.)
		g.draw_set_transform(pos,.0,Vector2(1.,.27))
		circle(0.,0.,1.+f*.019*r.size.y,fade(B,.74*(1.-f)),1.6)
	restore()

func flecks(r,t):
	var z=to_scene(r,.892,.775)
	var h=r.size.y
	var flash=.5+.5*sin(t*.69)
	g.draw_line(z-Vector2(h*.051,0.),z+Vector2(h*.026,.0),fade(A,.47+.29*flash),h*.0019,true)
	var a=z+Vector2(.002,-.0004)*h
	disc(a.x,a.y,h*.0061,fade(COPPER_DARK,.68))
	circle(a.x,a.y,h*.0056,fade(A,.8),1.35)
	var cx=a.x-h*.0018
	disc(cx,a.y-h*.0021,h*.0019,fade(SNOW,.81+.18*flash))
	for i in 2:
		var u=to_scene(r,.884+i*.009,.76-.006*i)
		disc(u.x,u.y,h*(.0027+.001*i),fade(COPPER_DARK,.58))
		disc(u.x-.5,u.y-.8,h*.00144,fade(SNOW,.66))
	var tip=to_scene(r,.144,.554)
	var d=Vector2(.009*r.size.x,-.013*r.size.y)
	g.draw_line(tip-d,tip+d,fade(A,.66),1.26,true)
	disc(tip.x+d.x,tip.y+d.y,h*.0038,Color("b63828"))
	flash_glass(r,t,.602,.408,.013,.157,8.4)

const COPPER_DARK=Color("963b2a")
func collimator(r,t,x,y,w,units):
	var ready=sin(t*1.77)*.47+.5
	var last=clampi(int(units*ready),1,units)
	for i in range(units):
		var p=to_scene(r,x+w*float(i)/units,y)
		var c=FROST if i<last else Color("798cb4")
		var d=Vector2(.001*r.size.x,.003*r.size.y)
		g.draw_line(p-d,p+d,fade(c,.84),r.size.x*.00145,true)

func send(r,t,x,y,w):
	var sec=fposmod(t,5.5)
	var ext=smoothstep(.48,1.46,sec)*(1.-smoothstep(3.63,4.21,sec))
	var org=to_scene(r,x,y)
	var size=r.size*Vector2(w,.076*ext)
	if size.y<1.:return
	var side=Vector2(size.x,0)
	var left=org+Vector2(.0,size.y)
	var right=left+side
	poly([org,org+side,right,left],Color("f4e6cc"))
	g.draw_line(left,right,BRONZE,1.55,true)
	for j in 4:
		var v=Vector2(0.,r.size.y*(.015+j*.014))
		if v.y>=size.y-.004*r.size.y:continue
		g.draw_line(org+side*.11+v,org+side*(.87-.07*(j%3))+v,fade(TINT,.58),1.3,true)

func main(id,r,t):
	var lens=g.stage.layer
	var has_water=id in WATER
	if has_water:
		var sea=WATER[id]
		lens.wavelets(r,t,Vector2(sea[0],sea[1]),Vector2(sea[2],sea[3]),B if id in ["slope","silverbook","innlobby","staylobby","voicecascade","harbormedic"] else A,sea[4])
	if id in VESSELS:
		var lane=VESSELS[id]
		lens.passing(r,t,lane[0],lane[1],lane[2],A,lane[3],lane[4])
	if id in PETALS:drifting(r,t,PETALS[id])
	if id.ends_with("20"):
		if not archives:archives=preload("res://world/vault_motion.gd").new(g)
		if archives.render(id,r,t):return true
	var visited=g.s.get("temp",{}).get("seen",[]) if not g.s.is_empty() and g.s.get("mode","")=="field" else []
	match id:
		"slope":
			rainline(r,t)
			lens.glow(r,t,.162,.091,A,.023,1.33)
			lens.glow(r,t,.838,.200,A,.063,1.68)
		"fallenseat":flecks(r,t)
		"higharray":
			ventilate(r,t,.637,.527,.87)
			if not "strip" in visited:send(r,1.27,.108,.522,.063)
			for k in range(5):
				var a=to_scene(r,.839+.014*k,.548)
				var b=to_scene(r,.857+.014*k,.472-.013*k)
				g.draw_line(a,b,fade(B,.12+.25*absf(sin(2.83*t-k*.67))),2.,true)
		"voicecascade":
			var m=.0 if "loop" in visited else t
			aperture(r,m,.908,.422,.067,.142)
			collimator(r,m,.446,.594,.077,14)
			if not "school" in visited:flash_glass(r,t,.838,.615,.085,.055,10.4)
		"helixforum":
			g.stage.drizzle(fit_rect(r,.249,.108,.52,.32),103,.55,.73)
			for z in 3:lens.glow(r,t+z*.51,.394+z*.1,.176,CHECK,.013,1.75)
		"oathsilk":
			flash_glass(r,t,.113,.385,.082,.168,11.9)
			aperture(r,t,.676,.478,.035,.071)
		"mandateseats":
			for i in 5:
				var b=to_scene(r,.134+i*.045,.286+.025*i)
				var v=Vector2(-.021,.103)*r.size
				g.draw_line(b,b+v,fade(SNOW,.14+.14*sin(i*.8-1.13*t)),3.1,true)
		"morilight":
			collimator(r,t,.372,.427,.248,22)
			flash_glass(r,t,.341,.593,.305,.063,9.4)
			for k in 2:
				var p=to_scene(r,.405+k*.174,.552)
				var a=p+Vector2(-.021,.131)*r.size
				var b=a+Vector2(.091,.0)*r.size
				poly([p,a,b],fade(FROST,.053+.022*sin(t*.923+k)))
		"notaryice":
			flash_glass(r,t,.079,.436,.063,.202,13.25)
			g.stage.dust(fit_rect(r,.11,.122,.198,.218),B,27)
		"dualwills":
			aperture(r,t,.501,.369,.133,.104)
			flash_glass(r,t,.165,.456,.065,.127,8.4)
		"councilrepair":flash_glass(r,t,.833,.533,.114,.041,6.8)
		"pearlchair":
			lens.glow(r,t,.916,.401,B,.069,.94)
			flash_glass(r,t,.273,.491,.042,.082,9.6)
		"irismed":
			var e=to_scene(r,.507,.344)
			for k in range(4):
				g.draw_set_transform(e,.0,Vector2(1.,.465))
				var theta=.87*k+t*.171
				g.draw_arc(Vector2.ZERO,r.size.x*(.077+.021*k),theta,theta+.51,19,fade(B,.58-k*.051),1.72,true)
				restore()
		"twinclinic25":
			# Unidirectional reading from the green archive. The simulation
			# has a physically separate amber output on the other side.
			var trunk=[Vector2(.258,.507),Vector2(.257,.431),Vector2(.269,.372),Vector2(.265,.331),Vector2(.245,.297),Vector2(.242,.26)]
			var u=fposmod(t*.247,1.)*5.
			var q=trunk[int(u)].lerp(trunk[int(u)+1],fposmod(u,1.))
			lens.glow(r,t,q.x,q.y,CHECK,.016,.95)
			var v=fposmod(.143*t,1.)
			var w=.618+.29*v
			var h=.377-.083*sin(TAU*1.5*v-.12)
			var p=to_scene(r,w,h)
			disc(p.x,p.y,r.size.y*.0042,fade(SUN,sin(v*PI)))
			if "legacy" not in visited:flash_glass(r,t,.748,.568,.063,.031,8.4)
		"deedbay25":
			# The 6-minute waveform occupies only the received part of a 14-minute record.
			var progress=fposmod(t,8.)
			if progress<6. and "speech" not in visited:
				var u=progress/6.
				var x=.65+.03*u
				g.draw_line(to_scene(r,x,.586),to_scene(r,x+.013,.555),fade(SUN,.95),1.8,true)
			if "main" not in visited:flash_glass(r,t,.47,.578,.061,.018,7.4)
		"inkbay25":
			# Shallow raking light sweeps each sheet independently at the angled clamp.
			for i in 3:
				var u=clampf(fposmod(t*.28,4.)-i,0.,1.)
				var x=.241+i*.052+.04*u
				var q=.016-.006*i
				for j in 3:
					var a=x+.0015*j
					g.draw_line(to_scene(r,a,.619),to_scene(r,a+q,.55),fade(CHECK,sin(u*PI)*(.68-.22*j)),1.8,true)
			if "system" not in visited:lens.glow(r,t,.753,.601,CHECK,.009,.92)
		"wardline25":
			# A pulse travels along each occupied channel on the handover panel.
			for j in 3:
				var u=fposmod(t*(.247+j*.013)+j*.233,1.)
				var x=.319+.21*u
				var amp=exp(-pow((fposmod(x+.011*j,.066)-.014)*430.,2.))
				var y=.376+j*.046-.014*amp
				var p=to_scene(r,x,y)
				disc(p.x,p.y,r.size.y*.0029,fade(CHECK,.84*sin(u*PI)))
				lens.glow(r,t+.6*j,.535-.006*j,.376+j*.046,A,.008,1.04)
			if "board" not in visited and "broken" not in visited:
				flash_glass(r,t,.19,.52,.018,.028,7.9)
		"scanloft25":
			# Translate a section cursor across the projection within its frame.
			var f=.5-.5*cos(t*.72)
			var x=.401+.183*f
			var rise=.156*sqrt(1.-pow(1.74*f-.87,2.))
			var a=to_scene(r,x,.318-rise)
			var b=to_scene(r,x,.318+rise)
			g.draw_line(a,b,fade(CHECK,.61),1.36,true)
			g.draw_line(a-Vector2(4.,0.),a+Vector2(4.,0.),fade(CHECK,.79),2.,true)
			flash_glass(r,t,.837,.438,.119,.024,10.7)
		"nightbay":aperture(r,t,.699,.537,.043,.075)
		"carebridge":flash_glass(r,t,.638,.556,.093,.022,8.6)
		"supportcare":
			var u=sin(t*.716)
			var pt=to_scene(r,.32,.512)
			lens.glow(r,t,.323,.519,ROSE,.041,1.12)
			g.draw_line(pt,pt+Vector2(-.036*r.size.x,.022*r.size.y),fade(A,.53+.22*u),1.7,true)
			flash_glass(r,t,.454,.267,.106,.138,7.7)
		"wellcare":
			collimator(r,t,.312,.421,.254,24)
			for j in 2:ventilate(r,t+1.2*j,.117+.102*j,.623,.83)
		"bedwell":
			collimator(r,t,.079,.284,.284,26)
			flash_glass(r,t,.681,.279,.232,.073,12.6)
		"greyarchive":
			for j in 4:
				var u=.5+.5*sin(t*.47+1.07*j)
				var upper=to_scene(r,.557+.031*j,.101)
				var p=upper+Vector2(-.052+.011*u,.471)*r.size
				poly([upper,p,p+Vector2(r.size.x*.037,0.),upper+Vector2(r.size.x*.013,0.)],fade(B,.062+.038*u))
			g.stage.dust(fit_rect(r,.456,.077,.236,.555),B,18)
		"propbench":
			g.stage.drizzle(fit_rect(r,.001,.017,.081,.538),21,.44,.78)
			var h=sin(1.54*t)*.5+.5
			for j in 5:
				var a=to_scene(r,.406+j*.039,.196)
				g.draw_line(a,a+Vector2(8.*h*(-.5+j*.25),.281*r.size.y),fade(COPPER_DARK,.047+.09*h),4.,true)
		"shaftglass":
			g.stage.dust(fit_rect(r,.08,.096,.332,.284),CHECK,19)
			flash_glass(r,t,.713,.416,.22,.116,9.7)
		"returnward":
			flash_glass(r,t,.291,.584,.158,.018,11.5)
			flash_glass(r,t+2.86,.497,.584,.112,.018,11.5)
		"medoffice":flash_glass(r,t,.719,.566,.044,.045,8.2)
		"innlobby":ventilate(r,t,.373,.511,.91)
		"staylobby":ventilate(r,t,.35,.501,.78)
		"relaylobby":flash_glass(r,t,.297,.506,.098,.058,12.4)
		"silverbook","harbormedic","protective":g.stage.dust(fit_rect(r,.16,.327,.511,.295),A,14)
		_:return has_water or id in VESSELS or id in PETALS
	return true

const LANDMARKS={
	"packetline20":[["纤维|断纹|复制",0.19,0.582,1.68],["两分钟|九分|到封|步运",0.52,0.54,1.68],["交隔间|签袋|到站",0.84,0.62,1.61]],
	"pulpbend20":[["水印|弯钩|右角|钝点",0.145,0.557,1.79],["印模|模具|校修|折线",0.565,0.584,1.56],["二十三|纸库存|装订",0.894,0.55,1.65]],
	"wellprint20":[["袋子|鞋|相纸|工务照|照片",0.173,0.561,1.67],["手写|来信|家信|轮班",0.449,0.549,1.65],["流向|水箱|侧口",0.767,0.449,1.66]],
	"riveratlas20":[["河谱|教材|读册",0.134,0.606,1.79],["口述|序言",0.372,0.552,1.74],["附表|条约",0.601,0.559,1.59],["标签|货槽|航段",0.88,0.486,1.47]],
	"crossdesk20":[["许荫|撤正|撤回",0.147,0.546,1.64],["旧槽|停用|照护",0.465,0.45,1.63],["司法|越界|主管",0.794,0.562,1.68]],
	"redress20":[["护送|本人识别",0.28,0.578,1.77],["副联|服从|司机",0.49,0.613,1.68],["健康转运|户籍|三份",0.8,0.455,1.52]],
	"sourcepair20":[["01:20|小数|管理侧",0.216,0.452,1.86],["衡台|外控|自采样",0.415,0.599,1.71],["原卡|工务袋|备用",0.697,0.602,1.78],["延伸|接收|深井",0.88,0.542,1.65]],
	"tare20":[["皮重|托角|物理秤",0.2,0.575,1.54],["车次|包装带",0.566,0.555,1.47],["架脚|支脚|见证照",0.832,0.566,1.74],["钥匙",0.94,0.602,1.68]],
	"starplate20":[["星位|误差原册",0.173,0.602,1.57],["别名|备选|分区",0.499,0.555,1.57],["保管簿|收妥",0.823,0.62,1.62]],
	"starstack20":[["两张|母联|钉孔|原图",0.102,0.545,1.54],["换了|幅宽|展层",0.318,0.594,1.74],["页号|抄送",0.549,0.616,1.58],["合并发件|连续编号",0.719,0.573,1.61],["铅笔套",0.888,0.666,1.62]],
	"stores20":[["仓位|清退|旧模块",0.167,0.586,1.48],["楼梯|消防",0.428,0.598,1.59],["温签|新件",0.631,0.522,1.67],["宣发|分母",0.884,0.604,1.58]],
	"charter20":[["通常|就职条",0.245,0.569,1.58],["代守|附则",0.441,0.559,1.61],["解除|议会",0.63,0.589,1.63],["保障站|急务",0.846,0.571,1.61]],
	"deputy20":[["注销|直投",0.166,0.565,1.58],["照护|认领人",0.317,0.542,1.63],["委托码|商务",0.456,0.536,1.69],["灯具|领灯",0.62,0.484,1.57],["追偿|旧例",0.74,0.546,1.61]],
	"rolltest20":[["维护纸|背标|裁切",0.14,0.582,1.69],["斜纹|夹纸|压纹",0.514,0.592,1.51],["两次|哪一次|司法保全",0.743,0.546,1.73]],
	"signalbooth20":[["会见申请|喉结",0.628,0.425,1.16]],
	"rinsearc20":[["工装",0.787,0.46,1.47],["戒指|盒里",0.333,0.663,1.94],["白衬衣",0.665,0.63,1.57]],
	"newsloop20":[["胶带|抽屉|别针",.572,.72,1.95],["灯|剪报墙",.638,.314,1.54],["杯垫|剪报",.58,.611,1.87]],
	"phonotheque20":[["外借|借用|号机",.151,.542,1.65],["回放|母本|另一个人",.473,.562,1.49],["备案|提示",.81,.597,1.61]],
	"concord20":[["合影|照片|耳后",.208,.59,1.53],["签名|授权",.504,.535,1.61],["窗口|指纹栏",.827,.512,1.66]],
	"folio20":[["活页|缺口|页码",.195,.58,1.71],["医嘱|推车",.51,.595,1.64],["倒计时|预测|提示",.814,.536,1.57]],
	"suture20":[["右上肢|补记",.158,.493,1.58],["条码|两张",.48,.48,1.51],["页脚|摘要",.839,.484,1.52]],
	"portfilm20":[["页脚|报关",.223,.559,1.66],["索引|末一列|转发秒",.47,.428,1.53],["备案件|末两位",.724,.544,1.68]],
	"register20":[["空白|白纸|实票|末次",.141,.597,1.63],["镜像|一百四十六",.392,.537,1.67],["封箱|签名|夜班",.616,.584,1.66],["注销|守墓人|纸本",.839,.568,1.56]],
	"slope":[["玻璃|热灯|小窗",.816,.245,1.41],["滑印|湿面|碎片|破盒",.198,.721,1.73],["备用灯|灯架",.577,.521,1.69]],
	"returnward":[["工衣|肘侧|补口|衣领|袖口",.762,.482,1.59],["手套|小指",.165,.471,1.65]],
	"fallenseat":[["椅背|椅子|带漆|纤维",.192,.593,1.51],["门口|门内|门槛|保洁|液滴",.866,.693,1.43]],
	"higharray":[["纸带|走带|机械孔",.133,.428,1.36],["对讲|振响",.873,.486,1.52]],
	"voicecascade":[["回听|录音",.144,.69,1.43],["转送|照明牌|学校",.856,.522,1.44]],
	"supportcare":[["白棉|检修环|空床|左后轮",.323,.696,1.66]],
	"morilight":[["夹持|低温|冷柜|核验灯",.454,.57,1.31]],
	"signedpalm":[["掌印|印迹|掌纹",.189,.637,1.47]],
	"greyarchive":[["灰纸|灰册|书页|封皮",.396,.612,1.55]],
	"rivernotes":[["河面|船窗",.639,.289,1.48],["信封|邮票",.574,.548,1.51]],
	"irismed":[["虹膜|角膜|视网膜",.497,.358,1.43]],
	"twinclinic25":[["模板|附录|登记",.265,.475,1.29],["原影像|灰环|采集",.498,.55,1.4],["试验|复算|会诊提示",.735,.414,1.32]],
	"deedbay25":[["附件|翻到最后|第九页",.337,.522,1.48],["录音|进度条|六分钟",.685,.549,1.53],["原件|正本|签名",.51,.562,1.53]],
	"inkbay25":[["纸背|压痕|反面|签名字样",.317,.542,1.57],["登记簿|破角|补签",.51,.57,1.48],["生成|终端",.7,.556,1.52]],
	"wardline25":[["交接片|交接箱|交接条",.219,.511,1.36],["床号|床位|移床|调度",.504,.442,1.27],["缓冲门|门缝",.838,.408,1.25]],
	"scanloft25":[["阅片|断层|冠状|影像",.496,.334,1.31],["封套|蓝夹",.674,.552,1.43],["复读架|读片架",.852,.402,1.26]],
	"nightbay":[["床号|扇面",.705,.531,1.41]],
	"coveward":[["床单|被角|孩子",.317,.569,1.27]],
	"guestroom":[["床|毯子|行李",.262,.559,1.32]],
	"winterinn":[["床|毯子|行李",.262,.559,1.32]],
	"notaryice":[["公证|冷光|签印",.241,.484,1.38]],
	"northticket":[["票|卡纸|夹纸",.737,.523,1.31]],
	"propbench":[["幕布|海|鲸",.571,.301,1.32]],
	"shaftglass":[["苗|温室|一棵",.806,.55,1.44]],
	"protective":[["灰容器|容器",.836,.324,1.37]]
}
func focus(id,line):
	if id=="nightroll25":id="rolltest20"
	if id=="nightticket25":id="northticket"
	for pair in LANDMARKS.get(id,[]):
		for token in pair[0].split("|"):
			if token in line:return pair.slice(1)
	return []

