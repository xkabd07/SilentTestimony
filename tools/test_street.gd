extends SceneTree
const Rules=preload("res://world/street_rules.gd")

func _initialize():
	var r=Rules.new()
	var rng=RandomNumberGenerator.new()
	rng.seed=2812157
	var total=0
	for v in range(1,9):
		var got=[]
		var high=0
		for l in range(3):
			for j in range(3):
				if j==l: continue
				for pass_i in range(21):
					var b=r.fresh(v)
					r.place(b,0,l)
					r.place(b,1,j)
					if not r.valid(b) or r.matches(b): push_error("initial "+str(b));quit(1);return
					if pass_i>0:
						for step in range(pass_i*3):
							var k=rng.randi_range(0,r.MOVES[v].size()-1)
							var d=rng.randi_range(0,1)*2-1
							r.turn(b,k,d)
					if not r.valid(b): push_error("input "+str(b));quit(1);return
					var count=0
					while not r.matches(b):
						var guide=r.advice(b)
						if guide.is_empty() or count>124: push_error("stuck "+str(b));quit(1);return
						if guide[0]<0: r.undo(b)
						else: r.turn(b,guide[0],guide[1])
						count+=1
					b.checked=true
					if pass_i==0: got.append(count)
					high=maxi(high,count)
					if not r.valid(b) or not r.solved(b): push_error("final "+str(b));quit(1);return
					total+=1
		print(v," ",r.TITLES[v]," ",got," longest ",high)
	print("HANDWORK PASS ",total)
	quit(0)

