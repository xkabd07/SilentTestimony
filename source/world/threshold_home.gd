extends "res://ui/ink.gd"
# The short and long envelopes end at 0.161 and 0.577 s. The second
# group starts exactly two seconds after the long pressure pulse ends.
const BEATS=[.033,.274,.515,.756,3.333,3.574,3.815,4.056]
const WARM=Color("ffb05d")
const LEAF=Vector2(1043.,420.)
var tracking=false
var amount=.0
var first=Vector2.ZERO
var phase=.0
var first_open=.0
var on_leaf=.0
var opened=false

func closed(s):
	return s.get("chapter")=="001" and s.get("mode")=="talk" and s.get("key")=="knock" and s.line==0

func reset(on_load=false):
	tracking=false
	var s=g.s
	if closed(s):
		amount=.0
		phase=5. if on_load else .0
		first_open=.0
		on_leaf=.0
		opened=false
	elif s.key=="knock" and s.line==1:
		if not on_load:g.cut=.0
		first_open=amount if not on_load and g.cfg.motion else 1.
		opened=on_load
	else:
		amount=.0
		first_open=.0
		phase=.0
		on_leaf=.0

func grab(p):
	if not closed(g.s):return
	tracking=true
	first=p
	g.auto=false
	g.fast=false

func slide(p):
	if tracking and closed(g.s):amount=clampf((first.x-p.x)/965.,.0,.78)

func cancel():
	tracking=false

func proceed():
	if not closed(g.s):return
	tracking=false
	g.flow.visible=g.s.quote.length()
	g.flow.advance()

func release(id,p):
	if id!="leaf:open":return false
	if not tracking:return true
	slide(p)
	tracking=false
	if p.distance_to(first)<18. or amount>.21:proceed()
	return true

func tick(dt,before,now):
	var s=g.s
	if closed(s):
		var old=phase
		phase+=dt
		for i in BEATS.size():
			if BEATS[i]>old and BEATS[i]<=phase:g.sound.fx("longtoll22" if i%4==3 else "toll22",.82)
		if not tracking:amount=move_toward(amount,.0,dt*.684)
		if g.cfg.motion:
			on_leaf=move_toward(on_leaf,1. if tracking or over("leaf:open") or phase>3.6 else .0,dt*2.82)
		else:on_leaf=.0
	elif s.key=="knock" and s.line==1 and not opened:
		if before<=.081 and now>=.081:
			g.sound.fx("leafseat22",.86)
			opened=true
	elif s.key=="soup" and s.line==4 and before<.31 and now>=.31:g.sound.fx("boottray22",.79)

func ring():
	if not g.cfg.motion:return .59
	var value=.0
	for i in BEATS.size():
		var q=phase-BEATS[i]
		if q<0.:continue
		var length=.577 if i%4==3 else .161
		if q<=length:value=maxf(value,smoothstep(.0,.024,q)*(1.-smoothstep(length-.064,length,q)))
	return value

func plate(p,silent=false):
	var tx=g.tex("bellplate22")
	if not tx:return
	var light=ring() if not silent else .0
	var size=Vector2(W,H)
	# Right jamb stays still as the leaf travels behind the left wall.
	var width=1443.
	var offset=-p*width
	image_part("bellplate22",Rect2(.0,.0,1508.,941.),Rect2(offset,0.,width,H))
	if p<.29:
		var edge=1.-smoothstep(.0,.29,p)
		image_part("bellplate22",Rect2(1508.,.0,164.,941.),Rect2(width,.0,W-width,H),fade(Color.WHITE,edge))
	if p>.001 and p<1.:
		gradient(offset+width-63.,0.,63.,H,fade(Color("8dadff"),0.),fade(Color("cbe2ff"),.59),true)
		ln(offset+width-1.,0.,offset+width-1.,H,Color("d4ecff"),3.1)
		gradient(offset+width,.0,103.,H,fade(Color("071733"),.37),fade(Color("071733"),0.),true)
	if light>0.:
		var x=offset+1051.
		for r in [69.,39.,20.]:disc(x,61.,r,fade(WARM,light*17./r*.57))
		disc(x,61.,14.,fade(Color("fff9c4"),light))
		ln(offset+540.,662.,offset+793.,401.,fade(WARM,light*.26),3.)
		ln(offset+541.,662.,offset+839.,443.,fade(Color("ffedad"),light*.36),4.5)

func fingers(p,kick,relax):
	var at=LEAF+Vector2(-1443.*p+80.*(1.-kick),544.*(1.-kick)+91.*relax)
	var scale1=.693+.067*(1.-kick)+.057*relax
	var k=clampf(.057+.15*p-.178*(1.-kick),-.24,.23)
	if at.x<-554.:return
	var root=Vector2(-305.,-117.)
	for j in 2:
		var off=Vector2(-41.,29.)-Vector2(27.,-23.)*(1.-kick)
		g.draw_set_transform(at+off if j==0 else at,k,Vector2.ONE*scale1)
		draw_tex("morninghand22",root.x,root.y,1448.,1086.,Color(.044,.059,.12,.47) if j==0 else Color("eae4e8"))
	g.draw_set_transform(Vector2.ZERO)

