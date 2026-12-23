"""Publish a lossless remux (video) of a named complete independent playthrough.
Keep clean H.264 stream and a chapter list derived from actual UI transition frames.
"""
import json, hashlib, sys, shutil
from pathlib import Path
from footage import ROOT, quality_job, publish
CATALOG={
    'plate18':('0.18/06_长明厅_连续实机_含剧透_1080p','长明厅 · 旧界与选区',[
        ('039_-1_slate','第三十九章'),('039_3_field','长明厅'),('039_3_bench_plate_kept_0','旧漆'),('039_3_bench_plate_kept_1','沿线走尺尾'),('039_3_bench_plate_kept_2','透窗与原钉'),('039_3_bench_plate_kept_3','登记图与席位'),('039_6_field','回到旅社'),('039_7_match','对应手续'),('039_8_field','原件'),('039_9_link','证据关联'),('039_10_choice','当场决定'),('039_13_route','留港信箱'),('039_17_finish','归档')]),
    'chest18':('0.18/07_中继站_私人物件_连续实机_含剧透_1080p','中继站 · 私人物件',[
        ('097_-1_slate','第九十七章'),('097_2_field','中继站'),('097_2_bench_hand_kept_0','家用工具箱'),('097_2_bench_hand_kept_1','橙肋在哪一面'),('097_2_bench_hand_kept_2','对准衬垫'),('097_2_bench_hand_kept_3','看两道刻痕'),('097_3_sort','清点与交接'),('097_8_choice','决定'),('097_10_talk','两人的晚饭'),('097_13_postal','留港信箱'),('097_17_finish','归档')]),
    'coda18':('0.18/08_玄关_两个人的高度_连续实机_终章剧透_1080p','终章 · 两个人的高度',[
        ('100_-1_slate','第一百章'),('100_2_talk','工作与私事'),('100_4_talk','旧港的学徒'),('100_6_talk','散场后'),('100_7_talk','回家'),('100_9_field','开门'),('100_9_bench_shared_kept_0','取尺'),('100_9_bench_shared_kept_1','浅色木钩'),('100_9_bench_shared_kept_2','以银点为准'),('100_9_bench_shared_kept_3','放回书格'),('100_9_bench_shared_kept_4','两把钥匙'),('100_10_talk','同一高度'),('100_11_choice','去留'),('100_15_talk_ending','尾声'),('100_16_finish','最后一页')]),
    'case613':('0.13/02_两个陆原_甲_检项与物证_连续实机_1080p','两个陆原 · 检项与物证',[
        ('006_-1_slate','第六章'),('006_2_match','对照检项'),('006_3_field','检查现场材料'),('006_9_link','限定复现能证明什么'),('006_10_sort','十三条标记的复核意见'),('006_12_choice','工作副本的保管'),('006_13_route','另接委托'), ('006_16_grid','寄修柜记录'), ('006_21_field','调度柜'), ('006_22_cross','当面核对'), ('006_24_choice','选择处理办法'), ('006_27_finish','归档')]),
    'case813':('0.13/03_两个陆原_乙_三处核验_连续实机_1080p','两个陆原 · 三处核验',[
        ('008_-1_slate','第八章 · 双重人格'),('008_0_talk','凌晨三点二十'),('008_3_field','回到原始渠道'),('008_7_device','核验硬件、现场物证与法医采样'),('008_9_talk','同一张表'),('008_11_sort','给技术意见标注证明力'),('008_14_choice','谁来具名复核'),('008_16_talk','回到白序家'),('008_17_talk_mail','鱼街旧窗外'),('008_18_postal','信件处理')]),
    'case1213':('0.13/04_两个陆原_丙_责任听证_连续实机_1080p','两个陆原 · 责任听证',[
        ('012_-1_slate','第十二章'),('012_2_field','核实写入、发起和现场接触'),('012_6_link','核验与法律结果'),('012_7_argue','提出责任意见'),('012_10_talk','裁断'),('012_11_talk','余响'),('012_15_talk','送达以后'),('012_16_choice','白序的选择'),('012_19_talk','第三公墓外阶'),('012_20_talk','回家')]),
    'duofilm':('04_分头走_连续实机_1080p', '午饭盒的提梁', [
        ('001_62_finish','回到已签字的案卷'),('001_62_talk_opening','临廊物件'),('ui_tutorial_partners','分头走的规则'),
        ('001_62_partners_assign__0_-1_detail','查看推荐依据'),('001_62_field_explore_b','白序查开水桌'),('ui_save','测量中保存并读回'),
        ('001_62_field_explore_j','纪行舟查临廊小架'),('001_62_talk_meet','互证'),('001_62_partners_argue','第一次反驳'),
        ('001_62_talk_right','改正判断'),('001_62_partners_act','共同处置'),('001_62_talk_later','后话')]),
    'nightfilm':('05_街灯_连续实机_1080p','两盏灯留到收市',[
        ('001_40_street_walk_invite','夜市邀请'),('001_40_talk_walk_summon','遇见第一位街坊'),('001_40_field_walk_seek','沿街走动'),
        ('001_40_street_walk_inspect_0','银鱼'),('001_40_street_walk_inspect_1','燕影'),('001_40_street_walk_inspect_2','开卷'),
        ('001_40_street_walk_bench','挂灯与并影'),('ui_save','中途存读档'),('001_40_talk_walk_crossing','碰面'),('001_40_street_walk_resolve','取舍'),('001_40_talk_walk_echo','回音'),('001_40_field_walk_return','沿街回望')]),
    'play120':('0.12/01_第一章_十三点零七分十二秒_全程实机_1080p','十三点零七分十二秒',[]),
    'play170':('0.17/01_第一章_十三点零七分十二秒_全程实机_1080p','十三点零七分十二秒',[]),
    'play140':('0.14/01_第一章_十三点零七分十二秒_全程实机_1080p','十三点零七分十二秒',[]),
    'play110':('0.11/01_第一章_十三点零七分十二秒_全程实机_1080p','十三点零七分十二秒',[]),
    'play100':('0.10/01_第一章_十三点零七分十二秒_全程实机_1080p','十三点零七分十二秒',[]),
    'play090':('06_第一章_新路线实机_1080p','十三点零七分十二秒',[]),
    'rebuildfilm':('07_四刻之间_连续实机_1080p','四刻之间',[]),
}
# Build 0.18 was withheld. Keep its old index readable, never relabel a recording.
for stem in ['plate','chest','coda']:
    report=CATALOG[stem+'18']
    CATALOG[stem+'19']=(report[0].replace('0.18/','0.19/'),report[1],list(report[2]))
