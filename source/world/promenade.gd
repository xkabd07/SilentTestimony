extends "res://ui/ink.gd"
# All navigation coordinates are in world space. Adjacent panels are drawn
# through a shared camera so walking across a seam never teleports the actor.
const SWATCH=[Color("9ff1de"),Color("ffd598"),Color("bed1ff")]
const THRESHOLD=.006
const SPAN=2.195
const FLOOR=954.
const ROOF=-34.
const RAIN=Color("8ccefa")
const SHADE=Color("273248")
const INLAY=Color("ffdaa2")

func world_rect(cam):
	var wide=FLOOR*SPAN*3.
	var left=clampf(W*.5-wide*cam,W-wide,.0)
	return Rect2(left,ROOF,wide,FLOOR)

func source_rect(id,i):
	var cells=g.street.footprints.get(id,[])
	if cells.size()!=3: return Rect2()
	var b=cells[i]
	return Rect2(b[0],b[1],b[2],b[3])

func item(id,i,centre,w,h,shade=Color.WHITE,angle=.0):
	var cut=source_rect(id,i)
	if not cut.has_area(): return
	var z=cut.size*minf(w/cut.size.x,h/cut.size.y)
	if angle==.0: image_part(id,cut,Rect2(centre-z*.5,z),shade)
	else:
		g.draw_set_transform(centre,angle)
		image_part(id,cut,Rect2(-z*.5,z),shade)
		g.draw_set_transform(Vector2.ZERO)

func token(i,x,y,w,h,mod=Color.WHITE,angle=.0):
	item("relic"+str(g.street.current().vol),i,Vector2(x,y),w,h,mod,angle)

