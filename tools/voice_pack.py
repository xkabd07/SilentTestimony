"""Grade the local Chinese synthetic line takes and publish playable, *provisional* audio.
This is a mechanical gate. It cannot verify pronunciation, interpretation or rights.
"""
from pathlib import Path
import os, sys, hashlib, re, json, collections
for k in ("OMP_NUM_THREADS","MKL_NUM_THREADS","OPENBLAS_NUM_THREADS"):os.environ[k]='1'
import numpy as np
import soundfile as sf
from scipy import signal
from listen_check import norm
root=Path(__file__).resolve().parents[1]
takes=root/'audio/candidates'
out=root/'source/voices'
manifest=root/'source/data/voices.json'
def jread(f,default=None):return json.loads(f.read_text('utf-8-sig')) if f.exists() else default
def dump(f,d):
    blob=json.dumps(d,ensure_ascii=False,separators=(',',':')).encode()
    if not f.exists() or f.read_bytes()!=blob:
        tmp=f.with_suffix('.new')
        tmp.write_bytes(blob)
        os.replace(tmp,f)
def rms(x):return float(np.sqrt(np.mean(x*x)+1e-12)) if x.size else .0
def block(x,rate,freq):
    n=max(1,int(rate/freq))
    return np.sqrt(np.mean(np.square(np.pad(x,(0,(-len(x))%n)).reshape((-1,n))),axis=1))