func draw_opening(age):
	if not g.cfg.motion or first_open> .998 or age>.928:return
	var u=smoothstep(.112,.82,age)
	var q=lerpf(first_open,1.,u)
	plate(q,true)
	fingers(q,lerpf(on_leaf,1.,smoothstep(.0,.126,age)),smoothstep(.17,.39,age))

func draw_closed():
	var opening=amount if g.cfg.motion else .0
	if opening>.0:
		photo("doorcg",Rect2(0,0,W,H),Color("ebf4ff"),1.04)
		g.stage.drizzle(Rect2(1180,37,420,700),62,.93,1.22)
	plate(opening)
	if g.cfg.motion and (on_leaf>.01 or opening>0.):
		fingers(opening,smoothstep(.0,1.,on_leaf),.0)
	elif not g.cfg.motion and tracking:
		fingers(.0,1.,.0)
	if phase>2. and not g.text_hidden and (not g.cfg.motion or opening<.015):
		var hot=over("leaf:open")
		var gain=smoothstep(2.,2.61,phase) if g.cfg.motion else 1.
		var word="按 A 开门" if g.pad_active else "按空格开门" if g.keyboard else "轻触或向左拉"
		if tracking and not g.cfg.motion:word="松手开门" if amount>.21 else "向左拉开"
		for i in 2:
			var color=fade(Color("0d1736") if not i else SUN,gain*.83)
			var wide=4. if not i else 1.46
			ln(515.,446.,591.,446.,color,wide)
			ln(591.,446.,626.,411.,color,wide)
			ln(626.,411.,909.,411.,color,wide)
		dia(909.,411.,4.75,fade(SUN,gain))
		right("弧扣   ·   "+word,150,454,345,23,fade(SUN if hot or tracking else PAPER,gain),"heading")

func knock(id):
	if not closed(g.s):return
	if id=="hot":
		hit("leaf:open",901.-(amount*1443. if g.cfg.motion else .0),119.,296.,619.)
	else:draw_closed()

func draw_case(age,area=Rect2(0,0,W,H)):
	var t=age if g.cfg.motion else 2.1
	var v=smoothstep(.32,1.12,t)
	var stop=sin((t-1.12)*20.)*exp(-maxf(0.,t-1.12)*13.) if t>1.12 else .0
	var zoom=lerpf(1.458,1.211,smoothstep(.35,1.96,t))
	var base=Vector2(.104,.594).lerp(Vector2(.534,.659),smoothstep(.08,1.8,t))
	var wh=Vector2(1672.,941.)
	var ratio=area.size.x/1672.*zoom
	var offset=area.position+(area.size-wh*ratio)*base
	var anchor=Vector2(70.+138.*v,599.+129.*v+1.4*stop)
	var k=.71+.191*v
	var alpha=smoothstep(.03,.67,v)
	draw_tex("bootwell22",offset.x,offset.y,wh.x*ratio,wh.y*ratio)
	var top=offset+(anchor-Vector2(0.,813.*k))*ratio
	var size=wh*k*ratio
	var center1=top+size*Vector2(.5,.866)
	g.draw_set_transform(center1,.0,Vector2(1.,.054))
	for j in range(5):disc(.0,.0,size.x*(.407+.019*j),fade(Color("030312"),.191-.027*j))
	g.draw_set_transform(Vector2.ZERO)
	var src=Rect2(13.,691.,1646.,128.)
	var ref=Rect2(top.x+13.*k*ratio,center1.y,1646.*k*ratio,122.*k*ratio)
	var tx=g.tex("pulledcase22")
	if tx:
		g.draw_set_transform(Vector2(0.,center1.y*2.),.0,Vector2(1.,-1.))
		image_part("pulledcase22",src,Rect2(ref.position-Vector2(0.,ref.size.y),ref.size),Color(.59,.67,.85,.22))
		g.draw_set_transform(Vector2.ZERO)
	draw_tex("pulledcase22",top.x,top.y,size.x,size.y,Color("8a95bb").lerp(Color("fff1e9"),alpha))
	var reflection=top+Vector2(819.,775.)*ratio*k
	if v>0.:
		var fraction=sin(PI*pow(v,1.3))
		ln(reflection.x-54.,reflection.y-1.,reflection.x+8.,reflection.y,fade(Color("ffe49a"),.55*fraction),1.9)
	if g.cfg.motion:g.stage.drizzle(Rect2(offset.x,offset.y,ratio*813.,ratio*186.),40,.81,.9)