func air(a,r,i,t):
	if not g.cfg.motion: return
	var w=r.size.x
	var l=r.position.x
	if a.vol==2:
		# Condensation and falling drops belong to the exterior glazing.
		# The figure, speech horn and workbench stay dry.
		var panes=[[[.049,.299,.169,.355],[.254,.324,.163,.307]],[[.047,.308,.164,.327]],[[.05,.292,.16,.36],[.302,.333,.254,.289],[.607,.333,.043,.255]]]
		for u in panes[i]+[[.126,.034,.741,.189]]:
			var light=Rect2(r.position+Vector2(u[0],u[1])*r.size,Vector2(u[2],u[3])*r.size)
			if light.position.x<W and light.end.x>.0: g.stage.drizzle(light,23,.51,.42)
		var ss=r.position+Vector2(.349,.725)*r.size
		for k in range(8):
			var v=fposmod(t*.51+k*.173,1.)
			var xx=ss.x+k*38.
			var yy=ss.y+v*r.size.y*.17
			ln(xx,yy,xx+16.+13.*sin(t+k),yy,fade(INLAY,.17*sin(v*PI)),1.2)
	elif a.vol==8:
		# Reflected sunlight skims a single gap in the arcade. The wall and
		# the rope shadows must not move with the water outside.
		var pool=[Vector4(.804,.542,.191,.198),Vector4(.004,.668,.125,.087),Vector4(.002,.568,.161,.166)][i]
		for n in range(35):
			var ph=t*(.51+.18*(n%3))+3.359*n
			var x=l+w*(pool.x+pool.z*(.51+.435*sin(n*1.728)+.029*sin(ph)))
			if x<.0 or x>W:continue
			var y=r.position.y+r.size.y*(pool.y+pool.w*fposmod(n*.7467,1.))
			var fw=2.+16.*pow(sin(ph),4.)
			ln(x-fw,y,x+fw,y,fade(PAPER,.69*pow(maxf(.0,sin(ph*.74)),3.)),.9+fw*.065)
		for n in range(16):
			var ph=t*.94+n*.951
			var pt=r.position+Vector2([.87,.071,.13][i]+.085*sin(n*4.57),.793+.0106*n)*r.size
			var spread=sin(ph+4.2)
			ln(pt.x-27.+6.*spread,pt.y,pt.x+31.+14.*spread,pt.y,fade(INLAY,.082+.076*sin(ph)),1.82)
			ln(pt.x-25.-spread*7.,pt.y+4.,pt.x+12.+spread*16.,pt.y+4.,fade(MINT,.054+.045*sin(ph)),1.3)
	elif a.vol==6:
		if i==1:
			for k in range(8):
				var pt=r.position+r.size*Vector2(.303+.069*k,.385+.088*pow(k/7.,1.9))
				var phase=pow(maxf(.0,cos(t*.42-k*.63)),11.)
				ln(pt.x-8,pt.y,pt.x+42,pt.y+24.,fade(PAPER,.32*phase),1.82)
		elif i==2:
			for j in range(13):
				var pt=r.position+r.size*Vector2(.087+j*.031,.418+j*.0076)
				var y=sin(t*1.37-j*.99)
				disc(pt.x,pt.y,2.8,fade(INLAY,.36+.33*y))
	elif a.vol in [1,7]:
		var edges=[.58,.98] if i==0 else ([.07,.24] if i==1 else [.05,.245])
		if a.vol!=1: edges=[.05,.94]
		var box=Rect2(l+edges[0]*w,114,(edges[1]-edges[0])*w,557)
		if a.vol==1:
			for n in range(56):
				var ph=n*199.9+t*.9
				var c=n*55.65+sin(t+n)*5.
				var x=box.position.x+fposmod(c,box.size.x)
				if x<-20 or x>W+25: continue
				var y=372.+158.*sin(n*316.02)
				var bright=pow(maxf(0.,sin(ph*1.7)),3.)
				disc(x,y,bright*2.3,fade(PAPER,.50*bright))
			for n in range(4):
				var u=fposmod(t*(.027 if n%2 else -.036)+n*.146,1.)
				var dip=1.-pow(2*u-1,8.)
				var x=box.position.x+box.size.x*u
				var y=182+n*54+sin(t*.4+n)*4.
				ln(x+4,y,x+11,y,fade(INLAY,dip*.93),2.4)
				ln(x-7,y+1,x+1,y+1,fade(RAIN,dip*.52),1.2)
		else:
			# The rain has passed. Only reflections and drips from the eaves remain.
			var bands=[[[.197,.475],[.324,.473]],[[.791,.471],[.923,.479]],[[.261,.457],[.403,.456]]]
			for at in bands[i]:
				for j in range(6):
					var f=t*1.23+j*.52
					var cx=l+w*at[0]+cos(f)*12.
					var ht=r.position.y+r.size.y*at[1]+j*7.
					ln(cx-13.,ht,cx+12.+sin(f*.8)*8.,ht,fade(INLAY,.16+.141*sin(f)),1.8)
			for j in range(4):
				var u=fposmod(t*.35+j*.234,1.)
				var xx=l+w*([.11,.63,.922][i]+j*.015)
				var yy=763.+j*21.
				g.draw_set_transform(Vector2(xx,yy),0.,Vector2(1.,.19))
				circle(0.,0.,6.+u*44.,fade(RAIN,.43*(1.-u)),2.3)
				g.draw_set_transform(Vector2.ZERO)
		if a.vol==1:
			for n in range(13):
				var x=l+fposmod(927*n+37.,w)
				if x<-60 or x>W+60: continue
				for j in range(5):
					var q=t*1.43+j*.72+n*.442
					var y=724+n%4*11+j*16
					var dx=sin(q)*16
					ln(x+dx,y,x+12.+dx+3.*cos(q),y,fade(INLAY,.121+.1*sin(q*.91)),2)
	elif a.vol==5:
		# Sleet is visible ONLY through the outer panes. The shelter is heated.
		var p1=[[[.236,.302,.047,.207],[.803,.21,.115,.316]],[[.062,.187,.147,.352],[.283,.207,.406,.257],[.80,.191,.137,.31]],[[.063,.201,.138,.30],[.3,.196,.391,.19],[.356,.389,.109,.102]]]
		for window in p1[i]:
			var pane=Rect2(r.position+Vector2(window[0],window[1])*r.size,Vector2(window[2],window[3])*r.size)
			if pane.end.x<0. or pane.position.x>W: continue
			for n in range(int(pane.size.x*.065)):
				var frac=fposmod(1.59*n+t*(.11+.022*(n%7)),1.)
				var x=pane.position.x+fposmod(n*93.+frac*34.,pane.size.x)
				var y=pane.position.y+frac*pane.size.y
				var alpha=.72*sin(frac*PI)
				ln(x-1.,y-3.,x+1.,y+1.,fade(PAPER,alpha),1.1+.42*(n%3))
		if i==1:
			var base=r.position+Vector2(.525,.415)*r.size
			var d=fposmod(t*.054,1.)
			var amount=.49+.41*sin(PI*d)
			for j in range(6):
				var pt=base+Vector2(d*150.-65.-j*6.,-d*136.+j*1.28)
				ln(pt.x,pt.y,pt.x-2,pt.y,fade(INLAY,amount*sin(PI*d)),2.)
	elif a.vol==3:
		var front=[Vector2(.824,.395),Vector2(.195,.413),Vector2(.421,.411)][i]
		var width=[.036,.082,.245][i]*r.size.x
		for j in range(18):
			var xy=r.position+front*r.size+Vector2(width*.88*sin(j*3.5),r.size.y*.081*sin(j*1.98))
			var power=pow(maxf(0.,sin(t*.8+j*1.7)),7.)
			disc(xy.x,xy.y,.5+power*2.1,fade(LIT,power*.71))
	else:
		g.stage.dust(Rect2(l,108,w,507),INLAY,18)
	if a.vol in [6,8]:
		var x=l+fposmod(t*84.+i*671.,w+420.)-300.
		poly([Vector2(x,0),Vector2(x+109,0),Vector2(x-28,730),Vector2(x-167,730)],fade(LIT,.035))

