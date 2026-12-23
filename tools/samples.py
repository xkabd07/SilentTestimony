"""Reproduce the selected subset of VSCO 2 CE from the pinned CC0 tree."""
import os
os.chdir(__import__('pathlib').Path(__file__).resolve().parents[1])
import json,urllib.request as u,pathlib,urllib.parse as url
from pathlib import Path
a=Path("audio/samples");v=json.loads((a/"manifest.json").read_text("utf8"));files=[x["path"] for x in v["tree"] if x["type"]=="blob"]
def get(p): return u.urlopen("https://raw.githubusercontent.com/sgossner/VSCO-2-CE/"+v["sha"]+"/"+url.quote(p),timeout=20).read()

from concurrent.futures import ThreadPoolExecutor
import re,hashlib,time
spec=[
 ('Keys/Upright Piano/',r'dyn[12]_rr1_(?:00[468]|01[02468]|02[02468]|03[02])'),
 ('Strings/Cello Section/susvib/',r'_v1_1'),
 ('Strings/Viola Section/pizz/',r'v1_rr1'),
 ('Strings/Solo Violin/Arco Vib/',r'_p[.]'),
 ('Strings/Harp/',r'_mf[.]'),
 ('Woodwinds/Clarinet/susLong/',r'v1_rr1'),
 ('Woodwinds/Flute/susvib/',r'v1_1'),
 ('Percussion/Marimba/',r'Outrigger'),
 ('Percussion/Glock/',r'glock_medium')]
def chosen(p):
 return p.lower().endswith('.wav') and any(p.startswith(folder) and re.search(pat,p) for folder,pat in spec)
def download(x):
 p=x['path']
 dest=a/p
 dest.parent.mkdir(parents=True,exist_ok=True)
 for retry in range(5):
  try:
   data=dest.read_bytes() if dest.exists() else get(p)
   assert x['sha']==hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()
   if not dest.exists(): dest.write_bytes(data)
   return {'path':p,'sha':x['sha'],'sha256':hashlib.sha256(data).hexdigest()}
  except Exception as e:
   if retry<4: time.sleep(retry+1)
   else: print('Failed',p,str(e))
with ThreadPoolExecutor(max_workers=7) as pool:
 selected=[x for x in v['tree'] if chosen(x['path'])]
 print(len(selected),'files',sum(x['size'] for x in selected)//1000000,'MB',flush=True)
 checks=list(pool.map(download,selected))
 (a/'used.json').write_text(json.dumps(checks,indent=1),'utf8')
 assert all(checks)
 print('Verified',len(checks),'blobs')

