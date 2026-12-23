extends "res://ui/ink.gd"
# An optional chapter-local decision snapshot. Completion and reading flags stay
# in the profile. Future evidence is never brought back onto an earlier path.
const DETACH=["ledger","traces","prior_links","decisions"]
var focus=-1
var showing_scores=false
var highlight=-1
var pending=""
var visited={}
var present=false

func setup():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(g.files.root+"branches"))
	present=FileAccess.file_exists(g.files.root+"return.json") or FileAccess.file_exists(g.files.root+"return.json.bak")

func begin():
	focus=g.s.decisions.size()-1
	highlight=-1
	showing_scores=false

func path_for(code):
	if code.length()!=64 or not code.is_valid_hex_number(false): return ""
	return g.files.root+"branches/"+code+".br"

func store_point():
	pending=""
	if g.is_test and g.is_dirty and not ("--pins" in OS.get_cmdline_user_args()): return
	var s=g.s
	if s.mode not in ["choice","route","partners","rehearse","street","annex"]: return
	var snap=s.duplicate()
	for k in DETACH: snap.erase(k)
	snap.director=s.director.duplicate()
	snap.director.erase("record")
	var obj={"schema":1,"revision":g.files.revision,"sig":g.flow.signature(),"chapter":s.chapter,"prev":s.decisions.size(),"pred":s.director.record.size(),"state":snap}
	var text_data=JSON.stringify(obj,"",false,true)
	var code=text_data.sha256_text()
	var path=path_for(code)
	if path=="": return
	if FileAccess.file_exists(path):
		pending=code
		return
	var f=FileAccess.open_compressed(path+".writing",FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
	if not f: return
	f.store_string(text_data)
	f.flush()
	var good=f.get_error()==OK
	f.close()
	if not good: return
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".writing"),ProjectSettings.globalize_path(path))!=OK: return
	pending=code
	visited[code]=true

func take_code():
	var current=pending
	pending=""
	return current

func can_restore(d):
	if d.size()<5: return false
	var code=d[4].get("pin","")
	var path=path_for(code)
	if path=="": return false
	if not visited.has(code): visited[code]=FileAccess.file_exists(path)
	return visited[code]

func former(i):
	var now=g.s
	if i<0 or i>=now.decisions.size(): return {}
	var d=now.decisions[i]
	if not can_restore(d): return {}
	var code=d[4].pin
	var f=FileAccess.open_compressed(path_for(code),FileAccess.READ,FileAccess.COMPRESSION_ZSTD)
	if not f: return {}
	if f.get_length()>16777216: return {}
	var raw=f.get_as_text()
	f.close()
	if raw.sha256_text()!=code: return {}
	var stored=JSON.parse_string(raw)
	if not stored is Dictionary or stored.get("schema",0)!=1 or stored.get("prev",-1)!=i: return {}
	var s=g.files.normalized(stored.state)
	if s.chapter!=stored.chapter or not g.files.books.has(s.chapter) or s.chapter!=d[0]: return {}
	if stored.pred>now.director.record.size() or s.director.seed!=now.director.seed: return {}
	s.director.record=now.director.record.slice(0,int(stored.pred),1,true)
	s.decisions=now.decisions.slice(0,i,1,true)
	for box in ["ledger","traces","prior_links"]:
		s[box]={}
		for c in s.saved_chapters:
			if c!=s.chapter and now[box].has(c):
				s[box][c]=now[box][c].duplicate(true)
	if not stored.has("revision"):g.routes.Appeal.recover(s,g.routes.compile(s).size())
	if stored.sig=="invalid" or g.flow.signature(s)!=stored.sig: return {}
	if s.mode not in ["choice","route","partners","rehearse","street","annex"]: return {}
	return s

func play_from(i):
	var then=former(i)
	if then.is_empty():
		g.notify("此处分支快照缺失或不兼容。当前进度未变。",true)
		return
	var saved=g.files.write_protected("return",{"sig":g.flow.signature(),"revision":g.files.revision,"state":g.s})
	if not saved:
		g.notify("无法保存当前位置，已取消改选。",true)
		return
	present=true
	change_to(then)
	g.notify("已回到分歧点   /   可在决策树中返回原进度")

