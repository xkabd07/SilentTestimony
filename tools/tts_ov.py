"""Built-in speaker preset audition. Model is local and loaded as OpenVINO IR."""
import os,sys,time
from pathlib import Path
t=Path(__file__).resolve().parent
os.environ['OPENVINO_TELEMETRY_DISABLED']='1'
os.environ['DO_NOT_TRACK']='1'
sys.path.insert(0,str(t/"ov_lib"))
import openvino_genai as ovg, openvino as ov
import numpy as np
import soundfile as sf
root=t.parent
os.chdir(root)
def getengine(device="CPU"):
    print("OV",ov.__version__,ov.Core().available_devices)
    path='tools/synthesis/voice_ov'
    start=time.time()
    opts={'INFERENCE_NUM_THREADS':4} if device=='CPU' else {'CACHE_DIR':'tools/synthesis/ov_cache'}
    model=ovg.Text2SpeechPipeline(path,device,**opts)
    print("model",device,round(time.time()-start,2))
    return model
def generate(m,text,speaker,instruction,seed=743):
    params={'speaker':speaker,'language':'Chinese','instruct':instruction,'rng_seed':seed,'max_new_tokens':int(22+6.5*len(text))}
    start=time.time()
    result=m.generate(text,None,**params)
    samples=np.array(result.speeches[0].data).reshape(-1)
    rate=result.output_sample_rate
    if len(samples)<1700 or not np.isfinite(samples).all() or np.max(np.abs(samples))<.01:raise ValueError((speaker,text))
    print("generate",speaker,seed,len(text),"seconds",round(len(samples)/rate,2),"in",round(time.time()-start,2))
    return samples,rate
if __name__=='__main__':
    import json
    m=getengine(sys.argv[1] if len(sys.argv)>1 else 'CPU')
    x=json.loads(Path('writing/ch1.json').read_text(encoding='utf8'))
    for speaker,phrase,style in [('ryan',x['wake'][-1],"青年男子。清晨刚醒，嗓音微哑，语气放松，压低声音自言自语。地道标准普通话。"),('aiden',x['wake'][-1],"安静、节制、口语化的青年男声，裹着困意，语速稍慢。说标准普通话。"),('uncle_fu',x['knock'][2+1],"中年男子，老熟人见面的口气，随口说一句，平实、关怀。标准普通话。")]:
        y,sr=generate(m,phrase.split('|')[-1],speaker,style)
        sf.write("qa/audition/ov_"+speaker+".wav",y,sr)