CATALOG['play190']=('0.19/01_第一章_十三点零七分十二秒_全程实机_1080p','十三点零七分十二秒',[])
CATALOG['lunch19']=('0.19/05_第一章_饭盒分头调查_连续实机_1080p','第一章 · 分头查饭盒',[
    ('001_63_finish','接续首章归档'),('001_63_partners_assign','分配调查点'),('001_63_field_explore_b','白序去找第一件'),('001_63_partners_measure_b','折足检视'),('001_63_partners_note_b','留记取样限度'),('001_63_field_explore_j','纪行舟复核'),('001_63_partners_measure_j','第二种量法'),('001_63_partners_note_j','保留同伴读数'),('001_63_partners_argue','互证和排除'),('001_63_partners_act','去处')])
CATALOG['lens19']=('0.19/09_静水公寓_取景检视_连续实机_含剧透_1080p','静水公寓 · 门内的横痕',[
    ('052_1_field','复查静水公寓'),('052_1_bench_chair_reading_0','倾倒的椅背'),('052_1_bench_chair_reading_2','顺着纤维找漆'),('052_1_bench_after_reading_0','门内外交叉偏光'),('052_1_bench_after_reading_2','水滴与痕尾'),('052_2_talk','工具间'),('052_11_field','接件小桌'),('052_22_finish','归档')])
CATALOG['plate190']=CATALOG['plate19']
for stem in ("plate","chest","coda","lens","lunch"):
    key=stem+'19'
    report=CATALOG[key]
    CATALOG[stem+'20']=(report[0].replace('0.19/','0.20/'),report[1],list(report[2]))
