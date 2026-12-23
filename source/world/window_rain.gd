extends "res://ui/ink.gd"
# Condensation lives on the near face. Player strokes are quantised to a
# sparse set of cells, independent of the resolution and the render driver.
const SKY=preload("res://world/low_cloud.gd")
const LAMP=Color("ffbf72")
const DARK_EDGE=Color("0f1836")
const RIM=Color("afb6cc")
const GRAIN=8
const SCALE=4
const MAX_DABS=420
const X0=191.
const X1=531.
const RAIL_Y=685.
const WEST=Vector2(676.,318.)
const EAST=Vector2(928.,318.)
const GLASS=Rect2(41,148,1517,476)
var atlas:ImageTexture
var fog:Image
var mist_base:Image
var shade_origin=0
var anchor=.0
var dirty=false
var cooldown=.0
var last_sound=-8.
var streak=.0
var wing=.0
var moving=false
var skip=.0
var water=[]

static func fresh():return {"shade":0,"marks":[],"spots":[-1,-1]}
static func uncell(n):
	return Vector2((n%200)*GRAIN+4,(n/200)*GRAIN+4)
static func cell(p):
	return floori(p.x/GRAIN)+floori(p.y/GRAIN)*200

static func band(p):
	if p.y<154 or p.y>524:return -1
	if absf(p.x-WEST.x)<=58.:return 0
	if absf(p.x-EAST.x)<=58.:return 1
	return -1

static func check(a,items):
	if a.size()!=4 or not a.get("shade") is int or a.shade not in range(101):return false
	if a.shade==100 and 2 not in items:return false
	if not a.get("marks") is Array or a.marks.size()>MAX_DABS:return false
	if not a.get("spots") is Array or a.spots.size()!=2:return false
	var seen={}
	for item in a.marks:
		if not item is int or item<0 or item>22399 or seen.has(item):return false
		var p=uncell(item)
		if not GLASS.grow(5.).has_point(p):return false
		var c=band(p)
		if c!=-1 and c not in items:return false
		seen[item]=true
	for i in 2:
		var v=a.spots[i]
		if not v is int or (i not in items and v!=-1):return false
		if i in items and (not seen.has(v) or band(uncell(v))!=i):return false
	return true

func new_condensate():
	mist_base=Image.create(400,225,false,Image.FORMAT_RGBA8)
	for y in range(225):
		var cold=.32+.36*smoothstep(101.,181.,y)
		for x in range(400):
			var ebb=.16*sin(.037*x+sin(.08*y))+.07*sin(.009*x+.092*y)+.032*sin(.43*x-.27*y)
			var a=clampf(.36+cold*.40+ebb,.27,.882)
			mist_base.set_pixel(x,y,Color(.57,.755,.866,a))

func rebuild(b):
	if not mist_base:new_condensate()
	fog=mist_base.duplicate()
	water.clear()
	for id in b.air.marks:erase(uncell(id))
	dirty=true
	streak=0.
	cooldown=.0
	anchor=0.
	wing=b.air.shade*.01
	moving=false
	skip=0.

func erase(p):
	if not fog:return
	var x0=int(p.x)/SCALE
	var y0=int(p.y)/SCALE
	for y in range(maxi(0,y0-15),mini(225,y0+16)):
		var dy=(y-y0)*.86
		for x in range(maxi(0,x0-13),mini(400,x0+14)):
			var dx=(x-x0)+.14*dy
			var r=dx*dx+dy*dy
			if r>155.:continue
			var c=fog.get_pixel(x,y)
			var a=.024+.66*smoothstep(99.,155.,r)
			if a<c.a:
				c.a=a
				fog.set_pixel(x,y,c)
	dirty=true

func wipe_here(host,b,p):
	if not GLASS.has_point(p):return
	var idx=cell(p)
	var v=uncell(idx)
	var m=b.air.marks
	if idx in m:return
	if m.size()>=MAX_DABS:
		# Let the oldest mist return while keeping the two sampled places.
		for n in 72:
			var f=m.pop_front()
			if f in b.air.spots:m.append(f)
		fog=mist_base.duplicate()
		for f in m:erase(uncell(f))
	m.append(idx)
	erase(v)
	if cooldown<=0.:
		water.append([v+Vector2(14.,24.),0.,fposmod(idx*1.63,1.)])
		if water.size()>28:water.pop_front()
		cooldown=.078
	if skip<=0.:
		g.sound.fx("mist22",.66,.93+fposmod(v.x*.006,.19))
		skip=.46
	var i=band(v)
	if i>=0 and i not in b.tapped:
		b.air.spots[i]=idx
		host.mark(i,b)

func aim(id,b):
	if id=="ma:2":return Vector2(lerpf(X1,X0,b.air.shade*.01),RAIL_Y)
	return [WEST,EAST][int(id.get_slice(":",1))]

