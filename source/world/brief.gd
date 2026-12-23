extends "res://world/binder.gd"
# Draft and proof impression only. Authorisation to sign still belongs to both
# characters at the next choice, including the separate-opinions route.
const SOURCE=[
	["contract","twins","续存原契   ×   公示层","在册条目共用登记号。原契约定谁能依法承名。"],
	["p7","stub","出单回执   ×   读取摘要","成文同秒，三份时间页都取自 P–7。原始采样另存。"],
	["statement","chair","修订口供   ×   夹持器","老廖看到的是预约表。内侧仍有三处未定年的痕迹。"],
	["dental","local","船医原账   ×   检材袋","船医港历 11831，望津门诊 11842 年一月。两批用料。"]]
const RIGHT=[1,3,0]
const ITEMS=["计时","齿科","身份锚"]
const CLAUSES=["成文时间与生理终止的关系","同一齿位与修复来源的关系","在册编号与实体锚的关系"]
var item=-1
var start=Vector2.ZERO
var lifted=false
var wing
func _init(owner):
	super(owner)
	wing=preload("res://world/carbon_lock.gd").new(g)
func cancel():
	lifted=false
	wing.cancel()
func reset():
	cancel()
	wing.reset()
	item=-1
func normalise(b):
	# Older saves held the proposed clauses but had no attachments. Bring the
	# reader back to the first unverified citation and retain those drafts.
	if b.get("brief_schema",0)!=1:
		b.brief_schema=1
		b.stage=0
		b.slot=0
		b.turn=false
		b.labels={}
		b.selected=-1
		b.tapped=[]
		b.notice=-1
		b.pressed=false
	wing.prepare(b)
func update(b,dt):
	normalise(b)
	if g.down=="":lifted=false
	wing.update(b,dt)
func cited(b,i): return b.labels.get(str(i),-1)==RIGHT[i]
func filed(b):
	return cited(b,0) and cited(b,1) and cited(b,2) and -1 not in b.columns
func ready(b):
	return filed(b) and b.get("turn",false) and b.get("stage",0)==2
func hint(b):
	if b.stage==0: return "按本页的题目配附件。计时查 P-7，齿科查两份原账，身份锚查原契和在册页。预约与夹持器另作现场调查。"
	if b.stage==1: return "选有材料支持、无需猜测的一行。时钟须复查原始记录，牙齿只能比修复，登记号不能给实体作证。"
	return wing.hint(b)
func hold(id,p):
	wing.begin(id,p)
	lifted=id=="stamp" or id.begins_with("cite:")
	if not lifted:return
	start=p
	item=-1 if id=="stamp" else int(id.get_slice(":",1))
func up(id,dest,p):
	if wing.release(id,dest,p,g.s.bag):return true
	if id!="stamp" and not id.begins_with("cite:"):return false
	if not lifted:return true
	lifted=false
	if id==dest or p.distance_to(start)<7.:
		g.activate(id,p)
	elif id=="stamp" and dest=="impress":
		impress(g.s.bag)
	elif dest.begins_with("clause:") and id.begins_with("cite:"):
		bind(g.s.bag,int(id.get_slice(":",1)),int(dest.get_slice(":",1)))
	else:
		g.s.bag.note="把螺印移到右下压口，也可轻点两次。" if id=="stamp" else "把双联签拖到对应的行，也能轻点附到当前行。"
	g.checkpoint()
	return true
func impress(b):
	if b.stage!=2 or not filed(b):return
	b.note=""
	wing.press(b)
	g.checkpoint()
func revisit(b,i):
	wing.reset_proof(b)
	b.slot=i
	b.stage=1 if cited(b,i) else 0
	b.selected=-1
func reject(b,i):
	b.notice=i
	if i not in b.tapped: b.tapped.append(i)
	b.columns[i]=-1
	b.wing22.writers[i]=-1
	revisit(b,i)
	g.checkpoint()
func bind(b,n,i):
	if b.stage!=0 or n not in range(4) or i not in range(3): return
	if n!=RIGHT[i]:
		var reason="这组记录没有说明%s。"%CLAUSES[i]
		if n==2: reason="口供与夹痕留作追查开机的附件。这页只谈计时、齿科和登记。"
		g.bench.wrong(reason)
		return
	for id in [SOURCE[n][0],SOURCE[n][1]]:
		if not g.s.ev.has(id):
			g.bench.wrong("档内缺少一份附件，不能引用。")
			return
	b.labels[str(i)]=n
	b.note=""
	b.wrong=.0
	revisit(b,i)
	wing.file(b,i)
	g.reset_focus()
	g.checkpoint()
func click(id):
	var b=g.s.bag
	normalise(b)
	if wing.action(id,b):return
	var n=int(id.get_slice(":",1))
	if id.begins_with("clause:") and n in range(3):
		revisit(b,n)
		g.sound.fx("paper")
	elif id=="cite_again" and b.stage==1:
		b.labels.erase(str(int(b.slot)))
		b.wing22.filed.erase(int(b.slot))
		revisit(b,b.slot)
	elif id.begins_with("cite:"): bind(b,n,int(b.slot))
	elif id.begins_with("rule:") and b.stage==1 and n in range(6):
		var i=int(n/2.)
		if i!=b.slot or not cited(b,i): return
		b.columns[i]=n%2
		wing.write(b,i)
		b.notice=-1
		b.turn=false
		g.checkpoint()
		for k in 3:
			if b.columns[k]==-1 or not cited(b,k):
				revisit(b,k)
				g.reset_focus()
				return
		b.stage=2
		g.reset_focus()
	elif id=="stamp" and b.stage==2 and filed(b) and b.wing22.state==0:
		b.pressed=true
		b.turn=false
		g.sound.fx("focus")
	elif id=="impress" and b.pressed: impress(b)
func draw(b):
	normalise(b)
	wing.view.draw(self,b,wing)
