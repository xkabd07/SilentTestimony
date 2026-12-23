extends RefCounted
# Transactional JSON saves. Numbered slots, auto and the reading profile have independent backups.
const SCHEMA := 5
const VOLS := ["","没有尸体的谋杀","太阳没有升起","十四分钟战争","死者共和国","无罪之城","不存在的星球","银河最漫长的一夜","静默证词"]
var g
var root="user://"
var books={}
var order=[]
var profile={}
var heads={}
var unreadable=[]
var active=0
var migration23
var wording24={}
var wording25={}
var dirty=false
var revision=ProjectSettings.get_setting("application/config/version")
var legacy=[]
var total_side=0
var vol_count={}
const SETTINGS={"volume":.73,"music":.65,"fx":.85,"amb":.63,"voiced":false,"dialogue":.90,"speed":35,"delay":2.8,"contrast":false,"motion":true,"size":1,"help":true,"skip_read":true,"fullscreen":false,"instant":false}
var ACHIEVES={
	"bytouch":["留作参照","找出上月同时扫到接头和同径管壁的记录。"],
	"onloan":["只借一页","与纪行舟核对两栏记录，到站收回权限。"],
	"tworows":["先留两行","交换读位，找出两次观测都支持的钟差。"],
	"scale":["半毫米的来路","翻看厨房纸本，分清读差、月差、估读误差和管段值。"],
	"diaphragm":["水停了，压力还在","合闸后，比对入户端的铜针和叶轮。"],
	"tripod":["给它留点余地","在校片下方试放三只球脚，找到回温时的滑动方向。"],
	"grazing":["借两面光","收回触针，两侧借光照出同一对旧印。"],
	"backlight":["一张合影，两道影子","依背号对照影向，把合影与授权分开。"],
	"twodates":["过零点的两枚扣","分清登记号和试读尾号，对齐末次动作与双签封箱。"],
	"studpin":["图角的钉孔","对齐两张异幅星图，追到新增地名引用的母本。"],
	"unmarked":["不替照片签名","分别核过洗印处、旧家信和实物交接，保留姓名空栏。"],
	"reednote":["河谱的第一行","对照触读纸带，追到转写和附表的出处。"],
	"trackbasis":["一张底片的两把尺","核回井内轮印的原始比例，用两处独立的交接记录检验指认。"],
	"threeline":["弯钩未合","用一张校读票复现错号，找到笔画之间被吞掉的两种空隙。"],
	"stroke":["两条压感线","比对同一段行笔和抬笔的压力。"],
	"threefold":["一源三收","查齐三处执行留存，保留同一出处。"],
	"obverse":["把灯放低","以托片短沟确认光线，再照签名背面。"],
	"notempty":["还差一层","核完设备与授权，调取预留原签。"],
	"dryproof":["水没过纸边","把站内收件、接救和进入决定分开核验。"],
	"no_claim":["空着的那一行","在接诊夹边保留无法确认的署名。"],
	"starfix":["对准远星","以双船观察核验替换灯和旧广播。"],
	"tracenib":["没有落下的墨","隔着保护层摹下笔尖的裂口，保留圆孔前的空白。"],
	"fivefold":["收好五件","逐一检视弧钥、钱夹、钢笔、内袋和折纸。"],
	"twinlight":["四处亮光","在望津湾辨明两组岸灯和倒影。"],
	"padded":["一箱家用","按领用人分清私人物品和借用件。"],
	"lintel":["伸手的高度","同一趟调查里比过两次扫描、核过席位、清点过私物，再把两把钥匙挂好。"],
	"leaves":["手松开以后","翻看比对尺，走完一次空行程，认出旧挡。"],
	"dryfold":["干燥的一角","在收费复核窗核过三份记录，分清首打、补发与签收。"],
	"nightmeal":["还有一份","对照柳塘巷两扇门，核对两晚的备餐和签收。"],
	"thirdhand":["再走一趟","跨旅程看过三份委托的实物，答对三道见闻小问。"],
	"returnstroke":["完整的一趟","核出轮架的检定质量，保留两趟往返记录。"],
	"custody":["一道黄线","复核两只同色封盒，分开保存计重和见证。"],
	"four":["袖口留半寸","用副盘记下收件时右腕的原数。"],
	"watchful":["熟门熟路","查看十八处细节，答对旧港的九个小问题。"],
	"glint":["余光","从一处不起眼的反光里，找到意料之外的物件。"],
	"byway":["隔墙有声","用两种视角找出一处隐藏空间。"],
	"door1":["别吵醒人","替下一位推门的人试一试换班凹间。"],
	"door2":["一个人也能坐","亲手辨出哪一块陶瓦会记住手温。"],
	"door3":["一寸光","在练手间，和纪行舟交接一次空托。"],
	"redsight":["光里合菱","在三号接头两次落尺，都先将蓝窗上的两半红菱对正再读数。"],
	"datum":["同一点","一次通过回路模拟和扫描对照，正确填写维修单。"],
	"lantern":["留到收市","在潮砖夜市，亲手点亮两张手作灯样。"],
	"noticed":["多看一眼","让没排上位置的人，亲手做完另一件事并留下回音。"],
	"allstreets":["沿街走过","在同一份旅程中完成八次街灯散步。"],
	"reconstruct":["四刻之间","让十二个落点都与观察吻合。"],
	"kept":["留下的人","完成一处现场重建，亲自决定下一步。"],
	"neighbors":["明年再来","听完八处重建现场里人物的后来。"],
	"dispatch":["各自的日子","看过八卷各一处散场以后的故事。"],
	"post":["蓝边回函","完整经手一件留港信函。"],
	"forked":["另一页","同一件信函留下两种不同的归档去向。"],
	"eight":["各有归处","在一次行程里留下八卷的本地回函。"],
	"home":["停暖以后","给三号接头卸压，保持公共回水畅通。"],
	"wakepair":["两个空位","返程核对签收时，先后用蓝片查过两笔无签收的写入。"],
	"secondleaf":["两人四手","试过铁夹的两只压脚，分别执笔完成同一份校样。"],
	"allpapers":["三种重影","在三份报告上分别合印依据、时刻和出单暗纹，保留异议。"],
	"time":["复印件","核对三份成文时间的共同来源。"],
	"full":["看过门缝的人","保全核验室的三处附带线索。"],
	"voice":["亲眼所见","让巡查人更正一项陈述。"],
	"salt":["这碗汤","听完门板那头的叮嘱。"],
	"pair":["同名异证","完成两份磨牙材料的保管链复核。"],
	"sign":["各留一格","提交第一份有限核验意见。"],
	"honest":["改过的笔录","提出质疑后接受退回，修订过度主张。"],
	"arc":["写在石上","完成卷一主案。"],
	"night":["走过长夜","完成第七卷。"],
	"ending":["回家","完成八卷行程。"],
	"side":["别人的生活","查完十八起支案。"],
	"echo":["余响","在重读中调出三处旧注。"]
}
func _init(game):
	g=game

