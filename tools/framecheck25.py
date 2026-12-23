"""Inspect real Godot viewport captures in place. No rescaling, no writes to assets.
Flag extremely uniform/dark midframes and exact repeats of talking shots
across distinct sets. A flag is for review, not a verdict on the artwork.
"""
import sys,json,hashlib
from pathlib import Path
from collections import defaultdict,Counter
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]/'qa/frames'
def scan(directory):
    scenes=defaultdict(list)
    labels=Counter()
    anomalies=[]
    for index,line in enumerate((directory/'frames.jsonl').read_text(encoding='utf8').splitlines(),1):
        frame=json.loads(line)
        if frame.get('fade',.0)>.001 or frame.get('mode')!='talk':continue
        basename=frame['file']
        labels[frame['chapter']]+=1
        source=(directory/basename).resolve()
        assert source.parent==directory and source.suffix.lower()=='.jpg'
        with Image.open(source) as img:
            w,h=img.size
            px=img.load()
            pixels=[px[int(w*(.05+.9*x/43)),int(h*(.258+.437*y/24))][:3] for y in range(25) for x in range(44)]
            brightness=sorted((r*3+g*6+b)//10 for r,g,b in pixels)
            band=brightness[-12]-brightness[11]
            stamp=hashlib.sha256(bytes(c for p in pixels for c in p)).digest()[:12]
            desc=(index,basename,frame['loc'],frame['speaker'],frame['quote'][:20])
            if band<6 or brightness[-12]<22:
                anomalies.append([*desc,band,brightness[-12]])
            scenes[stamp].append(desc)
    print(directory.name,'talk',sum(labels.values()),'chapters',len(labels),'check',len(anomalies))
    for hit in anomalies[:28]:print('CHECK',hit)
    repeated=[v for v in scenes.values() if len(set(p[2] for p in v))>1]
    print('same pixels across locations',len(repeated))
    for dup in repeated[:8]:
        print('STAGE',list({loc:n for n,_,loc,_,_ in dup}.items())[:4])
    return anomalies
if __name__=='__main__':
    found=[]
    for folder in sys.argv[1:]:
        path=(ROOT/folder).resolve()
        assert path.is_relative_to(ROOT.resolve())
        found.extend(scan(path))
    sys.exit(1 if found else 0)
