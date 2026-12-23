extends RefCounted
# Visit every exposed feature on both surfaces, using the same focus contract
# as a player. No story mutations or direct button calls from this check.
var seen={}
var reviews={}
var pending=[]
var steps=0
var mistakes=[]
func step(tape,g):
	var p=g.cases.plait
	var t=g.s.temp
	var b=g.flow.active()
	var wanted=""
	if not pending.is_empty():
		if not p.editing() or t.lacing[pending[0]]!=pending[1]:mistakes.append("selection "+str(pending))
		pending.clear()
	if p.editing():
		var v=t.lacing
		var ix=p.index_of(b,v.a,v.b)
		if ix<0:tape.finish(false,"没有反向对应的物证");return true
		var pair=b.pairs[ix]
		if v.a!=pair.b or v.b!=pair.a:mistakes.append("order "+str(ix))
		if v.phase=="read":
			for side in ["left","right"]:
				var key=v.a if side=="left" else v.b
				var target=p.target25(v,key)
				for k in 3:
					var j=(target+k+1)%3
					var id="line:"+side+":"+str(j)
					var stamp=key+"."+str(j)
					if not seen.has(stamp):
						wanted=id
						break
				if wanted!="":break
				if v[side]!=target:
					wanted="line:"+side+":"+str(target)
					break
			if wanted=="":wanted="plait_ok"
		else:
			var n=p.FINDINGS[p.finding(pair)].correct
			if not reviews.has(p.finding(pair)):
				if v.opinion!=(n+1)%3:wanted="line:opinion:"+str((n+1)%3)
				elif v.msg=="":wanted="plait_ok"
				else:
					reviews[p.finding(pair)]=v.msg
					wanted="plait_cancel"
			elif v.opinion!=n:wanted="line:opinion:"+str(n)
			else:wanted="plait_ok"
	else:
		for e in b.pairs:
			if g.cases.pair_id(e.a,e.b) in t.solution:continue
			var i=t.pool.find(e.b)
			if t.selected==i:i=t.pool.find(e.a)
			wanted="node:"+str(i)
			break
		if wanted=="":wanted="submit"
	if tape.age<.085:return true
	var active=g.keyboard and wanted==g.focus_id
	if active:
		steps+=1
		if wanted.begins_with("line:"):
			var side=wanted.get_slice(":",1)
			var index=int(wanted.get_slice(":",2))
			pending=[side,index]
			if side!="opinion":
				var key=t.lacing.a if side=="left" else t.lacing.b
				seen[key+"."+str(index)]=true
				if g.at(g.center_for(wanted))!=wanted:mistakes.append("overlap "+key+" "+wanted)
				if g.at(p.row_pins[wanted])!=wanted:mistakes.append("pin "+key+" "+wanted)
				if tape.stamp_shots:tape.snap("stud_"+key+str(index))
	tape.desk_button(active,wanted)
	return true

func verify(tape):
	var expected=33 if tape.branch_combo=="10" else 24
	var keys=6 if tape.branch_combo=="10" else 4
	tape.report["trace_buttons"]={"seen":seen,"reviews":reviews,"mistakes":mistakes,"steps":steps}
	for row in tape.full:
		if "_link_" not in row.get("screen",""):continue
		if row.get("id","").begins_with("line:") and row.get("kind","")!=tape.input_desk:return false
	return reviews.size()==keys and seen.size()==expected and mistakes.is_empty() and pending.is_empty()