func rim(x,y,z,t,lit):
	var wave=sin(t*1.2+z*.12)*.05 if g.cfg.motion else .0
	var ink=Color("172136")
	g.draw_set_transform(Vector2(x,y),wave,Vector2.ONE*z)
	ln(0,-212,0,-32,ink,3)
	var lantern=Color("df6539") if lit else Color("183550")
	for d in [-1,1]:
		ln(d*2,-35,d*22,-26,ink,3)
		ln(d*22,-26,d*22,26,ink,3)
		ln(d*22,26,d*2,36,ink,3)
	poly([Vector2(-10,-34),Vector2(-22,-25),Vector2(-22,25),Vector2(-10,34),Vector2(10,34),Vector2(22,25),Vector2(22,-25),Vector2(10,-34)],lantern)
	rect(-12,-35,24,70,INLAY if lit else Color("27425a"))
	for j in range(5): ln(-22,-24+j*12,22,-24+j*12,fade(ink,.52),1.6)
	rect(-16,-37,32,5,ink)
	rect(-16,32,32,6,ink)
	ln(0,34,0,57,ink,2.5)
	dia(0,51,6,lantern)
	for j in range(3): ln(j*3-3,54,j*4-5,78.+j,lantern,2.4)
	g.draw_set_transform(Vector2.ZERO)

