extends "res://ui/ink.gd"
# The same 16 seconds are rendered in the title, the exercise and the album.
# t is the local camera clock. Rewinding a record cannot affect world or story time.
const LENGTH=16.
const SCALE=2.04
const ORIGIN=Vector2(-405,-19)
const SITE=[Vector2(385,277),Vector2(877,289)]
const WATERLINE=336.
const INDEX=[0,2,3,1]
const MARKS=["甲","乙","丙","丁"]
const GOLD=Color("ffcb8b")
const TIDE=Color("a1efff")
var active=false
var seconds=0.
var running=true
var look=Vector2.ZERO
var age=0.
var lock=-1
var observed=[false,false]
var seen_clear=[false,false]
var solved=[false,false]
var message=""
var quiet=false
var inspected=""
var pending=-1

func enter():
	active=true
	quiet=false
	age=0.
	seconds=1.
	lock=-1
	observed=[false,false]
	seen_clear=[false,false]
	solved=[false,false]
	message=""
	inspected=""
	pending=-1
	running=bool(g.cfg.motion)
	g.reset_focus()
	g.sound.fx("bead",.62)
	observe()

func leave():
	active=false
	quiet=false
	g.reset_focus()
	g.sound.fx("tap",.56)
	g.fade_cut(.18)

func step(dt):
	if not g.cfg.motion: look=Vector2.ZERO
	elif not active:
		var goal=Vector2.ZERO
		if not g.keyboard and g.shell.panel=="":goal=(g.mouse/Vector2(W,H)-Vector2(.5,.5)).clamp(-Vector2.ONE*.5,Vector2.ONE*.5)
		look=look.lerp(goal,1.-exp(-11.*dt))
	if not active:return
	age+=dt
	if running:
		var old=seconds
		seconds=fposmod(seconds+dt,LENGTH)
		if not quiet:
			for i in 2:
				if old<passage(i) and seconds>=passage(i):
					g.sound.fx("bell",.24)
	observe()

func passage(idx):
	return 5. if idx==0 else 10.

func boat_x(t,i):
	var elapsed=t-passage(i)
	return site(i*2).x+(132.*elapsed if i==0 else -174.*elapsed-16.*pow(maxf(0.,elapsed),2.))

func wake(t,i):
	# The far lane crosses the short reflection first. The near lane stirs
	# only the longer one. A phase offset means the disturbances do not coincide.
	var d=t-passage(i)
	return smoothstep(-.88,-.24,d)*(1.-smoothstep(.68,1.85,d))

func site(j):
	var coord=SITE[j>>1]
	if j%2:coord.y=2.*WATERLINE-coord.y
	return ORIGIN+coord*SCALE

func observe():
	for i in 2:
		if wake(seconds,i)>.64:observed[i]=true
		if wake(seconds,i)<.07:seen_clear[i]=true
	if pending>=0 and seen_clear[pending] and observed[pending]:
		pending=-1
		message="两种水面都看过了。再点一次与标记同拍的那处亮光。"
	elif inspected!="" and lock>=0 and lock%2: explain(lock)

func scrub(x):
	set_time(LENGTH*clampf((x-275.)/931.,0.,1.))

func set_time(t):
	seconds=clampf(t,0.,LENGTH)
	running=false
	observe()
	if inspected!="" and lock>=0: explain(lock)

func jump(dir):
	if dir<0:set_time(10. if seconds>10.05 else (5. if seconds>5.05 else 1.))
	else:set_time(5. if seconds<4.95 else (10. if seconds<9.95 else 14.))
	g.sound.fx("bead",.42)

func key(code):
	match code:
		KEY_H:leave()
		KEY_SPACE,KEY_E:click("bay:play")
		KEY_LEFT:set_time(seconds-.25)
		KEY_RIGHT:set_time(seconds+.25)
		KEY_PAGEUP:jump(-1)
		KEY_PAGEDOWN:jump(1)
		KEY_1,KEY_2,KEY_3,KEY_4:choose(INDEX[code-KEY_1])
		KEY_C:click("bay:clean")
		_:return false
	return true

func click(id):
	match id:
		"bay:exit":leave()
		"bay:play":
			if g.cfg.motion:running=not running
			else:
				if seconds>13.:set_time(1.)
				else:jump(1)
		"bay:prev":jump(-1)
		"bay:next":jump(1)
		"bay:again":enter()
		"bay:clean":
			quiet=not quiet
			g.reset_focus()
		_:
			if id.begins_with("bay:spot"):choose(id.right(1).to_int())

