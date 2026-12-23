"""Assemble two independent x64 packages. Never write into the recording builds.
Requires the English output of neither Godot nor the OS. All pack content is local.
"""
import hashlib, json, re, shutil, sys, ctypes, os
from pathlib import Path
R=Path(__file__).resolve().parents[1]
SRC=R/'source'
GAME='SilentTestimony'
def hashfile(f):
    with f.open('rb') as s:return hashlib.file_digest(s,'sha256').hexdigest()
def version():
    label=re.search('config/version="([0-9.]+)"',(SRC/'project.godot').read_text('utf-8-sig'))[1]
    assert re.fullmatch(r'0\.\d+\.0',label)
    for name in ['file_version','product_version']:
        assert f'application/{name}="{label}.0"' in (SRC/'export_presets.cfg').read_text('utf-8-sig'),name
    return label
def shell_version(path):
    if os.name!='nt':raise RuntimeError('Windows is required to verify the version resource')
    lib=ctypes.windll.version
    obj=ctypes.create_string_buffer(lib.GetFileVersionInfoSizeW(str(path),None))
    if not lib.GetFileVersionInfoW(str(path),0,len(obj),obj):raise OSError(path)
    p=ctypes.POINTER(ctypes.c_uint32)()
    n=ctypes.c_uint()
    if not lib.VerQueryValueW(obj,'\\',ctypes.byref(p),ctypes.byref(n)):raise OSError(path)
    assert p[0]==0xFEEF04BD and n.value>=24
    def num(j):return '.'.join([str(h) for word in (p[j],p[j+1]) for h in (word>>16,word&65535)])
    assert num(2)==num(4)
    return num(2)
def safely_copy(file,out):
    out.parent.mkdir(exist_ok=True,parents=True)
    if not out.exists():
        with file.open('rb') as source,out.open('xb') as target:shutil.copyfileobj(source,target,1<<20)
    if out.stat().st_size!=file.stat().st_size:raise RuntimeError(out)
    digest=hashfile(file)
    if digest!=hashfile(out):raise FileExistsError(out)
    return digest
def package(edition,extra=None,binary_source=None):
    ver=version()
    minor=ver.split('.')[1]
    source=Path(binary_source) if binary_source is not None else R/'build'/(edition+minor)
    binfolder=source if not extra else R/'build'/extra
    exe=binfolder/(GAME+'.exe')
    pack=source/(GAME+'.pck')
    assert shell_version(exe)==ver+'.0',shell_version(exe)
    assert exe.stat().st_size>25_000_000 and pack.stat().st_size>200_000_000
    folder=R/'release'/'Windows'/('0.'+minor)/edition
    # Verifying an in-place export writes only notices and two small text files.
    in_place=binfolder.resolve()==source.resolve()==folder.resolve()
    if shutil.disk_usage(R).free<(51 if in_place else 54)*1024**3:
        raise OSError('D reserve: keep 50 GiB plus packaging budget')
    lang='第一章试玩' if edition=='ChapterOne' else '八卷内部测试'
    files=[(exe,exe.name),(pack,pack.name)]
    if int(minor)>=21:
        film=source/'TestimonyFilm.x86_64.dll'
        assert hashfile(film)==hashfile(SRC/film.name)
        files.append((film,film.name))
    for sub in [R/'release/授权/Godot', SRC/'fonts']:
        texts=sorted(sub.glob('*.txt'))
        assert len(texts)>=2,sub
        for file in texts:files.append((file,'Notices/'+file.name))
    digest={}
    for file,target in files:
        dest=folder/target
        digest[target]={'size':file.stat().st_size,'sha256':hashfile(file) if file.resolve()==dest.resolve() else safely_copy(file,dest)}
    readme=f"""《静默证词》   ·   {lang}    {ver}   /   Windows x64

直接运行 SilentTestimony.exe。同名 .pck、TestimonyFilm.x86_64.dll 和 Notices 文件夹需放在同一处。
录制扩展仅在本机制作工具开始实录时启用。平常启动游戏不会录屏、录音或读取麦克风。
本包离线运行。无需安装编辑器或语音模型。建议从 1920×1080 开始。
按 A/D 或方向键走动，有前后通道时用 W/S 进出，E 检查。可点场景移动，Q 查看附近调查点。
Tab 选取可操作部件，回车确认。遇到拖动可以先试轻点。设置里可关闭动态效果。
B 证物手册    I 随身图鉴    G 名词注释    T 决策树    L 完整回顾    Esc 暂停/返回
F5 打开保存面板，F9 打开读取面板。需要进一步提示可按 /。

在厨房调出智核记录。先听用水和滴水相隔几拍，再试着隔离漏水的接头。点圆环切换通断。
先在模拟里试，保持公共管网通畅。可随时复位。对照扫描时，看看两张图里有没有相同的完好管壁。
F1 可进实物练习，切换「对照」和「间隔」两项，看看同一份读数能说明什么。
在随身件里点夹芯笔，沿两道笔脊照进墨囊，再看帽夹和笔尖。斜光下能隔着保护层摹图。
冷柜前查看外置阅片匣，夹持器上转铜环看焦屑。按左右键移镜，Q/E 转动，F 留影。手柄可用方向键、肩键和 X。
G 会翻到现场相关的术语，F1 和 / 可以进入实物练习。用左右键调节，Page Up / Page Down 换件。练习不写入案卷。
口袋里的结算联展开后还能翻面。讯问时，纸上的手批和上方放大的字迹都能点选。
附件库的指套在封存像上使用。沿浅纹和边缘各走一遍，偏出就从最后一个实心点继续。也可以逐点按。
把收据牵到一张拓片，卷动船医原账，转动检材阅盘。在两张抄页各圈一处日期。左右键也能拨动。
本版查验完成后，按 B 找「船医签章页」或「检材与门诊账」，可以揭起拓片、复核批次和日期。
联署时可以拖动意见，也可以先选指向再确认。纸上两人的意见各有范围。
首章开放三处可再探访的房间。「归档」以后仍能分头走，换纪行舟从另一处复核。
归档后打开「二人时刻」。在去殡仪馆的车上核对一页记录，选好临时开放的范围，到站收回。
嫌疑人和正式调查结论须另行交叉核对。

存档在 %APPDATA%\\SilentTestimony-Wangjin 下，第一章放 chapter1 子目录，八卷放上级目录。
请保留同一目录的备份文件。录影和自动测试使用隔离目录，不必改动个人存档。
本地测试包。部分美术与设备提示音使用生成工具，待人工与权属终审。人物对白用字幕。智核的三条播报默认关闭。
授权声明见 Notices。尚未启用 Steam 成就或云同步。请勿对外分发。
"""
    for name,payload in [('开始前.txt',readme.replace('\n','\r\n').encode('utf-8-sig')),('manifest.json',(json.dumps(dict(edition=edition,build=ver,files=digest),ensure_ascii=False,indent=2)+'\n').encode('utf8'))]:
        path=folder/name
        if path.exists() and path.read_bytes()!=payload:raise FileExistsError(path)
        if not path.exists():path.write_bytes(payload)
    print('PORTABLE OK',str(folder),ver,digest[pack.name]['sha256'],digest[exe.name]['sha256'],flush=True)
    return folder
if __name__=='__main__':
    for edition in ('ChapterOne','Complete'):package(edition,sys.argv[1] if len(sys.argv)>1 else None)