func outcome(a,p,r,i,roving):
	var pt=a.map.display[i]
	var here=r.position+Vector2(pt[0],pt[1])*r.size
	var sz=r.size.y*.137
	var bright=p.missing>=0 and i!=p.missing
	if a.vol==1:
		if i==1 and p.missing>=0:
			var d=r.size.x*a.map.center[2]
			var h=r.size.y*a.map.center[3]
			gradient(here.x-d*.5,here.y-h*.5,d,h,Color("d3844e"),Color("ffe4a4"))
			ln(here.x,here.y-h*.5,here.x,here.y+h*.5,Color("64394b"),6.)
			for n in range(2):
				var j=p.board.slots[n]
				var xx=here.x+(n-.5)*d*.5
				token(j,xx+6,here.y+10,d*.399,h*.75,Color("81452a"))
				token(j,xx,here.y,d*.399,h*.75)
		if i!=1 and bright:
			var size=sz*(1.4 if i==2 else 1.0)
			for k in range(7): disc(here.x,here.y,size*(.5+.052*k),fade(SUN,.052))
			if i==0: disc(here.x,here.y,size*.52,Color("ffda88"))
			else: rect(here.x-size*.78,here.y-size*.415,size*1.56,size*.83,Color("e69652"))
			token(i,here.x,here.y,size*1.05,size*.78)
		if p.missing<0 and not roving and i==0:
			token(i,here.x,here.y,sz*.86,sz*.77,Color("67738d"))
	elif a.vol==2:
		# The items remain with their owners. The two grooves of the shared
		# drum light in the same order as the chosen sounds.
		if i==1:
			var c1=r.position+Vector2(.577,.512)*r.size
			var cycle=fposmod(g.time/3.92,1.) if g.cfg.motion and p.missing>=0 else .0
			var d1=r.size.y*.064
			for k in range(2):
				var active1=p.missing>=0 and k==floori(cycle*2.)
				var tone1=SWATCH[p.board.slots[k]] if p.missing>=0 else Color("63332e")
				var rr=d1*(.85-k*.34)
				circle(c1.x,c1.y,rr,fade(tone1,.71 if active1 else .4),1.8)
				for j in range(8):
					var tip=c1+Vector2.from_angle(j*TAU/8.-PI*.5)*rr
					if p.missing<0 or g.street.craft.rules.BEATS[p.board.slots[k]][j]==0: continue
					disc(tip.x,tip.y,4. if active1 and int(cycle*16.)%8==j else 2.,tone1)
			if p.missing>=0:
				var angle=TAU*fposmod(cycle*2.,1.)-PI*.5
				var tip=c1+Vector2.from_angle(angle)*d1
				ln(c1.x,c1.y,tip.x,tip.y,LIT,2.)
		if bright:
			for j in range(2):
				var tempo=fposmod((g.time*.93 if g.cfg.motion else .32)+j*.5,1.)
				g.draw_arc(here+Vector2(sz*.24,0),sz*(.14+.47*tempo),-.58,.58,18,fade(SWATCH[i],.65*(1.-tempo)),2.,true)
	elif a.vol==3:
		if bright:
			# Dried clay is darker at the pressed edge and carries relief, not the die itself.
			var d=sz*.56
			for lay in [[8.,Color("452534")],[5.,Color("9f5437")],[.0,Color("edad74")]]:
				g.draw_set_transform(here+Vector2(0.,lay[0]),-.028,Vector2(1.,.72))
				disc(0.,0.,d,lay[1])
				g.draw_set_transform(Vector2.ZERO)
			token(i,here.x+1,here.y+2,sz*.83,sz*.58,Color("fff1b7"))
			token(i,here.x-2,here.y-1,sz*.83,sz*.58,Color("ca6d44"))
	elif a.vol==4:
		if bright:
			token(i,here.x,here.y,sz*.907,sz*.739)
			var drift=.5-.5*cos((g.time if g.cfg.motion else 0.)*2.11)
			var dot=here+Vector2(-43.+drift*86.,32.)
			if i==1:
				ln(here.x-56,here.y+41.,here.x+56,here.y+41.,Color("713d27"),7.2)
				ln(here.x-54,here.y+40.,here.x+54,here.y+40.,INLAY,2.)
				disc(dot.x,dot.y,8.,PAPER)
	elif a.vol==5:
		if p.missing>=0 and i==1:
			for h in range(2):
				var q=r.position+Vector2(.388+.223*h,.608)*r.size
				var j=p.board.slots[h]
				token(j,q.x,q.y+4,sz*.96,sz*.664,Color("22648c"))
				token(j,q.x,q.y,sz*.96,sz*.664)
	elif a.vol==6:
		if i==1 and p.missing>=0:
			for h in range(2):
				var peg=r.position+r.size*Vector2(.436+.128*h,.391)
				var swing=sin(g.time*1.69+h*.88)*.062 if g.cfg.motion else .0
				var at=peg+Vector2(0.,sz*.42).rotated(swing)
				var j=p.board.slots[h]
				ln(peg.x,peg.y,at.x,at.y,Color("263149"),8.8)
				ln(peg.x,peg.y,at.x,at.y,INLAY,5.2)
				token(j,at.x+4.,at.y+6.,sz*.99,sz*.82,fade(DEEP,.74),swing)
				token(j,at.x,at.y,sz*.99,sz*.82,Color.WHITE,swing)
	elif a.vol==7:
		if bright:
			for row in [[5.,Color("4b2c3c")],[2.,Color("efbb85")],[-.0,Color("c77345")]]:
				disc(here.x,here.y+row[0],sz*.377,row[1])
			circle(here.x,here.y,sz*.322,Color("fbbe80"),2.1)
			g.street.craft.toolprint(here+Vector2(1,3),i,sz*.277,INLAY)
			g.street.craft.toolprint(here,i,sz*.277,Color("713437"))
	elif a.vol==8:
		if i!=1 or p.missing<0:return
		# The old samples go back to their owners. Only two NEW reeds show
		# behind the organ windows. Audition only on explicit request.
		var beat=g.street.craft.index if p.step=="return" else -1
		for h in range(2):
			var point=r.position+r.size*Vector2(.577+.014*h,.469)
			var j=p.board.slots[h]
			var z=sz*.082
			var c=SWATCH[j]
			var open=beat>=h*4 and beat<(h+1)*4
			if open: c=Color("fff7be")
			ln(point.x,point.y-z*1.82,point.x,point.y+z*1.82,DEEP,z*1.77)
			ln(point.x,point.y-z*1.64,point.x,point.y+z*1.64,fade(c,.97 if open else .71),z*.98)
			for n in range(j+1):ln(point.x-z*.5,point.y+(n-j*.5)*z*.67,point.x+z*.5,point.y+(n-j*.5)*z*.67,DEEP,2.3)
		if beat>=0:
			var line=r.position+r.size*Vector2(.553,.302)
			var wid=r.size.x*.16
			rect(line.x-wid*.5,line.y-55.,wid,70.,fade(DEEP,.94))
			var played=p.board.target[beat]
			var label=a.people[p.board.slots[beat/4]].icon
			center("试奏留音      "+label+"    /    "+g.street.craft.rules.MOVES[8][played],line.x-wid*.5,line.y-25.,wid,19,INLAY,"bold")
			for m in range(8):
				var q=p.board.target[m]
				var pos=line+Vector2((m-3.5)*32.,0.)
				var c=MINT if beat==m else fade(PAPER,.46)
				if q==3:circle(pos.x,pos.y,4,c,2.)
				else:ln(pos.x,pos.y+5.,pos.x,pos.y-3.-q*5.,c,4.1)
	elif bright:
		token(i,here.x+4,here.y+7,sz*1.37,sz,fade(DEEP,.72))
		token(i,here.x,here.y,sz*1.37,sz)

