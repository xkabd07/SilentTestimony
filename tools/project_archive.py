"""Create a verified editable Godot project. Local working package for the author."""
from pathlib import Path
import hashlib,json,sys,zipfile,re,os,time,collections
from portable import R as root,version
def eligible():
    for section in ['source','writing','tools','art','audio','release/授权/Godot','docs']:
        folder=root/section
        for f in sorted(folder.rglob('*') if section not in ('audio','art','tools') else folder.iterdir()):
            if not f.is_file() or f.is_symlink():continue
            key=f.relative_to(root)
            if any(name in key.parts for name in ['.godot','__pycache__','.git']):continue
            if f.suffix.lower() in ['.tmp','.bak','.lock','.log','.exe','.pck','.avi','.mkv','.zip']:continue
            if section in ('audio','art') and f.suffix!='.json':continue
            if section=='docs' and (f.name=='CONTINUE.md' or f.suffix.lower() not in ('.md','.json','.txt','.csv')):continue
            if section=='tools' and f.suffix not in ('.py','.ps1','.gd','.txt','.md','.json','.toml','.html'):continue
            yield key.as_posix(),f
    for name in ['stream.c','stream.gdextension','build.ps1','README.md']:
        item='tools/recorder/'+name
        if not (root/item).is_file():raise FileNotFoundError(item)
        yield item,root/item
    for item in ('audio/samples/LICENSE','audio/samples/manifest.json','audio/samples/used.json'):
        if (root/item).is_file():yield item,root/item
    media=root/'release/授权'/('.'.join(version().split('.')[:2]))
    for f in sorted(media.glob('*')):
        if f.is_file() and f.suffix in ('.md','.json','.txt','.csv'):yield f.relative_to(root).as_posix(),f

def pack():
    label=version()
    import shutil
    if shutil.disk_usage(root).free < 55*1024**3:raise OSError("Archive reserve: minimum 55 GiB")
    folder=root/'release'/'工程'
    folder.mkdir(parents=True,exist_ok=True)
    dest=folder/f'静默证词_{label}_可编辑工程.zip'
    temp=dest.with_suffix('.partial')
    if dest.exists() or temp.exists():raise FileExistsError(dest)
    keys={}
    stats=collections.Counter()
    print('START',label,flush=True)
    with zipfile.ZipFile(temp,'x',zipfile.ZIP_DEFLATED,compresslevel=4,allowZip64=True) as z:
        for key,f in eligible():
            if key in keys:raise KeyError(key)
            if len(keys)%128==0 and shutil.disk_usage(root).free < 52*1024**3:raise OSError("Archive reserve reached")
            blob=f.read_bytes()
            keys[key]=hashlib.sha256(blob).hexdigest()
            stats[key.split('/')[0]]+=1
            z.writestr(key,blob,compress_type=zipfile.ZIP_STORED if f.suffix in ('.ogg','.png','.mp3') else zipfile.ZIP_DEFLATED)
            if len(keys)%500==0:print('Included',len(keys),key,flush=True)
        assert 'source/project.godot' in keys and 'source/main.gd' in keys and 'source/data/book/100.json' in keys
        assert all(k.split('/')[0] not in ['canon','archive','capture','qa'] for k in keys)
        source_hash=hashlib.sha256()
        for k in sorted((k for k in keys if k.startswith('source/')),key=Path):
            source_hash.update(k.removeprefix('source/').encode('utf-8')+b'\0')
            source_hash.update(bytes.fromhex(keys[k]))
        fingerprint=source_hash.hexdigest()
        if int(label.split('.')[1])>=21:
            assert keys['source/stream.gdextension']==keys['tools/recorder/stream.gdextension']
            for product in ['ChapterOne','Complete']:
                receipt=root/'build'/(product+label.split('.')[1])/'verified.json'
                if not receipt.is_file():continue
                obj=json.loads(receipt.read_bytes())
                assert obj['build']==label and obj['edition']==product and obj['source']==fingerprint,('sealed build mismatch',fingerprint)
                assert keys['source/TestimonyFilm.x86_64.dll']==obj['artifacts']['TestimonyFilm.x86_64.dll']['sha256']
        if label=='0.24.0':
            receipt=json.loads((root/'docs/0.24_构建与复测.json').read_bytes())
            assert fingerprint==receipt['source_after_export'], 'source changed after verification'
        print('SOURCE',fingerprint,flush=True)
        z.writestr('SHA256.json',json.dumps(keys,indent=1,ensure_ascii=False)+'\n')
        z.writestr('打开工程.txt',('\ufeff《静默证词》  '+label+'    可编辑工作副本，含全卷剧透，仅供作者使用。\r\n解压到独立文件夹后用 Godot 4.8 + Compatibility 打开 source/project.godot，等导入结束按 F5。运行游戏不需要 Python。导出时需 Godot 4.8 对应的 x64 Windows 模板和图标工具。\r\nsource 是完整运行源，包括最终图片、字体、音频、对白和数据。writing 是编剧工作稿，tools 为制作脚本，art 和 audio 中是制作记录。工程没有打包原小说、历史会话、玩家存档、录屏、编辑器、第三方工具二进制、语音模型或中间采样。无需重新生成语音或重新合成音轨。首次打开前可执行 python tools/export_prepared.py --verify。构建与数据说明见 docs/工程与存档.md。部分制作脚本依赖本机工作区和外部依赖。使用 Python 3.12，工具依赖和制作流程见文档。SHA256.json 可核对每个工程文件。\r\n').encode('utf-8'))
    with zipfile.ZipFile(temp) as z:
        assert set(z.namelist())==set(keys)|{'SHA256.json','打开工程.txt'}
        assert json.loads(z.read('SHA256.json'))==keys
        for name,sha in keys.items():
            assert hashlib.sha256(z.read(name)).hexdigest()==sha,name
    with temp.open('rb') as f:digest=hashlib.file_digest(f,'sha256').hexdigest()
    temp.rename(dest)
    data={'archive':dest.name,'files':len(keys),'sections':dict(stats),'bytes':dest.stat().st_size,'sha256':digest,'source':fingerprint}
    dest.with_suffix('.json').write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n','utf-8')
    print('VERIFIED',data,flush=True)
if __name__=='__main__':pack()
