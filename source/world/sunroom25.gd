extends "res://ui/ink.gd"

const HALL="sunhall25"
const SHUT="sunoff25"
const BED="polarward25"
const SHEETS="sunsample25"
const CARDS="suntokens25"
const TECH="蒋木晴"
const SHIFT="汪荔阳"
const WHOLE=Rect2(0,0,W,H)

func sunset(t):
	# A single charge from the pole of the membrane, then a steady view.
	var light=smoothstep(.15,1.53,t) if g.cfg.motion else 1.
	if light<1.:photo(SHUT,WHOLE)
	if light>0.:photo(HALL,WHOLE,fade(Color.WHITE,light))
	if g.cfg.motion and light>=1.:
		g.stage.layer.wavelets(WHOLE,t,Vector2(.485,.639),Vector2(.109,.023),Color("ffd39b"),11)

func palm(t):
	var u=smoothstep(.07,2.7,t) if g.cfg.motion else 1.
	# The long edge almost touches the dialogue bar. Lift the insert slightly.
	photo("sunfour25",WHOLE,Color.WHITE,1.19-.066*u,Vector2(.48,.99))
	if g.cfg.motion:
		var beam=smoothstep(.14,1.68,t)
		g.stage.layer.glow(WHOLE,t,.294,.616,Color("ffad62"),beam*.063+.01,1.1)

func scene(s,b,choose=false):
	var node=b.sun25
	var i=int(s.line)
	var t=g.flow.char_time if g.cfg.motion else 3.
	var u=smoothstep(.0,2.6,t)
	var ending=s.key.ends_with("_end")
	var intro=b.type=="talk" and not ending
	var actor=s.who
	if choose:
		photo(s.bg,WHOLE,Color(.61,.65,.76),1.1,Vector2(.4,.64))
		g.stage.portrait(SHIFT if node in ["a","a10"] else TECH,"calm",376,true,1.,916.)
		return
	if actor in ["b","j"] and s.bg==BED:
		g.stage.directing.scene("testimony25",-1 if actor=="b" else -2,t,g.stage.scene_age)
		return
	if s.shot=="sunfour25":
		palm(t)
		return
	var wide=actor in ["n","s"]
	if node=="a" and intro:
		if i==0:
			sunset(t)
			return
		if i==3:
			photo(HALL,WHOLE,Color.WHITE,1.62+.027*u,Vector2(.992,.95))
			return
		if i in [8,9]:
			photo(HALL,WHOLE,Color.WHITE,2.07+.038*u,Vector2(.0,.946))
			return
	if wide:
		if s.bg=="sunstacks25":
			var archive_zoom=1.037 if i==0 else 1.485 if i==3 else 1.792
			photo(s.bg,WHOLE,Color.WHITE,archive_zoom+.024*u,Vector2(.853 if i==5 else .691,.591))
			return
		if s.bg=="suncommons25":
			if i==0:
				photo(s.bg,WHOLE)
				if g.cfg.motion:
					for x in [327.,474.]:g.stage.steam(Vector2(x,345))
			elif i==5 and s.get("mail",{}).get("mail3","")=="a101":
				photo(s.bg,WHOLE,Color.WHITE,2.42+.025*u,Vector2(.013,.461))
			else:photo(s.bg,WHOLE,Color.WHITE,1.89+.041*u,Vector2(.693,.61))
			return
		if s.bg==BED and (i==0 or ending):
			photo(BED,WHOLE,Color.WHITE,1.2+.024*u,Vector2(.47,.57))
			return
		if s.bg in [HALL,SHUT]:
			var gate=i==3 or "门" in s.quote
			var close=gate or i!=0 and "幕" not in s.quote
			photo(s.bg,WHOLE,Color.WHITE,(1.67 if close else 1.04)+.028*u,Vector2(.96 if gate else .145,.762))
			return
		if s.bg==BED:
			var copies=SHEETS if node in ["a10","a11"] else CARDS
			photo(copies,WHOLE,Color.WHITE,1.47+.029*u,Vector2(.29 if i<6 else .745,.62))
			if not g.text_hidden:
				rect(63,117,345,55,fade(DEEP,.85))
				center("床桌智核    /    随件影像",66,153,337,20,MINT,"bold")
			return
		photo(s.bg,WHOLE,Color.WHITE,1.17+.031*u,Vector2(.23 if i==0 else .71,.57))
		return
	var left=actor in [TECH,"童澈","b"]
	var close=actor==SHIFT and s.mood=="focus" or i in [1,5] and intro
	var tint_bg=Color(.79,.79,.87) if s.bg in [SHUT,BED] else Color(.72,.676,.73)
	photo(s.bg,WHOLE,tint_bg,1.24 if not close else 1.54,Vector2(.19 if left else .866,.537))
	var x=543. if left else 1088.
	if close:x=lerpf(x,800.,.46)
	g.stage.portrait(actor,s.mood,x,true,1.097 if close else 1.,954. if close else 913.)