func paint_scene(a,p,i,r,moving,t):
	var id=g.street.art_id(i)
	draw_tex(id,r.position.x,r.position.y,r.size.x+1.2,r.size.y)
	air(a,r,i,t)
	outcome(a,p,r,i,moving)
	if not moving: return
	var z=a.map.stations[i]
	var left=r.position.x
	var x=left+z[0]*r.size.x
	var y=r.position.y+z[1]*r.size.y
	var q=r.position+Vector2(z[2],z[3])*r.size
	if p.missing<0:
		var size=r.size.y*.11
		if a.vol!=2:
			token(i,q.x+4,q.y+3,size*1.07,size,fade(DEEP,.7))
			token(i,q.x,q.y,size*1.07,size)
		var extra=r.position+Vector2(z[4],z[5])*r.size
		if not (a.vol in [1,2,3] and i==2) and not(a.vol==3 and i==1):
			item("closet"+str(a.vol),i,extra,size*.82,size*.62,Color("e2c8b2"),-.93 if a.vol==4 and i==2 else .0)
	if p.missing==i and a.vol==1 and g.s.walks[p.src].action==1 and i==0: return
	var body="folk"+str(a.vol)
	var cut=source_rect(body,i)
	if not cut.has_area(): return
	var height=a.map.scale[i]*r.size.y
	var dim=cut.size*height/cut.size.y
	if x+dim.x*.57<0 or x-dim.x*.57>W: return
	shadow(x,y,dim.x*.95)
	var ink=Color("f8e8e1") if a.vol in [1,2,4,7] else Color("eff3ff")
	var lean=sin(t*.88+i*2.38)*.0042 if g.cfg.motion else 0.
	g.draw_set_transform(Vector2(x,y),lean)
	image_part(body,cut,Rect2(Vector2(-dim.x*.5,-dim.y),dim),ink)
	g.draw_set_transform(Vector2.ZERO)

func shadow(x,y,w):
	g.draw_set_transform(Vector2(x,y),.0,Vector2(1.,.145))
	disc(0,0,w*.58,fade(DEEP,.24))
	disc(0,0,w*.40,fade(DEEP,.50))
	g.draw_set_transform(Vector2.ZERO)

func conversation(toned):
	var p=g.s.walk
	var a=g.street.current()
	var i=p.place
	var t=g.time
	if p.step=="intro" and a.vol==1 and g.s.line==0:
		g.stage.ambient_frame("loft",false)
		return
	var h=H+54.
	var w=h*SPAN
	var pan=(1.-exp(-g.stage.scene_age*.36)) if g.cfg.motion else 0.
	var l=(W-w)*(.36+.19*pan)
	var r=Rect2(l,-23.,w,h)
	paint_scene(a,p,i,r,false,t)
	if p.step in ["inspect_done","notice"] and g.s.line==0 and g.s.who=="n":
		rect(0,0,W,H,fade(DEEP,.60))
		var art=("relic" if p.step=="inspect_done" else "closet")+str(a.vol)
		var size=425.+22.*pan
		item(art,p.current,Vector2(811,382),size*1.24,size,fade(DEEP,.88))
		item(art,p.current,Vector2(800,365),size*1.24,size)
		if not g.text_hidden:
			var who=a.people[p.current]
			var key=who.item if p.step=="inspect_done" else who.extra
			center(key,450,596,700,23,INLAY,"heading")
	elif toned: rect(0,0,W,H,fade(DEEP,.22))

