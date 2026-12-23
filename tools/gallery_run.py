"""Publish the original Godot frames without adding text, filters or upscaling."""
from pathlib import Path
import json,hashlib,shutil,os,struct,sys
ROOT=Path(__file__).resolve().parents[1]
from quality_paths import quality_job,qa_frame
def publish(version,items):
    folder=ROOT/'release'/'操作实拍'/version
    folder.mkdir(parents=True,exist_ok=True)
    manifest=[]
    for ix,(job,subject,view) in enumerate(items,1):
        path=qa_frame(job,view+'.png')
        out=folder/(str(ix).zfill(2)+'_'+subject+'.png')
        log=(ROOT/'qa'/(job+'.txt')).read_text('utf-8-sig')
        err=(ROOT/'qa'/(job+'.err')).read_text('utf-8-sig')
        assert "POINTER PASS" in log and 'ERROR:' not in err and 'ERROR:' not in log and 'CAPTURE '+job+'/'+view+' ' in log,job
        raw=path.read_bytes()
        w,h=struct.unpack('>II',raw[16:24])
        sha=hashlib.sha256(raw).hexdigest()
        if out.exists() and out.read_bytes()!=raw: raise FileExistsError(out)
        if not out.exists():shutil.copyfile(path,out)
        assert hashlib.sha256(out.read_bytes()).hexdigest()==sha
        manifest.append(dict(image=out.name,from_take=job,frame=path.name,w=w,h=h,sha256=sha))
    (folder/'取图记录.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n','utf8')
    print(folder,len(manifest),{(row['w'],row['h']) for row in manifest})
if __name__=='__main__' and sys.argv[1]=='14':
    publish('0.14', [('demo14deep',s,f) for s,f in [
    ('折足离座','gauge_lift'),('窗光读副尺','001_2_bench_gauge_2'),('练习台_右足悬空','gauge_school_broken2'),
    ('收据与防潮扣','001_52_bench_rpreceipt_slip_2_0'),('调阅机内首存联','001_52_bench_rpcounter_slip_3_1'),('加款联裁影','001_52_bench_rpadd_slip_3_2'),
    ('核对何盛然的证词','001_53_cross_read_何盛然_0_1_0_2'),('暂缓收费','fee_return'),('各留一联','shot_freenote'),('委托留底','ui_jobcopy0_held')]]+
    [('food14pics',s,f) for s,f in [('六只食盒','turn_rack_4'),('上下两户','001_52_bench_rlplate_slip_4_2'),('手签的落点','001_52_bench_rlstub_slip_4_2'),
    ('陶耳翻盖','grip_lid_4'),('两夜备餐','001_52_bench_rlcab_slip_6_2'),('物件图鉴','museum_1_10_0_zoom_at0')]])


if __name__=='__main__' and sys.argv[1]=='15':
    publish('0.15',[('assay15exe',s,f) for s,f in [
    ('复核室','field_assayhall'),('切面与同型对照','008_3_bench_cut_assay_3'),('只取一层','008_3_bench_cut_assay_5'),('同笔追加','008_3_bench_clock_assay_4'),('末次采样与误差带','008_3_bench_med_assay_4'),
    ('三个读座','008_7_device_assay_0_3_-1_0_-1_-1'),('原页先后','008_7_device_assay_0_0_0_0_1_0'),('折页还没拉到底','008_7_device_assay_1_0_-1_0_-1_-1_misread_700_700'),('两个时点','008_7_device_assay_1_0_-1_2_3_1_20_20'),
    ('同一张表','shot_proofcg'),('把一项引到原页','foil_cite'),('交接前复核','008_11_sort_folio_0_0_2_0_review'),('把笔尾推给他','foil_handoff'),('一指宽','shot_niboffer')]])