func restore():
	var temp=g.files.read_protected("return")
	if not temp.has("revision") and temp.get("state") is Dictionary and temp.state.has("director") and temp.state.get("chapter","") in g.files.books:g.routes.Appeal.recover(temp.state,g.routes.compile(temp.state).size())
	if not temp.has("state") or not temp.has("sig") or temp.sig=="invalid" or temp.sig!=g.flow.signature(temp.state):
		g.notify("原进度不可读，仍保留本页。",true)
		return
	change_to(temp.state)
	g.notify("已返回改选前的进度")

func change_to(state):
	g.s=state
	g.in_play()
	g.flow.restored()
	g.flush(true)
	g.sound.fx("paper")

func on_click(id):
	var dest=id.get_slice(":",0)
	var idx=int(id.get_slice(":",1))
	match dest:
		"inspectbranch":
			focus=idx
			highlight=-1
		"barview": showing_scores=not showing_scores
		"branchpin": g.shell.confirm("branchpin:"+str(focus))
		"original": g.shell.confirm("original")
		"branchlabel": highlight=idx
		"volumejump":
			for i in range(g.s.decisions.size()-1,-1,-1):
				var c=g.s.decisions[i][0]
				if g.files.books[c].vol==idx:
					focus=i
					highlight=-1
					g.shell.page=floori((g.s.decisions.size()-1-i)/4.)
					break
		_: return false
	return true

func after_page():
	focus=maxi(0,g.s.decisions.size()-1-g.shell.page*4)
	highlight=-1

func detail(d):
	if d.size()<5: return "此项来自早期存档，仅保留当时的决定。"
	var m=d[4]
	var s=g.s
	if m.get("kind","")=="annex":
		var id=m.id.right(1)
		var q=g.environs.atlas[id].secret
		return "门后的决定    /    "+q.name+"\n"+q.options[int(m.index)].title+("    ·    已有回访" if s.get("explored",{}).get(id,{}).get("replied",false) else "    ·    后来会有所回应")
	if m.has("walk"):
		var a=g.street.rows.get(m.walk,{})
		var outcome=s.get("walks",{}).get(m.walk,{})
		if a.is_empty(): return "曾在这里走过。"
		var txt1="街灯    /    "+a.title
		if m.leg=="host": txt1+="    ·    "+g.street.METHODS[m.method]
		if m.leg=="pair": txt1+="    ·    "+m.cross
		if not outcome.is_empty(): return txt1+"\n"+outcome.title+("    ·    听到了私下的回音。" if outcome.echo else "    ·    当晚的决定已经记下。")
		return txt1+"\n第一位叫住你的人和两件实物都会影响后续。"
	if m.has("scene_ch"):
		var a=g.rehearsals.rows.get(m.scene_ch,{})
		var fate=s.get("fates",{}).get(m.scene_ch,{})
		if a.is_empty(): return "已保留现场记录。"
		var note="重建现场    /    "+a.title
		if m.get("automatic",false): note+="    ·    委托纪行舟选择"
		return note+"\n"+("已定下去向「"+fate.title+"」。通关后在「后来」回访。" if not fate.is_empty() else "来得及核对一条独家观察，尚未决定怎么处置。")
	if m.has("split"):
		var a=g.partners.rows.get(m.split,{})
		var path=s.get("outings",{}).get(m.split,{})
		if a.is_empty(): return "以前的调查已保留记录。"
		var info="分头走   /   "+a.title
		if m.get("automatic",false): info+="    ·    由纪行舟选择"
		if not path.is_empty(): return info+"\n"+path.title+("    ·    已收到后话。" if path.viewed else "    ·    后话待收。")
		return info+"\n两人各留一张记录，在会合时一起复核。"
	if m.has("fork"):
		var r=s.arc_results.get(m.fork,"")
		if r!="": return r+("    ·    已在第 "+str(s.arc_results[m.fork+".return"])+" 章收到回音。" if s.arc_results.has(m.fork+".return") else "")
		return "继续调查主案，未接下这一件委托。" if m.index else "已受理，待现场核对。"
	if m.get("mail","")!="" or m.get("group","")=="mail":
		var mail_id=m.get("mail",m.id)
		if s.arc_results.has(mail_id): return s.arc_results[mail_id]
		if s.mail.get(mail_id,"")=="closed": return "这一封已经退回，之后不会再有续件。"
		return "本地封件    /    "+g.letters.rows[mail_id].title+"。下一次经手的材料会随这次决定改变。"
	if m.get("arc","")!="":
		return s.arc_results.get(m.arc,"再见面时，经手人会带着上一次决定的结果来。") if s.arches.get(m.arc,"")!="decline" else "婉拒。你们沿着主案继续走。"
	if m.id=="rr":
		for pair in s.director.trail:
			if pair[1]==d[0]: return "第 "+pair[0]+" 章    /    已收到《"+pair[2]+"》的回音。"
		return "没有占用这段空档。" if m.index==3 else "已接下委托，等候后续联络。"
	var active_links=[]
	for key in g.routes.forks.rows:
		var e=g.routes.forks.rows[key]
		if m.key in e.causes and s.flags.has(e.at+"."+key):
			var code=g.routes.forks.history(e,s)
			if code!="":
				active_links.append(e.branches[code].title)
	if not active_links.is_empty(): return "与另一项选择共同打开调查「"+"、".join(active_links)+"」。"
	if d[3]!=0: return "此处影响与纪行舟的配合。当时的意见"+("更接近。" if d[3]>0 else "仍有出入。")
	return "选择后的记录可在完整回顾中重读。"