func walk_marker(e,pos,seen):
	var u=g.stage.scanning>0.
	var id="spot:"+e.id
	var optional=e.role=="extra"
	if pos.x<-72 or pos.x>W+72: return
	var c=DIM if seen else (SUN if not optional else PAPER)
	if e.role=="bench": c=LIT if g.street.ready(g.s.walk) else DIM
	var radius=17.5 if e.plain else (9. if optional else 13.)
	var shift=46 if e.role=="talk" else 75 if e.role=="item" else 62 if e.role=="extra" else 18
	var centre=pos-Vector2(0,shift)
	var x=centre.x
	var y=centre.y
	var hot=hit(id,x-42,y-35,84,shift+79)
	if e.role=="talk":
		g.hots.append([id,Rect2(x-78,y+28,156,531)])
	elif e.role in ["bench","tune"]:
		g.hots.append([id,Rect2(pos-Vector2(116,81),Vector2(232,165))])
	if optional and not (u or hot or seen):
		var glint=sin(g.time*2.7)*2. if g.cfg.motion else .0
		disc(pos.x,pos.y,7,fade(DEEP,.65))
		dia(pos.x,pos.y,5+glint,fade(LIT,.86))
		return
	if e.role=="door" or e.role=="bench": c=MINT if (e.role=="door" or g.street.ready(g.s.walk)) else DIM
	var show=(hot or u or not seen and e.plain) and not (e.role=="tune" and g.street.craft.playback>=0.)
	if not show and seen: radius=7.
	if hot: c=LIT
	var glow=1.+sin(g.time*3.3)*.08 if g.cfg.motion and not seen else 1.
	if not e.plain: ln(x,y,x,pos.y-12,fade(DEEP,.79),3.8)
	if not e.plain: ln(x,y,x,pos.y-12,c,1.25)
	disc(x,y,radius+4,fade(DEEP,.88))
	circle(x,y,radius*glow,c,2.)
	if seen:
		ln(x-5,y,x-1,y+4,c,1.8)
		ln(x-1,y+4,x+5,y-4,c,1.8)
	elif e.role=="talk":
		for d in [-6,0,6]: disc(x+d,y,1.72,c)
	elif e.role=="door": arrow(x,y,c,.76)
	else: dia(x,y,6,c)
	if not show: return
	var label=e.name
	if optional and not hot and not seen: label="留意"
	var w=maxf(108.,measure(label,18,"bold")+34)
	var boxx=clampf(x-w*.5,15.,W-w-15)
	var boxy=clampf(y-59,94,710)
	if e.role=="bench" and not g.street.ready(g.s.walk):
		label="等候试摆"
		w=maxf(w,129)
	rect(boxx,boxy,w,35,fade(DEEP,.91))
	rect(boxx,boxy,3,35,c)
	center(label,boxx,boxy+24,w,18,c,"bold")
	hit(id,boxx,boxy,w,35)

func nav(a,p,field):
	var s=g.s
	gradient(0,745,W,154,fade(DEEP,0.),fade(DEEP,.82))
	rect(0,822,W,78,fade(DEEP,.91))
	for k in range(3):
		var l=182+k*412
		var x=l+412*fposmod(s.stage_x*3.,1.)
		var here=clampi(int(s.stage_x*3.),0,2)==k
		ln(l,819,l+396,819,fade(LINE,.85),3)
		if here:
			ln(l,819,l+396,819,SWATCH[k],2)
			dia(x,819,7,SWATCH[k])
		var mark=a.people[k].landmark
		fit(mark,l,864,114,18,SWATCH[k] if here else DIM,"bold")
		if hit("walk_go:"+str(k),l,837,114,45): ln(l,875,l+68,875,SWATCH[k],2.)
		if p.step=="return":
			var recall=a.vol==8 and k==1
			fit(a.people[k].icon+("    /    另作安排" if k==p.missing else "    /    已留下"),l+120,864,149 if recall else 255,18,DIM if k==p.missing else SWATCH[k])
			if recall:
				var live=g.street.craft.playback>=0.
				pill("spot:tune1","停下" if live else "回听试奏",l+277,838,118,43,live,true,17)
			continue
		for j in range(3):
			var e=field.spots[k*3+j]
			var seen=e.id in s.temp.seen
			var hot=hit("spot:"+e.id,l+111+j*92,833,86,52)
			var c=LIT if hot else (DIM if seen else SUN if j!=2 else PAPER)
			var label=["交谈","试用","细看"][j]
			rect(l+111+j*92,838,86,41,fade(c,.17 if hot else .054))
			dia(l+125+j*92,859,4.6,c,not seen)
			fit(label,l+139+j*92,865,54,17,c)
	if p.step=="return":
		pill("spot:door2","离开长廊",1419,837,153,45,true)
		return
	pill("scan","扫视    Q",32,837,122,45)
	pill("spot:bench1",("回到凹窗" if g.street.current().map.get("bay",1)==0 else "回到中段") if g.street.ready(p) else "试用台",1426,837,142,45,g.street.ready(p))
	pill("walk_back","返回主案",1428,103,139,38,false,true,16)
	if not g.text_hidden:
		var x=68
		gradient(x-17,99,393,48,fade(DEEP,.86),fade(DEEP,0.),true)
		txt("交谈  %d/3      实物  %d/3      细节  %d/3"%[p.people.size(),p.objects.size(),p.extras.size()],x,130,19,PAPER,"bold")