func finger(q,b,id):
	return aim("ma:2",b) if id=="ma:2" else q

func update(dt,b):
	cooldown=maxf(0.,cooldown-dt)
	skip=maxf(0.,skip-dt)
	streak=maxf(0.,streak-dt*1.63)
	wing=move_toward(wing,b.air.shade*.01,dt*4.8 if g.cfg.motion else 1.)
	for k in range(water.size()-1,-1,-1):
		water[k][1]+=dt*(.39+.28*water[k][2])
		if water[k][1]>1.:water.remove_at(k)

func touch(id,p,b):
	if id=="ma:2":
		anchor=p.x
		shade_origin=b.air.shade
		g.sound.fx("tilt22",.58)
		moving=true

func set_shade(host,b,amount):
	var prior=b.air.shade
	var v=clampi(amount,0,100)
	if v>=94:v=100
	if v<=6:v=0
	b.air.shade=v
	if v==100:host.mark(2,b)
	if v in [0,100] and prior!=v:
		streak=1.
		g.sound.fx("louver22",.86,1. if v==100 else .89)
	g.checkpoint()

func wipe(host,b,a,p,id):
	if id=="ma:2":
		var delta=roundi(100.*(anchor-p.x)/(X1-X0))
		set_shade(host,b,shade_origin+delta)
		wing=b.air.shade*.01
		return
	var n=mini(224,maxi(1,ceili(a.distance_to(p)/9.)))
	for k in n:wipe_here(host,b,a.lerp(p,(k+1.)/n))

func drop(_host,b,id):
	moving=false
	if id=="ma:2" and b.air.shade<100:b.note="再往左推，直到铜舌碰到挡肩。"
	elif id!="ma:2" and not(0 in b.tapped or 1 in b.tapped):b.note="水汽擦开了。两根深蓝色的缆柱在窗心。"

func tap(host,b,id,p):
	moving=false
	if id=="ma:2":
		set_shade(host,b,0 if b.air.shade==100 else 100)
		host.finger=aim(id,b)
		return
	if not GLASS.has_point(p):return
	if id in ["ma:0","ma:1"] and band(p)<0:p=aim(id,b)
	for k in range(12):
		var f=k/11.
		wipe_here(host,b,p+Vector2(17.*sin(f*PI)-5.,(f-.5)*148.))
	host.finger=p+Vector2(-5.,74.)
	if band(p)==-1:b.note="擦去里侧的结露，外头的雾还在。找两根深蓝色的缆柱。"

func caption(b):
	if b.tapped.size()==3 and b.air.shade==100:return "窗外    /    两缆夹着北站，站牌看不清"
	if b.air.shade==100:return "桌灯已掩    /    斜光跟着灭了"
	if b.tapped.is_empty():return "窗边    /    结露在内，低云在外"
	if 0 in b.tapped and 1 in b.tapped:return "两根缆上都有灯    /    斜光从哪儿来？"
	return "水汽散开了    /    玻璃上还压着一道橘光"

func instruction(b):
	if 0 not in b.tapped or 1 not in b.tapped:return "抹开窗心的水汽，看看两根深色缆柱。也可以直接点按。"
	if b.air.shade!=100:return "把下沿的铜舌向左推到底，遮住桌灯。哪道光还留在玻璃外？"
	return "桌边的亮线消失，缆灯还在原来的高度。可以推回去再看。"

func screen_light():
	var f=1.-smoothstep(.0,.94,wing)
	if f<=.002:return
	var a=Vector2(270.,492.)
	var z=Vector2(1116.,264.)
	var dir=(z-a).normalized()
	var side=dir.orthogonal()
	var lefta=a+dir*wing*260.
	var righta=z-dir*wing*383.
	for i in 7:
		var width1=[3.,7.,12.,18.,27.,41.,60.][i]
		var alpha=[.71,.27,.16,.11,.055,.04,.027][i]*f
		var wide=side*width1
		poly([lefta-wide*.6,righta-wide,righta+wide,lefta+wide*.6],fade(LAMP,alpha))
	g.draw_line(lefta+side*12,righta+side*13,fade(PAPER,.35*f),1.7,true)

