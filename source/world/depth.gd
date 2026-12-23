extends "res://ui/ink.gd"
# Motion layers use world coordinates. Empty window cells in the transparent carriage
# and front portals at the rail platform are occluders, not black overlays.
func through_glass(t,shade):
	var frame_t=t if g.cfg.motion else .0
	var tremor=sin(frame_t*8.7)*.41+sin(frame_t*2.17)*.65
	var shift=fposmod(t*18.,2265.)
	var y=-142+tremor
	# The same two cables remain visible for several seconds through the side opening.
	for i in range(2): draw_tex("coast",-204.-shift+2264.*i,y,2266,809,shade)
	var barrier=Color("303660")*shade
	rect(0,488+tremor,W,17,barrier)
	rect(0,486+tremor,W,3,Color("e99475")*shade)
	for k in range(10):
		var xx=fposmod(k*218.-t*271.,2180.)-101.
		poly([Vector2(xx,486),Vector2(xx+37,486),Vector2(xx+4,552),Vector2(xx-33,552)],barrier)
	for i in range(3):
		var x=fposmod(i*935.-t*749.+470.,2805.)-340.
		var c=Color("202948")*shade
		rect(x,0,28,619,c)
		rect(x,0,4,619,Color("686482")*shade)
		rect(x+30,0,4,619,c)
		rect(x-5,394,44,23,c)
		rect(x-6,402,45,5,Color("fac983")*shade)
		ln(x+22,1,x+154,129,c,15.)
	ln(0,222+tremor,W,222+tremor,fade(barrier,.47),2.)
	ln(0,243+tremor,W,243+tremor,fade(barrier,.41),1.)
	poly([Vector2(354,62),Vector2(602,62),Vector2(302,610),Vector2(56,610)],fade(PAPER,.07))
	poly([Vector2(643,71),Vector2(670,71),Vector2(370,620),Vector2(343,620)],fade(PAPER,.11))
	for k in range(71):
		var f=fposmod(k*.619,1.)
		var size=1.2+2.6*f*f
		var a=fposmod(k*.431+t*(.078+f*.18),1.)
		var px=fposmod(k*186.2+a*a*51.-a*7.,1581.)
		var py=53+534*a*a
		ln(px,py,px-size*.83,py-25*a,fade(PAPER,.21),1.)
		disc(px,py,size,fade(Color("34396d"),.42))
		disc(px-1,py+1,.7*size,fade(PAPER,.63))
		disc(px-.6,py-1,.36*size,PAPER)
	draw_tex("skyseat22",-40,-21.+tremor*.92,W+80,H+45,shade)
	var streak=fposmod(t*715.,2580.)-650.
	gradient(streak,0,152,H,fade(SUN,0),fade(SUN,.14),true)
	gradient(streak+152,0,75,H,fade(SUN,.14),fade(SUN,0),true)

func railway(t,r,shade):
	if not g.cfg.motion: return
	var u=fposmod(t,24.5)
	var a=r.position+r.size*Vector2(.169,.427)
	var b=r.position+r.size*Vector2(.275,.197)
	var pulse=.65+.34*sin(t*3.)
	disc(a.x,a.y,r.size.y*.014,fade(MINT,pulse*.41))
	disc(a.x,a.y,r.size.y*.028,fade(MINT,pulse*.23))
	disc(b.x,b.y,3.1,fade(RED,pulse*.84))
	if u>5.63: return
	var tx=g.tex("harborrail")
	if not tx: return
	var w=1.65*r.size.y
	var h=w*tx.get_height()/tx.get_width()
	var x=lerpf(r.end.x+.09*r.size.x,r.position.x-w,(u+.66)/6.21)
	var y=r.position.y+r.size.y*.775-h*.907
	# The platform has an open foreground. Cutting a passing vehicle to
	# the horizon posts removes the front or rear in the middle of a shot.
	var left=0.
	var edge=W
	var area=Rect2(x,y,w,h)
	var vis=area.intersection(Rect2(left,y,edge-left,h))
	if vis.size.x<1.: return
	var offset=(vis.position.x-x)/w*tx.get_width()
	var width=vis.size.x/w*tx.get_width()
	rect(vis.position.x,area.position.y+h*.879,vis.size.x,9,fade(DEEP,.58))
	g.draw_texture_rect_region(tx,vis,Rect2(offset,0.,width,tx.get_height()),shade*Color("d0d9e6"),false,true)
	# Restore the signal over the moving car using the matching plate at the same scale.
	var sig=Rect2(.156,.302,.036,.42)
	var tex=g.tex("harbor")
	if tex:
		g.draw_texture_rect_region(tex,Rect2(r.position+sig.position*r.size,sig.size*r.size),Rect2(sig.position*tex.get_size(),sig.size*tex.get_size()),shade,false,true)

