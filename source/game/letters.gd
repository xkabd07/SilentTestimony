extends "res://ui/ink.gd"
# Local files use a prefix code. Each volume's event is a full binary tree with
# three decisions, not three independent labels applied to a fixed rescue.
var rows={}
var by_chapter={}
var selected=""
var library_index=0
var library_vol=1
var comparison=false

func setup():
	rows=g.files.read_json("res://data/letters.json")
	for key in rows:
		var a=rows[key]
		for i in range(3): by_chapter[a.at[i]]=[key,i]
	if not g.files.profile.has("keepsakes"): g.files.profile.keepsakes={}
	if not g.files.profile.has("mail_runs"): g.files.profile.mail_runs=[]

func stamp(s):
	if not by_chapter.has(s.chapter): return ""
	var id=by_chapter[s.chapter][0]
	return "|"+id+":"+s.get("mail",{}).get(id,"")

func splice(s,beats):
	if not by_chapter.has(s.chapter): return
	var here=by_chapter[s.chapter]
	var id=here[0]
	var stage=int(here[1])
	var r=rows[id]
	var address=s.get("mail",{}).get(id,"")
	if stage==0:
		beats.append({"type":"route","id":id,"group":"mail","ask":r.lead,"title":r.title,"options":[]})
	if not address.begins_with("a") or address.length()<=stage: return
	var node=address.left(stage+1)
	var n=r.nodes[node]
	var branch=id+"_"+node
	var start=beats.size()
	beats.append({"type":"talk","loc":n.loc,"music":"after" if stage==2 else "home" if n.bg in ["kitchen","cafe","loft"] else "noir","cue":"paper","bg":n.bg,"lines":n.lines,"key":branch})
	beats.append({"type":"postal","id":branch,"letter":id,"step":stage,"prefix":node,"doc":n})
	beats.append({"type":"choice","id":branch+"_reply","mail":id,"ask":n.ask,"arc_title":r.title+"    /    "+n.heading,"options":n.options,"style":[n.options[0].style,n.options[1].style],"prefix":node})
	if stage==2 and address.length()==4:
		var ending=r.endings[address.substr(1,3)]
		beats.append({"type":"talk","lines":ending.lines,"cue":"stamp","key":branch+"_end"})
		beats.append({"type":"delivery","mail":id,"code":address.substr(1,3)})
	if n.has("sun25"):
		for i in range(start,beats.size()):
			beats[i].merge({"bg":n.bg,"loc":n.loc,"sun25":node})
		beats[start].music="after" if stage==2 else "home"
		beats[start].cue="step" if stage==0 else "signal"
		beats[start].sound_on={"6":"scan","9":"paper"} if stage==0 else {"6":"tick"}
		if node=="a":
			beats[start].cuts={"6":"sunfour25"}
			beats[start].until=7
		if stage==2 and address.length()==4:
			# The sealed report may show a later local handover. It never
			# brings a patient to the site or advances the main case clock.
			var code=address.right(3)
			var end=beats[beats.size()-2]
			var room="sunhall25" if code in ["000","001"] else "sunoff25"
			var site="深井 · 日照厅"
			if code in ["100","101"]:
				room="suncommons25"
				site="深井 · 公共茶台" if code=="100" else "深井 · 借还处"
			if code in ["110","111"]:
				room="sunstacks25"
				site="深井 · 档房"
			end.switches={"0":room}
			end.places={"0":site}
			end.clocks25={"0":"后续回执"}
			if code in ["010","011","101","111"]:
				var at="5" if code=="111" else "4"
				end.switches.merge({"3":n.bg,at:room})
				end.places.merge({"3":n.loc,at:site})
				end.clocks25.merge({"3":"晚间",at:"后续回执"})
			if code=="001":
				end.switches.merge({"3":"sunoff25","4":n.bg,"5":"sunoff25"})
				end.places.merge({"4":n.loc,"5":site})
				end.clocks25.merge({"4":"晚间","5":"后续回执"})
	if id=="mail7" and node!="a":
		# This is Bai Xu at a different site on the same day. The exchange
		# overlaps the relay interview; it does not put both leads there.
		var when="同日下午" if stage==1 else "早晨"
		var day=g.files.books[s.chapter].date.get_slice(" ",0)
		for i in range(start,beats.size()):
			beats[i].merge({"bg":n.bg,"loc":n.loc,"date":day,"time":when,"blue25":node,"dark25":i-start,
				"recover_room25":[n.bg,n.loc,day,when]})
		if stage==2 and address.length()==4:
			var key=address.right(3)
			var result=beats[start+3]
			result.sail_end25=key
			if key in ["110","111","011"]:
				result.time="当天夜里"
				result.recover_room25[3]="当天夜里"
			if key in ["010","011"]:
				result.cue="water"
				result.sound_on={"0":"cloth21","3":"step"} if key=="010" else {"2":"paper","4":"tick"}
				if key=="011":
					result.loc="旧港 · 南口挂帆处"
					result.recover_room25[1]=result.loc
		beats[start].cue="water" if node in ["a0","a01"] else "cloth21"
		beats[start].sound_on={"3":"step","6":"scan","9":"cloth21"}
		if node=="a0":beats[start].sound_on={"5":"cloth21","8":"water","10":"scan"}
		beats[start+1].sail25=true
	if id=="mail7" and node=="a":
		for i in range(start,beats.size()):
			beats[i].merge({"bg":n.bg,"loc":n.loc,"time":"夜里","blue25":node,"dark25":i-start,
				"recover_room25":[n.bg,n.loc,g.files.books[s.chapter].date,"夜里"]})
		beats[start].cue="water"
		beats[start].sound_on={"4":"paper","8":"cloth21","11":"tick"}
	if id=="mail6":
		var when=["深夜","傍晚","离站"][stage]
		for i in range(start,beats.size()):
			beats[i].merge({"bg":n.bg,"loc":n.loc,"time":when,"pastry25":node,"dock25":i-start,
				"recover_room25":[n.bg,n.loc,g.files.books[s.chapter].date,when]})
		beats[start].cue="signal" if stage==2 else "step"
		beats[start].sound_on={"1":"paper","7":"scan"} if stage==0 else {"0":"paper","4":"tick","7":"cloth21"}
	if n.has("tailor25"):
		for i in range(start,beats.size()):
			var here_now=beats[i]
			here_now.merge({"bg":n.bg,"loc":n.loc,"date":n.date,"time":n.time,"tailor25":node,
				"recover_room25":[n.bg,n.loc,n.date,n.time]})
		beats[start].music="after" if stage==2 else "home"
		beats[start].cue="step"
		if node=="a":beats[start].sound_on={"4":"paper","9":"scan"}
		if node=="a1":beats[start].sound_on={"4":"bell","5":"tick"}
		if node=="a10":beats[start].sound_on={"5":"tick"}