CATALOG['play200']=('0.20/01_第一章_十三点零七分十二秒_全程实机_1080p','十三点零七分十二秒',[])
for ch in ('6','8','12'):
    name,title,chapters=CATALOG['case'+ch+'13']
    CATALOG['case'+ch+'20']=(name.replace('0.13/','0.20/'),title,list(chapters))

CATALOG['case620'][2].extend([
            ('006_3_bench_original_assay_0','隔罩读原照片 · 第三道偏痕'),('006_3_bench_surrogate_assay_0','同型签与原物'),('006_3_bench_model_assay_2','翻出量轮 · 罩外弧样'),('006_3_bench_model_assay_3','沿第一道弧滚量'),('006_4_talk','离开检验罩'),('006_26_talk','归档之前')])
CATALOG['case820'][2].extend([('008_3_bench_cut_assay_0','封存切面 · 三处宽度'),('008_3_bench_clock_assay_0','设备本地事务的先后'),('008_3_bench_med_assay_0','有效采样与干扰'),('008_20_finish','归档'),('008_7_device_assay_1_', '打开一月与十月两份回执'),('008_11_sort_folio_0_-1_-1_1','准备交接'),('008_11_talk__0_b_next','两人各签一联')])
CATALOG['case1220'][2].extend([
            ('012_2_bench_signed_assay_0','打开原簿 · 写入和显示'),('012_2_bench_init_assay_0','分叶核对 · 发起和应答'),('012_2_bench_actual_assay_0','同号之下的两处来源'),('012_21_finish','归档')])
def marked_play20(driver,actions):
    """Require actual recorded gestures before attaching bookmarks at sub-scene granularity."""
    assert driver['platform']=='Windows' and driver['input']=='Viewport.push_input'
    assert driver['build']=='0.20.0' and driver['final_mode']=='finish'
    assert len(actions)==driver['actions'] and actions[0]['id']=='new'
    assert all(0<=a['frame']<b['frame']<=driver['frames'] for a,b in zip(actions,actions[1:]))
    flags=driver['flags']
    assert flags['001.gauge']==[1.98,2.02] and flags['001.optical']['lines']==[3,2]
    assert all(flags['001.'+k] for k in ('waterline','footprint','support','return_spring'))
    assert flags['001.delta_review']==4 and driver['sheet']['original_intact']
    assert driver['water']['strikes']==2 and driver['water']['max_offset']<.02
    assert {'scale','grazing','leaves','diaphragm','tripod','custody','sign'}<=set(driver['achievements'])
    assert {'p7','dental','contract','statement'}<=set(flags['001.grounds'])
    assert sum(1 for link in driver['links'] if link['proved'])>=4 and len(driver['choices'])>=5
    assert driver['trust']>0 and driver['response']['accepted']>=6
    assert any(a['id']=='answer_loop' and a['kind']=='drag' and a['dest']=='choose:0' for a in actions)
    assert [a['dest'] for a in actions if a['id'] in ('ml:mark0','ml:mark1')]==['ml:mark2','ml:mark3']
    assert 'ui_recheck_4_-1_0' in [r['at'] for r in driver['scenes']]
    assert 1 in driver['slots'] and any('sign_together' in r['at'] for r in driver['scenes'])
    walk=iter(actions)
    tracks=[]
    def event(id_,label='',kind=''):
        for a in walk:
            if a['id']==id_:
                assert not kind or a['kind']==kind,a
                if label:
                    k='live_%03d'%len(tracks)
                    driver['scenes'].append({'at':k,'f':a['frame']+1})
                    tracks.append((k,label))
                return
        raise AssertionError(('action out of order',id_))
    event('wheel','转动月牙，压合水道','drag')
    event('flow:down','叶轮与铜针')
    event('flow:up')
    event('cc:open','翻检校片底部，三处支承')
    event('cc:ring','直槽随回温伸长的方向','drag')
    event('cc:foot','给平托留出余量','drag')
    event('sh:turn','','drag')
    event('g_window','','drag')
    event('shoe:body','借窗光寻找两个旧足印','drag')
    event('g_read','第一处重合的亮纹')
    event('g_read','重新落尺，独立读数')
    event('open_leaf','白序的纸本')
    event('ml:mark1','同一天的两次落尺','drag')
    event('ml:mark0','跨月比对，读差和误差','drag')
    event('ml:mark4')
    event('ml:mark5')
    for tap in ('save','slot:1','tab:load','slot:1','accept'):event(tap)
    event('tooth:27','左上第二磨牙')
    event('stampdie:1','两联的压记')
    event('node:0','重新核实证明力')
    event('stamp','白序的有限意见')
    event('tree')
    event('answer_loop','决定联署','drag')
    return tracks