func shutters(t):
	if t<0 or t>=1.22: return
	var d=smoothstep(.12,1.22,t)
	var w=804.*(1.-d)
	for i in range(2):
		var right_side=i==1
		var x=1600-w if right_side else 0.
		rect(x,0,w,900,Color("293249"))
		gradient(x,0,w,900,fade(Color("5a759a"),.68),fade(Color("5a759a"),.0),true)
		rect(x if right_side else x+w-11.,0,10.,900,Color("7789a3"))
		for row in [178,190,583,732]:
			rect(x,row,w,3,Color("202941"))
			rect(x,row+3,w,2,Color("4c5e80"))
		var z=x+74 if right_side else x+w-98.
		rect(z,362,21,165,DEEP)
		rect(z+4,366,13,157,Color("a4b8c5"))
		var m=x+148 if right_side else x+w-382
		rect(m,219,234,67,Color("121d32"))
		txt("B 2    /    1 1 4",m+31,262,21,LIT,"mono")

func street_flow(t,r):
	for i in range(26):
		var x=r.position.x+r.size.x*fposmod(i*.636+t*.021*(1.+.12*sin(i*.2)),1.)
		var y=r.position.y+r.size.y*(.13+.58*fposmod(i*.621+t*.054,1.))+13.*sin(t*3.55+i*6.283*.214)
		var s=3.+sin(i*2.)*1.4
		var a=t*1.68+i*7.4
		var p=Vector2(x,y)
		var v1=Vector2.RIGHT.rotated(a)*s
		var v2=Vector2.DOWN.rotated(a)*s*.61*maxf(.19,absf(sin(t*5.+i)))
		poly([p+v1,p+v2,p-v1,p-v2],fade(Color("f5c699"),.68))


# The slight side-to-side flutter follows roll. The stalk bends away from the fan.
func ginkgo(p,span,roll,strength):
	var tilt=.76*sin(roll*1.87)-.56
	g.draw_set_transform(p,tilt,Vector2(span*(.32+.68*absf(cos(roll))),span))
	var edge=fade(Color("bc7433"),.91*strength)
	var sun=fade(Color("ffd665"),strength)
	var shadow=fade(Color("e69e3c"),strength)
	ln(0.,0.,-.12,-.48,edge,.062)
	ln(-.12,-.48,.03,-.86,edge,.055)
	poly([Vector2.ZERO,Vector2(-1,.71),Vector2(-.84,.96),Vector2(-.45,1.15),Vector2(-.06,1.21),Vector2(.04,.77),Vector2(.2,1.14),Vector2(.58,1.05),Vector2(.87,.81),Vector2(.94,.60)],sun)
	poly([Vector2.ZERO,Vector2(.2,1.14),Vector2(.58,1.05),Vector2(.87,.81),Vector2(.94,.60)],shadow)
	g.draw_set_transform(Vector2.ZERO)


# Motion is registered to windows and functional props, including during camera travel.
func wavelets(r,t,uv,extent,c,count=16):
	var orig=r.position+r.size*uv
	for i in range(count):
		var p=orig+Vector2(fposmod(i*.137+.04*sin(t*1.4+i),1.),fposmod(i*.127,1.))*r.size*extent
		var amp=(1.+sin(t*(1.17+.13*(i%7))+i*.73))*.5
		var pad=r.size.y*(.002+.014*amp)
		ln(p.x-pad,p.y,p.x+pad,p.y,fade(c,.16+.32*amp),.8+amp*.98)

