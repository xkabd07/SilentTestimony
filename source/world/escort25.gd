extends "res://ui/ink.gd"
# East gate. The local lock has its own clock. The panel at the receiver
# belongs to the city and must keep the stale answer until the evening.
const SHADE=Color("10223e")
const BADGE=Color("0c4451")
const SILL=664.
const SPAN=318.
const TOP=213.

func devices(id,r,shade):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	var b=g.flow.active()
	var s=g.s
	var n=int(b.get("shore25",-1))
	var seen=s.get("ev",{}).keys()
	seen.append(s.get("temp",{}).get("pending",""))
	if id=="hengroom25":
		towers(b,n,seen,shade)
	elif id=="passage25":
		var live=n==8 and s.get("mode","")=="talk" and int(s.get("line",0))==0
		var t=g.flow.char_time if live and g.cfg.motion else 3.6
		locals(n,seen,shade)
		if live:unseal(t)
		elif n>=9 and "keys" in seen:
			disc(930,430,35,BADGE)
			center("08:10",897,435,66,17,LIT,"bold")
		if n in [4,7] and s.get("mode","")=="talk" and int(s.get("line",-1))==0:
			# The four stills precede the opening. They cannot establish
			# movement, treatment, or the time of admission.
			if n==4:
				var i=clampi(int(timeline()/.61),0,3)
				rect(763,268,334,68,fade(SHADE,.88))
				center("门内    /    清点影像     %d   ·   4"%(i+1),775,297,310,20,LIT,"bold")
				center(["07:50","07:55","08:00","08:05"][i],782,322,291,18,PAPER)
			stretcher(930.,659.,258.,.94)
	g.draw_set_transform(Vector2.ZERO)

func timeline():
	return g.flow.char_time if g.cfg.motion else 3.6

func towers(b,n,seen,shade):
	var alt=b.get("intercept25",false)
	var left="南岸  /  发信锁" if alt else "值班庭  /  收件"
	var right_title="上一趟  /  回执" if alt else "门岗  /  转押令"
	var a="待发" if alt else "已签收"
	if alt and ("post" in seen or n>1):a="未发出"
	if alt and n>=3:a="暂停签发"
	if not alt and ("notify" in seen or n>1):a="昨晚  18:14"
	var c="已收妥" if alt else "沿用旧令" if "restore" in seen or n>1 else "转押"
	if alt and "remote" in seen:c="旧件  ·  两光时"
	for j in 2:
		var x=539+440*j
		center(right_title if j else left,x,288,340,20,shade*LIT,"bold")
		ln(x+48,305,x+291,305,shade*LINE)
		center(c if j else a,x,347,340,31,shade*(SUN if j else MINT),"heading")
	for k in 3:
		var x=666+k*32.
		var y=444.+(sin(g.time*3.+k)*9. if g.cfg.motion else 0.)
		ln(x,y,x+10,y,shade*LIT,2.1)
		ln(x,464,x+12,464,shade*PAPER,1.3)
	for j in 5:
		ln(1458,467+j*6,1516.-6.*(j%3),467+j*6,shade*Color("916748"),1.3)
		ln(1539,467+j*6,1554.,467+j*6,shade*Color("916748"),1.25)
	if "ward" in seen or "remote" in seen:
		for j in 5:ln(1124+j*4,472,1129+j*4,480,shade*SHADE,1.8)

func locals(n,seen,shade):
	# The medical insignia is the station's wave, also present on the pod.
	disc(290,350,34,shade*BADGE)
	for j in 32:
		var h=sin(j*.46)*exp(-.018*pow(j-15.,2))
		var h1=sin((j+1)*.46)*exp(-.018*pow(j-14.,2))
		ln(266+j*1.5,350+h*16,267.5+j*1.5,350+h1*16,shade*LIT,2.4)
	center("总控    /    东门",1468,389,215,18,shade*PAPER,"bold")
	center("未放行",1468,427,215,28,shade*SUN,"heading")
	var found="phone" in seen
	disc(330,435,10,shade*(MINT if found else SUN))
	for line in 3:
		ln(257,501+line*6,299-6*(line%2),501+line*6,shade*Color("895a3b"),1.3)
		if n>=9:ln(1554,500+5*line,1607-line*6,500+line*5,shade*Color("705540"),1.1)
	if n>=8:
		for x in [570.,1289.]:
			ln(x,321,x,478,shade*MINT,9.)
	if n>=9:
		# A patient number is unnecessary at this public desk.
		rect(1509,478,140,16,shade*SHADE)
		center("急诊回单" if "sheet" not in seen else "急诊  08:26",1511,491,136,14,shade*LIT,"bold")

