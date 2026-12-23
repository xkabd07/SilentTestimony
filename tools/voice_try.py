from tts_ov import *
import json
m=getengine(sys.argv[1])
lines=json.loads(Path('writing/ch1.json').read_text('utf8'))
def find(c,n=0):
    return [s.split('|')[-1] for a in lines.values() for s in a if s.startswith(c+'|') and 12<len(s.split('|')[-1])<22][n]
for key,speaker,speaker_dir,seed in [('j','aiden','沉稳冷静的成年男声，音域中低，字音干净，克制，语调自然，不要拖长。',439),('x','dylan','开朗明快的青年男声，有笑意，语气亲切俏皮。',107),('w','uncle_fu','有点沙哑的中老年男声，小心翼翼，犹豫，迟疑。',107),('b','ryan','清冷的年轻男声，清晰利落地分析事实，平静，自然，收尾干净。',239)]:
    text=find(key)
    print(key,text)
    y,rate=generate(m,text,speaker,'用自然的标准普通话说话。'+speaker_dir,seed)
    sf.write("qa/audition/test_"+sys.argv[1]+'_'+key+".wav",y,rate)