func explain(j):
	var i=j>>1
	inspected=MARKS[INDEX.find(j)]
	var pulse="两下短闪" if i==0 else "一段长亮"
	if not j%2:message=inspected+"   /   "+pulse+"。船过时，对照它在水面上的光。"
	elif wake(seconds,i)>.45:message=inspected+"   /   光斑被尾浪打散了。抬高视线，找还在亮的那一处。"
	else:message=inspected+"   /   "+pulse+"。移到船迹刻度，看看这束光会不会断。"

func choose(j):
	var i=j>>1
	if quiet or solved[i]:return
	pending=-1
	if lock<0:
		lock=j
		explain(j)
		g.sound.fx("bead",.63)
		return
	if lock==j:
		lock=-1
		message="已放下标记。换一处试试。"
		inspected=""
		return
	inspected=""
	if (lock>>1)!=i:
		if j%2==lock%2:
			message="这两处都在水面上。找一盏岸灯跟它对照。" if j%2 else "这两处都在岸上。转去找随它明灭的水光。"
		else:message="短短两下和一次长亮对不上。换一个光斑。"
		g.sound.fx("tap",.45)
		return
	if not observed[i] or not seen_clear[i]:
		pending=i
		message="缺一帧船过时的水面。拖到 %02d 秒的船迹再配对。"%int(passage(i)) if not observed[i] else "再看一眼渡船经过前的水面，确定这束光原先是连着的。"
		return
	solved[i]=true
	lock=-1
	g.sound.fx("bell",.62)
	if solved.has(false):
		message="同一盏灯，尾浪只打散了倒影。还有一组。"
	else:
		message="灯有两盏，亮处有四个。两份记录若来自同一件事，只能算一个来源。"
		g.files.mark_cg("baydawn20")
		g.files.earn("twinlight")
		g.files.flush()
		g.reset_focus()

func pulse(t,i):
	var p=fposmod(t+(0.2 if i else 1.19),3.)
	if i==0:return maxf(smoothstep(.0,.16,p)*(1.-smoothstep(.31,.43,p)),smoothstep(.56,.74,p)*(1.-smoothstep(.88,1.06,p)))
	return smoothstep(.15,.36,p)*(1.-smoothstep(1.47,1.76,p))

func halo(pt,c,k,d):
	for i in range(6,0,-1):
		disc(pt.x,pt.y,d*(i*.93+1.),fade(c,(.092-i*.011)*k))
	disc(pt.x,pt.y,d,fade(c,k))
	disc(pt.x,pt.y,d*.62,fade(Color.WHITE,k))

func city(t):
	# Architectural coordinates refer to the 1024-wide layout drawing.
	var guide=Vector2(0.,0.)
	for h in range(7):
		var u=fposmod(t*.053+.37-h*.008,1.)
		var x=295.+u*432.
		var y=293.7-55.*pow(u,.60)
		var p0=ORIGIN+Vector2(x,y)*SCALE
		var cull=smoothstep(.0,.10,u)*(1.-smoothstep(.93,1.,u))
		if h:ln(guide.x,guide.y,p0.x,p0.y,fade(PAPER,.72*cull),2.2)
		else:halo(p0,LIT,cull,1.55)
		guide=p0
	for x in [732.,785.]:
		for y in ([36.,117.] if x<780. else [26.,109.]):
			halo(ORIGIN+Vector2(x,y)*SCALE,RED,.44+.56*pow(.5+.5*cos(t*2.8+x),6.),2.1)
	for i in 2:
		var q=site(i*2)
		var c=GOLD if i==0 else TIDE
		var value=pulse(t,i)
		ln(q.x,q.y-11,q.x,q.y+18,fade(DEEP,.72),2.1)
		ln(q.x-7,q.y+5,q.x+7,q.y+5,fade(INK,.88),3.)
		halo(q,c,.44+.56*value,4.1+value*2.7)
		var r=site(i*2+1)
		var strength=1.-wake(t,i)
		for k in 3:
			var u=fposmod(.48*t+.33*k,1.)
			var wx=11.+u*23.
			var wy=r.y+5.+14.*u
			var tone=fade(c,(1.-u)*(.16+.52*value)*strength)
			ln(r.x-wx,wy,r.x-2.,wy+1.,tone,1.3)
			ln(r.x+wx,wy,r.x+5.,wy+1.,tone,1.3)
		for n in 16:
			var phase=n*1.73+t*(1.4+.1*(n%4))
			var a=(.63+.37*value)*(.62+.37*sin(n+t*3.))*(.25+.75*strength)
			var yy=r.y+(n-7.5)*3.4+1.2*cos(phase)
			var xx=r.x+(4.+(1.-strength)*23.)*sin(phase*.89)
			var width=(3.+8.*sin(n*2.7+2.31)*sin(n*2.7+2.31))*maxf(.24,strength)
			ln(xx-width,yy,xx+width,yy,fade(c,a),1.8)
		halo(r,c,.86*strength*(.51+.49*value),4.5+value*4.)
	for n in 96:
		var f=n/96.
		var x=fposmod(float(233*n),1690.)-40.
		var y=678.+f*206.
		if x<maxf(0,(y-767.)*4.):continue
		var phi=t*(1.23+f)+n*3.1
		var a=(.17+.81*f)*pow(.5+.5*sin(phi),3.)
		var xx=x+7.*cos(phi*.67)
		var c=GOLD if absf(x-992.)<94. or absf(x-1490.)<58. else LIT
		ln(xx,y+sin(phi),xx+4.+f*21.,y,fade(c,a*.46),1.+f)