func stretcher(x,foot,w,light=1.):
	var h=w*1199./1312.
	var pts=PackedVector2Array()
	for k in 36:pts.append(Vector2(x,foot-7.)+Vector2.from_angle(k*TAU/36)*Vector2(w*.48,w*.054))
	poly(pts,fade(SHADE,.45))
	draw_tex("stretcher25",x-.5*w,foot-h,w,h,Color(light,light,light,1.))
	var y=foot-h*.407
	ln(x-.068*w,y,x-.026*w,y,LIT,1.8)
	ln(x-.026*w,y,x-.01*w,y-.021*w,MINT,2.1)
	ln(x-.01*w,y-.021*w,x+.011*w,y+.012*w,MINT,1.9)
	ln(x+.011*w,y+.012*w,x+.026*w,y,MINT,2.)
	ln(x+.026*w,y,x+.06*w,y,LIT,1.8)

func unseal(t):
	# The inner doors move in two tracks. Reveal the pod progressively
	# through the real opening and clip both leaves at their metal jamb.
	var q=smoothstep(.126,.984,t)
	var span=SPAN*q
	if span<=.03:return
	var h=SILL-TOP
	# View down the corridor. The door recess is not visible above its arch.
	rect(612.,TOP,636.,h,SHADE)
	image_part("carebridge",Rect2(385,15,630,614),Rect2(614,TOP+1.,632,h-3.),Color(.68,.806,.9))
	rect(613,TOP,634,12,BADGE)
	for k in 3:
		var depth=k*17.
		for side in [-1.,1.]:
			var x=930.+side*(304.-depth)
			ln(x,233.+depth,x,661.-depth,Color("213451"),12.)
			ln(x-side*4,237.+depth,x-side*4,614.-depth,LIT,2.)
		ln(626.+depth,228.+depth,1234.-depth,228.+depth,Color("284263"),9.)
	# The rails, light reflected at the opening and the nose of the stretcher
	# use the same vanishing point. Its speed peaks past the threshold.
	var f=1./(1.-.493*smoothstep(.85,2.95,t))
	var foot=405.+211.*f
	if q>.66:
		for side in [-1.,1.]:
			ln(930+side*55.,585.,930+side*186.,847.,fade(MINT,.48*q),4.)
		gradient(739,666,382,181,fade(LIT,.25*q),fade(LIT,0.))
	stretcher(930.,foot,217.*f,.82+.18*q)
	if q<.9999:
		var z=SPAN-span
		image_part("passage25",Rect2(612+span,TOP,z,h),Rect2(612,TOP,z,h))
		image_part("passage25",Rect2(930.,TOP,z,h),Rect2(930+span,TOP,z,h))
		ln(930-span,TOP,930-span,SILL,BADGE,4.)
		ln(930+span,TOP,930+span,SILL,BADGE,4.)

func decision(b):
	if b.has("service25"):
		service_view(g.s,b,0,1.,true)
		return
	var alt=b.get("intercept25",false)
	g.stage.shore().drawing("hengroom25" if alt else "carebridge",.443,.436,1.304)
	rect(0,0,W,H,fade(SHADE,.45))
	g.stage.portrait("b","focus",438,true,1.062,943)