func read_json(path):
	if not FileAccess.file_exists(path): return {}
	var h=FileAccess.open(path,FileAccess.READ)
	if not h: return {}
	var json=JSON.new()
	if json.parse(h.get_as_text())!=OK: return {}
	return json.data if json.data is Dictionary else {}

func setup(path):
	root=path
	for retired in ["leaves","redsight","scale","diaphragm","tripod","grazing"]:
		ACHIEVES.erase(retired)
	if g.demo:
		for k in ACHIEVES.keys():
			if k not in ["bytouch","onloan","redsight","scale","diaphragm","tripod","grazing","tracenib","fivefold","twinlight","leaves","dryfold","nightmeal","thirdhand","returnstroke","custody","four","watchful","glint","byway","door1","door2","door3","datum","lantern","noticed","home","time","allpapers","secondleaf","wakepair","full","voice","salt","pair","sign","honest"]: ACHIEVES.erase(k)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
	var names=DirAccess.get_files_at("res://data/book")
	for name in names:
		if not name.ends_with(".json"): continue
		var book=read_json("res://data/book/"+name)
		if book.get("beats",[]).is_empty():
			push_error("Bad chapter "+name)
			continue
		var key=name.get_basename()
		books[key]=book
		order.append(key)
		if book.get("side",0)>0: total_side+=1
		var v=int(book.vol)
		vol_count[v]=vol_count.get(v,0)+1
	order.sort()
	legacy=read_json("res://data/echoes.json").get("echoes",[])
	profile=read_protected("profile")
	for setter in {"settings":{},"unlocked":["001"],"complete":[],"read":{},"ach":[],"cg":[],"echo":[],"runs":0}.keys():
		if not profile.has(setter): profile[setter]={"settings":{},"unlocked":["001"],"complete":[],"read":{},"ach":[],"cg":[],"echo":[],"runs":0}[setter]
	if not profile.has("sample_mix23"):
		profile.settings.voiced=false
		profile.sample_mix23=true
	for k in SETTINGS:
		if not profile.settings.has(k): profile.settings[k]=SETTINGS[k]
	refresh()