if __name__=='__main__' and sys.argv[1]=='16':
    publish('0.16',
        [('teach16exe',s,f) for s,f in [('隔罩实验位','field_mintdeck'),('原照里的第三道痕','006_3_bench_original_assay_2'),('没有个人登记','006_3_bench_surrogate_assay_2'),('翻轮','006_3_bench_model_assay_2'),('罩外两段弧长','006_3_bench_model_assay_5'),('黄线之外','shot_yellowline')]]+
        [('trial16exe',s,f) for s,f in [('原件质证桌','field_mandateroom'),('执行与显示','012_2_bench_signed_assay_4'),('发起与应答','012_2_bench_init_assay_4'),('同号与两只实体','012_2_bench_actual_assay_4')]]+
        [('dock16exe',s,f) for s,f in [('事故甲板','field_tugstern'),('合叶入缝','075_1_bench_base_assay_1'),('开叶至止点','seat_return_gap1_3'),('退尺留数','seat_return_gap1_0'),('四处原读数','075_1_bench_base_assay_15'),('在场签认前','story_draftiron_0'),('断口','075_1_bench_rope_assay_4'),('找出私人物品','075_1_bench_box_assay_1')]]+
        [('claim16exe',s,f) for s,f in [('临时理赔台','field_claimport'),('工票背面','080_1_bench_weld_assay_2'),('压轮与机校片','080_1_bench_plate_assay_1'),('模板和签名','080_1_bench_claim_assay_3')]])

if __name__=='__main__' and sys.argv[1]=='17':
    publish('0.17',
    [('demo17deep',title,name) for title,name in [
      ('抽屉里的扁梭','shell_face'),('陶足藏进腹槽','shell_base'),('翻过背簧','shell_rear'),('白线与机械旧挡','shell_spring'),('试压片行程','dry_travel_2_617'),('松手以后','shell_stop'),('白序掌心','shell_hand'),
      ('比对尺离座','gauge_lift'),('窗光借尺','001_2_bench_gauge_2'),('里外两联','shot_freenote')]]+
    [('paper17exe',title,name) for title,name in [
      ('船医纸本','002_6_bench_note_reading_2'),('足垫朝向','002_13_bench_bench_reading_1'),('调度席签','002_23_bench_v1aledger_reading_3'),('试铃带','002_23_bench_v1atest_reading_2')]]+
    [('dock17exe',title,name) for title,name in [
      ('甲板上的合叶','075_1_bench_base_assay_1'),('从间隙中退出','seat_return_gap1_3'),('收回薄叶','seat_return_gap1_0'),('四角复测','075_1_bench_base_assay_15')]]+
    [('claim17exe',title,name) for title,name in [
      ('签认与归责','080_1_bench_meter_assay_2'),('读数和座号','080_1_bench_meter_assay_4'),('事故船的空位','080_1_bench_plate_assay_2')]])

if __name__=='__main__' and sys.argv[1]=='18':
    publish('0.18',
    [('demo18deep',t,n) for t,n in [
        ('厨房_抽屉内的比对尺','shell_face'),('翻看长边','dry_turn_2_258'),('陶足与触针','shell_base'),('背簧的旧挡','shell_spring'),('试压片','dry_travel_2_617'),('回弹','shell_stop'),('掌中物','shell_hand'),
        ('双足展开','gauge_lift'),('校零与旧痕','001_2_bench_gauge_2')]]+
    [('plate18exe',t,n) for t,n in [
        ('长明厅','field_gingkohall'),('席位检视教程','ui_tutorial_kp_plate'),('蓝地白线','use_trace_3'),('套图移近','use_map_2'),('两孔对原钉','ready_kept')]]+
    [('chest18exe',t,n) for t,n in [
        ('中继站','field_signalspine'),('私物教程','ui_tutorial_kp_hand'),('倒置','097_2_bench_hand_kept_0_0_94_0'),('提起','097_2_bench_hand_kept_1_1_94_0'),('沿长边翻转','use_flip_1'),('同一条橙肋','use_flip_2'),('落槽','097_2_bench_hand_kept_3_1_94_0'),('同一双手','ready_kept'),('触到私刻','shot_caseheart')]]+
    [('hook18exe',t,n) for t,n in [
        ('木钩教程','ui_tutorial_kp_shared'),('伸出陶足','use_set_2'),('右钩偏低','100_9_bench_shared_kept_2_0_94_0'),('复位','100_9_bench_shared_kept_3_0_0_0'),('送回书格下','use_rack_2'),('先挂一把','100_9_bench_shared_kept_4_0_0_1'),('两个人的高度','ready_kept'),('一同回家_终章剧透','story_hookcouple_1')]])