func draw_field():
	var s=g.s
	var p=s.walk
	var a=g.street.current()
	var stage=g.stage
	var r=world_rect(stage.camera)
	var t=g.time
	var w=r.size.x/3.
	hit("floor",0,100,W,723)
	for i in range(3):
		var l=r.position.x+i*w
		if l+w<.0 or l>W: continue
		paint_scene(a,p,i,Rect2(l,ROOF,w,FLOOR),true,t)
		if i>0:
			gradient(l-19,0,19,714,fade(DEEP,0.),fade(DEEP,.53),true)
			gradient(l,0,19,714,fade(DEEP,.53),fade(DEEP,0.),true)
	if g.cfg.motion and stage.beam>0:
		var q=1.-stage.beam
		gradient(W*q-130,0,130,H,fade(MINT,0.),fade(MINT,.052),true)
	var foot=r.position+Vector2(s.stage_x,a.map.floor)*r.size
	shadow(foot.x,foot.y,179.)
	if stage.target>=0.:
		var to=Vector2(r.position.x+r.size.x*stage.target,foot.y)
		if to.x>=32 and to.x<=W-32:
			g.draw_set_transform(to,.0,Vector2(1.,.38))
			circle(0,0,32,MINT,2.)
			circle(0,0,22,fade(LIT,.73))
			g.draw_set_transform(Vector2.ZERO)
	stage.puppet.draw_actor(foot,FLOOR*.552,Color("e9eef9") if a.vol in [1,2,7] else Color.WHITE,g.cfg.motion)
	if a.vol==1:
		for n in range(6):
			var x=r.position.x*1.105+102+n*1185
			if x>-128 and x<W+128: rim(x,118+(n%3)*33,1.33+(n%2)*.28,t,n%3!=0)
	var field=g.street.field_data()
	for e in field.spots:
		walk_marker(e,r.position+Vector2(e.at[0],e.at[1])*r.size,e.id in s.temp.seen)
	nav(a,p,field)


func score_detail(v):
	var a=g.street.rows.get(v.at,{})
	if a.is_empty(): return
	txt("街灯    /    "+a.title,853,254,23,MINT,"bold")
	txt("引路人",855,305,17,DIM)
	txt("手动选择前的偏好",1024,305,17,DIM)
	txt("换个方向的概率",1280,305,17,DIM)
	for k in range(3):
		var y=349+k*52
		var c=SUN if v.choice==k else PALE
		if v.choice==k: dia(842,y-6,5,SUN)
		txt(a.people[k].name,855,y,21,c,"bold")
		for j in range(2):
			var x=[1026,1279][j]
			var frac=v.score[k] if j==0 else v.novelty[k]
			ln(x,y-5,x+129,y-5,LINE,5.)
			ln(x,y-5,x+129*frac,y-5,c if j==0 else MINT,5.2)
			fit("%.1f%%"%(frac*100),x+143,y,72,17,DIM,"mono")
	fit("已选  "+v.label+"    /    "+g.street.METHODS[v.method]+"    ·    此前手选 %d 次"%v.manual_count,851,511,629,20,SUN,"bold")
	para("左列是当时三种邀请的相对偏好。右列给较少遇见的类型更多机会。你能自由改选。系统代选不会被记作你的意愿。",851,555,610,20,31,PALE,"ui",3)
	fit("本次修正权重 %.1f%%    /    旧习惯随手选逐渐减弱。"%(v.weight*100),851,753,623,17,DIM)