func draw():
	var s=g.s
	var n=s.decisions.size()
	var p=s.director
	var page=g.shell.page
	txt("行程    /    %03d 次决定"%n,85,176,20,MINT,"bold")
	for vol in range(1,9):
		var u=330+(vol-1)*60
		if s.vol>=vol and n>0:
			tag("volumejump:"+str(vol),"%02d"%vol,u,144,52,45,focus>=0 and g.files.books[s.decisions[focus][0]].vol==vol)
		else: center("%02d"%vol,u,174,52,16,LINE,"mono")
	tag("barview","查看分歧" if showing_scores else "协作倾向",1341,147,177,51,showing_scores,18)
	if present: tag("original","返回改选前",1137,147,193,51,false)
	if n==0:
		txt("作出第一次选择后，可以在这里重看分歧。",92,342,24,PALE)
		if showing_scores: scores(p)
		return
	focus=clampi(focus,0,n-1)
	var current=s.decisions[focus]
	for i in range(4):
		var j=n-1-page*4-i
		if j<0: break
		var y=237+i*132
		var d=s.decisions[j]
		var lit=(focus==j)
		var hover=hit("inspectbranch:"+str(j),74,y-17,684,114)
		if lit or hover:
			gradient(83,y-13,652,111,fade(MINT,.17 if lit else .08),fade(MINT,0.),true)
		if j>0 and i<3: ln(105,y+50,105,y+159,LINE,1.55)
		var accent=SUN if lit else MINT if d[3]!=0 else DIM
		dia(105,y+41,11,accent,lit)
		dia(105,y+41,4,INK if lit else accent)
		if lit:
			ln(105,y+40,143,y+40,SUN)
			ln(143,y+40,162,y+59,SUN)
			ln(162,y+59,199,y+59,SUN)
		txt(d[0],155,y+16,17,DIM,"mono")
		fit(d[1],217,y+16,488,18,PALE)
		fit(d[2],220,y+66,464,23,accent,"heading")
		if lit: arrow(733,y+47,accent)
	ln(790,218,790,759,LINE)
	if showing_scores:
		scores(p)
	else:
		draw_detail(current,s)
	fit("选择一条记录，展开当时的选项。改选保留原周目的抽签结果。",90,829,943,18,DIM)
	g.shell.pager()

