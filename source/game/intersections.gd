extends "res://ui/ink.gd"
# The admissible story is determined only by actions actually taken. A score
# is a guide, never a missing switch, never permission to replace testimony.
var rows={}
var by_chapter={}

# One bookplate for each investigation. This is the player's bookmark,
# never a photograph of a newly obtained clue.
const SETS=["returnport25","returncity25","returnwharf25"]
func plate(key,at,w,alpha=1.):
	if not rows.has(key):return
	var index=(int(key[1])-1)*3+int(key[2])-1
	var bank=floori(index/9.)
	var sheet=SETS[bank]
	if not g.has_tex(sheet):return
	var tx=g.tex(sheet)
	var unit=tx.get_size()/3.
	var center_uv=Vector2(index%3+.5,floori((index%9)/3.)+.5)/3.
	var half=Vector2(w*.5,w*.5*unit.y/unit.x)
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	for j in 48:
		var side=Vector2.from_angle(TAU*float(j)/48.)
		var z=Vector2(signf(side.x)*pow(absf(side.x),.42),signf(side.y)*pow(absf(side.y),.42))
		points.append(at+z*half)
		uv.append(center_uv+z*Vector2(.164,.162))
	g.draw_polygon(points,PackedColorArray([fade(Color.WHITE,alpha)]),uv,tx)

func setup():
	rows=g.files.read_json("res://data/intersections.json")
	for key in rows:
		var e=rows[key]
		for branch in e.branches.values():
			for beat in branch.beats:
				if beat.has("act25"):
					beat.act25.targets=beat.act25.targets.map(func(n):return int(n))
		for ch in [e.at,e.after]:
			if not by_chapter.has(ch): by_chapter[ch]=[]
			by_chapter[ch].append(key)

func history(e,s):
	var code=""
	for a in e.causes:
		if not s.flags.has(a): return ""
		code+=str(int(s.flags[a]))
	return code if code in e.branches else ""

func stamp(s):
	var value=""
	for key in by_chapter.get(s.chapter,[]):
		var e=rows[key]
		value+="|"+key+history(e,s)+str(int(s.flags.get(e.at+"."+key,-1)))
	return value

func splice(s,source,beats,slot,extra):
	if not by_chapter.has(s.chapter): return
	var edits=[]
	var special=s.director.gate and g.routes.rare.has(s.chapter)
	for key in by_chapter[s.chapter]:
		var e=rows[key]
		var code=history(e,s)
		if code=="": continue
		var part=e.branches[code]
		var action=int(s.flags.get(e.at+"."+key,-1))
		var visiting=e.at==s.chapter
		var field="before" if visiting else "after_before"
		var start=int(e.get(field+"_rare",e[field]) if special else e[field])
		var index=start+(extra if start>slot else 0)
		var add=[]
		if visiting:
			add.append({"type":"route","group":"fork","id":key,"ask":part.lead,"code":code,"options":[],"title":part.title,"style":part.style})
			if action==0:
				var bg=source.bg
				var loc=source.loc
				var music="noir"
				for z in range(start):
					var earlier=source.beats[z]
					bg=earlier.get("switch_bg",earlier.get("bg",bg))
					loc=earlier.get("switch_loc",earlier.get("loc",loc))
					music=earlier.get("music",music)
				for n in part.beats:
					var item=n.duplicate(true)
					item["fork"]=key
					if item.has("canal25"):
						var hour="午前" if special else "下午"
						item.merge({"time":hour,"recover_room25":[item.bg,item.loc,source.date,hour]})
					if key=="i11" and item.get("bg","")=="morgue": item["bg"]="foyer"
					add.append(item)
				add.append({"type":"return","bg":bg,"loc":loc,"music":music,"id":"fork_return","name":part.title,"arc":key,"result":part.result})
		elif action==0:
			add.append({"type":"talk","key":"reunion","cue":"signal","lines":part.later,"reunion":key,"headline":part.title})
			if key=="i71":add.back().merge({"dark25":-1,"ramp_return25":true})
		if not add.is_empty(): edits.append([index,add])
	edits.sort_custom(func(a,b): return a[0]>b[0])
	for op in edits:
		for j in range(op[1].size()): beats.insert(op[0]+j,op[1][j])

func offer(b):
	var s=g.s
	s.temp.rank=[0,1]
	s.temp.pred=g.routes.director.score(s)
	s.temp.focus=int(b.style) in s.temp.pred.rank.slice(0,2)
	g.sound.fx("prompt")

func accept(b,index):
	if index not in [0,1]: return
	var s=g.s
	var e=rows[b.id]
	var memo=s.temp.pred.duplicate(true)
	s.flags[s.chapter+"."+b.id]=index
	memo.decision=int(b.style) if index==0 else -1
	memo.event=b.id
	memo.label=b.title
	memo.focus=s.temp.focus
	s.director.record.append(memo)
	if index==0: g.routes.director.mark(s,"",0,int(b.style))
	var why="接下调查" if index==0 else "继续主案"
	g.flow.record_decision(b,index,e.title+" · "+b.title,why,0,["接下调查","继续主案"],{"fork":b.id,"code":b.code,"recommended":s.temp.focus})
	s.log.append(["岔路",b.title+" · "+why,s.loc])
	g.sound.fx("link")
	g.flow.next()

func draw(b):
	var e=rows[b.id]
	var t=g.s.temp
	var c=MINT if t.focus else SUN
	var names=g.routes.director.NAMES
	txt("岔   路      /      两个决定的交点",122,161,18,MINT,"bold")
	fit(e.title,119,245,930,44,PAPER,"title")
	plate(b.id,Vector2(1144,231),185.)
	right("可选调查   ·   "+names[int(b.style)],988,166,491,19,DIM)
	for i in range(2):
		var x=133
		var y=341+i*126
		var code=e.causes[i].get_slice(".",0)
		var chosen=int(b.code.substr(i,1))
		dia(x,y,11,DEEP)
		dia(x,y,7,c,false)
		ln(x+15,y,x+68,y,LINE)
		txt(code,x,y-31,16,DIM,"mono")
		var labels=e.get("cause_text_rare",e.cause_text) if g.s.director.gate else e.cause_text
		fit(labels[i][chosen],x+83,y+7,389,21,PAPER,"bold")
		ln(x+495,y,685,y,c,1.45)
		ln(685,y,754,404,c,1.45)
	dia(754,404,7,c)
	ln(761,404,823,404,c,1.5)
	dia(827,404,5,c,false)
	fit(b.title,863,350,613,31,PAPER,"heading")
	para(b.ask,864,412,575,22,35,PALE,"ui",4)
	var ph="刚才的做法和这件事有些相似。" if t.focus else "这次调查会换一个角度。"
	ln(122,590,1468,590,LINE,1.5)
	txt(ph+"接下后，第 "+e.after+" 章还会收到回音。",127,649,23,c,"bold")
	txt("继续主案会错过这一次现场，仍可正常推理。",126,700,20,DIM)
	pill("tree","决策树",126,760,185,59)
	pill("route:1","继续主案",890,730,255,70,false,true,23)
	pill("route:0","接下调查    ›",1179,730,289,70,true,true,23)

