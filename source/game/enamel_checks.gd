extends RefCounted
# Review completed rubbings through both original notebook entries.
const Album=preload("res://world/enamel_file.gd")
var enabled="--enamel-file" in OS.get_cmdline_user_args()
var visited=[]
var keep={}
var substantiated={}
var intent=false
var denied=0
var checked=false

func frame(r,g):
	if not enabled:return
	var panel=g.shell.panel
	if panel=="enamel_copy":
		var file=g.shell.tooth_file
		if file.count>0 and g.time-file.changed<.29:return
		var key=str(file.mode)
		if file.mode==0:key+="_"+str(file.spot_id)+"_"+str(int(file.exposure))
		if key not in visited:visited.append(key)
		if r.contact:r.snap("med_leaf_"+key)
	elif panel=="notes" and g.shell.age>.06 and g.shell.note_id in ["dental","local"]:
		if g.shell.link_from=="local" and visited.size()>=5:intent=true
		if r.contact:r.snap("med_card_"+g.shell.note_id+("_intent" if g.shell.link_from!="" else ""))

func review(r,g):
	if not enabled or g.s.mode!="talk" or g.s.key!="dental_ok" or g.s.line<1:return false
	if not checked:
		if not Album.valid(g.s) or not Album.accessible(g.s.ev):r.finish(false,"未封存本次拓片");return true
		keep=g.s.ev.local.crown22.duplicate(true)
		substantiated=g.s.links.duplicate(true)
		for fault in [{"v":0},{"v":1.},{"tooth":17},{"part":"B-115"},{"extra":false},{"form":[0,0]},{"form":[.0,1]},{"dates":[]},{"dates":[1,"0"]},{"dates":[2,0]},{"check":"uncertain"}]:
			var clone=g.s.duplicate(true)
			clone.ev.local.crown22.merge(fault,true)
			if not Album.valid(clone):denied+=1
		var old=g.s.duplicate(true)
		old.ev.local.erase("crown22")
		if Album.accessible(old.ev) or not Album.valid(old):r.finish(false,"旧册误发手工描线");return true
		var edited=g.s.duplicate(true)
		edited.ev.dental.crown22=edited.ev.local.crown22
		if Album.valid(edited):r.finish(false,"误把本地封存片归给船医");return true
		var older={"chapter":"002","ledger":{"001":g.s.ev.duplicate(true)},"ev":{}}
		if not Album.valid(older):r.finish(false,"后章复查不可用");return true
		older.ledger["001"].erase("receipt")
		if Album.valid(older):r.finish(false,"缺少手写原件");return true
		if denied!=11:r.finish(false,"档案形制复查 "+str(denied));return true
		checked=true
		r.chain([["save",1.],["slot:3",1.],["tab:load",1.],["slot:3",1.],["accept",1.]])
		return true
	if not Album.accessible(g.s.ev) or g.s.ev.local.crown22!=keep:r.finish(false,"检材存读更改印记");return true
	if r.once("trace_from_local"):
		r.tap("notes")
		var page=floori(g.s.ev.keys().find("local")/8.)
		for i in range(floori((g.s.ev.size()-1)/8.)-page):r.tap("prev")
		r.chain(["clue:local","connect","crown_view","cf:spot:0","cf:clear","cf:clear","cf:spot:1","cf:sheet:1","cf:sheet:2","back","back","back"])
		return true
	if r.once("trace_from_ship"):
		r.tap("notes")
		var page=floori(g.s.ev.keys().find("dental")/8.)
		for i in range(floori((g.s.ev.size()-1)/8.)-page):r.tap("prev")
		r.chain(["clue:dental","crown_view","cf:sheet:0","back","back"])
		return true
	var ok=visited.size()>=5 and intent and keep==g.s.ev.local.crown22 and g.s.links==substantiated
	r.report["notations"]={"mismatch":denied,"intent":intent,"visited":visited,"unchanged":ok,"source":keep}
	r.finish(ok,"齿面复查、顺序与日期精度" if ok else "复查顺序或连线漂移 "+str(visited))
	return true
