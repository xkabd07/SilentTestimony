extends "res://ui/ink.gd"
# One kitchen, one delivery shaft. Keep its position across reverse shots.
# The working surface, not yesterday's speaker, is the subject of inserts.
const M="孟小芦"
const T="唐禾柄"
const S="施庭树"
const A="敖添雁"
const HOME="homeport"
const SHOP="threadatelier25"
const SOUP="souparcade25"
const WASH="washvault25"
const ROOM_LOCUS={"a":.29,"a0":.43,"a1":.12,"a00":.474,"a01":.57,"a10":.832,"a11":.615}

func at_fold(s):
	return s.key=="mail2_a" and s.line in [4,8,9,10]

func serve(s):
	return s.bg==SOUP and s.chapter=="019" and s.line==4 and g.flow.active().type=="postal"

func serve_caption(s,sz):
	gradient(0,206,645,316,fade(DEEP,.93),fade(DEEP,.79),true)
	gradient(645,206,154,316,fade(DEEP,.79),fade(DEEP,.0),true)
	ln(106,285,156,285,SUN,3.)
	para(s.quote,106,346,530,sz,42,PAPER,"serif",4,int(g.flow.visible))
	if g.flow.visible>=s.quote.length():dia(628,477,6,MINT,false)

func caption(s,sz):
	var x=996.
	gradient(715,407,455,405,fade(DEEP,0.),fade(DEEP,.87),true)
	rect(1170,407,430,405,fade(DEEP,.87))
	if s.who!="n":fit(g.flow.names.get(s.who,s.who),x,511,355,25,SUN,"heading")
	ln(x,541,1496,541,fade(MINT,.51),1.6)
	para(s.quote,x,594,493,sz,42,PAPER,"serif",5,int(g.flow.visible))
	if g.flow.visible>=s.quote.length():dia(1495,789,6,MINT,false)

func room(id,center_x,zoom=1.,center_y=.5,shade=1.):
	var texture=g.tex(id)
	var sz=texture.get_size()
	var t=g.time if g.cfg.motion else 3.
	var m=maxf(W/sz.x,H/sz.y)*zoom
	var w=sz.x*m
	var h=sz.y*m
	var corner=Vector2(clampf(.5*W-center_x*w,W-w,0.),clampf(.5*H-center_y*h,H-h,0.))
	draw_tex(id,corner.x,corner.y,w,h,Color(shade,shade,shade,1.))
	var area=Rect2(corner,Vector2(w,h))
	if id==WASH:
		var s=g.s
		if g.cfg.motion:
			g.stage.layer.wavelets(area,t,Vector2(.471,.493),Vector2(.113,.055),Color("ffc37a"),14)
			g.stage.layer.glow(area,t,.423,.873,Color("9dffdf"),.078,1.7)
			var u=fposmod(t*.17,1.)
			var beam=corner.y+(.50+.238*smoothstep(.0,1.,u))*h
			ln(corner.x+w*.089,beam,corner.x+w*.30,beam,fade(MINT,sin(PI*u)*.7),2.3)
		if s.get("mode","")=="talk" and g.flow.active().type=="postal" and s.line==0 and not g.text_hidden:
			var m0=corner+area.size*Vector2(.19,.267)
			var k=smoothstep(.0,1.25,g.flow.char_time) if g.cfg.motion else 1.
			rect(m0.x-229,m0.y-51,458,116,fade(DEEP,.82))
			center("封存中     /     %02d     ·     5.76 kg"%floori(24.*k),m0.x-220,m0.y-12,440,21,MINT,"bold")
			for i in 24:
				var p=m0+Vector2(-176+32*(i%12),15+21*floori(i/12.))
				if i<floori(24.*k):center("%02d"%[i+1],p.x-14,p.y+6,28,16,MINT if i<16 else SUN,"mono")
				else:dia(p.x,p.y,4.,MINT if i<16 else SUN,false)
	if id==SHOP and zoom>=1.50 and g.s.get("mode","")=="talk" and g.s.get("key","")=="mail2_a00" and g.s.line==4:
		var done=smoothstep(.2,1.61,g.flow.char_time) if g.cfg.motion else 1.
		var at=corner+area.size*Vector2(.473,.561)
		var beam=at.y+43.+done*233.
		ln(at.x-562,beam,at.x+561,beam,fade(MINT,.8),2.)
		if not g.text_hidden:
			for col in 2:
				var place=at.x-270.+col*540.
				rect(place-144,at.y-37,288,58,fade(DEEP,.886))
				center(("织标   %02d     /     A 批"%[15+col] if done>.9 else "复验   %02d    /    04"%[3+col]),place-144,at.y+1,288,22,MINT,"bold")
	if not g.cfg.motion:return
	if id==SHOP:
		g.stage.layer.wavelets(area,t,Vector2(.515,.474),Vector2(.20,.027),Color("fcc391"),18)
		g.stage.layer.passing(area,t,.335,.719,.405,Color("faffff"),14.,1.35)
	if id==SOUP:
		for xy in [Vector2(.225,.515),Vector2(.681,.522)]:g.stage.steam(corner+area.size*xy)
		g.stage.layer.wavelets(area,t,Vector2(.905,.50),Vector2(.126,.021),Color("ffd18a"),21)
	if id in [SOUP,SHOP]:
		var sensor=Vector2(.545,.446) if id==SOUP else Vector2(.103,.539)
		var half=area.size.x*(.044 if id==SOUP else .066)
		var p=corner+area.size*sensor
		var u=fposmod(t*.37,1.)
		p.y+=h*.096*smoothstep(.02,1.,u)
		var ink=sin(PI*u)
		ln(p.x-half,p.y,p.x+half,p.y,fade(MINT,.24*ink),8.*m)
		ln(p.x-half,p.y,p.x+half,p.y,fade(PAPER,.9*ink),1.8*m)