func ferry(t,i):
	var x=boat_x(t,i)
	var width=294. if i==0 else 207.
	if x<-.83*width or x>W+width*.86:return
	var direction=1. if not i else -1.
	var y=(site(i*2+1).y-9.)+1.8*sin(2.23*t+.83*i)
	var texture=g.tex("silkferry20" if i==0 else "postboat20")
	if not texture:return
	var size=texture.get_size()
	var h=width*size.y/size.x
	var water=.84 if i==0 else .89
	var c=Color.WHITE if not i else Color(.92,.93,1.,1.)
	var emergence=1.
	c.a=emergence
	if emergence<=0.:return
	# Broken mirror below the keel. Each strip samples a new region of the
	# original painting. It does not deform the hull or supply its animation.
	g.draw_set_transform(Vector2(x,y),0.,Vector2(direction,1.))
	for n in 13:
		var v=.9+h*.043
		var sp=water*size.y-(n+1)*v*size.x/width
		if sp<=0:break
		var xx=-.5*width+(n*.58+1.)*sin(n*3.84+t*3.2)
		g.draw_texture_rect_region(texture,Rect2(xx,n*v*.82,width,v*.66),Rect2(0,sp,size.x,v*size.x/width),fade(Color(.62,.8,.92),(.54-n*.037)*emergence),false,true)
	for n in 21:
		var d=fposmod(t*.69+n*.159,1.)
		var xx=width*(-.43-d*.67)
		var yy=(n%3-1)*(.7+d*7.)+1.8*sin(23.*n+4*t)
		ln(xx,yy,xx+8.+18.*d,yy+1.7*d,fade(LIT,.65*(1.-d)*emergence),1.35)
	for n in 16:
		var progress=fposmod(t*.72+n*.132,1.)
		var delta=width*(.36-progress*.89)
		var crest=1.+12.*progress+3.*sin(11.*progress+n)
		ln(delta,crest,delta-4.-14.*progress,crest+1.6,fade(LIT,.72*(1.-progress)),1.7)
	g.draw_texture_rect(texture,Rect2(-.5*width,-h*water,width,h),false,c)
	ln(-.44*width,.5,.39*width,.5,fade(LIT,.68*emergence),1.45)
	for n in 11:
		var d=fposmod(t*1.8+n*.143,1.)
		var xx=width*(.42-d*.19)
		disc(xx,-sin(PI*d)*float(3+n%5),.75+sin(d*PI),fade(PALE,.94*(1.-d)*emergence))
	g.draw_set_transform(Vector2.ZERO)

func landscape(t):
	draw_tex("baydawn20",ORIGIN.x,ORIGIN.y,1024.*SCALE,1024.*SCALE/2.25)
	city(t)
	ferry(t,1)
	ferry(t,0)

func blink(t,i):
	if not g.cfg.motion:return ""
	var v=fposmod(t+(3.19 if i==0 else 2.17),5.43 if i==0 else 6.52)
	if v>.21:return ""
	return "frontrest20" if v>.057 and v<.144 else "frontlower20"

