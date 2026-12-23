extends RefCounted
# Verify the player route through the manual. Navigation, retrieval
# and exit go through real keyboard events in the game's viewport.
const ROUTE={
	"valve":[KEY_G,"dictionary",0],
	"boots":[KEY_SLASH,"hint",2],"seal":[KEY_G,"dictionary",1],"palm":[KEY_F1,"help",3],
	"chair":[KEY_SLASH,"hint",7],"body":[KEY_G,"dictionary",8]}
var visited={}
var stage=0
var before=[]
var origin=""
var focus=""
var count=0
var elapsed=.0
func compare(g):
	return [g.s.bag,g.s.ev,g.s.log,g.s.flags,g.s.bad].duplicate(true)
func key(r,g,code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=code
		e.pressed=down
		r.injected=true
		g.get_viewport().push_input(e,true)
		r.injected=false
	r.event_note("keys",{"code":code,"fixture":origin,"guide_stage":stage,"focus":g.focus_id})
	count+=1
	r.press_count+=1
	r.stalls=.0
	r.age=.0
	if count>255:r.finish(false,"练习返回时无法还原焦点 "+origin)
func step(r,g):
	if not stage:
		if g.shell.panel!="" or g.s.get("mode","")!="bench":return false
		var b=g.s.bag
		var id=g.s.temp.get("pending","") if b.tool=="optic" else b.tool
		if not ROUTE.has(id) or visited.has(id):return false
		if r.age<.5:return true
		if id=="body" and not g.bench.slides.stable():return true
		origin=id
		before=compare(g)
		key(r,g,KEY_TAB)
		focus=g.focus_id
		if focus=="":r.finish(false,"键盘没有可选位置")
		stage=1
		return true
	if r.age<.18:return true
	var expected=ROUTE[origin]
	var dest=expected[1]
	var lab=g.guide.lab
	match stage:
		1:
			key(r,g,expected[0])
			stage=2
		2:
			if g.shell.panel!=dest:r.finish(false,"练习入口不可达 "+origin);return true
			if dest=="dictionary":
				var a=g.guide.terms[g.guide.term_idx]
				if lab.MAP.get(a[0],-1)!=expected[2] or g.shell.page!=floori(g.guide.term_idx/10.):
					r.finish(false,"词典没有定位到术语 "+origin)
					return true
			if g.focus_id=="openlab":
				r.snap("lab_entry_"+origin)
				key(r,g,KEY_ENTER)
				stage=3
			else:key(r,g,KEY_TAB)
		3:
			if g.shell.panel!="fieldlab" or lab.k!=expected[2]:r.finish(false,"实物课与现场不符 "+origin);return true
			key(r,g,KEY_RIGHT)
			stage=4
		4:
			if lab.goal<=.0:r.finish(false,"练习未移动 "+origin);return true
			key(r,g,KEY_PAGEDOWN)
			stage=5
		5:
			if lab.k!=(expected[2]+1)%lab.PLATES.size():r.finish(false,"练习无法换页 "+origin);return true
			key(r,g,KEY_ESCAPE)
			stage=6
		6:
			if g.shell.panel!=dest or g.focus_id!="openlab" or not g.keyboard:r.finish(false,"教学返回后键盘焦点丢失 "+origin);return true
			key(r,g,KEY_ESCAPE)
			stage=7
		7:
			if g.shell.panel!="" or g.focus_id!=focus or not g.keyboard or not g.hots.any(func(x):return x[0]==focus):
				r.finish(false,"教学返回现场后焦点丢失 "+origin)
				return true
			if before!=compare(g):
				r.finish(false,"实物练习改变了现场 "+origin)
				return true
			visited[origin]=[dest,lab.PLATES[expected[2]][0],focus]
			r.snap("lab_return_"+origin)
			stage=0
	return true
func verified(r):
	r.report["course_keys"]={"visited":visited,"inputs":count}
	return visited.size()==ROUTE.size() and stage==0
