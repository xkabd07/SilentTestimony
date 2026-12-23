extends RefCounted
# Silent performance has its own clock. Changing typewriter speed never changes
# a character's phrasing. Only compile the line being performed, once.
const REST="，。、！？；：…—,.!?;:\n \t"
const SILENT="‘’“”「」『』《》（）()【】[]·"
const LONG="。？！!?；;\n"
const LENGTH={"j":.221,"b":.205,"x":.173,"t":.213,"w":.197}
var openings=PackedFloat64Array()
var breaks=PackedFloat64Array()
var end_at=.0
var actor=""
var sentence=""
var feeling=""

func prepare(who,line,mood):
	if actor==who and sentence==line and feeling==mood:return
	actor=who
	sentence=line
	feeling=mood
	openings.clear()
	breaks.clear()
	var seed=absi(hash(who))
	var tempo=float(LENGTH.get(who,.187+float(seed%35)*.001))
	if mood in ["soft","eyes"]:tempo*=1.105
	elif mood=="shock":tempo*=.895
	var cursor=.047+float(seed%51)*.001
	var phrase=0
	var gap=.0
	for i in line.length():
		var ch=line[i]
		if ch in SILENT:continue
		if ch in REST:
			var pause=.285 if ch in LONG else .166
			if ch in "…—":pause=.24 if gap==.0 else minf(.61,gap+.19)
			if ch in "、 ":pause=.092
			gap=maxf(gap,pause)
			continue
		if gap>.0:
			if phrase>2 and gap>.14:breaks.append(cursor+.016)
			cursor+=gap
			phrase=0
			gap=.0
		var stamp=absi(hash(ch+str(i)+who))
		var duration=tempo*(.895+.021*float(stamp%11))
		if i+1==line.length() or line[i+1] in REST:duration*=1.14
		if ch in "的吗了呢吧啊着地过":duration*=.86
		var bite=.19 if ch in "不别白把帮被并没吗门明买怕碰凭" else .065
		var open_for=.54+.028*float(stamp%6)
		openings.append(cursor+bite*duration)
		openings.append(cursor+minf(.86,bite+open_for)*duration)
		cursor+=duration
		phrase+=1
	end_at=cursor if not openings.is_empty() else .0
	if end_at>.83 and (line.contains("…") or (seed+line.length())%4==0):
		breaks.append(end_at+.07)

func parted(t):
	return t>=0. and t<end_at and (openings.bsearch(t,false)%2)==1

func blinking(who,now,elapsed=-1.):
	# Five unequal intervals, a distinct phase and tempo for every performer.
	# Rest on selected phrase boundaries instead of blinking on a new word.
	var seed=absi(hash(who+" / eye"))
	var speed=.931+float(seed%137)*.001
	var local=fposmod(now*speed+float(seed%1861)*.01,19.63)
	var span=.104+.004*float(seed%8)
	if elapsed>=.0 and who==actor:
		if feeling=="shock" and elapsed<.38:return false
		var n=breaks.bsearch(elapsed)
		if n>0 and elapsed-breaks[n-1]<.91:
			return elapsed-breaks[n-1]<span*1.12
		if n<breaks.size() and breaks[n]-elapsed<.73:return false
	for beat in [.42,4.17,9.32,12.09,16.53]:
		if local>=beat and local<beat+span:return true
	return false

# Move whole drawings about their standing marks. Do not rotate the face
# separately or distort the collar. The partner responds later, not in unison.
func shift(who,mood,side,active,now,age,clock):
	var seed=absi(hash(who+" / pose"))
	var size=.82+.033*float(seed%13)
	var breath=now*(1.21+.027*float(seed%17))+.23*float(seed%31)
	var v=Vector2(.52*cos(breath*.52),.97*sin(breath)+.19*sin(2.*breath-.6))
	var turn=smoothstep(.0,.24,age)*(1.-smoothstep(.24,.74,age))
	if active:
		var strong=mood=="shock"
		v.x+=side*(-5.8 if strong else (3.3 if mood=="focus" else 1.75))*turn
		v.y+=(-5.3 if strong else 1.25)*turn
		if actor==who and end_at>.54 and clock>.0:
			var finish=smoothstep(end_at-.22,end_at+.06,clock)*(1.-smoothstep(end_at+.06,end_at+.46,clock))
			v.y+=finish*(-1.7 if sentence.ends_with("？") else 1.4)
	elif mood!="shock" and clock>=.0:
		var delay=.33+float(seed%23)*.01
		var listen=smoothstep(delay,delay+.25,age)*(1.-smoothstep(delay+.25,delay+.72,age))
		v+=Vector2(side*1.5,1.9 if mood in ["soft","eyes"] else .59)*listen
	return v*size
