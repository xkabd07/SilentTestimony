extends RefCounted
# Pure finite-domain checker. All observations are local and unprivileged.
# An incomplete observation is never marked false just for being incomplete.
const ABC="ABCD"
const UNKNOWN=0
const FAIL=-1
const PASS=1
const EMPTY=[[-1,-1,-1],[-1,-1,-1],[-1,-1,-1],[-1,-1,-1]]

func adjacent(i,j,edges):
	if i<0 or j<0 or i==j: return false
	return ABC[i]+ABC[j] in edges or ABC[j]+ABC[i] in edges

func fits(k):
	return PASS if k else FAIL

func compare_positions(a,b,same):
	if mini(a,b)<0: return UNKNOWN
	return fits((a==b)==same)

func in_range(n,free,expected):
	if n>expected or n+free<expected: return FAIL
	return PASS if free==0 else UNKNOWN

func check(grid,r,edges):
	var a=r[1]
	var b=r[2]
	match r[0]:
		"at","not":
			var x=grid[a][b]
			return UNKNOWN if x<0 else fits((ABC[x] in r[3])==(r[0]=="at"))
		"empty":
			var q=ABC.find(b)
			if q in grid[a]: return FAIL
			return UNKNOWN if -1 in grid[a] else PASS
		"same","different":
			return compare_positions(grid[a][b],grid[r[3]][r[4]],r[0]=="same")
		"near":
			var x=grid[a][b]
			var y=grid[a][r[3]]
			return UNKNOWN if mini(x,y)<0 else fits(adjacent(x,y,edges))
		"count":
			var count=0
			var free=0
			var point=ABC.find(b)
			for frame in grid:
				if frame[a]==point: count+=1
				elif frame[a]<0 and point not in frame: free+=1
			return in_range(count,free,r[3])
		"moves":
			var moved=0
			var open=0
			for t in range(3):
				var status=compare_positions(grid[t][a],grid[t+1][a],false)
				if status==PASS: moved+=1
				if status==UNKNOWN: open+=1
			return in_range(moved,open,b)
	return FAIL

func relevant(rule):
	match rule[0]:
		"moves","count": return [0,1,2,3]
		"same","different": return [rule[1],rule[3]]
		_: return [rule[1]]

func leg(a,b,edges):
	if -1 not in a and a==b: return ["still"]
	for i in range(3):
		if a[i]<0 or b[i]<0 or a[i]==b[i]: continue
		if not adjacent(a[i],b[i],edges): return ["jump",i]
		for j in range(i+1,3):
			if a[i]==b[j] and b[i]==a[j]: return ["swap",i,j]
	return []

func board_valid(g):
	if not g is Array or g.size()!=4: return false
	for f in g:
		if not f is Array or f.size()!=3: return false
		for x in f:
			if not x is int or x< -1 or x>3 or (x>=0 and f.count(x)>1): return false
	return true

func assess(grid,layout,facts):
	var done=0
	var invalid=[]
	var why=""
	var statuses=[]
	var first=-1
	for i in range(4):
		done+=3-grid[i].count(-1)
		if i==0: continue
		var problem=leg(grid[i-1],grid[i],layout.edges)
		if not problem.is_empty():
			invalid.append(i)
			if why!="": continue
			var pref=layout.times[i-1]+" → "+layout.times[i]+"   "
			match problem[0]:
				"still": why=pref+"三件都没动。每段至少一件换位。"
				"jump": why=pref+layout.actors[problem[1]]+"走过了没有直连的两处。"
				"swap": why=pref+layout.actors[problem[1]]+"和"+layout.actors[problem[2]]+"不能迎面互换。"
	for i in range(facts.size()):
		var status=check(grid,facts[i].rule,layout.edges)
		if status==FAIL and first<0: first=i
		statuses.append(status)
	if why=="" and first>=0: why="第 %02d 条观察与落点冲突   ·   "%(first+1)+facts[first].source
	return {"filled":done,"status":statuses,"invalid":invalid,"issue":why,"first":first,"good":why.is_empty() and done==12 and statuses.count(PASS)==facts.size()}

func solve(layout,facts,limit=2):
	# Used only by an explicit second hint request and by structural checks.
	# There is no authored layout solution in the build.
	var singles=[[],[],[],[]]
	var grid=EMPTY.duplicate(true)
	for t in range(4):
		for i in range(4):
			for j in range(4):
				if i==j: continue
				for k in range(4):
					if k==i or k==j: continue
					grid[t]=[i,j,k]
					if compatible(grid,layout,facts): singles[t].append([i,j,k])
		grid[t]=[-1,-1,-1]
	var solved=[]
	extend(solved,grid,singles,0,layout,facts,limit)
	return solved

func compatible(grid,layout,facts):
	for fact in facts:
		if check(grid,fact.rule,layout.edges)==FAIL: return false
	return true

func extend(result,grid,singles,i,layout,facts,limit):
	if i==4:
		result.append(grid.duplicate(true))
		return
	for q in singles[i]:
		if i>0 and not leg(grid[i-1],q,layout.edges).is_empty(): continue
		grid[i]=q
		if compatible(grid,layout,facts): extend(result,grid,singles,i+1,layout,facts,limit)
		if result.size()>=limit: break
	grid[i]=[-1,-1,-1]

func diagnose(layout,facts,tentative,when):
	var solutions=solve(layout,facts)
	if solutions.size()!=1: return "观察不足以确定全部路线。请核对当前的现场材料。"
	var grid=solutions[0]
	# Correct a placed contradiction first. Otherwise give a single anchor on
	# the active frame. Never fill in any square or disclose a final claim.
	for located in [true,false]:
		for d in range(4):
			var time=(when+d)%4
			for who in range(3):
				var dest=grid[time][who]
				var now=tentative[time][who]
				if dest==now or (now>=0)!=located: continue
				var label=layout.times[time]+"，"+layout.actors[who]
				var suffix="。再看与这处相连的两段路线。" if time in [1,2] else "。再核对相邻的时刻。"
				return label+("需要改放在" if located else "可以先放在")+layout.locations[dest]+suffix
	return "落点全部满足证言。看清最后两刻谁先抵达，回放后再比较三种说法。"