func banner(a,p):
	var art=g.street.art_id(p.proposal if p.proposal>=0 else 1)
	photo(art,Rect2(0,0,W,H),Color("aba5b7"),1.01)
	gradient(0,0,W,462,fade(DEEP,.98),fade(DEEP,.29))
	gradient(0,411,W,H-411,fade(DEEP,.28),fade(DEEP,.99))
	txt("街 灯     /     %02d      ·      "%a.vol+a.place+"    "+a.when,98,135,20,SUN,"bold")
	fit(a.title,93,208,602,48,PAPER,"title")
	para(a.lead,712,157,767,22,36,PAPER,"ui",2)
	for i in range(3):
		var h=a.people[i]
		var x=104+i*470.
		var y=253.
		var w=451.
		var hot=hit("walk_host:"+str(i),x,y,w,380)
		var lit=i==p.proposal or hot
		var c=SWATCH[i]
		var entry=1.-exp(-g.street.clock*6.6) if g.cfg.motion else 1.
		if lit: y-=6.
		photo(g.street.art_id(i),Rect2(x,y,w,380),Color("eee4e2") if lit else Color("b7b6c8"),1.09)
		var atlas="residents"+str(a.vol)
		var d=g.stage.portrait_info(h.name,"calm")
		if d.size()>=2:
			var height=348.
			var width=height*d[1].size.x/d[1].size.y
			image_part(atlas,d[1],Rect2(x+w-width+7,y+11.+16.*(1.-entry),width,height),Color.WHITE if lit else Color("d2d3e1"))
		gradient(x,y,183,324,fade(DEEP,.88),fade(DEEP,0.),true)
		gradient(x,y+122,w,258,fade(DEEP,0.),fade(DEEP,.99))
		rect(x,y+319,w,61,fade(DEEP,.8))
		corner(x,y,w,380,c if lit else fade(PAPER,.37),22,2.6)
		txt("0"+str(i+1),x+23,y+47,23,c,"mono")
		txt(h.landmark,x+22,y+85,21,PAPER,"bold")
		token(i,x+81,y+188,127,116)
		fit(h.name,x+24,y+280,w-43,29,PAPER,"heading")
		fit(h.role,x+25,y+309,w-38,17,c,"ui")
		fit(h.wish,x+26,y+357,w-43,19,PAPER,"bold")
		if i==p.proposal:
			rect(x,y+375,w,5,c)
			dia(x+w-34,y+34,19,DEEP)
			dia(x+w-34,y+34,10,c)
		if p.explain:
			rect(x+15,y+108,w-30,142,fade(DEEP,.964))
			fit(g.routes.director.NAMES[int(h.policy)],x+36,y+144,w-70,20,c,"bold")
			fit("偏好      %4.1f%%"%(p.chart.score[i]*100),x+36,y+188,203,19,PALE)
			fit("探索      %4.1f%%"%(p.chart.novelty[i]*100),x+36,y+223,203,19,PALE)
			for j in range(2):
				var fraction=p.chart.score[i] if j==0 else p.chart.novelty[i]
				ln(x+204,y+181+35*j,x+399,y+181+35*j,LINE,5)
				ln(x+204,y+181+35*j,x+204+195*fraction,y+181+35*j,c,5)
	pill("walk_decline","暂时不去",105,763,182,57)
	pill("walk_explain","收起分数" if p.explain else "怎么看我",300,763,175,57)
	pill("walk_prefer","顺着习惯",594,763,186,57,p.method=="prefer")
	pill("walk_explore","换个方向",792,763,185,57,p.method=="explore")
	var picked=p.proposal>=0
	pill("walk_start","见"+a.people[p.proposal].name+"      ›" if picked else "先选引路人",1129,758,362,68,true,picked,23)
	if p.explain:
		fit("偏好参考这份档案之前的 %d 次手选。探索会照顾较少遇见的类型，每次散步只抽一次。两种推荐都可以改。"%p.chart.manual_count,104,700,1386,20,LIT)
	elif picked:
		fit(g.street.METHODS[p.method]+"    /    先遇到"+a.people[p.proposal].name+"。稍后仍能决定留下哪两样。",104,700,1386,21,INLAY)
	else:
		fit("点一位街坊亲自决定。也可以按之前的偏好推荐，或让系统试着找一位平日较少遇到的人。",106,700,1386,20,PALE)

func decision(a,p):
	var h=a.people[p.missing]
	photo(g.street.art_id(p.missing),Rect2(0,0,W,H))
	gradient(0,0,W,H,fade(DEEP,.46),fade(DEEP,.99),true)
	g.stage.portrait(h.name,"focus",385,true,1.01,923)
	gradient(0,654,738,246,fade(DEEP,0.),fade(DEEP,.77))
	var x=747.
	fit("抉 择    /    "+a.crossings[str(p.host)+str(p.missing)].title,x,205,720,23,INLAY,"bold")
	fit(h.name,x,282,710,47,PAPER,"title")
	para(h.ask,x,350,698,26,40,PAPER,"heading",3)
	for i in range(2):
		var tag="walk_reply:"+str(i)
		var y=465+i*105
		var hot=hit(tag,x,y,721,88)
		var c=INK if hot else PAPER
		rect(x,y,721,88,LIT if hot else fade(DARK,.92))
		rect(x,y,4,88,INK if hot else SWATCH[i])
		txt("0"+str(i+1),x+29,y+52,20,c,"mono")
		fit(h.actions[i].label,x+109,y+53,520,23,c,"bold")
		arrow(x+674,y+45,c)
	fit("今夜留下     "+a.people[p.board.slots[0]].icon+"   /   "+a.people[p.board.slots[1]].icon,x,729,693,21,MINT,"bold")
	if p.missing in p.extras: fit("你还看过    "+h.extra,x,781,691,18,PALE)

func draw():
	var a=g.street.current()
	var p=g.s.walk
	match p.step:
		"invite": banner(a,p)
		"withdraw":
			photo(g.street.art_id(p.place),Rect2(0,0,W,H),Color("534e54"))
			rect(294,259,1013,358,fade(DEEP,.945))
			corner(294,259,1013,358,SUN,23)
			center("先回去吗？",300,360,1000,34,PAPER,"heading")
			center("保留见过的人和谈话记录。这一趟不会留下作品。",300,427,1000,22,PALE)
			pill("walk_abandon","先回去",486,493,291,60)
			pill("walk_continue","继续散步",810,493,291,60,true)
		"resolve": decision(a,p)
		_: g.street.craft.draw()
