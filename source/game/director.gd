extends RefCounted
# Offline narrative ranker. The planner is a small fitted network, the legal constraints are explicit.
# None of the inputs leave this session. It cannot modify proof, gate eligibility or absolute story facts.
const KEYS=["public","partner","local","quiet"]
const NAMES=["公共记录","共同校验","街区生活","个人边界"]
# Per-choice authored tags. Unmarked choices still have authored callbacks but do not alter preferences.
const TAGS={
	"001.fee":"lo","001.keeper":"lo","001.soup":"ql","001.permission":"pq","001.sign":"po",
	"002.letters":"ql","003.route":"qo","004.custody":"lp","005.rehear":"lo","006.copy":"po","007.heir":"lq","008.appeal":"po",
	"009.billingreply":"lo","009.preserve":"pq","010.notice":"po","011.care":"lq","012.stone":"lq",
	"013.terms":"op","014.nurse":"qo","015.audit":"po","016.amends":"lo","017.hearing":"po","018.familyvoice":"qp","019.dep":"qo","020.record":"ql","021.memo":"ol","022.ward":"lp","023.reclock":"pq","024.familywalk":"lo",
	"025.first":"op","026.copy":"pl","027.keepstamp":"po","028.interview":"qp","029.reply":"ol","030.stay":"pl","031.replyto":"pl","032.delivery":"ol",
	"039.rollcheck":"pq","040.care":"lo","042.watch":"pl","043.listen":"oq","044.hours":"op","045.carefees":"ol","046.marker":"lq","047.mark":"lo","048.scope":"op","049.receipt":"po","050.shared":"lo","050.grocer":"lp",
	"051.privacy":"oq","052.sister":"lo","053.quiet":"lo","054.appeal":"op","055.bus":"ol","056.copy":"pq","057.soup":"lq","058.terms":"lp","059.own":"lo","060.steer":"lp","061.trail":"oq","062.leaving":"ol",
	"063.beds":"lo","064.consent":"lq","065.renew":"lp","066.chart":"lq","067.publish":"op","068.layer":"po","069.route":"lo","070.bundles":"qp","071.footer":"po","072.pages":"lq","073.floor":"ol","074.seal":"ql",
	"075.gate":"lo","075.register":"ol","076.reserve":"ol","077.boy":"ol","078.correction":"lo","079.carrier":"po","080.insurance":"lp","081.alias":"oq","082.transfer":"oq","083.scope":"pq","084.access":"oq","085.guards":"lp","086.loss":"qo","087.witness":"po",
	"088.suspension":"pq","090a.notice":"lp","091.meal":"ol","092.appeal":"op","094.attend":"lp","095.burial":"lo","096.floor":"po","096a.copy":"qo","097.chest":"lq","099.appendix":"ol","100.cat":"pl"}
var model={}
func _init(data):
	model=data

func empty():
	var bytes=Crypto.new().generate_random_bytes(4)
	var key=bytes.decode_u32(0) if bytes.size()==4 else randi()
	return {"prefs":[1.,1.,1.,1.],"recent":[.25,.25,.25,.25],"examined":0,"presses":0,"extra":0,"discovered":0,"checks":0,"errors":0,"hints":0,"visits":0,"route_count":0,"record":[],"seed":int(key),"invitation_nonce":Crypto.new().generate_random_bytes(10).hex_encode(),"gate":false,"end":"","trail":[]}

func mark(s,tag,i,policy=-1):
	var p=s.director
	var c=policy
	if c<0 and TAGS.has(tag) and i<TAGS[tag].length(): c="oplq".find(TAGS[tag].substr(i,1))
	if c<0 or c>3: return
	p.prefs[c]+=2.25 if policy>=0 else 1.
	for j in range(4): p.recent[j]=.66*p.recent[j]+(.34 if j==c else 0.)

