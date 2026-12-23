"""Generate a verifiable, conservative production inventory of all runtime media.
Source hashes are identifiers, never proof of rights, consent, or human approval.
"""
from pathlib import Path
import hashlib,json,collections,re,struct,csv,io,os
from portable import R,version,hashfile
A=R/'art'
S=R/'source'
RAW=R/'audio'
O=R/'release/授权'
def read(p):return json.loads(p.read_text('utf-8-sig'))
def rel(p):return p.relative_to(R).as_posix()
def collect():
    v=version()
    base=O/('.'.join(v.split('.')[:2]))
    base.mkdir(parents=True,exist_ok=True)
    by_hash=collections.defaultdict(list)
    for f in sorted(A.glob('*.png')):by_hash[hashfile(f)].append(f)
    print('ART INDEX',len(by_hash),flush=True)
    proofmap={}
    for f in A.glob('*.cells.json'):
        item=read(f)
        proofmap[f.name]=str(item)[:135]
    names={'Barlow':'barlowcondensed','Mono':'ibmplexmono','SourceSans':'notosanssc','SourceSerif':'notoserifsc'}
    rows=[];unmapped=[];nodoc=[];matched_originals=0
    recovery=base/'原图复核.json'
    indexed=read(recovery)['assets'] if recovery.is_file() else {}
    def add(file,kind,source,record,basis,status,digest=None,anno=''):
        rows.append({'file':rel(file),'group':kind,'sha256':digest or hashfile(file),'bytes':file.stat().st_size,'source':source,'record':record,'basis':basis,'to_review':status,'note':anno})
    for f in sorted((S/'art').glob('*.png')):
        sha=hashfile(f)
        refs=by_hash.get(sha,[])
        checks=[t.with_suffix('.prompt.json') for t in refs if t.with_suffix('.prompt.json').exists()]
        for t in refs:
            alternate=t.with_suffix('.json')
            if not checks and alternate.is_file() and read(alternate).get('prompt') and read(alternate).get('source'):
                checks.append(alternate)
        with f.open('rb') as fp:
            h=fp.read(24)
            assert h[:8]==b'\x89PNG\r\n\x1a\n'
            w,height=struct.unpack('>II',h[16:24])
        originals=[rel(t) for t in refs]
        evidence=indexed.get(f.name,{})
        if not refs and evidence.get('sha256')==sha and evidence.get('originals'):
            originals=['本项目生成原件 / '+nm for nm in evidence['originals']]
            matched_originals+=1
            prompt=A/f.with_suffix('.prompt.json').name
            if evidence.get('record')==prompt.name and prompt.is_file() and read(prompt).get('prompt'):
                checks.append(prompt)
        if originals and not checks:nodoc.append(f.name)
        if not originals:unmapped.append(f.name)
        add(f,'二维原画、图集或物件',' / '.join(originals) or '待查派生过程',' / '.join(rel(t) for t in checks) or '保留原件文件名，待还原制作记录','项目插画或用户项目衍生，含生成素材','人工审图、输入素材权利、适用生成条款、相似性复查',sha,f'{w}×{height}')
    print('IMAGES',len(rows),'missing hash',unmapped,'no prompt',nodoc,flush=True)
    add(S/'icon.ico','图标','工程 source/icon.ico','图标母版需核','项目图标','确认源图权属并核小尺寸辨识')
    for f in sorted((S/'fonts').glob('*.ttf')):
        notice=S/'fonts'/(names[f.stem]+'-OFL.txt')
        assert 'SIL OPEN FONT LICENSE' in notice.read_text('utf-8-sig').upper()
        add(f,'字体',names[f.stem],rel(notice),'SIL OFL 1.1','随包保留许可，复核子集化与保留名称')
    sample=read(RAW/'samples/manifest.json')
    assert 'CC0 1.0' in (RAW/'samples/LICENSE').read_text('utf8')
    score=[]
    for f in sorted((S/'audio').glob('*.ogg')):
        side=RAW/('score_'+f.stem+'.json')
        piece=side.is_file()
        if piece:score.append(f.stem)
        add(f,'项目配乐' if piece else '声效或环境音','项目作曲与合成，采样来源为 VSCO 2 CE' if piece else '本地合成与拟音工具',
            rel(side) if piece else 'tools/mix.py 及同目录各 sound 脚本','音色库 CC0 1.0，项目谱面和编曲另核' if piece else '自制程序音频，核对各轨来源','听审、使用记录与权属归档')
    actors=read(S/'data/voices.json')
    active={k for k in actors if k in {'66d65a368e602aac51','b46cc26bed1981e0f1','e407fb09248b923dcc'} and actors[k]['actor']=='s'}
    if int(v.split('.')[1])>=24:
        from fnmatch import fnmatchcase
        excluded=re.search('exclude_filter="([^"]*)"',(S/'export_presets.cfg').read_text('utf-8-sig'))[1].split(',')
        included={k for k in actors if not any(fnmatchcase('voices/'+k+'.ogg',pattern) for pattern in excluded)}
        assert len(active)==3 and included==active,(active,included^active)
    noted=set()
    for f in sorted((S/'voices').glob('*.ogg')):
        key=f.stem
        assert key in actors,key
        actor=actors[key]
        noted.add(key)
        add(f,'合成试音','Qwen3-TTS CustomVoice OpenVINO','tools/voice_model.py 及 audio/director.json','模型卡标注 Apache-2.0，生成输出未作法务认定','人工听审、发音、角色声线及商业许可，另核生成内容申报',anno=(v+' 可选智核播报 / ' if key in active else '工程留存，'+v+' 未导出 / ')+actor['actor']+' / '+str(actor['source']))
    assert noted==set(actors)
    scope={'.ogg','.png','.ttf','.ico','.wav','.webp','.otf','.svg','.mp3','.jpg','.jpeg','.ogv'}
    expected={rel(f) for root in [S/'art',S/'audio',S/'voices',S/'fonts',S/'layers'] for f in root.rglob('*') if f.is_file() and f.suffix.lower() in scope}|{rel(f) for f in S.iterdir() if f.is_file() and f.suffix.lower() in scope}
    assert expected=={x['file'] for x in rows},expected.symmetric_difference({x['file'] for x in rows})
    with (base/'逐文件检查表.csv').open('w',encoding='utf-8-sig',newline='') as fp:
        dw=csv.DictWriter(fp,fieldnames=rows[0].keys())
        dw.writeheader();dw.writerows(rows)
    for file,save in [(RAW/'samples/LICENSE','VSCO2-CE-CC0.txt'),(R/'tools/synthesis/voice_ov/README.md','Qwen3-TTS-OV-模型卡.md')]:
        dest=base/save
        if file.exists():
            if dest.exists():assert hashfile(dest)==hashfile(file)
            else:
                with dest.open('xb') as fp:fp.write(file.read_bytes())
    memo={'version':v,'files':len(rows),'sources_verified':len(rows)-len(nodoc)-len(unmapped)-1,'unknown_art':unmapped,'unlinked_prompt':nodoc,'score':score,'voices':len(actors),'actors':len(set(x['actor']for x in actors.values())),'samples_revision':sample['sha'],'media':dict(collections.Counter(row['group']for row in rows)),'commercial_clearance':False,'digest':hashfile(base/'逐文件检查表.csv')}
    memo.pop('sources_verified',None)
    memo['same_project_originals']=matched_originals
    if int(v.split('.')[1])>=24:
        memo['voice_export_keys']=sorted(active)
        memo['archived_only']=len(actors)-len(active)
    (base/'media.json').write_text(json.dumps(memo,ensure_ascii=False,indent=2)+'\n','utf8')
    print('MEDIA INDEX',memo,flush=True)
if __name__=='__main__':collect()