func scene(s,b,i,t,u,n):
	if b.has("service25"):return service_view(s,b,i,u,false)
	var f=g.stage.shore().south()
	var alt=b.get("intercept25",false)
	if n==0 and not i:
		g.stage.shore().visit().watch(t,true)
		gradient(0,0,W,681,fade(LIT,.146),fade(SUN,.02))
		return true
	if n==1:return f.examine(s,b,u,"hengroom25")
	if n in [0,2] or (alt and n==3):
		var pos=.614 if s.who=="j" else .39
		if n==0 and i==1:pos=.5
		f.room("hengroom25",pos,.425,1.196+.044*u if i==1 else 1.418+.037*u)
		f.show(s,1172 if s.who in ["j","顾令"] else 413,1.036)
		return true
	if alt or n==12:
		f.room("carebridge",.569 if i in [0,1] else .29,.385,1.229+.026*u)
		gradient(0,0,W,H,fade(Color("5c3558"),.44),fade(SHADE,.526))
		if not alt and i==5:
			g.stage.shore().visit().inset(1,2.711+.056*u,.826,.539)
			rect(0,0,W,H,fade(SHADE,.237))
		elif s.who=="s":
			rect(418,342,764,130,fade(SHADE,.94))
			center("门岗记录  /  紧急送医",447,389,706,26,PAPER,"bold")
			center("已放行",449,444,702,37,MINT,"heading")
		elif (not alt and i==2) or (alt and i==3):
			g.stage.portrait("袁小汀" if not alt else "证人许禾","soft",1095,true,1.014,956)
		else:f.show(s,471 if s.who in ["b","顾令"] else 1167)
		return true
	if n in [3,10,11]:
		# Do not use the side-gate screen, which carries a visitor permit.
		var front=i==0 or (n==11 and i==1)
		g.stage.directing.draw_cel("wardturn25",.309 if front else .657,.494,1.173+.031*u)
		var r=g.stage.directing.loc
		g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
		center("市立医院",493,298,110,16,LIT,"bold")
		center("急诊",493,356,110,21,MINT,"heading")
		if n>=10:center("08:26",493,398,110,17,PAPER)
		if n==3 and i==0:
			for step in 2:
				var power=smoothstep(.0,.17,t-step*1.22)*smoothstep(1.14,.72,t-step*1.22)
				if not g.cfg.motion:power=.41
				for j in 3:
					var p=[Vector2(685,337),Vector2(701,400),Vector2(720,460)][j]
					disc(p.x,p.y,[15.,25.,12.][j],fade(PAPER,.81*power))
		g.draw_set_transform(Vector2.ZERO)
		f.show(s,524 if s.who=="b" else 1078,1.077)
		return true
	if n==9:
		for entry in b.spots:
			if s.dialogue!=entry.lines:continue
			var x=entry.at[0]
			f.room("passage25",x,entry.at[1],1.683+.057*u if entry.id=="keys" else 1.938+.066*u)
			if entry.id=="sheet":return true
			f.show(s,1286 if s.who=="j" else 361,1.021)
			return true
		return false
	if n==8 and i==0:
		g.stage.shore().drawing("passage25",.5,.51,1.028+.041*u,.441)
		return true
	if n==4 and i==0 or (n==7 and i==0):
		f.room("passage25",.5,.5,1.317+.039*u)
		return true
	if n==6 and s.dialogue==b.hit and not i:
		f.room("passage25",.848,.451,2.235+.063*u)
		return true
	var position=.314 if s.who in ["b","门岗值班","值班见证"] else .663
	f.room("passage25",position,.464,1.389+.041*u)
	f.show(s,519 if position<.44 else 1097,1.084)
	return true

func service_view(s,b,i,u,choice):
	var f=g.stage.shore().south()
	var kiosk=b.service25
	var art={"public":"seaclerk25","local":"riverstove25","partner":"stilllab25"}[kiosk]
	var who={"public":"卢熙","local":"蒲熙","partner":"杜胜"}[kiosk]
	if kiosk=="partner" and int(b.shore25)>=3:art="carebridge"
	if choice:
		f.room(art,.44,.45,1.28)
		rect(0,0,W,H,fade(SHADE,.36))
		g.stage.portrait(who,"soft",439,true,1.05,950)
		return true
	if b.type=="field":
		for e in b.spots:
			if s.dialogue!=e.lines:continue
			var right=s.who in ["杜胜","j"] or (s.who=="b" and e.at[0]<.39)
			var x=clampf(e.at[0]+(.087 if right else -.092),.24,.76)
			if e.id=="rktag":
				g.stage.directing.draw_cel("nearread25",.501,.505,1.205+.039*u)
				var face=g.stage.directing.loc
				var p=face.position+face.size*Vector2(.501,.505)
				center("M09",p.x-108,p.y+15,216,42,MINT,"mono")
				return true
			if e.id=="rlmeal":x=.727
			f.room(art,x,.387 if kiosk=="local" else .47,1.78+.056*u)
			f.show(s,1260 if right else 342,1.016)
			return true
		return false
	if s.who=="n" and kiosk=="local":
		f.room(art,.353 if int(b.shore25)!=2 else .741,.504,1.737+.051*u)
		return true
	var left=s.who in ["卢熙","蒲熙","腕带维护工","b"]
	var x=.33 if left else .645
	if s.who=="n":x=.48 if i==0 else .326
	f.room(art,x,.445,(1.235 if s.who=="n" else 1.491)+.033*u)
	if s.who=="n" and b.shore25==3 and kiosk=="partner":
		g.stage.portrait("杜胜","soft",1111,true,1.078,955)
	else:f.show(s,464 if left else 1130,1.06)
	return true

