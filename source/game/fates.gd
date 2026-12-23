extends "res://game/afters.gd"
# Archived choices only. Four-character IDs are disjoint from the ordinary
# three-character epilogue shelf, including bookmarks and achievements.
func setup():
	collection_title="后来"
	award="neighbors"
	serial_width=4
	for at in g.rehearsals.rows:
		var a=g.rehearsals.rows[at]
		var volume=str(int(a.vol))
		var variants={}
		for i in range(a.paths.size()):
			var e=a.paths[i]
			for j in range(e.options.size()):
				var o=e.options[j]
				var k="5"+str(i)+str(j)
				var art=g.rehearsals.location_art(a)
				var causes=[at+"   /   "+e.title+"    ·    "+e.from,e.decide+"    /    "+o.label]
				variants[k]={"title":o.title,"music":a.music,"bg":art,"policy":int(o.policy),"date":"后来","place":a.place,"lines":o.later,"answered":causes,"evidence":e.facts[0].label}
		rows[volume]={"title":a.title,"at":at,"variants":variants}

func decode(state):
	var result={}
	if state.get("chapter","")!="100" or state.get("mode","")!="finish": return result
	var flags=state.get("flags",{})
	var states=state.get("fates",{})
	for v in rows:
		var at=rows[v].at
		var item=states.get(at,{})
		if not item is Dictionary or not item.has("path") or not item.has("decision"): continue
		if item.path not in range(3) or item.decision not in range(2): continue
		if flags.get(at+".scene_witness",-1)!=item.path: continue
		if flags.get(at+".scene_choice",-1)!=item.decision: continue
		var c="5"+str(int(item.path))+str(int(item.decision))
		if c in rows[v].variants: result[v]=c
	return result

func seal():
	var seen=decode(g.s)
	for v in seen:
		g.files.profile.after_open[v+seen[v]]=true
	g.files.dirty=true

func available(vol):
	var a=[]
	if not archive:
		if current.has(vol): a.append(current[vol])
	elif vol in rows:
		for k in rows[vol].variants:
			if g.files.profile.after_open.get(vol+k,false): a.append(k)
	return a

func answer_strings():
	return data.answered

func draw_index():
	if rows.is_empty(): return
	var prof=g.files.profile
	var can_swap=g.screen!="title" and g.s.get("chapter","")=="100" and g.s.get("mode","")=="finish"
	txt("本机已归档的去向。各条记录独立，互不覆盖。" if archive else "从当时的一句话，看到那个人的后来。仅显示这一次行程。",76,171,20,PALE)
	if can_swap: pill("after_all","仅本次行程" if archive else "查看全部记录",1307,141,215,45)
	var unread=false
	var amount=0
	for i in range(8):
		var v=str(i+1)
		if not rows.has(v): continue
		var row=rows[v]
		var pick=choice(v)
		var has_entry=pick!=""
		var x=74+365*(i%4)
		var y=205+153*floori(i/4.)
		var hot=hit("afcard:"+v,x,y,352,140)
		var lit=v==focus_no
		var box=Rect2(x,y,352,140)
		if has_entry:
			photo(row.variants[pick].bg,box,Color.WHITE if lit or hot else PALE,1.15,Vector2(.25,.35))
			gradient(x,y,352,140,fade(DEEP,.94),fade(DEEP,.38),true)
			gradient(x,y+54,352,86,fade(DEEP,0.),fade(DEEP,.93))
			for k in available(v):
				amount+=1
				if not prof.after_read.has(v+k): unread=true
		else: rect(x,y,352,140,fade(DARK,.95))
		txt("0"+v,x+18,y+37,20,SUN if has_entry else DIM,"mono")
		right("第 "+row.at+" 章",x+167,y+36,162,16,PALE if has_entry else DIM)
		fit(row.title if has_entry else "尚未归档",x+18,y+83,306,24,PAPER if has_entry else DIM,"heading")
		if has_entry:
			txt("读过" if prof.after_read.has(v+pick) else "未读",x+19,y+117,16,LIT)
			if archive: right("%d 份记录"%available(v).size(),x+192,y+117,137,16,PALE)
		else: txt("章末可进入重建现场",x+19,y+118,16,DIM)
		if lit or hot: corner(x-2,y-2,356,144,SUN if hot else MINT,16,2.)
		ln(x,y+139,x+352,y+139,MINT if lit else LINE,1.4)
	var row=rows[focus_no]
	var c=choice(focus_no)
	var shelf=available(focus_no)
	if c=="":
		txt("卷 0"+focus_no+"    /    尚无记录",80,607,34,DIM,"heading")
		para("第 "+row.at+" 章结束时，点「重建现场」解开四刻的摆法，听完当事人的话，决定如何处置。保留这次选择走到终章，这里才会有他们的后来。",80,674,1140,21,35,PALE,"ui",3)
	else:
		var d=row.variants[c]
		fit(d.title,78,580,670,35,PAPER,"heading")
		txt(d.place,81,620,18,DIM)
		fit("证言    /    "+d.evidence,81,666,658,19,LIT)
		for j in range(2): fit(d.answered[j],748,581+j*54,766,21,PALE)
		if shelf.size()>1:
			for j in range(shelf.size()):
				var z=shelf[j]
				tag("afedition:"+z,("已读" if prof.after_read.has(focus_no+z) else "记录")+" 0"+str(j+1),78+j*164,700,151,44,z==c,17)
		var cursor=int(prof.after_resume.get(focus_no+c,0))
		pill("after_read","接着看    ›" if cursor>0 else "看看后来    ›",78,775,235,61,true)
		if cursor>0: pill("after_start","从头看",333,775,150,61)
	if preferred!="" and unread:
		right("本页共 %d 份记录"%amount,977,814,260,18,PALE)
		pill("after_suggest","先看卷 0"+preferred,1272,775,252,61)
	elif amount>0: right("本页已读完",1140,813,378,18,MINT)