func front(t,motion=true):
	var offset=look if motion else Vector2.ZERO
	var size=Vector2(1402,1122)
	var scale=1208./size.x
	var origin=Vector2(424,-32)+Vector2(-offset.x*18,-offset.y*14)
	var strip=Rect2(origin,Vector2(112.*scale,size.y*scale))
	var pts=PackedVector2Array([strip.position,strip.position+Vector2(strip.size.x,0),strip.end,strip.position+Vector2(0,strip.size.y)])
	var alpha=PackedColorArray([Color(1,1,1,0),Color.WHITE,Color.WHITE,Color(1,1,1,0)])
	var uv=112./size.x
	g.draw_polygon(pts,alpha,PackedVector2Array([Vector2.ZERO,Vector2(uv,0),Vector2(uv,1),Vector2(0,1)]),g.tex("fronttide20"))
	image_part("fronttide20",Rect2(112,0,size.x-112,size.y),Rect2(origin+Vector2(strip.size.x,0),Vector2(size.x-112,size.y)*scale))
	if motion and g.cfg.motion:
		for i in 2:
			var id=blink(t,i)
			if id!="":
				var part=[Rect2(472,408,222,85),Rect2(755,154,187,126)][i]
				image_part(id,part,Rect2(origin+part.position*scale,part.size*scale))
	# Dark reveal at the interior edge of the observation window.
	var wall=Color("0b142b")
	gradient(0,0,443,H,fade(wall,.96),fade(wall,.79),true)
	gradient(443,0,353,H,fade(wall,.79),fade(wall,0),true)
	gradient(0,702,W,198,fade(DEEP,0),fade(wall,.61))

func title(t):
	if active:
		landscape(seconds)
		controls()
		return
	landscape(fposmod(t+6.,LENGTH) if g.cfg.motion else 5.)
	front(t)

func gallery(t):
	landscape(fposmod(4.6+t,LENGTH) if g.cfg.motion else 5.)

func indicator(j,idx):
	var p=site(j)
	var i=j>>1
	var col=MINT if solved[i] else (GOLD if lock==j else PAPER)
	var x=p.x
	var y=p.y
	var sign_side=-1. if i==1 else 1.
	var label=MARKS[idx]
	var id="bay:spot"+str(j)
	var hot=false
	if not solved[i]:hot=hit(id,x-36-(97. if sign_side<0 else 0.),y-34,169,68)
	var a=1. if hot or solved[i] or lock==j else .84
	var side=29. if hot else 25.
	corner(x-side,y-side,2.*side,2.*side,fade(DEEP,a*.65),9,4.)
	corner(x-side,y-side,2.*side,2.*side,fade(col,a),9,1.85)
	var lx=x+81.*sign_side
	ln(x+side*sign_side,y,lx,y,fade(col,.78),1.5)
	rect(lx-40,y-18,80,36,fade(INK,.83))
	center(("同 " if solved[i] else str(idx+1)+"   ")+label,lx-40,y+7,80,19,col,"bold")
	if lock==j:dia(x,y-side-11,5,col)

func controls():
	if quiet:
		hit("bay:clean",0,0,W,H)
		return
	gradient(0,0,W,313,fade(DEEP,.78),fade(DEEP,.0))
	gradient(0,797,W,103,fade(DEEP,.0),fade(DEEP,.93))
	emblem(81,67,19,MINT)
	txt("望津湾    /    黎明",114,78,31,PAPER,"heading")
	txt("06  :  16   +   %05.2f"%seconds,398,75,17,LIT,"mono")
	var done=not solved.has(false)
	txt("同源记录    %d / 2"%solved.count(true),69,136,21,MINT,"bold")
	if done:
		txt("已收入场面集    ·    可以隐去标记，听完这一段潮声。",282,136,20,PAPER)
	else:
		txt("把同时明灭的岸灯和水光配成一组。先看船过前后，再点两处亮光。",282,136,20,PAPER)
	var note=message
	if note=="":note="拖动下方记录可以复看。两处船迹标出了尾浪经过的时刻。"
	fit(note,69,182,1260,22,SUN if done or lock>=0 else PALE,"heading")
	for a in 4:indicator(INDEX[a],a)
	if done:
		tag("bay:again","重新观测",68,224,121,40)
	tab("bay:clean","C","净景",1228,44,126)
	tab("bay:exit","H","回到标题",1367,44,157)
	var language="暂停" if running else "播放"
	if not g.cfg.motion:language="换一帧"
	pill("bay:play",language,66,831,110,46,false,true,18)
	right("%04.1f s"%seconds,178,862,80,16,LIT,"mono")
	var x0=275.
	var width=931.
	var cur=x0+seconds/LENGTH*width
	var y=855.
	var hot=hit("bay:track",x0-8,y-22,width+16,44)
	ln(x0,y,x0+width,y,fade(PALE,.71),1.6)
	ln(x0,y,cur,y,MINT,2.8)
	for i in 17:
		var x=x0+i*width/LENGTH
		if i==5 or i==10:
			dia(x,y,6,SUN)
			center("船迹   %02d"%i,x-54,y-16,108,15,SUN)
		else:ln(x,y-4,x,y+4,fade(PALE,.7))
	disc(cur,y,10. if hot else 8.,PAPER)
	disc(cur,y,4.,INK)
	tag("bay:prev","‹    上一处",1236,832,133,46,false,17)
	tag("bay:next","下一处    ›",1380,832,146,46,false,17)