func service_table(id,r,shade):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	var b=g.flow.active()
	var s=g.s
	var seen=s.get("ev",{}).keys()
	var pending=s.get("temp",{}).get("pending","")
	seen.append(pending)
	var n=int(b.get("shore25",-1))
	var t=g.stage.scene_age if g.cfg.motion else 2.
	if id=="riverstove25":
		var text="炉座   /   余热不足"
		if n>=3:text="加热结束"
		elif "rlbag" in seen:text="17 号  /  0.4 kg"
		elif "rlpick" in seen:text="净重   3.0 kg"
		center(text,804,363,253,22,shade*LIT,"bold")
		if pending=="rlpick" or pending=="rlbag":
			var bag=pending=="rlbag"
			var cx=929. if bag else 532.
			ln(cx,312,cx,284,shade*LIT,1.55)
			rect(cx-151,222,302,62,fade(SHADE,.94))
			center("今日   /   扣额   3.0 kg" if bag else "昨晚   /   连袋   3.4 kg",cx-147,261,294,22,SUN,"bold")
		for page in 2:
			for line in 6:
				var x=1244+page*103+line*5
				ln(x,453+line*7,x+58-line%3*7,448+line*7,shade*Color("af794b"),1.25)
		if n>=3:
			# Only the ceramic facets lose their glow. The chamber is clear.
			var resource=g.tex(id)
			if resource:
				var contour=PackedVector2Array([Vector2(474,443),Vector2(487,416),Vector2(520,398),Vector2(544,396),Vector2(567,409),Vector2(580,440),Vector2(571,458),Vector2(546,481),Vector2(501,481)])
				var uv=PackedVector2Array()
				for v in contour:uv.append(v/Vector2(1860.,846.))
				g.draw_colored_polygon(contour,shade*Color(.422,.584,.765),uv,resource)
		else:
			for side in [-1.,1.]:
				for j in 3:
					var x=531.+side*(157.+fposmod(t*56.+32.*j,171.))
					ln(x,504,x+side*7.,504,shade*LIT,2.1)
	elif id=="stilllab25":
		for j in 5:
			ln(666+j*5,433+j*7,701+j*3,431+j*7,shade*Color("488783"),1.4)
		if "rktag" in seen and s.mode=="field":
			rect(604,360,231,41,fade(SHADE,.93))
			center("当班    /    M09",609,388,222,20,shade*MINT,"bold")
		if "rknode" in seen and (pending=="rknode" or s.mode=="field"):
			rect(844,318,222,43,fade(SHADE,.93))
			center("失联    /    4 分钟",852,346,204,20,shade*SUN,"bold")
		for j in 9:
			var x=917.+j*8
			var d=15.*sin(j*1.27+t*4.2)
			ln(x,409-d,x,409+d,shade*LIT,1.6)
	elif id=="seaclerk25":
		center("急诊    /    接车联",705,410,326,22,shade*LIT,"bold")
		ln(733,423,1007,423,shade*LINE,1.)
		if "rpdel" in seen:
			for j in 6:
				center("甲乙丙丁戊己"[j],725+48*j,463,43,22,shade*(MINT if j in [1,4] else SUN),"bold")
		else:center("待调阅",710,465,322,25,shade*PAPER,"heading")
		if pending in ["rpline","rpstat"] or (s.mode=="field" and "rpstat" in seen):
			var l=pending=="rpline"
			var x=454 if l else 1242
			rect(x-167,270,334,74,fade(SHADE,.95))
			var a="接线   /   甲乙丙丁甲戊己" if l else "年报     乙  2′    戊  4′"
			if l or "rpstat" in seen:center(a,x-160,315,320,21,LIT,"bold")
			else:center("年报    /    尚未调阅",x-160,315,320,21,LIT,"bold")
	g.draw_set_transform(Vector2.ZERO)
