extends RefCounted
# Integer mechanisms. No random numbers, file access or scene state here.
# A board is complete only when its mechanism has accepted two different pieces.
const MOVES=[
	[],
	["左片","中轴","右片"],
	["左谱","右谱"],
	["左模","中模","右模"],
	["第一槽","第二槽","第三槽"],
	["左边匀出","右边匀出","从左退回","从右退回"],
	["左扣","中扣","右扣"],
	["左上","上","右上","左","中央","右","左下","下","右下"],
	["低声","中声","高声","顿拍"]
]
const TITLES=["","并影","接拍","压泥","送珠","匀雪","穿结","试纹","试奏"]
const DO=[
	"",
	"让每圈亮点和同色缺口重合。左、右片各带动中轴一格，转中轴则只动自己。",
	"拖转两面谱轮，让轮沿的小菱形与外面的三角扣对齐。实心点有声，空心点留空，可试听。",
	"向下拖铜柄，压深两格，旁边的泥会隆起一格。向上提能退回。让三个白尖都对上青色刻线。",
	"拖动槽尾上下调节，让白尖通向青圈。投一颗珠子试试，看看它能不能滚到右边的软垫上。",
	"从中舱拖一勺冷砂到雪托。多了就往回拖，让两侧的砂面刚好碰到各自的横线。",
	"拖动绳头和邻位交换，或点中间的双箭头。让三根承重绳的日、潮、叶纹分别对准底扣。空位对短横。",
	"右盘是试泥，按一处，连同相邻的上下左右一起翻出或抹去纹路。与左盘相同后，下拉木柄给两块真坯定形。",
	"照亮起的琴键复奏八拍，顿拍也要按。可以重听，或点拍号、摇手柄听单音。键盘用 D F J K。"
]
const CHIMES=[[0,2,0,1],[1,3,2,2],[2,1,3,0]]
const BEATS=[[1,0,0,1,0,0,1,0],[1,1,0,0,1,0,0,1],[0,1,0,1,1,0,1,0]]
const STAMP=[[1,0,1,1,1,1,0,1,0],[1,0,1,1,1,0,0,1,1],[0,1,1,1,1,0,1,0,0]]

func fresh(v):
	return {"v":v,"intro":false,"slots":[-1,-1],"pick":-1,"state":[],"target":[],"history":[],"checked":false,"dials":0,"readback":false,"trail":[]}

func filled(b):
	return b.slots.size()==2 and -1 not in b.slots and b.slots[0]!=b.slots[1]

func valid(b):
	if not b is Dictionary or b.get("v",0) not in range(1,9) or not b.get("slots") is Array or b.slots.size()!=2: return false
	for x in b.slots+[b.get("pick",-2)]:
		if x not in [-1,0,1,2]: return false
	if b.slots[0]>=0 and b.slots[0]==b.slots[1]: return false
	if not b.get("history") is Array or not b.get("state") is Array or not b.get("target") is Array: return false
	if b.history.size()>64 or not b.get("trail") is Array or b.trail.size()>10:return false
	if b.get("dials",-1)<0 or not b.get("checked") is bool:return false
	for point in b.trail:
		if point not in [0,1,2]:return false
	for entry in b.history:
		if not entry is Dictionary or entry.get("k",-1) not in range(MOVES[b.v].size()) or entry.get("d",0) not in [-1,1]:return false
	if not filled(b): return b.state.is_empty() and b.target.is_empty()
	var check=fresh(b.v)
	check.slots=b.slots.duplicate()
	start(check)
	if check.target!=b.target or check.state.size()!=b.state.size(): return false
	for a in [b.state]+b.history.map(func(r): return r.get("at",[]) if r is Dictionary else []):
		if not legal_state(b,a): return false
	return not b.checked or matches(b)

func legal_state(b,a):
	if not a is Array or a.size()!=b.state.size(): return false
	var v=b.v
	for y in a:
		if not (y is int or y is float) or not is_finite(y) or y!=int(y): return false
		if v in [1,2] and y not in range(8): return false
		if v==3 and absi(y)>30: return false
		if v==4 and y not in range(3): return false
		if v==5 and y not in range(13): return false
		if v==6 and a.count(y)!=1: return false
		if v==7 and y not in [0,1]: return false
	if v==6 and (not a.has(0) or not a.has(1) or not a.has(2) or not a.has(3)): return false
	if v==5 and a[0]+a[1]+a[2]!=12: return false
	if v==8 and a[0] not in range(b.target.size()+1): return false
	return true

func place(b,i,x):
	if i not in [0,1] or x not in range(3): return false
	if b.slots[i]==x: return false
	if b.slots[1-i]==x: b.slots[1-i]=b.slots[i]
	b.slots[i]=x
	b.pick=-1
	start(b)
	return true

