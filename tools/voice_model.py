"""Fetch a pinned public OpenVINO IR model locally without running model repo code."""
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import HTTPError
import hashlib,json,time,shutil,sys,os
name="paloik/Qwen3-TTS-12Hz-1.7B-CustomVoice-int4-mixed-ov"
revision="71ca466b941c111a24a7e89f360032614f509f3a"
target=Path(__file__).resolve().parent/'synthesis'/'voice_ov'
target.mkdir(exist_ok=True)
base='https://huggingface.co/'
def request(url,offset=0):
    return urlopen(Request(url,headers={'User-Agent':'SilentTestimony-voice-dev/0.1',**({'Range':'bytes=%d-'%offset} if offset else {})}), timeout=75)
def fetch(item):
    key=item['rfilename']
    if not key.endswith(('.txt','.json','.bin','.xml','.md','LICENSE')) or 'encoder.' in key: return
    out=target/key
    assert out.resolve().is_relative_to(target)
    out.parent.mkdir(parents=True,exist_ok=True)
    part=out.with_suffix(out.suffix+'.part')
    size=item['size'];ref=item.get('lfs',{}).get('sha256')
    def ok(p):
        if not p.exists() or p.stat().st_size!=size:return False
        with p.open('rb') as f:
            if ref:return hashlib.file_digest(f,'sha256').hexdigest()==ref
            return hashlib.sha1(b'blob '+str(size).encode()+b'\0'+f.read()).hexdigest()==item['blobId']
    if ok(out):return
    url=base+name+'/resolve/'+revision+'/'+key
    for t in range(4):
        if ok(part):
            part.replace(out);print("verified",key,size);return
        pos=part.stat().st_size if part.exists() and part.stat().st_size<size else 0
        print('get',key,size,'start',pos,'attempt',t+1)
        try:
            with request(url+('' if t==0 else '?download=true&part='+str(t)),pos) as src:
                if pos and src.status!=206:pos=0
                with part.open('ab' if pos else 'wb') as sink:shutil.copyfileobj(src,sink,1<<20)
            if ok(part):
                part.replace(out);print("verified",key,size);return
        except Exception as e:print(type(e).__name__,str(e)[:60])
        time.sleep(2)
    raise RuntimeError(key)
data=json.load(request(base+'api/models/'+name+'/revision/'+revision+'?blobs=true'))
assert data['sha']==revision
(target.parent/'ov_sources.json').write_text(json.dumps(data,ensure_ascii=False,indent=1),encoding='utf8')
errors=[]
for item in sorted(data['siblings'],key=lambda i:i['size']):
    try:fetch(item)
    except Exception as e:errors.append(item['rfilename']);print("failed",errors[-1],str(e)[:60])
if errors:raise SystemExit(str(errors))
print("MODEL VERIFIED",revision)
