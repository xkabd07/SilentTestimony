"""Standalone casting lab, fixed stock voice IDs only. No remote inference."""
from pathlib import Path
import sys, os, json, time
root=Path(__file__).resolve().parents[1]
here=Path(__file__).parent
sys.path[:0]=[str(here/"tts_lib"),str(here/"lib")]
import soundfile as sf
import numpy as np
from scipy import signal
def load_tts(threads=2):
    import sherpa_onnx as t
    here=Path(__file__).parent
    os.chdir(root)
    home='tools/synthesis/kokoro-multi-lang-v1_1/'
    k=t.OfflineTtsKokoroModelConfig(model=home+'model.onnx', voices=home+'voices.bin', tokens=home+'tokens.txt',
      data_dir=home+'espeak-ng-data',lexicon=home+'lexicon-us-en.txt,'+home+'lexicon-zh.txt')
    p=t.OfflineTtsConfig(model=t.OfflineTtsModelConfig(kokoro=k,num_threads=threads))
    if not p.validate():raise RuntimeError(p)
    m=t.OfflineTts(p)
    print("local",m.sample_rate,"Hz /",m.num_speakers,"stock speakers", flush=True)
    return m
def make(m, line, sid, speed=1):
    a=m.generate(text=line,sid=sid,speed=speed)
    x=np.array(a.samples,dtype=np.float32)
    if x.size<500 or not np.isfinite(x).all() or np.max(np.abs(x))<.005:
        raise ValueError((sid,line))
    return x,a.sample_rate
def pitch(x,rate):
    h=np.hanning(1200)
    fs=[]
    for s in range(0,len(x)-1200,360):
        q=h*x[s:s+1200]
        if np.std(q)<.009:continue
        r=signal.correlate(q,q,method='fft')[1199:]
        peaks=signal.find_peaks(r,height=.35*r[0])[0]
        peaks=peaks[(peaks>rate/380)&(peaks<rate/65)]
        if len(peaks)>0:fs.append(rate/peaks[np.argmax(r[peaks])])
    return np.percentile(fs,[10,50,90]).round().astype(int).tolist() if fs else [0,0,0]
if __name__=="__main__":
    m=load_tts()
    path=root/'qa/audition'
    path.mkdir(exist_ok=True)
    test=json.loads((root/'writing/ch1.json').read_text(encoding="utf8"))['wake'][-1].split('|')[-1]
    for i in list(range(58,103))+[4,8,11,15,19,22,27,31,33,39,41,48,51,53,56]:
        t=time.time()
        x,r=make(m,test,i)
        sf.write(path/(str(i)+'.wav'),x,r)
        print(i, pitch(x,r),round(len(x)/r,2),round(time.time()-t,2),flush=True)