func respond(b,index):
	var s=g.s
	var r=rows[b.id]
	if index not in [0,1]: return
	s.mail[b.id]="a" if index==0 else "closed"
	s.flags[s.chapter+"."+b.id]=index
	var label=("接收   ·   " if index==0 else "退回   ·   ")+r.title
	g.flow.record_decision(b,index,r.lead,label,0,["接收来件","退回信箱"],{"group":"mail","tag":r.title})
	s.log.append(["留港信箱",label,s.loc])
	g.sound.fx("paper" if index==0 else "return")
	g.flow.next()

func decide(b,i):
	var s=g.s
	s.mail[b.mail]=b.prefix+str(i)
	var score=s.temp.estimate.duplicate(true)
	score.decision=int(b.style[i])
	score.event=b.mail
	score.label=b.options[i].label
	score.focus=s.temp.choice==i
	s.director.record.append(score)
	g.routes.director.mark(s,"",0,int(b.style[i]))

func file_end(b):
	var r=rows[b.mail]
	var z=r.endings[b.code]
	var s=g.s
	var id=b.mail+"_"+b.code
	s.arc_results[b.mail]=z.title+"   /   "+z.result
	s.log.append([r.title,z.result,s.loc])
	if not g.files.profile.keepsakes.has(b.mail): g.files.profile.keepsakes[b.mail]=[]
	if not b.code in g.files.profile.keepsakes[b.mail]:
		g.files.profile.keepsakes[b.mail].append(b.code)
		g.files.dirty=true
	g.files.earn("post")
	if g.files.profile.keepsakes[b.mail].size()>=2: g.files.earn("forked")
	g.flow.obtain({"id":id,"name":z.keepsake,"kind":"留港封件","source":r.title,"note":z.result,"person":r.contact,"certainty":"本地归档"})
	g.notify("留港信箱    /    "+z.title)
	var done=0
	for v in s.mail.values():
		if v.begins_with("a") and v.length()==4: done+=1
	if done==8: g.files.earn("eight")