func glow(r,t,x,y,shade,span,freq=1.):
	var p=r.position+r.size*Vector2(x,y)
	var v=.7+.26*sin(t*freq)+.11*sin(t*freq*2.15)
	disc(p.x,p.y,r.size.y*span,fade(shade,.081*v))
	disc(p.x,p.y,r.size.y*span*.56,fade(shade,.102*v))
	disc(p.x,p.y,r.size.y*span*.26,fade(shade,.162*v))

func passing(r,t,y,xa,xb,tint1,period,speed=1.):
	var length=absf(xb-xa)*r.size.x
	var frac=clampf(fposmod(t,period)/period*speed,0,1.)
	var p=r.position+r.size*Vector2(lerpf(xa,xb,frac),y)
	var ww=minf(minf(frac,1.-frac)*length,12.)
	if ww<.4: return
	var tail=Vector2(ww*signf(xb-xa),1.54)
	ln(p.x-tail.x*2,p.y+tail.y,p.x,p.y,fade(tint1,.37),1.8)
	ln(p.x-tail.x*.55,p.y,p.x,p.y,tint1,2.65)
	disc(p.x,p.y,2.85,PALE)

func light_cycle(id,t,r):
	if id=="duo5":
		# Two-hole blue paper and single-hole glazed stoneware. The specular edge
		# belongs only to the latter. Keep the original drawer and metal fittings.
		var coord=r.size/Vector2(1860,846)
		for i in range(2):
			var p=r.position+Vector2(1330+7*i,512+25*i)*coord
			g.draw_set_transform(p,0.,coord*Vector2(1.,.355))
			disc(0,0,31.1,Color("332744"))
			disc(0,0,29.5,Color("658bc5") if i==0 else Color("aba3a5"))
			if i==0:
				for d in [-1,1]:
					disc(d*21,0,4.9,Color("d79b55"))
					disc(d*21,0,3.1,INK)
			else:
				disc(0,-15,4.9,SUN)
				disc(0,-15,3.45,INK)
				var spark=fade(PAPER,.72+.14*sin(t*1.8))
				g.draw_arc(Vector2.ZERO,24.8,.05,1.56,22,spark,3.,true)
				g.draw_arc(Vector2.ZERO,20.2,.38,1.19,21,spark,1.5,true)
			g.draw_set_transform(Vector2.ZERO)
	if not g.cfg.motion: return
	match id:
		"theatre1":
			wavelets(r,t,Vector2(.225,.46),Vector2(.096,.022),PAPER,15)
			passing(r,t,.17,.22,.676,LIT,13.4,1.1)
			glow(r,t,.623,.357,SUN,.026,2.31)
		"theatre2":
			passing(r,t,.381,.763,.829,MINT,6.85,1.36)
			wavelets(r,t,Vector2(.707,.392),Vector2(.204,.014),PAPER,12)
			glow(r,t,.091,.169,SUN,.074,2.07)
		"duo1":
			passing(r,t,.194,.088,.236,LIT,8.5,2.)
			passing(r,t+1.37,.163,.879,.692,PAPER,11.3,3.7)
		"duo2":
			g.stage.drizzle(Rect2(r.position+r.size*Vector2(.385,.17),r.size*Vector2(.29,.588)),117,.94,.87)
			wavelets(r,t,Vector2(.397,.652),Vector2(.264,.138),SUN,11)
			glow(r,t,.85,.441,Color("ffc584"),.084,1.67)
			for j in range(11):
				var a=fposmod(j*.831+t*.45,1.)
				var p=r.position+Vector2(.41+fposmod(.273*j,.235),.716+fposmod(.0349*j,.078))*r.size
				g.draw_set_transform(p,0.,Vector2(1.,.22))
				circle(0,0,2.+a*15,fade(LIT,(1.-a)*.34),1.3)
				g.draw_set_transform(Vector2.ZERO)
		"duo3":
			glow(r,t,.507,.367,SUN,.053,3.0)
			var o=r.position+r.size*Vector2(.954,.54)
			for i in range(17):
				var q=fposmod(t*.41+i*.156,1.)
				var p=o+Vector2(-.088*q,.044*i-.19)*r.size.y
				ln(p.x,p.y,p.x+10,p.y-.8,fade(LIT,.14*sin(q*PI)),.85)
		"duo4","garden":
			var is_yard=id=="garden"
			for i in range(15):
				var h=fposmod(t*(.13+.014*(i%3))+.417*i,1.)
				var x=.51+fposmod(i*.317+.124*h,.221) if not is_yard else fposmod(i*.136+.33*h,.93)
				var p=r.position+r.size*Vector2(x+.018*sin(h*10.+i),.13+h*.622)
				ginkgo(p,4.+float(i%4),h*8.3+i*2.17,.85*sin(h*PI))
			if not is_yard:
				g.stage.steam(r.position+r.size*Vector2(.827,.488))
		"duo5":
			glow(r,t,.961,.482,SUN,.073,2.5)
			var p=r.position+r.size*Vector2(.37,.251)
			for i in range(5):
				var h=fposmod(t*.5+.192*i,1.)
				var a=p+Vector2(-.107*h,.041*sin(t*2.3+i)+.014)*r.size
				ln(a.x,a.y,a.x+46*h,a.y+sin(h*1.46+i),fade(PALE,.26*sin(h*PI)),.85)
		"duo6":
			passing(r,t+2.12,.205,.891,.682,LIT,9.2,1.35)
			passing(r,t,.23,.187,.296,SUN,6.1,1.22)
			for i in range(28):
				var point=r.position+Vector2(.1+fposmod(i*.3261,.796),.154+fposmod(i*.83,.168))*r.size
				var a=.47+.38*sin(t*1.62+3.36*i)
				disc(point.x,point.y,.72+fmod(i*1.35,1.2),fade(PAPER,a))
			glow(r,t,.205,.522,LIT,.068,1.6)
		"rationbay25":
			g.stage.steam(r.position+r.size*Vector2(.894,.55))
			wavelets(r,t,Vector2(.534,.246),Vector2(.322,.013),SUN,9)
			for j in 5:
				var u=fposmod(t*(.74+.114*j)+j*.623,1.)
				var a=r.position+r.size*Vector2(.456+.01*j,.626+u*u*.171)
				ln(a.x,a.y,a.x+1,a.y+5.,fade(LIT,(1.-u*u)*.72),1.68)
		"duo7":
			g.stage.steam(r.position+r.size*Vector2(.886,.504))
			wavelets(r,t,Vector2(.315,.211),Vector2(.401,.02),PAPER)
			wavelets(r,t,Vector2(.308,.747),Vector2(.188,.04),SUN,11)
		"duo8":
			g.stage.drizzle(Rect2(r.position+r.size*Vector2(.854,.19),r.size*Vector2(.091,.512)),37,.81,.88)
			wavelets(r,t,Vector2(.857,.625),Vector2(.079,.105),LIT,8)
			glow(r,t,.423,.318,SUN,.095,1.7)
			# A sleeping cat on the landing. Four gentle whisker movements.
			var cat=r.position+r.size*Vector2(.115,.733)
			for j in range(2):
				for k in range(2):
					var d=1 if j==1 else -1
					var delta=(.5+sin(t*2.56))*(1.+k)
					ln(cat.x+d*9,cat.y+1+k*3,cat.x+d*(20+4*k),cat.y+delta+7*k-3,fade(Color("ffe7ae"),.79),.8)
		"fishglass","gazette":
			var glass=id=="fishglass"
			wavelets(r,t,Vector2(.019,.559),Vector2(.099 if glass else .15,.112),SUN,16)
			glow(r,t,.853 if glass else .584,.538 if glass else .555,SUN,.083,2.46)
			if glass:
				wavelets(r,t,Vector2(.91,.559),Vector2(.071,.127),LIT,12)
				glow(r,t,.509,.8,Color("46ccff"),.078,1.7)

