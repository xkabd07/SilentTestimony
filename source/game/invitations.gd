extends RefCounted
# Per-save, voluntary choices only. Offers use a fixed four-feature preference
# vocabulary, with a hard mask applied BEFORE probability normalization.
var params={}
var director

func _init(data,base):
	params=data
	director=base

func state():
	var cov=[]
	for i in range(4):
		var row=[.0,.0,.0,.0]
		row[i]=float(params.prior_variance)
		cov.append(row)
	return {"version":params.version,"mean":[.0,.0,.0,.0],"cov":cov,"n":[0,0,0,0],"odds":.0,"steps":0}

func load_state(s):
	var old=s.director.get("attentions",{})
	if old.get("version","")!=params.version: return state()
	return old

func valid(m):
	if not m is Dictionary or m.get("version","")!=params.version: return false
	for key in ["mean","cov","n"]:
		if m.get(key,[]).size()!=4: return false
	for i in range(4):
		if m.cov[i].size()!=4 or m.cov[i][i]<.0 or not is_finite(m.mean[i]): return false
		for j in range(4):
			if not is_finite(m.cov[i][j]) or absf(m.cov[i][j]-m.cov[j][i])>.000001: return false
	return is_finite(m.odds) and m.steps>=0

static func normalize(x):
	var a=x.duplicate()
	var highest=float(a.max())
	var sum_exp=.0
	for i in range(a.size()):
		a[i]=exp(float(x[i])-highest)
		sum_exp+=a[i]
	for i in range(a.size()): a[i]/=sum_exp
	return a

static func sigmoid(x):
	return 1./(1.+exp(-clampf(float(x),-25.,25.)))

func estimate(m,mass,policies):
	var base=[]
	var adjusted=[]
	var adventurous=[]
	for k in policies:
		var prior=params.gain*log(maxf(.00001,float(mass[k])))
		base.append(prior)
		adjusted.append(prior+m.mean[k])
	var calibrated=normalize(base)
	var biased=normalize(adjusted)
	var strength=sigmoid(params.log_prior+params.evidence_gain*m.odds)
	var final=[]
	for i in range(policies.size()):
		var k=policies[i]
		var score=lerpf(calibrated[i],biased[i],strength)
		final.append(score)
		var bonus=sqrt(maxf(.0,m.cov[k][k]))
		adventurous.append(.55*log(maxf(.00001,score))+params.curiosity*bonus-params.repetition*log(1.+m.n[k]))
	var novelty=normalize(adventurous)
	for i in range(policies.size()):
		novelty[i]=lerpf(novelty[i],1./policies.size(),params.minimum_uniform_mass)
	return {"calibrated":calibrated,"adapted":biased,"weight":strength,"score":final,"novelty":novelty}

func observe(m,mass,policies,chosen):
	# Rejected options must actually have been available and distinguishable.
	if chosen<0 or chosen>=policies.size() or policies.size()<2: return
	for k in policies:
		if k not in range(4) or policies.count(k)>1: return
	var pred=estimate(m,mass,policies)
	m.odds=clampf(m.odds*params.evidence_decay+log(pred.adapted[chosen]/pred.calibrated[chosen]),-12.,12.)
	var rho=float(params.retention)
	var count=1./(policies.size()-1)
	var c=m.cov
	var w=m.mean
	for i in range(4):
		w[i]*=rho
		for j in range(4):
			c[i][j]*=rho*rho
			if i==j: c[i][j]+=(1.-rho*rho)*params.prior_variance
	var yes=policies[chosen]
	for no in policies:
		if yes==no: continue
		var diff=[]
		for i in range(4): diff.append(c[i][yes]-c[i][no])
		var prior=params.gain*(log(maxf(mass[yes],.00001))-log(maxf(mass[no],.00001)))
		var p=sigmoid(w[yes]-w[no]+prior)
		var curvature=count*p*(1.-p)
		var den=1.+curvature*(diff[yes]-diff[no])
		for i in range(4):
			w[i]+=diff[i]*(count*(1.-p)/den)
			for j in range(4): c[i][j]-=diff[i]*diff[j]*curvature/den
	m.n[yes]+=1
	m.steps+=1

func learn(s,alternatives,index,automatic=false,mass=[]):
	if automatic or index<0 or index>=alternatives.size(): return
	var policies=[]
	for site in alternatives:
		var key=site.get("policy",-1)
		if key is String: key=director.KEYS.find(key)
		if int(key) not in range(4): return
		policies.append(int(key))
	var m=load_state(s)
	observe(m,director.score(s).mass if mass.is_empty() else mass,policies,index)
	s.director.attentions=m

func entropy_token(s):
	# A separate draw independent of the rare branch and of global animation RNG.
	# Existing v0.6 saves get stable legacy entropy without calling window().
	if not s.director.has("invitation_nonce"):
		var source="legacy/"+str(s.director.seed)+"/"+s.get("start_from","")
		s.director.invitation_nonce=source.sha256_text().left(20)
	return str(s.director.invitation_nonce)

func offer(s,people,event):
	var m=load_state(s)
	var x=director.score(s)
	var ids=[]
	for e in people: ids.append(int(e.policy))
	var v=estimate(m,x.mass,ids)
	var unit=(float((entropy_token(s)+"/"+event).sha256_text().left(8).hex_to_int())+.5)/4294967296.
	var ref=v.score.find(v.score.max())
	# Track introductions separately from voluntary policy choices. A delegated
	# action may have already shown a character, it cannot teach a preference.
	var count=s.director.get("introductions",[0,0,0,0])
	var total=.0
	for i in range(ids.size()):
		v.novelty[i]/=pow(1.+count[ids[i]],.88)
		total+=v.novelty[i]
	var draw=ids.size()-1
	var cursor=.0
	for i in range(ids.size()):
		v.novelty[i]=lerpf(v.novelty[i]/total,1./ids.size(),.06)
		cursor+=v.novelty[i]
		if unit<cursor and draw==ids.size()-1: draw=i
	x.merge(v)
	x["novel"]=draw
	x["suggested"]=ref
	x["manual_count"]=m.steps
	x["prior_count"]=count.duplicate()
	x["event"]=event
	x["policies"]=ids
	x["scope"]="street"
	x["estimator"]=params.version
	return x

func accept(s,people,pick,mode,chart):
	var record=chart.duplicate(true)
	record["auto"]=mode!="manual"
	record["method"]=mode
	record["choice"]=pick
	record["label"]=people[pick].name
	s.director.record.append(record)
	var counts=s.director.get("introductions",[0,0,0,0])
	counts[int(people[pick].policy)]+=1
	s.director.introductions=counts
	learn(s,people,pick,record.auto,record.mass)
	if not record.auto: director.mark(s,"",pick,int(people[pick].policy))

