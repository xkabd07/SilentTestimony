extends "res://ui/ink.gd"
var districts={}
# Use the original scene only as an archive thumbnail. A return can arrive
# after travelling to another station. It is never a live picture of it.
func reunion_source(beat,s):
	var id=beat.get("reunion","")
	var forks=g.routes.forks
	var e=forks.rows.get(id,{})
	if e.is_empty() or e.after!=s.chapter or s.flags.get(e.at+"."+id,-1)!=0:return {}
	var code=forks.history(e,s)
	if code.is_empty():return {}
	var branch=e.branches[code]
	if branch.later!=s.dialogue or branch.title!=beat.get("headline",""):return {}
	var src=branch.beats[0]
	var bg="foyer" if id=="i11" and src.bg=="morgue" else src.bg
	if districts.is_empty():districts=g.files.read_json("res://data/districts.json")
	var pic=districts.get(bg,{}).get(src.loc,bg)
	if not g.has_tex(pic):pic=bg
	if not g.has_tex(pic):return {}
	var entries=[]
	var old=s.ledger.get(e.at,{})
	for b in branch.beats:
		if b.type=="get" and old.has(b.id):entries.append(old[b.id])
	return {"pic":pic,"site":src.loc,"title":branch.title,"chapter":e.at,
			"index":int(branch.style),"code":code,"case":id,"result":branch.result,"entries":entries}
# A follow-up reaches the player's current address, even several chapters
# later. Do not stage the sender inside that room or imply a live feed.
# Pull the place the player actually examined out of this run's commission.
func follow_up_source(beat,s):
	var id=beat.get("callback","")
	var i=int(s.flags.get(id+".rr",-1))
	if i<0 or i>2 or not g.routes.sets.has(id):return {}
	var job=g.routes.sets[id].options[i]
	if job.title!=beat.headline or job.later!=s.dialogue:return {}
	var src={}
	for b in job.beats:
		if not b.has("bg") or not b.has("loc"):continue
		if src.is_empty():src=b
		if b.type=="field":
			src=b
			break
	if src.is_empty():return {}
	if districts.is_empty():districts=g.files.read_json("res://data/districts.json")
	var pic=districts.get(src.bg,{}).get(src.loc,src.bg)
	if id=="001":pic=["feeport","cargo","mealport"][i]
	if not g.has_tex(pic):return {}
	var evidence=[]
	for place in job.beats:
		if place.type=="get" and place.has("name"):evidence.append(place.name)
		for obj in place.get("spots",[]):
			if not obj.get("optional",false):evidence.append(obj.name)
	return {"pic":pic,"site":src.loc,"title":job.title,"index":i,"chapter":id,"evidence":evidence}

func follow_up(s,beat):
	var crossed=beat.has("reunion")
	var a=reunion_source(beat,s) if crossed else follow_up_source(beat,s)
	if a.is_empty():return false
	var t=g.time if g.cfg.motion else 2.
	var u=smoothstep(.01,.62,g.flow.char_time) if g.cfg.motion and s.line==0 else 1.
	var color=[MINT,SUN,Color("95c5fc"),Color("ffae94")][a.index] if crossed else g.routes.route_colors[a.index]
	var plain=g.text_hidden
	g.stage.ambient_frame(s.bg,true)
	gradient(0,0,W,H,fade(DEEP,.37),fade(DEEP,.95))
	gradient(0,0,1000,H,fade(DEEP,.72),fade(DEEP,.0),true)
	var origin=Vector2(1032.,391.)
	var size=Vector2(481.,220.*(.08+.92*u))
	var top=PackedVector2Array()
	var bottom=PackedVector2Array()
	# The two bowed edges match the private reader used in the opening.
	# Mask the recorded scene, never distort its horizon or its actors.
	var tx=g.tex(a.pic)
	var fit_size=tx.get_size()
	fit_size*=maxf(2.*size.x/fit_size.x,440./fit_size.y)*1.1
	var uv_origin=Vector2(.5+.024*sin(t*.36),.511)
	if not g.cfg.motion:uv_origin=Vector2(.5,.511)
	for j in 41:
		var x=j*.05-1.
		var y=.09+.91*pow(1.-x*x,.852)
		top.append(origin+size*Vector2(x,-y))
		bottom.append(origin+size*Vector2(x,y))
		if j>0:
			var verts=PackedVector2Array([top[j-1],top[j],bottom[j],bottom[j-1]])
			var uv=PackedVector2Array()
			for p in verts:uv.append(uv_origin+(p-origin)/fit_size)
			var ink=Color("dbe2f3") if not plain else Color.WHITE
			g.draw_primitive(verts,PackedColorArray([ink,ink,ink,ink]),uv,tx)
	for side in [top,bottom]:
		g.draw_polyline(side,fade(DEEP,.96),9.,true)
		g.draw_polyline(side,fade(color,.84),2.3,true)
		if g.cfg.motion:
			for j in 6:
				var pt=fposmod(t*.23-j*.017,1.)*39.
				var at=side[int(pt)].lerp(side[int(pt)+1],pt-floorf(pt))
				disc(at.x,at.y,3.6-j*.45,fade(PAPER,.92-.14*j))
	for x in [origin.x-size.x,origin.x+size.x]:
		disc(x,origin.y,23.,DEEP)
		circle(x,origin.y,18.,color,2.)
		dia(x,origin.y,8.,color)
	if plain:return true
	var name="委托人留言"
	if s.who=="n":name="后续记录"
	elif s.who=="s":name="办理通知"
	elif s.who in ["b","j"]:name="调查笔记"
	else:name="收到留言"
	var x0=103.
	var caption="智核   /   调查回音     " if crossed else "智核   /   委托回访     "
	if beat.get("queued25",false):caption="智核   /   昨晚暂存的回信     "
	txt(caption+a.chapter,x0,252,20,color,"bold")
	fit(a.title,x0,330,398,44,PAPER,"serif")
	ln(x0,365,x0+350.*u,365,fade(color,.52),1.4)
	fit(name+"    ·    "+("%02d / %02d"%[s.line+1,s.dialogue.size()]),x0,409,402,22,MINT,"bold")
	if crossed:
		txt("上次离开时",x0,483,18,DIM)
		para(a.result,x0,523,390,23,35,PALE,"ui",3)
		if not a.entries.is_empty():
			var p=Vector2(737.,506.+17.*(1.-u))
			disc(p.x,p.y,109,fade(DEEP,.94*u))
			g.draw_arc(p,108.,-.45,5.45*u,74,fade(color,.83*u),2.3,true)
			g.routes.forks.plate(a.case,p-Vector2(0,8),185.,u)
			center("调查书签",p.x-82,p.y+78,164,16,fade(PALE,u))
	else:
		if not a.evidence.is_empty():
			txt("当时核过",x0,503,18,DIM)
			fit(a.evidence[0],x0,543,391,23,PALE)
			if a.evidence.size()>1:fit(a.evidence[-1],x0,583,391,23,PALE)
	center("调查留影    /    "+a.site,552,670,963,19,fade(PAPER,u),"bold")
	if not g.text_hidden:g.stage.close_caption(s.who)
	return true

