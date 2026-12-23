extends SceneTree
# Runs without a window. No profile, audio player or user save is created.
const P=preload("res://world/phrasing26.gd")
const Camera=preload("res://world/framing25.gd")
const Actor=preload("res://world/performer.gd")
const Acting=preload("res://world/acting.gd")
var s={"who":"b","quote":"你等等，先看这儿。","mode":"talk","mood":"focus"}
var cfg={"motion":true,"instant":true,"skip_read":false}
var shell={"panel":""}
var flow={"speech_clock":0.,"used_before":false}
var vocals={"current":""}
var fast=false
var time=.0
var checked=0
var failed=0
var rows=0
var speakers={}
var volumes={}
var p=P.new()

func expect(valid,tag):
	checked+=1
	if valid:return
	if failed<8:printerr("FAILED ",tag)
	failed+=1

func words(content):
	if content is Dictionary:
		for k in content:words(content[k])
	elif content is Array:
		for part in content:words(part)
	elif content is String and content.count("|")==2:
		var a=content.split("|")
		if a[1] not in ["focus","soft","calm","eyes","shock","angry","hard","sad"] or a[0] in ["n","s"]:return
		rows+=1
		speakers[a[0]]=1
		p.prepare(a[0],a[2],a[1])
		var last=-1.
		for j in range(0,p.openings.size(),2):
			var start=p.openings[j]
			var stop=p.openings[j+1]
			expect(last<start and start<stop and p.parted((start+stop)*.5) and not p.parted(stop),a[0])
			last=stop
		expect(not p.parted(-1.) and not p.parted(p.end_at+.03),a[0])

func _init():
	var actor=Acting.new(self)
	for name in DirAccess.get_files_at("res://data/book"):
		if not name.ends_with(".json"):continue
		var doc=JSON.parse_string(FileAccess.get_file_as_string("res://data/book/"+name))
		volumes[doc.vol]=true
		words(doc.beats)
	expect(volumes.size()==8 and rows>1000,"eight volumes")
	p.prepare("b","……？！","eyes")
	expect(p.openings.is_empty(),"punctuation")
	var count=0
	var blink_delta=0
	for i in 1200:
		flow.speech_clock=i/60.
		time=flow.speech_clock
		if actor.utter("b"):count+=1
		expect(not actor.utter("j"),"listening")
		if actor.blink_at("b")!=actor.blink_at("j"):blink_delta+=1
	expect(count>12 and count<103 and blink_delta>12,"instant")
	flow.speech_clock=actor.phrasing.openings[0]+.032
	expect(actor.utter("b"),"speaking")
	for panel in ["menu","log","picture"]:
		shell.panel=panel
		expect(not actor.utter("b"),"panel")
	shell.panel=""
	fast=true
	expect(not actor.utter("b"),"fast")
	fast=false
	cfg.motion=false
	expect(not actor.utter("b") and not actor.blink_at("b"),"motion")
	cfg.motion=true
	flow.speech_clock=-1.
	expect(not actor.utter("b"),"restored")
	for h in [["day23",2],["red23",1]]:
		expect(actor.use_lips(h[0],h[1],false) and not actor.use_lips(h[0],h[1],true),"rest mouth")
	var arm=Actor.new(self)
	var variations={}
	for rig in Actor.CARRIAGE:
		arm.rig_id=rig
		arm.pace=1.
		arm.mix=1.
		var vals=arm.carriage(.0,.0,.0,true)
		var opp=arm.carriage(.5,.0,.0,true)
		expect(is_zero_approx(vals[1]+opp[1]) and absf(vals[1])<.43,rig)
		variations[vals[1]]=1
	expect(variations.size()==6,"arm signatures")
	for hz in [24,30,60,90,120,144]:
		var c=Camera.new()
		var dt=1./hz
		var x=.5
		var center=.5
		for i in 8:
			x+=3./5000.
			center=c.follow(center,x,3.,5000.,72.,dt,true)
			expect(is_equal_approx(center,.5),"tap")
		for sign1 in [1.,-1.]:
			for i in hz:
				var dx=sign1*406.*dt
				x+=dx/5000.
				var before=center
				center=c.follow(center,x,dx,5000.,72.,dt,true)
				expect((center-before)*(center-c.aim)<=.0000000001 and absf(x-center)*5000.<145.,"bounded pan")
			for i in hz:center=c.follow(center,x,.0,5000.,72.,dt,true)
			expect(absf(center-c.aim)*5000.<.1,"camera rest")
		expect(c.follow(center,x,.0,5000.,72.,dt,false)==x,"motion off")
	print("PERFORMANCE26 ",volumes.size()," volumes, ",speakers.size()," labels, ",rows," dialogue records, ",checked," checks, failures=",failed)
	quit(int(failed>0))