func input_for(s):
	var p=s.director
	var x=[]
	var sum1=0.
	for q in p.prefs: sum1+=q
	for q in p.prefs: x.append(clampf(2.*q/sum1,0.,1.))
	x.append(clampf((p.presses+1.)/(p.examined+2.),.0,1.))
	x.append(clampf((p.discovered+1.)/(p.extra+2.),.0,1.))
	x.append(clampf(1.-(p.errors+1.)/(p.checks+p.errors+2.),0.,1.))
	x.append(.5+.5*tanh(s.trust/4.))
	x.append(clampf((p.route_count+1.)/(p.visits+2.),0.,1.))
	x.append(clampf((p.hints+1.)/(p.checks+2.),0.,1.))
	x.append_array(p.recent)
	return x

func forward(x):
	var a=x.duplicate()
	var weights=model.layers
	for i in range(0,weights.size(),2):
		var c=weights[i+1].duplicate()
		for k in range(a.size()):
			for j in range(c.size()): c[j]+=a[k]*weights[i][k][j]
		a=c
		if i<weights.size()-2:
			for k in range(a.size()): a[k]=tanh(a[k])
	var norm=0.
	var top=a.max()
	for k in range(a.size()):
		a[k]=exp(a[k]-top)
		norm+=a[k]
	for k in range(a.size()): a[k]/=norm
	return a

func score(s):
	var x=input_for(s)
	var dist=forward(x)
	var rank=[0,1,2,3]
	rank.sort_custom(func(i,j): return dist[i]>dist[j])
	return {"at":s.chapter,"x":x,"mass":dist,"rank":rank,"version":model.version}

static func window(seed_value):
	# Three independent four-bit windows. A bijective rotation leaves all 4096 equiprobable states.
	var n=int(seed_value)
	return (n&15)==3 and ((n>>10)&15)==7 and ((n>>24)&15)==11

func eligible(s):
	if s.chapter!="050" or s.start_from!="001": return false
	if s.director.errors>3 or s.director.hints>0: return false
	if s.director.route_count<8 or s.director.discovered<6: return false
	for c in range(1,50):
		if not "%03d"%c in s.saved_chapters: return false
	for flag in ["009.preserve","023.reclock","027.keepstamp"]:
		if s.flags.get(flag,-1)!=0: return false
	return window(s.director.seed)


# A constrained planner for mutually exclusive assignments. A masked explanation is the
# score difference after replacing one group with neutral readings (not a causal claim).
const SIGNALS=["累计选择","证人追问","自选取证","推断复核","协作记录","接案习惯","提示使用","最近选择"]
const GROUPS=[[0,1,2,3],[4],[5],[6],[7],[8],[9],[10,11,12,13]]
func explain(data,policy):
	var x=data.x
	var baseline=[.5,.5,.5,.5,.5,.5,.5,.5,.5,.5,.25,.25,.25,.25]
	var shifts=[]
	var strongest=0
	for n in range(GROUPS.size()):
		var neutral=x.duplicate()
		for i in GROUPS[n]: neutral[i]=baseline[i]
		var d=data.mass[policy]-forward(neutral)[policy]
		shifts.append(d)
		if absf(d)>absf(shifts[strongest]): strongest=n
	var err=0.
	for v in data.mass: err-=v*log(maxf(.00000001,v))/log(4.)
	return {"effect":shifts,"feature":strongest,"spread":clampf(err,0.,1.)}

func assign(s,sites,b):
	var r=score(s)
	var order=[]
	var total=0.
	for k in range(sites.size()):
		if k==b: continue
		total+=r.mass[sites[k].policy]
		order.append(k)
	order.sort_custom(func(i,j):
		var a=r.mass[sites[i].policy]
		var z=r.mass[sites[j].policy]
		return a>z if a!=z else i<j)
	var stars=[]
	for i in range(sites.size()):
		stars.append(0. if i==b else r.mass[sites[i].policy]/maxf(total,.000000001))
	var policy=sites[order[0]].policy
	r.merge(explain(r,policy))
	r["order"]=order
	r["stars"]=stars
	r["cold"]=s.decisions.size()<3
	r["gap"]=stars[order[0]]-stars[order[1]]
	r["winner"]=policy
	r["scope"]="partners"
	r["blocked"]=b
	return r

