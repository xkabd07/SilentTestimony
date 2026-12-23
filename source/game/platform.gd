extends RefCounted
# Conditional GodotSteam bridge. No account, entitlement or online identity is assumed.
var steam
var online=false
var app_id=0
var mapped={}
var cached=[]
func attach(settings):
	app_id=int(settings.get("app_id",0))
	mapped=settings.get("achievements",{})
	if app_id<=0 or not Engine.has_singleton("Steam"): return
	steam=Engine.get_singleton("Steam")
	if not steam.has_method("steamInitEx"): return
	var result=steam.call("steamInitEx",app_id)
	online=result is Dictionary and int(result.get("status",-1))==0
func tick():
	if online and steam.has_method("run_callbacks"): steam.call("run_callbacks")
func unlock(id):
	if not online or not mapped.has(id): return
	if steam.has_method("setAchievement") and steam.has_method("storeStats"):
		if steam.call("setAchievement",mapped[id]): steam.call("storeStats")
func sync(keys):
	for id in keys: unlock(id)

