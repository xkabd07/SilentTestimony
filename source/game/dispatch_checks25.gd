extends RefCounted
# Non-visual checks use the real input dispatcher and reload the resulting save.
# Try mistakes without committing them to a story route's error counters.
static func exercise(driver,g,answer):
	var b=g.flow.active()
	var d=b.dispatch25
	var desk=g.transit.desk
	var n=str(int(d.volume))
	if not desk.valid(g.s,b):driver.fail("dispatch initial "+n);return
	var baseline=g.s.temp.duplicate(true)
	var codes=g.transit.solve(b,0,100,[0])
	var attempts=0
	for path in codes:
		g.activate("resetgraph")
		for k in path.slice(1):g.activate("loc:"+str(k))
		if g.s.temp.route!=path or (g.s.temp.cost<=b.limit)!=(path==answer) or not desk.valid(g.s,b):
			driver.fail("dispatch calculation "+str(path));return
		attempts+=1
		if path!=answer:g.activate("trip_keep")
	if d.volume==8:
		g.activate("resetgraph")
		g.activate("loc:1")
		if g.s.temp.memo=="" or g.s.temp.route!=[0]:driver.fail("stair");return
		attempts+=1
	g.activate("resetgraph")
	g.activate("loc:"+str(answer[1]))
	driver.roundtrip("path_half_"+n)
	if not driver.active:return
	var saved=g.s.temp.duplicate(true)
	g.activate("trip_swap")
	if g.s.temp.route!=saved.keep25:driver.fail("comparison swap");return
	g.activate("trip_swap")
	if g.s.temp.route!=saved.route or g.s.temp.keep25!=saved.keep25:driver.fail("comparison restore");return
	g.activate("pathundo")
	if g.s.temp.route!=[0]:driver.fail("first leg undo");return
	g.activate("trip_lesson")
	g.activate("trip_step:1")
	g.activate("trip_lesson")
	for k in answer.slice(1):g.activate("loc:"+str(k))
	var old={"mode":"path","temp":baseline,"ev":g.s.ev}
	if not desk.valid(old,b):driver.fail("legacy itinerary");return
	for test in [{"route":[0,0]},{"cost":-1},{"route":[0,-1]},{"route":[0,1.5]},{"passed":[null]},{"keep25":[0,5]},{"cite25":["unknown"]},{"read25":3},{"cite25":[d.docs[0],d.docs[0]]}]:
		var sample={"temp":g.s.temp.duplicate(true),"mode":"path","ev":g.s.ev}
		sample.temp.merge(test,true)
		if desk.valid(sample,b):driver.fail("bad itinerary "+str(test));return
	for i in range(d.docs.size()):
		var id=d.docs[i]
		if id in d.need:continue
		g.activate("trip_view:"+str(i))
		g.activate("trip_cite")
		if desk.proof_ok(d,g.s.temp.cite25):driver.fail("wrong item accepted");return
		g.activate("trip_cite")
	for id in d.need:
		g.activate("trip_view:"+str(d.docs.find(id)))
		g.activate("trip_cite")
	driver.roundtrip("path_proof_"+n)
	if not driver.active:return
	if not desk.proof_ok(d,g.s.temp.cite25) or g.s.temp.route!=answer:driver.fail("dispatch resume");return
	g.activate("submit")
	if g.s.mode!="talk" or g.s.dialogue!=b.done:driver.fail("delivery did not play");return
	print("DISPATCH ",n," paths=",attempts," approved=",answer," records=",d.need)