func draw_detail(d,s):
	if d.size()<5: return
	var m=d[4]
	var labels=m.get("labels",[])
	var sel=int(m.index)
	var clicked=sel if highlight<0 or highlight>=labels.size() else highlight
	var c=SUN if clicked==sel else DIM
	var at=g.files.time_string(m.time)
	fit(m.scene,840,183,282,20,PALE,"bold")
	fit("CH. "+d[0]+"      /      "+at,839,237,625,17,MINT,"mono")
	para(d[1],837,287,663,24,34,PAPER,"heading",2)
	var fromx=858
	var fromy=346+labels.size()*29.
	var pulse=.5+.45*sin(g.time*2.8) if g.cfg.motion else .9
	for k in range(labels.size()):
		var y=342+k*60
		var x=962
		var hover=hit("branchlabel:"+str(k),x,y,547,52)
		var line=SUN if k==sel else PALE if hover or clicked==k else LINE
		ln(fromx,fromy,899,fromy,line,1.6)
		ln(899,fromy,933,y+26,line,1.5)
		ln(933,y+26,x,y+26,line,1.5)
		if k==sel:
			var u=fposmod(g.time*.47,1.) if g.cfg.motion else .76
			disc(899+u*34,lerpf(fromy,y+26,u),3,fade(SUN,pulse))
		rect(x,y,547,52,fade(line,.18 if clicked==k else .09 if hover else .045))
		rect(x,y,3,52,line)
		fit(labels[k],x+23,y+34,417,20,PAPER if clicked==k else PALE,"bold")
		right("已选" if k==sel else ("占用" if k==m.get("blocked",-1) else "未选"),x+438,y+33,86,17,line)
	disc(fromx,fromy,15,DEEP)
	dia(fromx,fromy,11,MINT,false)
	dia(fromx,fromy,5,MINT)
	ln(842,600,1508,600,LINE)
	if clicked==sel:
		para(detail(d),844,638,659,19,30,PALE,"ui",3)
	else:
		para("这里已经分配给白序。要让纪行舟前往，请从白序的分工开始改选。" if clicked==m.get("blocked",-1) else "这条分支尚未在本次行程中发生。可从这里重新选择，故事会沿着新决定继续。",844,638,660,19,30,DIM,"ui",3)
	var ok=can_restore(d)
	pill("branchpin","从这次决定重选     ›" if ok else "此处没有分歧存档",1194,714,313,56,true,ok,20)
	fit("纪行舟    /    "+("配合默契" if s.trust>2 else "逐步互信" if s.trust>0 else "各自核验" if s.trust==0 else "保留分歧"),843,749,327,19,SUN,"bold")

func scores(p):
	var i=g.shell.rec_idx
	var data=g.routes.director.score(g.s) if p.record.is_empty() else p.record[clampi(i,0,p.record.size()-1)]
	if data.get("scope","")=="street":
		g.street.lane.score_detail(data)
		if not p.record.is_empty():
			pill("prevrec","‹",850,655,60,44,false,i>0,21)
			pill("nextrec","›",1428,655,60,44,false,i<p.record.size()-1,21)
			center("推荐记录   %02d / %02d"%[i+1,p.record.size()],913,683,507,18,DIM)
		return
	txt("协作倾向   /   "+("当前" if p.record.is_empty() else "第 "+data.at+" 章"),853,259,21,MINT,"bold")
	for k in range(4):
		var x=856
		var y=313+k*51
		txt(g.routes.director.NAMES[k],x,y,18,PALE)
		ln(x+127,y-5,x+521,y-5,LINE,5.)
		ln(x+127,y-5,x+127+394*data.mass[k],y-5,MINT if int(data.rank[0])==k else fade(PALE,.71),5.2)
		right("%d%%"%roundi(data.mass[k]*100),x+545,y,78,17,DIM,"mono")
	para("本机模型按当时的取证、追问与选择估计四项偏好。分值越高，越容易推荐这一类行动。分值不表示证词可信度，也不决定罕见事件的抽签结果。",851,530,622,20,31,PALE,"ui",4)
	if not p.record.is_empty():
		pill("prevrec","‹",850,655,60,44,false,i>0,21)
		pill("nextrec","›",1428,655,60,44,false,i<p.record.size()-1,21)
		center("推荐记录   %02d / %02d"%[i+1,p.record.size()],913,683,507,18,DIM)
	txt("已回访  %02d     /     接受委托  %02d"%[p.trail.size(),p.route_count],852,748,18,MINT)
