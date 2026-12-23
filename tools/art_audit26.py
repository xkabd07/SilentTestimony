from pathlib import Path
from PIL import Image
from hashlib import sha256
from io import BytesIO
import argparse,json,csv,collections,sys
def scan(root,report):
 art=root/'source/art'
 regions=json.loads((root/'source/data/cels.json').read_text('utf8'))
 pivots=json.loads((root/'source/data/pivots.json').read_text('utf8'))
 images={}
 failures=[];groups=collections.defaultdict(list)
 for p in sorted(art.rglob('*.png')):
  data=p.read_bytes()
  with Image.open(BytesIO(data)) as img:
   img.verify()
  with Image.open(BytesIO(data)) as img:
   img.load()
   if not img.getbbox():failures.append('empty '+p.name)
   h=sha256(data).hexdigest()
   images[p.stem]=[img.width,img.height,img.mode,h]
   groups[h].append(p.stem)
  if len(images)%300==0: print(len(images),flush=True)
 def region(name,xywh,kind):
  x,y,w,h=xywh
  if name not in images:failures.append('absent '+name);return
  if min(x,y)<0 or min(w,h)<1 or x+w>images[name][0] or y+h>images[name][1]:
   failures.append(str([kind,name,xywh,images[name][:2]]))
 patches=empty=0
 for name,slots in regions.items():
  for chunk in slots:
   if not chunk:empty+=1
   for box in chunk:
    if not box:continue
    patches+=1;region(name,box,'portrait');region(name+'speech',box,'ink')
 turns=0
 for rig,frames in pivots.items():
  for name,x,y,w,h,px,py,height in frames:
   region(name,[x,y,w,h],'pivot')
   if not (x<px<x+w and y<=py<=y+h+5 and height>0):failures.append('pivot anchor '+str([name,x,y,w,h,px,py,height]))
   turns+=1
 info=dict(pngs=len(images),sheets=len(regions),slots=sum(map(len,regions.values())),empty_slots=empty,patches=patches,turn_cels=turns,duplicates=[v for v in groups.values() if len(v)>1],issues=sorted(set(failures)),inventory=images)
 report.write_text(json.dumps(info,ensure_ascii=False,indent=1),'utf8')
 print(str({k:v for k,v in info.items() if k!='inventory'})[:960])
if __name__=='__main__':
 scan(Path(__file__).resolve().parents[1],Path(sys.argv[1]))