# A caller never appears on the floor beside the listener. Each authored
# cue belongs to the active dialogue, including on a mid-sentence reload.
func cue(s):
	if s.chapter=="001" or s.mode!="talk" or s.after!="next":return []
	var b=g.flow.active()
	if not b.has("channel") or s.dialogue!=b.get("lines",[]):return []
	for key in b.channel:
		if key[0]<=s.line and s.line<=key[1]:return key
	# A cutaway can fill a gap, but cannot override a contiguous excerpt.
	for key in b.channel:
		if s.line==key[1]+1 and s.who in ["n","s",key[3]]:return [s.line,s.line,"cut",key[3],key[4]]
		if s.line<key[0] and key[3]=="j" and key[4]=="b" and s.who=="j":return [s.line,s.line,"cut","j","b"]
	return []

# Recovered depositions use the same registered portrait and eye cels as
# an appearance on-site, without ever adding a remote actor to the room.
func deposition(s,origin):
	var st=g.stage
	var archived=origin[1] not in ["站内通话","现场连线"]
	var color=SUN if archived else MINT
	var info=st.portrait_info(s.who,s.mood)
	st.ambient_frame(s.bg,true)
	if not info.is_empty():
		var region=info[1]
		var width=region.size.x-12.
		var height=region.size.y*.93
		var scale=536./height
		var dst=Rect2(521.-width*scale*.5,129,width*scale,536.)
		region=Rect2(region.position+Vector2(6,0),Vector2(width,height))
		var area=Rect2(189.,129.,664.,536.)
		var shade=Color("eef3fd")
		rect(182,122,678,551,DEEP)
		photo("relay",area,Color("647588"),1.21,Vector2(.53,.423))
		image_part(info[0],region,dst,shade,info[2])
		st.acting.overlay(s.who,[info[0],region],dst,shade,info[2],true)
		corner(188,128,666,538,color,19.,2.)
		gradient(853,91,747,640,fade(DEEP,.77),fade(DEEP,.23),true)
	else:
		gradient(0,0,W,H,fade(DEEP,.1),fade(DEEP,.81))
	var x=926. if not info.is_empty() else 490.
	if not g.text_hidden:
		var y=274.
		txt(origin[0]+"    /    "+origin[1],x,y,24,color,"bold")
		fit(s.who,x-2,y+104,470,58,PAPER,"serif")
		var amount=clampf(float(g.flow.visible)/maxi(1,s.quote.length()),0.,1.)
		ln(x,y+148,x+460.,y+148,fade(PALE,.43),2.)
		if archived:
			ln(x,y+148,x+460.*amount,y+148,color,3.)
			dia(x+460.*amount,y+148,5.,PAPER)
		var subtitle="已收存    ·    播放片段" if archived else "居务值班室    ·    接通"
		if origin.size()>2:subtitle=origin[2]
		if not info.is_empty() or archived:txt(subtitle,x,y+198,21,PALE)
		if info.is_empty():
			for j in range(24):
				var phase=g.time*9. if g.cfg.motion and amount<1. else 1.
				var level=6.+31.*absf(cos(phase+j*.9)*sin(float(j)/24.*PI))
				ln(551.+j*18.,548.-level,551.+j*18.,548.+level,fade(color,.78),4.)