func refresh():
	heads.clear()
	for i in range(13):
		var obj=read_protected("slot%02d"%i)
		if obj.get("meta") is Dictionary and books.has(obj.meta.get("chapter","")) and typeof(obj.meta.get("seconds")) in [TYPE_INT,TYPE_FLOAT] and typeof(obj.meta.get("loc"))==TYPE_STRING and typeof(obj.meta.get("at"))==TYPE_STRING:
			heads[i]=obj.meta

func read_protected(stem):
	for suffix in [".json",".json.bak"]:
		var file=root+stem+suffix
		if not FileAccess.file_exists(file): continue
		var obj=read_json(file)
		if typeof(obj.get("schema",0)) not in [TYPE_INT,TYPE_FLOAT] or obj.get("schema",0)>SCHEMA: continue
		var data=obj.get("data","")
		if typeof(data)==TYPE_STRING and not data.is_empty() and data.sha256_text()==obj.get("sha256",""):
			var parsed=JSON.parse_string(data)
			if parsed is Dictionary:
				if suffix.ends_with(".bak") and not unreadable.has(stem): unreadable.append(stem)
				return normalized(parsed)
	return {}

func normalized(v):
	if typeof(v)==TYPE_FLOAT:
		if is_finite(v) and floor(v)==v and absf(v)<9e15: return int(v)
	elif v is Array:
		for i in range(v.size()): v[i]=normalized(v[i])
	elif v is Dictionary:
		for key in v: v[key]=normalized(v[key])
	return v

func write_protected(stem,object):
	var path=ProjectSettings.globalize_path(root+stem+".json")
	var content=JSON.stringify(object,"",false,true)
	var f=FileAccess.open(path+".writing",FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify({"schema":SCHEMA,"version":revision,"data":content,"sha256":content.sha256_text()}))
	f.flush()
	var success=f.get_error()==OK
	f.close()
	if not success: return false
	if FileAccess.file_exists(path):
		if not unreadable.has(stem):
			if FileAccess.file_exists(path+".bak") and DirAccess.remove_absolute(path+".bak")!=OK: return false
			if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
		else:
			if DirAccess.rename_absolute(path,path+".damaged."+str(Time.get_ticks_usec()))!=OK: return false
			unreadable.erase(stem)
	return DirAccess.rename_absolute(path+".writing",path)==OK

func flush():
	if dirty:
		if not write_protected("profile",profile):
			g.notify("设置未写入，请检查存档目录。",true)
		else: dirty=false

func put(i):
	if g.s.is_empty() or g.s.get("mode","").is_empty(): return false
	var s=g.s
	var meta={"chapter":s.chapter,"at":Time.get_datetime_string_from_system(false,true),"seconds":s.play,"loc":s.loc,"mode":s.mode,"count":s.ev.size(),"beat":s.beat,"version":revision,"signature":g.flow.signature()}
	if not write_protected("slot%02d"%i,{"meta":meta,"session":s}):
		g.notify("存档写入失败。上一份档案仍可读取。",true)
		return false
	heads[i]=meta
	active=i
	return true