def digest(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def syll(s):
    # Distinguish dropped initials, repeats, additional words, all digits and punctuation-free identifiers.
    return norm(s.replace("扩调","扩掉").replace("待调件","待掉件").replace("校零","较零").replace("校准","较准").replace("地黑","的黑").replace("地说","的说").replace("锚检","毛检").replace("陆案","鹿案"))
def grade(t,who,c,rate,x):
    faults=[]
    a,b=syll(t['audible']),syll(c['recognized'])
    if not b or a!=b:faults.append("听写有差异")
    if not c['end'] and a[-1:]!=b[-1:]:faults.append("尾音")
    if who=='l' and c['voice']!='dylan':faults.append('更换声线')
    if c['who']!=who or c['text']!=t['text']:faults.append("串句")
    if syll(c['audible'])!=a:faults.append("旧读法")
    if rate!=24000 or x.ndim!=1 or len(x)<max(9600,len(a)*rate/8.5) or len(x)>rate*(1.8+len(a)*.58):faults.append("异常时长")
    if not np.all(np.isfinite(x)) or np.max(np.abs(x))<.045 or np.sum(np.abs(x)>.9996)>6:faults.append("异常电平")
    if rms(x[-int(rate*.025):])>.029:faults.append("尾部有截断风险")
    if rms(x[:int(rate*.005)])>.072:faults.append("起音截断风险")
    if np.mean(block(x,rate,30)<.003)>.6:faults.append("大量静音")
    return faults
def master(x,rate,who):
    # Leave short inhalations intact, filter inaudible rumble, match voiced RMS,
    # use restrained gain reduction per phrase and a safety ceiling below full scale.
    x=signal.sosfilt(signal.butter(2,65,btype='highpass',fs=rate,output='sos'),x)
    tuning={'l':91,'老许':96,'w':94,'蒲岸生':103,'陶晚芹':94,'姜大娘':91,'何盛然':95,'项信生':106,'龚绮':102,'尹七':103}
    if who in tuning:
        # Prestaged secondary speakers use a more distant, individual timbre.
        x=signal.resample_poly(x,100,tuning[who])
    if who=='s':
        x=signal.sosfilt(signal.butter(1,[230,6800],btype='bandpass',fs=rate,output='sos'),x)
        x=x+.058*np.pad(x,(299,0))[:len(x)]-.027*np.pad(x,(424,0))[:len(x)]
    v=np.flatnonzero(abs(x)>.004)
    x=x[max(0,v[0]-int(.112*rate)):v[-1]+int(.189*rate)]
    db=block(x,rate,12)
    strength=rms(db[db>max(db)*.11])
    x=x*min(5.2,.130/max(strength,.0001))
    x=np.tanh(x*1.28)/1.28
    x[:120]*=np.linspace(0,1,120)
    x[-200:]*=np.linspace(1,0,200)
    x=np.pad(x,(480,1632))
    return x
def run():
    out.mkdir(exist_ok=True)
    rows=jread(takes/'index.json')
    approved=jread(root/'audio/director.json',{})
    prev=jread(manifest,{})
    edits=jread(root/"audio/edits.json",{})
    report=[];accepted={};missing=[];count=collections.Counter();yes=collections.Counter()
    for token,row in rows.items():
        who=row['who']
        count[who]+=1
        assert token==hashlib.sha256((who+'|'+row['text']).encode()).hexdigest()[:18]
        file=out/(token+'.ogg')
        options=[]
        for idx in range(5):
            name=token+'-'+str(idx)
            path=takes/(name+'.json')
            if not path.exists():continue
            try:c=jread(path)
            except json.JSONDecodeError:continue
            wav=path.with_suffix('.wav')
            if not wav.exists():continue
            x,hz=sf.read(wav,dtype='float64')
            head=edits.get(name,0)
            if head:
                # Reviewed breath and false-start removals, never write into source takes.
                assert 0<head<len(x)/hz-1
                x=x[round(hz*head):]
            faults=grade(row,who,c,hz,x)
            review=approved.get(name,"")
            if review=="omit":faults.append("弃用")
            if review=="accept" and not [f for f in faults if f not in ['听写有差异','尾音']]:faults=[]
            report.append(dict(key=name,group=row["group"],actor=who,text=row["text"],heard=c["recognized"],length=c["length"],score=c['score'],reject=faults,review=review))
            if not faults:options.append((review=='accept',c['score']-.002*idx,name,hz,x,wav,c))
        if not options:
            if '--preserve' in sys.argv and token in prev:raise ValueError('No approved replacement for '+token)
            missing.append(token)
            if token in prev and file.is_file() and re.fullmatch('[0-9a-f]{18}',token):
                file.unlink()
                imp=file.with_suffix('.ogg.import')
                if imp.exists():imp.unlink()
            continue
        _,__,src,hz,x,wav,c=max(options,key=lambda a:a[:2])
        if '--preserve' in sys.argv and token in prev and prev[token]['source']!=src:raise ValueError('Take drift '+token)
        f=master(x,hz,who)
        level=np.minimum(1.,np.sqrt(block(f,hz,30)*5.4))
        encoded=''.join('0123456789abcdef'[int(round(float(v)*15))] for v in level)
        if not file.exists() or prev.get(token,{}).get("source")!=src or prev.get(token,{}).get("trim",0)!=edits.get(src,0) or '--rebuild' in sys.argv:
            sf.write(file,f,hz,format='OGG',subtype='VORBIS',compression_level=.48)
            back,rate=sf.read(file)
            assert rate==hz and abs(len(back)-len(f))<hz*.04 and np.max(abs(back))<1.04,src
        accepted[token]=dict(source=src,actor=who,trim=edits.get(src,0),length=round(len(f)/hz,4),lips=encoded)
        yes[who]+=1
    seconds=sum(d['length'] for d in accepted.values())
    dump(manifest,accepted)
    dump(root/'qa/voice_review.json',report)
    dump(root/'qa/voice_missing.json',missing)
    audit=dict(total=len(rows),active=len(accepted),provisional=True,seconds=round(seconds,1),speakers={who:[yes[who],count[who]] for who in count},faults=collections.Counter(s for r in report for s in r['reject']))
    dump(root/'qa/voice_status.json',audit)
    print(json.dumps(audit,ensure_ascii=False))
if __name__=='__main__':run()