func start(b):
	b.history=[]
	b.trail=[]
	b.dials=0
	b.checked=false
	b.state=[]
	b.target=[]
	if not filled(b): return
	var l=b.slots[0]
	var r=b.slots[1]
	var code=l*3+r
	match b.v:
		1:
			b.target=[(l*2+1)%8,(code+3)%8,(r*3+6)%8]
			b.state=[(b.target[0]+l+1)%8,(b.target[1]+2+r)%8,(b.target[2]+8-r-1)%8]
		2:
			b.target=[(2+l*3)%8,(r+5)%8]
			b.state=[(b.target[0]+5+r)%8,(b.target[1]+l+1)%8]
		3:
			b.target=[2+l,2+((l+r)%3),2+r]
			b.state=b.target.duplicate()
			for k in [l,r,l,3-l-r]: push(b.state,k,-1)
		4:
			b.target=[(l+2)%3,(l+r)%3,(r+1)%3]
			b.state=[(b.target[0]+1)%3,(b.target[1]+2)%3,(b.target[2]+1)%3]
		5:
			b.target=[3+l,6-l-r,3+r]
			b.state=[1,10,1]
		6:
			b.state=[0,1,2,3]
			b.target=[r,3,3-l-r,l]
		7:
			b.target=STAMP[l].duplicate()
			if r>l: b.target.reverse()
			b.state=b.target.duplicate()
			for k in [l,3+r,6+(3-l-r),3,5]: flip(b.state,k)
		8:
			b.target=CHIMES[l]+CHIMES[r]
			b.state=[0]

func push(a,k,amt):
	a[k]+=2*amt
	if k>0: a[k-1]-=amt
	if k<2: a[k+1]-=amt

func flip(a,k):
	for pos in range(9):
		if absi(pos%3-k%3)+absi(floori(pos/3.)-floori(k/3.))<=1: a[pos]=1-a[pos]

func turn(b,k,d=1):
	if not filled(b) or k<0 or k>=MOVES[b.v].size() or d not in [-1,1]: return false
	var a=b.state.duplicate()
	match b.v:
		1:
			a[k]=posmod(a[k]+d,8)
			if k!=1: a[1]=posmod(a[1]+d,8)
		2: a[k]=posmod(a[k]+d,8)
		3: push(a,k,d)
		4: a[k]=posmod(a[k]+d,3)
		5:
			var n=0 if k%2==0 else 2
			var step=1 if k<2 else -1
			a[n]+=step
			a[1]-=step
		6:
			var tmp=a[k]
			a[k]=a[k+1]
			a[k+1]=tmp
		7: flip(a,k)
		8:
			if a[0]>=b.target.size(): return false
			if b.target[a[0]]==k: a[0]+=1
			else: a[0]=0
	if not legal_state(b,a): return false
	b.history.append({"at":b.state.duplicate(),"k":k,"d":d})
	if b.history.size()>64: b.history.pop_front()
	if b.v==6:
		b.trail.append(k)
		if b.trail.size()>10: b.trail.pop_front()
	b.checked=false
	b.dials+=1
	b.state=a
	return true

func undo(b):
	if b.history.is_empty(): return false
	b.state=b.history.pop_back().at
	if b.v==6 and not b.trail.is_empty(): b.trail.pop_back()
	b.checked=false
	return true

func matches(b):
	if not filled(b): return false
	if b.v==8: return b.state[0]==b.target.size()
	return b.state==b.target

func solved(b):
	return matches(b) and (b.v not in [4,8] or b.checked)

func balance(a,t):
	# Solve the 3x3 discrete pressure system. Inverse is integral on reachable states.
	var d=[t[0]-a[0],t[1]-a[1],t[2]-a[2]]
	return [roundi((3*d[0]+2*d[1]+d[2])/4.),roundi((d[0]+2*d[1]+d[2])/2.),roundi((d[0]+2*d[1]+3*d[2])/4.)]

func advice(b):
	if not filled(b) or matches(b): return []
	var a=b.state
	var t=b.target
	match b.v:
		1,2,4:
			var count=3 if b.v==4 else 8
			for k in ([0,2,1] if b.v==1 else range(a.size())):
				var diff=posmod(t[k]-a[k],count)
				if diff!=0: return [k,1 if diff<=count*.5 else -1]
		3:
			var path=balance(a,t)
			for k in range(3):
				if path[k]!=0 and absi(a[k]+2*signi(path[k]))<=30:
					var next=a.duplicate()
					push(next,k,signi(path[k]))
					if legal_state(b,next): return [k,signi(path[k])]
			# Only a protective bound can impede a direct move at the edge.
			if not b.history.is_empty(): return [-1,0]
		5:
			for k in [0,2]:
				if a[k]>t[k]: return [2 if k==0 else 3,1]
			for k in [0,2]:
				if a[k]<t[k]: return [0 if k==0 else 1,1]
		6:
			for i in range(4):
				if a[i]!=t[i]: return [a.find(t[i])-1,1]
		7:
			for mask in range(1,512):
				var c=a.duplicate()
				var first=-1
				for k in range(9):
					if mask&(1<<k):
						if first<0: first=k
						flip(c,k)
				if c==t: return [first,1]
		8: return [t[a[0]],1]
	return []