def matches_take(driver,edition,minor):
    """Require the exact executable, version, and (for the packaged layout) manifest."""
    minor=int(minor)
    actual=Path(driver['exe']).resolve(strict=True)
    if driver['build']!=f'0.{minor}.0' or edition not in ('Complete','ChapterOne'):
        return False
    if minor<20:
        return actual==(ROOT/'build'/f'{edition}{minor}'/'SilentTestimony.exe').resolve()
    target=ROOT/'release'/'Windows'/f'0.{minor}'/edition
    if actual!=(target/'SilentTestimony.exe').resolve():return False
    stamp=json.loads((target/'manifest.json').read_text('utf-8-sig'))
    if stamp['edition']!=edition or stamp['build']!=driver['build']:return False
    for file in (actual,actual.with_suffix('.pck')):
        info=stamp['files'][file.name]
        if file.stat().st_size!=info['size']:return False
        with file.open('rb') as stream:
            if hashlib.file_digest(stream,'sha256').hexdigest()!=info['sha256']:return False
    return True

def archive(key):
    folder=ROOT/'capture'/key/'encoded'
    assert folder.is_dir()
    for n in ['input.jsonl','result.json']:
        save=folder/n
        if not save.exists():
            shutil.copyfile(quality_job(key)/n,save)
    driver=json.loads((folder/'result.json').read_text('utf8'))
    stats=json.loads((folder/'demux.json').read_text('utf8'))
    assert not driver['quick'] and driver['pass'] and 0<=stats['frames']-driver['frames']<=30
    assert driver['exe'].lower().endswith('silenttestimony.exe') and stats['full_recording'] and stats['fps']==30
    assert stats['resolution']==[1920,1080] and stats['pcm_rate']==48000
    if key=='case616':
        CATALOG[key]=('0.16/02_两个陆原_甲_检项与物证_连续实机_1080p','两个陆原 · 检项与物证',CATALOG['case613'][2]+[
            ('006_3_bench_original_assay_0','隔罩读原照片 · 第三道偏痕'),('006_3_bench_surrogate_assay_0','同型签与原物'),('006_3_bench_model_assay_2','翻出量轮 · 罩外弧样'),('006_3_bench_model_assay_3','沿第一道弧滚量'),('006_4_talk','离开检验罩'),('006_26_talk','归档之前')])
    if key=='case1216':
        CATALOG[key]=('0.16/04_两个陆原_丙_责任听证_连续实机_1080p','两个陆原 · 责任听证',CATALOG['case1213'][2]+[
            ('012_2_bench_signed_assay_0','打开原簿 · 写入和显示'),('012_2_bench_init_assay_0','分叶核对 · 发起和应答'),('012_2_bench_actual_assay_0','同号之下的两处来源'),('012_21_finish','归档')])
    if key=='case815':
        CATALOG[key]=('0.15/03_两个陆原_乙_三处核验_连续实机_1080p','两个陆原 · 三处核验',CATALOG['case813'][2]+[('008_3_bench_cut_assay_0','封存切面 · 三处宽度'),('008_3_bench_clock_assay_0','设备本地事务的先后'),('008_3_bench_med_assay_0','有效采样与干扰'),('008_20_finish','归档'),('008_7_device_assay_1_', '打开一月与十月两份回执'),('008_11_sort_folio_0_-1_-1_1','准备交接'),('008_11_talk__0_b_next','两人各签一联')])
    if key in CATALOG:
        name,title,custom=CATALOG[key]
        if key in ('play100','play110','play120','play140','play170','play190','play200'):
            from footage import CHAPTERS
            number=int(key[4:6])
            assert driver['build']==f'0.{number}.0' and driver.get('feature') and driver['final_mode']=='finish'
            assert matches_take(driver,'ChapterOne',number) and driver.get('input')=='Viewport.push_input'
            if key in ('play110','play120','play140','play170','play190','play200'):
                assert driver.get('guided') and 900<=stats['seconds'],stats['seconds']
                if stats['seconds']>1800: print('Full take longer than 30 minutes:',stats['seconds'])
            custom=CHAPTERS+[
                ('001_2_bench_valve','关闭住户总阀'),('001_2_bench_gauge_0','扁梭比对尺 · 展开'),
                ('001_2_bench_gauge_2','平校片 · 两足一针'),('001_2_bench_gauge_4','三号接头 · 复测'),
                ('001_14_bench_bag_0_seal','三折封袋 · 侧光留档'),('001_16_cross','当面出示记录'),
                ('001_23_grid','门厅 · 蒲垫架'),('001_45_bench_dental_2','留取两组批次'),
                ('001_58_link','复核物证'),('001_61_choice','谁来署名'),('001_63_finish','第一章 · 归档')]
            required=['title','bench_gauge','bench_reports','bench_bag','_cross','choice','bench_dental','_link','ui_save','finish']
            sequence=','.join(x['at'] for x in driver['scenes'])
            print('chapter flags', {s:s in sequence for s in required})
            if key in ('play110','play120','play140','play170','play190','play200'):
                assert all(s in sequence for s in required), [s for s in required if s not in sequence]
                custom+=[('001_2_bench_gauge_2','窗光校零 · 对齐两道栅线'), ('001_2_talk_gauge_bad','错取宽凹 · 核对旧印'), ('001_2_bench_gauge_5','原位复测')]
                if key in ('play120','play140','play170','play190','play200'):
                    custom+=[('001_52_bench_rkmanifest_slip_0','交接台 · 读取发货联'), ('001_52_bench_weigh_0','空轮架 · 独立检定'), ('001_52_bench_rklocal_slip_0','库房双联'), ('001_53_dial','验算净重'), ('001_54_sort','封存复核')]
        if key in ('play170','play190','play200'):
            # The bench is still the same drawer. Use press/release frames to mark
            # state changes below scene granularity, without changing the source log.
            actions=[json.loads(t) for t in (folder/'input.jsonl').read_text('utf8').splitlines()]
            labels={'sh:view':'从抽屉里取出比对尺','sh:turn':'翻看梭腹 · 找收针口','sh:probe':'背侧双簧','sh:cut':'掀盖看剖面','sh:travel':'空行程 · 白线回弹','sh:stop':'白序 · 留在原处','sh:deploy':'展开弧翼'}
            events={t['id']:t['frame'] for t in actions if t['id'] in labels}
            assert list(events)==list(labels),events
            driver=dict(driver,scenes=list(driver['scenes']))
            for action,frame in events.items():
                mark='prop_'+action
                driver['scenes'].append({'at':mark,'f':frame+1})
                custom.append((mark,labels[action]))
            assert 'leaves' in driver.get('achievements',[])
        if key in ('case613','case813','case1213','case815','case616','case1216','case620','case820','case1220'):
            assert driver['build']=='0.'+key[-2:]+'.0'
            assert matches_take(driver,'Complete',key[-2:])
            chapter=key[4:-2].zfill(3)
            assert any(x['at'].startswith(chapter+'_') and x['at'].endswith('_finish') for x in driver['scenes'])
            assert all(t['at']=='title' or t['at'].startswith(chapter+'_') or t['at'].startswith('ui_') for t in driver['scenes'])
        if key=='play090':
            from footage import CHAPTERS
            custom=CHAPTERS+CATALOG['nightfilm'][2]
        if key=='rebuildfilm':
            custom=[('006_'+str(e['at'].split('_')[1])+'_rehearse_'+t,l) for t,l in [('offer','看三条路线'),('floor','四刻复原'),('claim','验证说法'),('action','处置')] for e in driver['scenes'] if '_rehearse_'+t in e['at']]
        if not custom:custom=None
        if key=='duofilm':assert driver['final_mode']=='finish' and driver['build']=='0.8.0'
        if key in ('lunch19','lens19','lunch20','lens20'):
            assert driver['build']=='0.'+key[-2:]+'.0' and driver['final_mode']=='finish'
            actions=[json.loads(t) for t in (folder/'input.jsonl').read_text('utf8').splitlines()]
            ids=[q['id'] for q in actions]
            if key.startswith('lunch'):
                assert matches_take(driver,'ChapterOne',key[-2:]) and ids.count('read_scale')>=4 and 'split' in ids
                assert all(any('_partners_measure_'+who in s['at'] for s in driver['scenes']) for who in 'bj')
            else:
                assert matches_take(driver,'Complete',key[-2:]) and len([v for v in ids if v.startswith('rc:locus') or v=='rc:field'])>=4
                assert any('052_1_bench_after_reading_4' in v['at'] for v in driver['scenes'])
        if key in ('play190','play200'):
            from required_art import check_visits
            check_visits(driver)
            assert 900<=stats['seconds']<=1800,stats['seconds']
            assert 'ui_load' in sequence and 'ui_tree' in sequence and 'ui_confirm' in sequence
            assert '001_2_bench_gauge_5' in sequence
            custom+=[('ui_load','读取手动存档'),('ui_tree','决策树与关系记录'),('ui_jobcopy0','复查委托副本')]
        if key=='play200':
            custom+=marked_play20(driver,actions)
            custom+=[('001_59_link_1_0_dental_local_read','对照船医与本地修复批次'),
                     ('001_59_link_2_0_contract_twins_read','登记号、承名与归并'),('001_61_talk_sign_together','两种笔迹')]
        if key in ('plate18','chest18','coda18','plate19','chest19','coda19','plate20','chest20','coda20'):
            chapter,what={'plate':('039','plate'),'chest':('097','hand'),'coda':('100','shared')}[key[:-2]]
            assert driver['build']=='0.'+key[-2:]+'.0' and driver['feature'] and driver['final_mode']=='finish'
            assert matches_take(driver,'Complete',key[-2:]) and any('_bench_'+what+'_kept_' in s['at'] for s in driver['scenes'])
            assert any(s['at'].startswith(chapter+'_') and s['at'].endswith('_finish') for s in driver['scenes'])
        if key=='plate190':
            assert driver['build']=='0.19.0' and not driver.get('feature') and 'Complete19' in driver['exe']
            assert driver['final_mode']=='finish' and driver.get('input')=='Viewport.push_input'
            assert any('039_3_bench_plate_kept_' in s['at'] for s in driver['scenes'])
            assert any(s['at'].startswith('039_') and s['at'].endswith('_finish') for s in driver['scenes'])
            assert any(json.loads(a)['id']=='spot:seal' for a in (folder/'input.jsonl').read_text('utf8').splitlines())
        dest=ROOT/'release/视频'/(name+'.mp4')
        if not dest.exists():publish(folder,'静默证词   |   '+title+'   ·   连续实机',stats,driver,dest,custom)
        else:
            from footage import verify
            verify(dest,stats,folder)
        shutil.copyfile(folder/'chapters.txt',dest.with_suffix('.txt'))
        receipt={'name':dest.name,'build':driver['build'],'exe':driver['exe'],'actions':driver['actions'],'fps':stats['fps'],'frames':stats['frames'],'sha256':hashlib.file_digest(dest.open('rb'),'sha256').hexdigest()}
        (folder/'receipt.json').write_text(json.dumps(receipt,indent=2,ensure_ascii=False),encoding='utf-8')
        print(receipt)
    else:print(key,'archived',driver['build'],driver['frames'])
if __name__=='__main__':
    for key in sys.argv[1:]: archive(key)