func runner(b):
	# A cowl rides over the under-lip task light. Its front covers the
	# sightline to the glass without switching the whole table off.
	var h=RAIL_Y
	var x=lerpf(X1,X0,wing)
	var hot=hit("ma:2",x-61,h-46,122,94)
	var y=h+23
	poly([Vector2(0,y-27),Vector2(1600,y-27),Vector2(1600,900),Vector2(0,900)],Color("16233d"))
	gradient(0,y-29,1600,54,Color("bbcce1"),Color("57658e"))
	poly([Vector2(0,y-34),Vector2(1600,y-34),Vector2(1600,y-28),Vector2(0,y-28)],Color("17244b"))
	ln(0,y-24,1600,y-24,RIM,3.)
	ln(0,y+27,1600,y+27,Color("434f75"),2.)
	poly([Vector2(0,642),Vector2(581,642),Vector2(640,695),Vector2(619,721),Vector2(0,721)],DARK_EDGE)
	poly([Vector2(0,649),Vector2(575,649),Vector2(620,690),Vector2(603,708),Vector2(0,708)],Color("354364"))
	ln(0,651,575,651,Color("7088a9"),3.)
	ln(32,673,564,673,DEEP,17.)
	ln(X0,670,x,670,Color("e7934e"),9.)
	ln(X0,668,x,668,Color("fff4d6"),4.)
	if x-X0>2.:
		gradient(X0,674,x-X0,44,fade(LAMP,.71),fade(LAMP,.0))
	poly([Vector2(x,649),Vector2(573,649),Vector2(617,690),Vector2(598,712),Vector2(x+7,712),Vector2(x-8,690)],Color("111d3b"))
	ln(x+15,655,575,655,Color("526991"),2.3)
	ln(x+25,693,594,693,Color("273454"),2.)
	for off in [0,2]:
		var z1=x+off*1.8
		var col=Color("ffcd84") if not off else Color("aa522a")
		poly([Vector2(z1-21,h-39),Vector2(z1+19,h-39),Vector2(z1+32,h-9),Vector2(z1+28,h+20),Vector2(z1+12,h+34),Vector2(z1-18,h+34),Vector2(z1-30,h+12),Vector2(z1-29,h-17)],col)
	poly([Vector2(x-18,h-35),Vector2(x+18,h-35),Vector2(x+29,h-14),Vector2(x-25,h-14)],Color("fcd593"))
	for j in range(3):
		ln(x-9+j*8,h-6,x-9+j*8,h+16,Color("612b2f"),3.)
		ln(x-7+j*8,h-7,x-7+j*8,h+16,SUN,1.2)
	if hot or b.air.shade<100:
		var cx=maxf(X0-50,x-66)
		for j in 2:
			var c1=cx-12*j
			ln(c1,680,c1-9,687,LIT if hot else SUN,2.5)
			ln(c1,694,c1-9,687,LIT if hot else SUN,2.5)
	if hot:circle(x,h,46.,LIT,2.)
	if streak>0. and g.cfg.motion:circle(x,h,46.+(1.-streak)*27.,fade(SUN,streak*.6),1.6)

func display(host,b):
	draw_tex(SKY.PORT,0,0,W,H)
	g.bench.low_cloud.lamps(Vector2.ZERO,Vector2(W,H))
	var t=g.time if g.cfg.motion else .0
	g.stage.layer.wavelets(Rect2(0,0,W,H),t,Vector2(.52,.897),Vector2(.48,.055),Color("99c7ff"),23)
	g.stage.drizzle(Rect2(0.,0.,1600.,628.),93,.47,.43)
	screen_light()
	if not fog:rebuild(b)
	if dirty:
		if not atlas:atlas=ImageTexture.create_from_image(fog)
		else:atlas.update(fog)
		dirty=false
	g.draw_texture_rect(atlas,Rect2(0,0,W,H),false)
	for i in 143:
		var p=Vector2(fposmod(i*859.66,1578.)+11.,fposmod(i*i*293.27,616.)+23.)
		if cell(p) in b.air.marks or fog.get_pixel(int(p.x/4.),int(p.y/4.)).a<.22:continue
		var d=.71+fposmod(i*1.476,1.27)
		disc(p.x,p.y,d*1.54,fade(DARK_EDGE,.16))
		disc(p.x+.3,p.y-1.,d*.76,fade(PAPER,.41))
	if g.cfg.motion:
		for w in water:
			var pp=w[0]+Vector2(1.,minf(641.-w[0].y,126.*w[1]*w[1]))
			ln(pp.x,pp.y-13.,pp.x,pp.y,fade(PAPER,.29*(1.-w[1])),2.)
			disc(pp.x,pp.y,2.+w[2]*1.8,fade(MINT,.76*(1.-w[1])))
			disc(pp.x-.5,pp.y-1.,1.4,fade(PAPER,.91*(1.-w[1])))
	poly([Vector2(0,0),Vector2(0,709),Vector2(169,709)],Color("121f3b"))
	poly([Vector2(1600,0),Vector2(1600,709),Vector2(1498,709)],Color("263153"))
	ln(0,0,167,693,Color("afbdd9"),5.)
	ln(1600,0,1503,682,Color("aaabd4"),4.)
	hit("ma:field",94,149,1404,474)
	for k in 2:
		var u=[WEST,EAST][k]
		var id=host.TAPS[k]
		if hit(id,u.x-58,u.y-154,116,342):
			if g.keyboard:corner(u.x-55,u.y-144,110,304,LIT,15,2.4)
			else:dia(g.mouse.x,g.mouse.y,7.,PAPER,false)
	runner(b)