func resume(i):
	var file=read_protected("slot%02d"%i)
	if not file.get("session") is Dictionary or not file.get("meta") is Dictionary:
		g.notify("存档不存在或校验未通过。",true)
		return false
	var s=file.session
	if typeof(s.get("chapter"))!=TYPE_STRING or not books.has(s.chapter) or file.meta.get("chapter","")!=s.chapter or typeof(s.get("beat"))!=TYPE_INT or not s.get("director") is Dictionary:
		g.notify("无法定位存档的章节，当前进度未变。",true)
		return false
	for k in ["temp","bag","ev","flags","face","ledger"]:
		if not s.get(k) is Dictionary:
			g.notify("存档中的调查记录不完整。",true)
			return false
	for k in ["links","decisions","log","dialogue"]:
		if not s.get(k) is Array:
			g.notify("存档中的记录无法核对。",true)
			return false
	if typeof(s.get("mode"))!=TYPE_STRING or typeof(s.get("line"))!=TYPE_INT or (s.mode=="talk" and (s.line<0 or s.line>=s.dialogue.size())):
		g.notify("对话位置无效，当前进度未变。",true)
		return false
	for k in ["annex","walk","walks","partner","outings","rehearsal","fates","explored","mail"]:
		if s.has(k) and not s[k] is Dictionary:
			g.notify("存档中的支线记录异常。",true)
			return false
	if file.meta.get("version","")=="0.23.0":restore_wording24(s)
	if file.meta.get("version","") in ["0.23.0","0.24.0"]:restore_wording25(s)
	if not g.bench.packet.valid(s):
		g.notify("封袋的压印记录异常。当前进度未变。",true)
		return false
	if s.has("annex") and not g.environs.valid(s):
		g.notify("这份走访记录的房间、观察或分支无法复原，已保留当前位置。",true)
		return false
	if not s.has("mail"): s.mail={}
	if not s.has("outings"): s.outings={}
	if not s.has("fates"): s.fates={}
	if not s.has("walks"): s.walks={}
	if not g.street.valid(s):
		g.notify("此版本缺少对应的街区，或设施状态无法还原。当前进度未变。",true)
		return false
	if not g.rehearsals.valid(s):
		g.notify("这份现场重建档案无法核对。当前进度未变。",true)
		return false
	if not g.partners.valid(s):
		g.notify("无法核对分工、量具或已记读数，当前进度未变。",true)
		return false
	if not books.has(s.chapter) or not s.has("director") or s.beat< -1 or s.beat>g.routes.compile(s).size():
		g.notify("本构建没有这段章节。",true)
		return false
	if str(file.meta.get("version","")).get_slice(".",1).to_int()<20 and not s.director.has("appeal"):
		g.routes.Appeal.recover(s,g.routes.compile(s).size())
	if file.meta.get("version","")=="0.22.0":
		if not migration23:migration23=preload("res://game/upgrade23.gd").new(g)
		if not migration23.checked(s,file.meta):
			g.notify("旧档的场景或进度无法核对。原存档已保留。",true)
			return false
	if file.meta.get("version","")=="0.22.0":
		restore_wording24(s)
		restore_wording25(s)
	if g.flow.signature(s)=="invalid" or (file.meta.get("signature","")!="" and g.flow.signature(s)!=file.meta.signature):
		g.notify("这一段的调查结构已更新。请从章节开头重读。",true)
		return false
	if not g.bench.Morning.valid_pages(s):
		g.notify("窗边与卧室的观察次序无法核对，已保留当前进度。",true)
		return false
	if not preload("res://world/cold_record.gd").documents(s):
		g.notify("留影的部位或查验顺序与封存页不符，已保留当前进度。",true)
		return false
	if not preload("res://world/field_print.gd").valid_records(s):
		g.notify("现场描片与检视记录不符，已保留当前进度。",true)
		return false
	if not preload("res://world/enamel_file.gd").valid(s):
		g.notify("齿面拓片与封存记录不符，已保留当前进度。",true)
		return false
	if not preload("res://world/measurement_leaf.gd").valid(s):
		g.notify("纸本与三号接头的实测记录不符，已保留当前进度。",true)
		return false
	if s.bag.get("tool","")=="valve" and not g.bench.circuit.valid(s):
		g.notify("回路的状态和观察记录不符，已保留当前进度。",true)
		return false
	if s.bag.get("tool","")=="gauge":
		# A palm check temporarily owns the screen. Validate the exact drawer
		# state it will restore, with the same strict rules as a bench save.
		var work=s
		if s.has("examine"):
			work=s.duplicate(false)
			g.handling.put_back(work)
		if not g.gauge.valid(work) or not g.gauge.underside.valid(work):
			g.notify("比对尺的读数损坏，已保留当前进度。",true)
			return false
		if file.meta.get("version","")=="0.19.0":g.environs.finish_old_coupling(s)
		if not s.get("annex",{}).is_empty():
			g.notify("住区走访和管壁检视位置不符，已保留当前进度。",true)
			return false
	var widened=file.meta.get("version","")=="0.18.0" and g.environs.restore_018(s)
	g.s=s
	g.bench.packet.start()
	g.in_play()
	g.flow.restored()
	active=i
	if widened:g.notify("已展开当前房间。旧档里的观察和读数都保留了。")
	if file.meta.get("reopen23",false):g.notify("本处的玩法已更新。已保留调查进度，请重新操作这一项。")
	else:g.notify("读取了上一份备份" if unreadable.has("slot%02d"%i) else "档案已载入")
	return true