func close_run():
	var seq=[]
	var p=g.files.profile
	for i in range(1,9): seq.append(g.s.mail.get("mail"+str(i),""))
	var rec={"end":g.s.director.end,"pages":seq}
	for a in p.mail_runs:
		if a.end==rec.end and a.pages==rec.pages: return
	p.mail_runs.append(rec)
	g.files.dirty=true

func draw_offer(b):
	var r=rows[b.id]
	var age=g.flow.timer if g.cfg.motion else 3.
	var d=clampf(1.-age*2.2,0.,1.)
	var x=93-d*d*90
	# Folding envelope: paper travels on its own trajectory inside the flap.
	rect(x+18,281,554,375,fade(Color.BLACK,.42))
	rect(x,271,554,369,Color("82795f"))
	poly([Vector2(x,271),Vector2(x+275,165),Vector2(x+554,271)],Color("b8ac92"))
	var p=223.+117*d*d
	rect(x+42,p,467,361,Color("e5dfca"))
	ln(x+64,p+21,x+478,p+21,Color("796f58"),1)
	txt("留 港    /    本 地 存 件",x+78,p+77,23,INK,"heading")
	emblem(x+459,p+68,22,INK)
	fit(r.title,x+75,p+145,407,39,INK,"title")
	fit("经手人     "+r.contact,x+79,p+196,387,20,INK)
	poly([Vector2(x,332),Vector2(x+554,612),Vector2(x+554,640),Vector2(x,640)],Color("a39578"))
	poly([Vector2(x+554,333),Vector2(x,615),Vector2(x,640),Vector2(x+554,640)],Color("c1b498"))
	disc(x+277,500,41,Color("9b3e31"))
	circle(x+277,500,33,Color("eba981"),1.8)
	emblem(x+277,500,19,SUN)
	txt("留港信箱      /      POSTE RESTANTE",738,203,18,SUN,"bold")
	fit(r.title,733,286,747,52,PAPER,"title")
	para(r.lead,741,372,718,26,43,PALE,"serif",3)
	ln(757,552,1391,552,LINE,2.)
	for i in range(3):
		var px=756+i*316
		dia(px,552,10,MINT,i==0)
		txt(["开封","回信","交还"][i],px-16,521,19,MINT)
		txt("CH "+r.at[i],px-14,595,17,DIM,"mono")
	para("三次经手会留下不同的物品和当事人的近况。回信封存在当地，可以随后在信箱中翻看。",742,671,745,20,32,DIM)
	pill("route:1","退回信箱",744,766,262,64)
	pill("route:0","接收来件     ›",1047,766,425,64,true,true,22)


func open_library():
	comparison=false
	library_index=0
	library_vol=1
	if g.screen=="play":
		library_vol=g.s.vol
	else:
		for i in range(1,9):
			if g.files.profile.keepsakes.has("mail"+str(i)):
				library_vol=i
				break

func library_click(id):
	var arg=int(id.get_slice(":",1))
	match id.get_slice(":",0):
		"volume":
			library_index=0
			library_vol=arg
		"other": library_index=arg
		"collectionview": comparison=not comparison
		_ : return
	g.sound.fx("paper",.58)
	g.shell.age=.0

