"""Local audition reel. Index by immutable token, never amend source dialogue or waveform."""
from pathlib import Path
import sys,json,base64,io
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly
root=Path(__file__).resolve().parents[1]
d=root/'audio'/'candidates'
read=lambda p:json.loads(p.read_text('utf8'))
items=read(d/'index.json')
omit=read(root/'audio/director.json')
if sys.argv[1]=='prepare':
    ls=read(root/'qa/voice_missing.json')
    out=root/'qa'/'list12.json'
    if out.exists():assert read(out)==ls
    else:out.write_text(json.dumps(ls),'utf8')
    sys.exit(0)
m=read(root/'qa/list12.json')
buf=[];meta=[]
for a in sys.argv[1:]:
    k,_,dec=a.partition(':')
    token=m[int(k)] if k.isnumeric() else k
    takes=[p for p in sorted(d.glob(token+'-*.json')) if p.with_suffix('.wav').is_file() and omit.get(p.stem)!='omit']
    if not takes:continue
    eligible=[p for p in takes if dec==p.stem.split('-')[-1] or not dec]
    if not eligible:continue
    best=max(eligible,key=lambda p:read(p)['score'])
    data=read(best)
    meta.append((a,best.stem,items[token]['audible'],data['recognized']))
    audio,rate=sf.read(best.with_suffix('.wav'),dtype='float32')
    x=resample_poly(audio,16000,rate)
    y=np.clip(x*.76/max(.09,np.max(np.abs(x))),-.96,.96)
    buf.extend([y,np.zeros(6800,'f')])
if not buf:raise ValueError(sys.argv)
f=io.BytesIO();sf.write(f,np.concatenate(buf),16000,format='WAV',subtype='PCM_16')
print(json.dumps(meta,ensure_ascii=False))
print(base64.b64encode(f.getvalue()).decode('ascii'))
