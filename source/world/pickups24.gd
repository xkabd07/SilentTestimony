extends "res://ui/ink.gd"
# Blocking is a pure function of the current line, including on re-entry
# from the gallery or a save. Never award clues from the direction pass.
func render(reel,s,i,t):
	if s.chapter=="100" and s.loc=="旧港区 · 合住后的夜晚":
		if i==6:
			reel.cut("quiet23",2,1.014,.28,.62)
			if g.cfg.motion:
				g.stage.layer.wavelets(Rect2(0,0,W,H),g.time,Vector2(.328,.507),Vector2(.118,.076),Color("ffa76e"),15)
				rect(0,0,W,H,fade(Color("11194f"),.27*smoothstep(1.45,2.07,t)))
			return true
		if i==7:
			reel.cut("quiet23",3)
			if g.cfg.motion:g.stage.layer.passing(Rect2(0,0,W,H),g.time,.108,.23,.68,Color("ffa45b"),16.,.6)
			return true
	if s.chapter!="001":return false
	if s.key=="room_egg" and s.get("annex",{}).get("id")==2:
		# The two fish cels share precisely the same support. A hard shadow
		# travels across the glaze as Tan moves his glove across the light.
		if i==1 or i==2 or i==5:reel.cut("sidelight24",2,1.125,.82,.35)
		elif i==3:reel.cut("sidelight24",3,1.04,.53,.44)
		else:
			var bright=1.
			if g.cfg.motion:
				if i==0:bright=smoothstep(.32,1.41,t)
				else:bright=1.-smoothstep(.13,.58,t)+smoothstep(1.32,1.91,t)
			reel.cut("sidelight24",0)
			var edge=W*(1.-bright)
			if edge<W-1:
				var tex=g.tex("sidelight24")
				var w=floorf(tex.get_width()*.5)
				var h=floorf(tex.get_height()*.5)
				image_part("sidelight24",Rect2(w+3.+(w-6.)*edge/W,3.,(w-6.)*bright,h-6.),Rect2(edge,0.,W-edge,H))
		return true
	if s.key=="room_egg" and s.get("annex",{}).get("id")==3:
		reel.cut("quiet23",0 if i<3 else 1)
		return true
	if s.shot=="echocg3":
		reel.cut("quiet23",0 if i<=4 or i>=7 else 1)
		return true
	match s.key:
		"visitor":
			# The close-up comes before the question. No later document is
			# held up to the camera while Lu is still getting to his feet.
			if i==0:
				reel.cut("civic23",2)
			elif i==1:
				reel.cut("witness23",2,1.08,.64,.70)
			elif i in [10,11]:
				reel.cut("witness23",3)
			elif i in [3,5,6,8,9]:
				photo("lureno",Rect2(0,0,W,H),Color.WHITE,1.31,Vector2(.015,.09))
				g.stage.acting.in_shot("lurecord",1.31,Vector2(.015,.09),t)
			else:return false
			return true
		"keeper":
			if i<=1:
				reel.cut("witness23",0)
				return true
		"keeper_kind","keeper_hard":
			if i==1:
				reel.cut("witness23",1)
				return true
		"after_lu","writes_ok":
			var index=0
			if s.key=="after_lu":
				if i==0:index=0 if t<1.68 else 1
				elif i in [1,2]:index=2
				elif i==3:index=3
				else:index=0
			else:index=[2,3,0,2,3,2,0][clampi(i,0,6)]
			reel.cut("return24",index)
			if index!=1:reel.glass(g.time)
			if index==1:
				var pulse=smoothstep(1.70,2.43,t)
				g.draw_set_transform(Vector2(494.,665.),.20,Vector2(1.,.41))
				circle(0,0,25.+121.*pulse,fade(SUN,.74*(1.-pulse)),3.)
				g.draw_set_transform(Vector2.ZERO)
			return true
		"registry":
			private_call(s,i,t)
			return true
		"morning":
			if i==4:
				reel.cut("near23",0)
				return true
		"closing":
			if i>=4:
				last_note(i,t)
				return true
	# A successful challenge gets its own reaction shot, even though
	# the continuation in the case runner has a blank dialogue key.
	if g.flow.active().get("type","")=="cross":
		var who=g.flow.active().get("who","")
		if who=="w" and s.after=="next" and i<=2:
			reel.cut("witness23",1 if i!=1 else 0)
			return true
	return false

func private_call(s,i,t):
	# Registry has been compared. Only now may the common code be read.
	if i<3:
		photo("readingbow22",Rect2(0,0,W,H),Color.WHITE,1.065,Vector2(.5,.64))
		gradient(0,40,W,541,fade(Color("08193b"),.02),fade(Color("050f2a"),.71))
		for k in range(2):
			var y=294+161*k
			txt("进港站" if k==0 else "核验室",355,y,25,PALE,"bold")
			txt("W-7-0311-442",587,y+5,41,MINT if k==0 else SUN,"mono")
			txt("在册",1118,y,24,PAPER)
		if i==2:
			ln(410,529,1190,529,fade(PALE,.47),1.)
			center("六年前的附注　 /　 建议人工复核",344,592,907,24,SUN,"heading")
		return
	if i==3 and (t<1.17 or not g.cfg.motion):
		photo("behindear",Rect2(0,0,W,H),Color.WHITE,1.075,Vector2(.53,.34))
		return
	photo("sling23",Rect2(0,0,W,H),Color("6a71a0"),1.11,Vector2(.68,.45))
	gradient(0,0,1027,H,fade(DEEP,.90),fade(DEEP,.0),true)
	var talking=s.who=="t"
	var answered=i>=4 or t>1.6
	txt("望津旧港    /    私人通话",132,236,20,LIT,"bold")
	txt("谭峻",128,340,61,PAPER,"heading")
	txt("已接通" if answered else "呼入",318,334,23,MINT)
	# Local pickup indicator, decorative, never a claimed voice recording.
	for n in 67:
		var u=n/66.
		var a=sin(u*PI)
		var size=3.+a*(4.+sin(u*17.)*2.)
		if talking and g.flow.visible<s.quote.length() and g.cfg.motion:
			size+=a*(12.+8.*cos(t*15.-u*23.)+12.*sin(t*17.+u*81.))
		rect(134+n*7,437-size,3,size*2.,MINT if talking else DIM)
	txt("治安署    /    值班席",135,546,22,PALE)
	if i>=5:txt("冷备调阅    ·    预计至少三天",135,601,24,SUN,"bold")

func last_note(i,t):
	photo("waterleaf20",Rect2(0,0,W,H),Color.WHITE,1.063,Vector2(.81,.51))
	var ink=Color("43334a")
	txt("B-114   04:40",704,273,40,ink,"mono")
	if i>=5:
		var n=clampi(floori(t*3.8),0,3) if g.cfg.motion else 3
		txt("谁在场".left(n),708,362,39,ink,"serif")
		if n==3:ln(712,383,712.+184.*smoothstep(.83,1.14,t),378,fade(ink,.73),2.)