func scene(s,b,choose=false):
	var node=b.tailor25
	var x0=ROOM_LOCUS[node]
	if choose:
		room(s.bg,x0,1.16,.53,.63)
		var lead={"a10":S,"a11":A,"a01":T}.get(node,M)
		g.stage.portrait(lead,"calm" if lead!=M else "soft",382.,true,1.025,931.)
		return
	var i=int(s.line)
	var intro=b.type=="talk" and not s.key.ends_with("_end")
	var reading=b.type=="postal"
	var epilogue=s.key.ends_with("_end")
	var person=s.who
	var mood=s.mood
	var wide=person=="n"
	var part=smoothstep(.0,1.8,g.flow.char_time) if g.cfg.motion else 1.
	if serve(s):
		photo("soupseat25",Rect2(0,0,W,H))
		g.stage.steam(Vector2(265.,587.))
		g.stage.steam(Vector2(299.,603.))
		return
	if at_fold(s):
		var zoom=1.008 if i==4 else 1.032
		var bias=Vector2(.36,.79)
		photo("selvedge25",Rect2(0,0,W,H),Color.WHITE,zoom,bias)
		if g.cfg.motion and i==10:
			var y=807.-118.*part
			ln(44.,y,1532.,y,fade(MINT,.51*sin(PI*part)),7.)
			ln(50.,y,1530.,y,fade(PAPER,.96*sin(PI*part)),1.6)
		return
	if wide:
		if intro and i==0:
			room(s.bg,x0,1.+.027*part)
			return
		if node=="a0" and intro and i==8:person=S
		elif node=="a1" and intro and i==8:person=S;mood="focus"
		elif node=="a10" and intro and i==5:
			room(SHOP,.863,1.62,.67)
			return
		elif node=="a11" and intro and i==7:person=T
		elif node=="a11" and intro and i==4:person=S;mood="focus"
		elif node=="a10" and epilogue and "捋平" in s.quote:person=S;mood="focus"
		elif node=="a00" and epilogue and i==3:person=S;mood="focus"
		elif node=="a" and reading and i==0:person=M;mood="soft"
		else:
			if s.bg==SOUP:
				var counter=(i==0 and reading) or "汤" in s.quote
				room(SOUP,.278 if counter else .54,1.72+.036*part,.552 if counter else .482)
			elif s.bg==WASH:room(WASH,.214,1.46+.017*part,.51)
			elif s.bg==SHOP:
				var close_x=.484 if node in ["a00","a11"] else .842
				room(SHOP,close_x,1.53+.022*part,.663)
			else:room(HOME,.34,1.21,.46)
			return
	var left=person in ["b",S] or person==A and mood!="focus"
	if intro and person==M and node in ["a","a0","a1","a00","a10"]:mood="calm"
	if intro and person==T and node in ["a0","a00"]:mood="focus"
	var look=1. if left else -1.
	var away=(person==M and node=="a1") or (person==T and i==2 and intro)
	var z=1.23 if not away else 1.11
	room(s.bg,x0-.114*look,z,.536,.72 if person in ["b","j"] else .812)
	var cx=(545. if left else 1055.)
	if person=="b" and s.bg==HOME and mood=="focus":cx=991.
	if person=="j":cx=924.
	if s.bg==WASH and left:cx=750.
	if person==M and (reading or epilogue or b.type=="choice"):
		if mood!="focus" or epilogue:mood="soft"
	if person==S and (reading or epilogue) and mood=="soft":mood="calm"
	var close=1.116 if intro and (i in [2,5,7] or s.bg==HOME and i==1) else 1.025
	if close>1.1:cx=lerpf(cx,800.,.385)
	g.stage.portrait(person,mood,cx,true,close,935. if close>1.1 else 919.)