if __name__=='__main__' and sys.argv[1]=='19':
    publish('0.19',
    [('demo19deep',t,n) for t,n in [('起始画面','title'),('卧舱行走','field_loft'),('低处检视','room_shot1_1'),('厨房触达','reach_inspect_homebook'),('抽屉观察','001_2_bench_homebook_optic_1')]]+
    [('demo19deep',t,n) for t,n in [
        ('厨房_抽屉内的比对尺','shell_face'),('翻看长边','dry_turn_2_258'),('陶足与触针','shell_base'),('背簧的旧挡','shell_spring'),('试压片','dry_travel_2_617'),('回弹','shell_stop'),('掌中物','shell_hand'),
        ('双足展开','gauge_lift'),('校零与旧痕','001_2_bench_gauge_2'),('贴近平校片','spot_gauge_zero'),('读数虽亮_足点不对','spot_gauge_bad'),('同位复测','spot_gauge_checked'),('折回衬槽','gauge_stow'),('手册试台','gauge_school_two1'),('第三殡仪馆','field_morgue'),('口供记录','shot_liaorecord'),('接待口的鱼','room_shot2_1'),('双人读页','shot_jointcg'),('名词注释','ui_dictionary'),('手动保存','ui_save'),('读取记录','ui_load'),('决策树','ui_tree'),('分头走_白序','split_b_walk'),('白序_压量','meal_b_bar_0_drag'),('分头走_纪行舟','split_j_walk'),('纪行舟_比带','meal_j_foil_1_finish'),('黄梁下架','spot_split_later')]]+
    [('plate19exe',t,n) for t,n in [
        ('长明厅','field_gingkohall'),('席位检视教程','ui_tutorial_kp_plate'),('蓝地白线','use_trace_3'),('套图移近','use_map_2'),('两孔对原钉','ready_kept')]]+
    [('scene19exe',t,n) for t,n in [('静水公寓_椅背','052_1_bench_chair_reading_0'),('找漆纤维','052_1_bench_chair_reading_2'),('门内侧的水滴','052_1_bench_after_reading_0'),('改正取景','052_1_bench_after_reading_2_wrong'),('横痕的读法','052_1_bench_after_reading_4')]]+
    [('chest19exe',t,n) for t,n in [
        ('中继站','field_signalspine'),('私物教程','ui_tutorial_kp_hand'),('倒置','097_2_bench_hand_kept_0_0_94_0'),('提起','097_2_bench_hand_kept_1_1_94_0'),('沿长边翻转','use_flip_1'),('同一条橙肋','use_flip_2'),('落槽','097_2_bench_hand_kept_3_1_94_0'),('同一双手','ready_kept'),('触到私刻','shot_caseheart')]]+
    [('hook19exe',t,n) for t,n in [
        ('木钩教程','ui_tutorial_kp_shared'),('伸出陶足','use_set_2'),('右钩偏低','100_9_bench_shared_kept_2_0_94_0'),('复位','100_9_bench_shared_kept_3_0_0_0'),('送回书格下','use_rack_2'),('先挂一把','100_9_bench_shared_kept_4_0_0_1'),('两个人的高度','ready_kept'),('一同回家_终章剧透','story_hookcouple_1')]])