func draw_library():
	var x=86.
	var p=g.files.profile
	var ingame=g.screen=="play"
	var onlylocal=ingame and not comparison
	if ingame:
		tag("collectionview","本次行程" if onlylocal else "所有收藏",1108,55,211,43,true)
	var count=0
	for i in range(1,9):
		var k="mail"+str(i)
		var r=rows.get(k,{})
		if r.is_empty(): continue
		var y=168+(i-1)*78
		var key=g.s.mail.get(k,"") if ingame else ""
		var seen=(key!="" if onlylocal else p.keepsakes.has(k))
		var selected_now=library_vol==i
		var h=hit("volume:"+str(i),x,y,414,67)
		var state=""
		if onlylocal:
			if key=="closed": state="退回"
			elif key.begins_with("a"):
				state=str(key.length()-1)+" / 3"
				if key.length()==4: count+=1
		else:
			var n=p.keepsakes.get(k,[]).size()
			count+=n
			state="%d / 8"%n if n else ""
		rect(x,y,414,67,MINT if selected_now else (LINE if h else DARK))
		var fg=INK if selected_now else PAPER
		txt("%02d"%i,x+18,y+42,20,fg,"mono")
		fit(r.title if seen else "第 "+r.at[0]+" 章来件",x+76,y+43,243,22,fg,"heading")
		right(state,x+317,y+41,73,18,fg)
	fit(("本次归档     %d / 8"%count if onlylocal else "跨周目收藏     %d / 64"%count)+"     ·     仅收录已封存的回信",x,842,454,17,DIM)
	var id="mail"+str(library_vol)
	if not rows.has(id): return
	var book=rows[id]
	var mine=g.s.mail.get(id,"") if ingame else ""
	var list_codes=p.keepsakes.get(id,[]).duplicate()
	if onlylocal: list_codes=[mine.substr(1)] if mine.begins_with("a") and mine.length()==4 else []
	var path=mine if onlylocal else ""
	var z={}
	if list_codes.size():
		library_index=clampi(library_index,0,list_codes.size()-1)
		var code=list_codes[library_index]
		path="a"+code
		z=book.endings[code]
	var shift=28.*pow(clampf(1.-g.shell.age*3.5,0,1),2.) if g.cfg.motion else .0
	var l=553.+shift
	var px=l+56
	rect(l+13,176,944,597,Color("514d44"))
	rect(l,163,944,597,Color("eae5d5"))
	rect(l,163,9,597,Color("8b3940"))
	txt("留 港    /    %02d"%library_vol,px,219,18,INK,"bold")
	right("CH. "+"    →    ".join(PackedStringArray(book.at)),px+273,220,534,17,INK,"mono")
	ln(px,242,l+886,242,Color("998d78"))
	var has_case=path.begins_with("a")
	fit(z.get("title",book.title if has_case else "尚无归档"),px,309,678,39,INK,"title")
	if has_case:
		circle(l+819,297,47,Color("994242"),2.3)
		circle(l+819,297,41,Color("994242"),1)
		emblem(l+819,297,23,Color("994242"))
		for n in range(3):
			var u=px+n*277
			ln(u,361,u+253,361,fade(INK,.29))
			var confirmed=n+1<path.length()
			var t=book.nodes[path.left(n+1)].options[int(path[n+1])].label if confirmed else "尚待回音"
			fit(t,u,399,254,18,INK if confirmed else Color("746758"),"bold")
		if not z.is_empty():
			para(z.page,px,462,828,22,35,Color("202a38"),"serif",6)
			ln(px,683,l+883,683,Color("aa9f8a"))
			fit(book.contact+"   ·   "+z.keepsake,px,727,799,21,Color("843c39"),"heading")
		else:
			para(book.lead,px,485,773,24,41,INK,"serif",4)
			fit("下一次经手   /   CH. "+book.at[clampi(path.length()-1,0,2)],px,690,814,20,INK)
	else:
		para("你把这一封退了回去。" if onlylocal and mine=="closed" else "在第 "+book.at[0]+" 章接收来件。三次交接完成后，这里将留下一件实物和它后来的故事。",px,425,774,24,42,INK,"serif",4)
	for i in range(list_codes.size()):
		tag("other:"+str(i),"%02d"%(i+1),559+i*95,788,78,49,i==library_index)
	if list_codes.is_empty(): fit("回信保存在当地，能翻看的只有亲手查过的记录。",558,830,919,18,DIM)

