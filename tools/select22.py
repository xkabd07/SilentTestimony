"""0.22.0 real gameplay stills. Exclude the menu, the end card, CGs, debug overlays,
and cinematics. The two pairs of follow-up angles use actual playable branches.
Each selected PNG is pixel-checked against a second decode from the published video.
"""
from pathlib import Path
import json,sys
import subprocess as sp
from PIL import Image
from curation22 import workspace
from scene_sampler import check,select,FF
from quality_paths import ROOT
from portable import hashfile
read=lambda p:json.loads(p.read_bytes())
REVIEW={
'play220':{
'01_附件库':1398.74,
'02_借光合零':199.82,
'03_隔片摹痕':590.50,
'04_保全权限':1327.60,
'05_折叠比对尺':149.36,
'06_旧港公寓':94.30,
'07_三处来源':428.17,
'08_双人同行':519.50,
'09_斜光看印':529.50,
'10_两条写入':1078.44,
'11_雨夜的选择':1189.39,
'12_齿面取样':1420.44,
'13_连接物证':1623.22,
'14_逐句核对':1655.04},
'cargo220':{'15_空架回程':93.10},
'after220':{'16_布耳与针尖':53.95}}
def prove(take,out):
    folder=ROOT/'capture'/take/'encoded'
    info=read(folder/'receipt.json')
    release=ROOT/'release/视频/0.22'/info['name']
    refs=read(out/('source_'+take+'.json'))
    assert info['build']=='0.22.0' and info['continuous'] and not info['fast']
    assert hashfile(release)==info['sha256']
    expected=REVIEW[take]
    assert refs['h264Source']==read(folder/'stream.json')['picture']
    assert len(expected)==len(refs['screens'])
    done=[]
    for item in refs['screens']:
        path=out/item['file'];n=item['zero_based_frame']
        assert path.stem in expected and round(expected[path.stem]*30)==n
        assert item['scene'].startswith('001_') and item['source']==take and item['build']=='0.22.0'
        assert hashfile(path)==item['sha256']
        # The published MP4 has chapters, H.264, and AAC, not the editor-only source.
        # Use an independent whole-second origin for a second pixel comparison.
        sec=max(0,n//30-3)
        rgb=sp.check_output([str(FF),'-hide_banner','-nostdin','-loglevel','error','-ss',str(sec),'-threads','3','-i',str(release),
            '-map','0:v:0','-vf',f'select=eq(n\\,{n-sec*30})','-fps_mode','passthrough','-an','-frames:v','1','-pix_fmt','rgb24','-f','rawvideo','pipe:1'],creationflags=sp.CREATE_NO_WINDOW)
        with Image.open(path) as img:
            assert img.size==(1920,1080) and img.mode=='RGB' and img.tobytes()==rgb,(n,path)
        done.append(dict(frame=n,scene=item['scene'],file=path.name,pixel_match=True,sha256=item['sha256']))
        print('RGB',n,path.name,item['scene'],flush=True)
    text=json.dumps(dict(build=info['build'],movie=info['sha256'],verified=done),ensure_ascii=False,indent=2)
    (out/('pixels_'+take+'.json')).write_text(text+'\n','utf8')
def main():
    assert __debug__
    out=workspace()/'stills'
    out.mkdir(parents=True,exist_ok=True)
    for take,source in REVIEW.items():
        if not (out/('source_'+take+'.json')).exists():select(take,source,out)
        prove(take,out)
    assert len(list(out.glob('*.png')))==16
    print('VERIFIED 16 genuine PNG stills',flush=True)
if __name__=='__main__':main()