func draw_link(v,s):
	var local=v[3]
	var remote=v[4]
	var stored=v[2]=="tape"
	var broadcast=v[2]=="pa"
	var video=v[2]=="video"
	var color=SUN if stored else MINT
	var st=g.stage
	# The officer on a joint call is in the same room as the lead.
	if s.who in ["b","j"] and s.who!=remote and not stored:local=s.who
	var local_speaks=s.who==local
	# Keep the caller on one side of the frame if the listeners take turns.
	var left=v[3]!="b" if video else local!="b"
	var x=1085. if left else 515.
	var u=165. if left else 969.
	if g.flow.active().get("hearing36",false):
		st.directing.scene("testimony25",-3,g.flow.char_time,st.scene_age)
	else:st.portrait(local,s.face.get(local,"calm"),x,local_speaks,1.04)
	if v[2]=="cut":return
	var caption=g.flow.names.get(remote,remote)
	if video:
		var info=st.portrait_info(remote,s.face.get(remote,"calm"))
		if not info.is_empty():
			var area=Rect2(u,121,461,461)
			var cut=info[1]
			var side=minf(cut.size.x,cut.size.y)
			cut=Rect2(cut.position+Vector2(.5*(cut.size.x-side),0.),Vector2(side,side))
			var col=Color("a2babb") if local_speaks else Color("d5edee")
			rect(u,121,461,461,fade(DEEP,.91))
			image_part(info[0],cut,area,col,info[2])
			st.acting.overlay(remote,[info[0],cut],area,col,info[2],s.who==remote)
			for i in range(78):rect(u,122+i*5.8,461,1.,fade(LIT,.045))
			corner(u-2,119,465,465,color,19.,2.)
			if g.text_hidden:return
			rect(u,528,461,54,fade(DEEP,.94))
			txt(caption,u+22,563,23,PAPER,"heading")
			var site="环带中转站   ·   延迟接入"
			if remote=="邓渠":site="农业带接驳车   ·   通话中" if g.flow.active().get("huai25",-1)==4 else "农业带候车室   ·   通话中"
			right(site,u+139,562,300,17,color)
			return
	if g.text_hidden:return
	gradient(u-104,120,722,484,fade(DEEP,.0),fade(DEEP,.68))
	if v[2]=="text":
		txt("智核   /   收件     ·     "+caption,u,254,22,MINT,"bold")
		ln(u,279,u+470,279,fade(MINT,.64),1.6)
		txt("清算副联",u,346,39,PAPER,"heading")
		txt("签收号已送达     ·     原件分存三处",u,401,22,PALE)
		for i in 3:
			var step=smoothstep(.07+i*.14,.39+i*.14,g.flow.char_time) if g.cfg.motion else 1.
			ln(u+i*156,446,u+i*156+136,446,fade(MINT,.24),3.)
			ln(u+i*156,446,u+i*156+136*step,446,MINT,3.)
		return
	var cy=349.
	var cx=u+69.
	var talking=stored and s.who in ["s",remote] or s.who==remote
	var t=g.time if g.cfg.motion else 0.
	var tint_=1. if talking else .56
	circle(cx,cy,46,fade(color,.33),1.4)
	if stored:
		poly([Vector2(cx-8,cy-13),Vector2(cx+13,cy),Vector2(cx-8,cy+13)],color)
	else:
		for n in range(-2,3):
			var h=4.+(1.+cos(n*1.6+t*5.))*7.*tint_
			ln(cx+n*7,cy-h,cx+n*7,cy+h,color,3.)
	for k in 3:
		var a=t*.51+TAU*k/3.
		g.draw_arc(Vector2(cx,cy),52,a,a+.61,19,fade(color,.7),2.,true)
	var beat=g.flow.active()
	var label=beat.get("clips25",{}).get(str(int(v[0])),beat.get("playback25",["录音回放" if stored else "广播",caption]))
	txt(label[0] if stored or broadcast else "智核    /    语音通话",u+150,cy-24,20,color,"bold")
	fit(label[1] if stored or broadcast else caption,u+148,cy+38,315,42,PAPER,"heading")
	ln(u+6,cy+90,u+470,cy+90,fade(color,.37))
	if stored:
		# The progress bar only shows position within this excerpt.
		var fraction=clampf(float(g.flow.visible)/maxi(1,s.quote.length()),0.,1.)
		var f=clampf((s.line-v[0]+fraction)/maxf(1.,v[1]-v[0]+1.),0.,1.)
		ln(u+6,cy+90,u+6+464*f,cy+90,color,2.6)
		dia(u+6+464*f,cy+90,5,color,true)
	elif g.cfg.motion:
		var f=fposmod(t*.54,1.)
		var at=u+6+464*(1.-f if talking else f)
		disc(at,cy+90,3.,color)

