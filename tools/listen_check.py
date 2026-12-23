"""Offline editor QA only. Decode the local synthesis takes, never microphone input."""
from pathlib import Path
import sys,os,re
from difflib import SequenceMatcher
t=Path(__file__).resolve().parent
sys.path.insert(0,str(t/'tts_lib'))
os.chdir(t.parent)
import numpy as np
import sherpa_onnx as onnx
import soundfile as sf
def decoder():
    p='tools/synthesis/speech_check/'
    return onnx.OfflineRecognizer.from_sense_voice(model=p+"model.int8.onnx",tokens=p+"tokens.txt",use_itn=False,language="zh",num_threads=2)
def transcribe(engine,x,rate):
    s=engine.create_stream()
    s.accept_waveform(rate,x)
    engine.decode_stream(s)
    return re.sub('<\\|.*?\\|>','',s.result.text).strip()
def norm(s):
    from pypinyin import lazy_pinyin
    mapping=str.maketrans('0123456789','零一二三四五六七八九')
    return lazy_pinyin(re.sub('[^a-z0-9一-龥]','',s.lower()).translate(mapping))
def grade(a,b):
    x=norm(a);y=norm(b)
    return round(SequenceMatcher(None,x,y).ratio(),4)
if __name__=="__main__":
    m=decoder()
    for file in sorted(Path('qa/audition').glob('*.wav')):
        if file.stem.isnumeric():continue
        buf,r=sf.read(file,dtype='float32')
        print(file.stem,transcribe(m,buf,r),flush=True)