func earn(id):
	if not ACHIEVES.has(id) or profile.ach.has(id): return
	profile.ach.append(id)
	dirty=true
	g.notify("成就解锁   /   "+ACHIEVES[id][0])
	g.sound.fx("achieve")
	g.bridge.unlock(id)

func mark_cg(id):
	if g.has_tex(id) and not profile.cg.has(id):
		profile.cg.append(id)
		dirty=true

func unlock(id):
	if books.has(id) and not profile.unlocked.has(id):
		profile.unlocked.append(id)
		dirty=true

func time_string(seconds):
	return "%02d:%02d:%02d"%[int(seconds/3600.),int(seconds/60.)%60,int(seconds)%60]

# Text-only patches do not grant evidence or bypass the original signature.
# Match a complete (actor, mood, quote) row and never rewrite the player's history.
func restore_wording25(s):
	if wording25.is_empty():wording25=read_json("res://data/compat25.json")
	# Amend the presented note and matching clipping as one unit. All source
	# choices, prior links, old transcripts and unmatched clippings survive.
	var notes=wording25.get("notes",{})
	if s.get("arc_results") is Dictionary:
		for id in wording25.get("outcomes",{}):
			var prior=s.arc_results.get(id,"")
			if prior is String and wording25.outcomes[id].has(prior):
				s.arc_results[id]=wording25.outcomes[id][prior]
	var bags=[s.ev]
	if s.get("ledger") is Dictionary:bags.append_array(s.ledger.values())
	for bag in bags:
		if not bag is Dictionary:continue
		for item in bag.values():
			if not item is Dictionary or not item.get("note") is String:continue
			var before=item.note.sha256_text()
			var key=str(item.get("chapter",""))+"."+str(item.get("id",""))
			var titles=wording25.get("titles",{}).get(key,{})
			if titles.has(item.get("name","")):item.name=titles[item.name]
			var sources=wording25.get("sources",{}).get(key,{})
			if sources.has(item.get("source","")):item.source=sources[item.source]
			if not notes.has(before):continue
			# Commission and neighbourhood entries have R and T prefixes.
			# Collected items retain the chapter and the unprefixed spot ID.
			var clips=wording25.get("clippings",{})
			var from_slot=str(item.get("id",""))
			var arc="T"+from_slot.substr(1,1)+"."+from_slot if from_slot.begins_with("v") and from_slot.length()>2 and from_slot[1].is_valid_int() else ""
			var changes=clips.get(key,clips.get("R"+key,clips.get(arc,[])))
			if not changes.is_empty() and item.get("citations")==changes[0]:
				item.citations=changes[1].duplicate()
			item.note=notes[before]
	if s.mode=="talk":
		# A line reused in four different callbacks cannot be migrated
		# by text alone. Never infer an earlier decision from a score.
		for fork in wording25.get("forks",{}).get(s.chapter,{}).values():
			var route=""
			for id in fork.causes:
				var flag=s.flags.get(id,-1)
				if flag is int and flag in [0,1]:route+=str(flag)
			if route.length()==2 and fork.paths.has(route):refresh_words(s,fork.paths[route])
		# Before the split, ch.50 includes the appeal on both outcomes.
		# Afterwards "held" and "proposed detention" can share old wording.
		var branch=s.get("director",{}).get("gate",false) and g.routes.rare.has(s.chapter)
		var section=("r" if branch else "")+s.chapter
		refresh_words(s,wording25.get("chapter_rows",{}).get(section,{}))
		refresh_words(s,wording25.get("lines",{}))

func restore_wording24(s):
	if wording24.is_empty():wording24=read_json("res://data/compat24.json")
	refresh_words(s,wording24)

func refresh_words(s,dictionary):
	if s.get("mode")!="talk" or not s.get("dialogue") is Array:return
	if not s.get("line") is int or s.line<0 or s.line>=s.dialogue.size():return
	var lines=s.dialogue.duplicate()
	for i in lines.size():
		if not lines[i] is String: return
		var row=lines[i]
		var next=dictionary.get(row.sha256_text(),"")
		if next=="" or row.get_slice_count("|")!=3:continue
		if i==s.line and s.get("quote")!=row.get_slice("|",2):return
		lines[i]=next
	if s.dialogue!=lines:
		s.dialogue=lines
		s.quote=lines[s.line].get_slice("|",2)
