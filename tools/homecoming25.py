"""Wangjin, after the blackout. Index only local script beats, before branch insertion."""
from shore25 import bind,move,field

def install(books,rare):
    for group in (books,rare):
        alt=group is rare
        marks={0:'清晨',1:'上午',2:'午后',3:'傍晚',6:'入夜'} if alt else {0:'清晨',6:'上午',7:'午后',9:'傍晚',12:'入夜'}
        a=bind('088',group['088'],marks,'last25')
        assert len(a)==(7 if alt else 14)
        seq=[0,6,7,9,10,11,13] if alt else range(14)
        for k,b in zip(seq,a):
            b['rain25']=k
            if k==0:b.update(sound_on={'0':'water','3':'paper','7':'stamp'})
            if k==1:b.update(sound_on={'0':'paper','6':'paper'})
            if k==5:b.update(brief25='同屋和同事说的是同一件事吗？把能核实的、本人报的和还得再查的分开记。')
            if k==6:b.update(sound_on={'0':'wind','6':'cloth21'})
            if k==7:b.update(sound_on={'0':'latch','4':'paper','10':'cloth21'})
            if k==8:
                move(b,'morgue','第三殡仪馆 · 避雨廊')
                b.update(sound_on={'0':'water','5':'paper'})
            if k==9:
                field(b,'form cuff stamp names','空白公证书 撕页处 七号印 名册',.217,
                    '邵葵拿这张纸能领回弟弟吗？先查纸从哪儿来，再看谁有权盖章。','原纸是真的。那枚钢印又是干什么用的？')
            if k==10:b.update(brief25='一张公证用纸，一枚盖过的印。各找一件能查出它来历的东西。')
            if k==12:b.update(sound_on={'0':'water','4':'cloth21'})
            if k==13:b.update(sound_on={'0':'water','3':'step','8':'cloth21','9':'paper'})

        a=bind('089',group['089'],{0:'上午'},'last25')
        assert len(a)==(8 if alt else 12)
        for k,b in zip(([0,2,3,4,8,1,9,11] if alt else range(12)),a):
            b['east25']=k
            if k==0:b.update(sound_on={'0':'step','3':'paper'})
            if k==2:
                field(b,'finger holes rule ninth','入职卡 打孔卡 处置册 第九条',.321,
                    '一张卡上有蒲砚的指印。它能证明蒲砚碰过公证书吗？先查这张卡原来用在哪儿。','指印对上了。那份处置令现在还有效吗？查查旧册上的规定。')
            if k==4:b.update(brief25='蒲砚碰过哪张纸？旧档上的命令今天还能执行吗？分开查。')
            if k==9:b.update(sound_on={'0':'step','1':'paper'})
            if k==10:b.update(sound_on={'0':'tick','5':'latch'})
            if k==11:
                move(b,'street','望津 · 修表铺外的斜坡')
                b.update(sound_on={'0':'water','3':'cloth21','5':'step'})
        a=bind('090',group['090'],{0:'入夜'},'last25')
        assert len(a)==(4 if alt else 9)
        for k,b in enumerate(a):
            b['lab25']=k+(10 if alt else 0)
        if not alt:
            field(a[1],'inside else tray ledger','故障回单 退件联 补验签 检修表',.49,
                  '有一张退件签没人认领。查查三个槽的回单，再看谁有权签字。','读头还在返回数据。请易泉来做一次独立复验。')
            a[0].update(sound_on={'0':'step','5':'paper','8':'latch'})
            a[2].update(sound_on={'0':'paper','6':'signal'})
            d=a[3]
            assert d['type']=='dial' and d['answer']==5
            # Only the first appearance of a verified, current serial counts.
            d.update(pulses25=[[[2,0],[6,1],[9,0],[4,0]],[[3,0],[2,0],[11,2],[12,0]],[[7,1],[8,0],[5,0],[9,0]]],
                     brief25='读头响了十二次。要签收，得先查清哪些编号还没收到。')
            a[4].update(brief25='查的是哪一次故障？把原件放回对应的取证位置。')
            a[5].update(sound_on={'0':'latch','4':'paper','7':'tick'})
            a[6].update(sound_on={'4':'paper','5':'step'})
            a[7].update(sound_on={'0':'paper','3':'cloth21'})
            a[8].update(sound_on={'1':'latch','2':'wind'})
        else:
            field(a[1],'vacant late reserve appeal','旧席通知 异议书 双存根 复验申请',.32,
                '白栩申请的复验有结果了吗？查四份原件，注意谁能拆封。','把已经生效的、要等的和不能公开的分开。')
            a[0].update(sound_on={'0':'latch','5':'scan'})
            a[3].update(sound_on={'0':'paper','2':'step'})


        a=bind('090a',group['090a'],{0:'深夜'},'last25')
        assert len(a)==(12 if alt else 17)
        for k,b in zip(([0,1,2,3,4,5,6,7,12,13,14,16] if alt else range(17)),a):
            b['north25']=k
            if 6<=k<=13:move(b,'tower','望津港 · 中继站公共广播机房')
            if k==0:b.update(sound_on={'0':'bell','4':'latch','8':'paper'})
            if k==3:b.update(sound_on={'0':'paper','3':'water','6':'signal'},places={'3':'北坡小学 · 两处布告栏'})
            if k==6:b.update(sound_on={'0':'latch','4':'signal','7':'paper'})
            if k==8:b.update(sound_on={'3':'paper','9':'water'})
            if k==13:b.update(sound_on={'0':'step','5':'paper'})
            if k==16:b.update(sound_on={'0':'water','4':'bell','6':'signal'})
        field(a[1],'loop school capacity sign','监听屏 回听单 灯牌说明 签到原联',.306,
            '取水通知只听见了开头。先比机房录音和学校的回单，少的那句去哪儿了？','把喇叭和灯牌分开查。哪件东西能解释消息为什么少了一截？')
        field(a[4],'schools minute loop2 guard ear','导引图 值守记录 回传盒 照料登记 临时小册',.215,
            '白栩到了北坡小学。两张回单就代表两扇门都回过话吗？检查分线，再问门口的人。','回单、门口的目击和居民自己的话，各能证明什么？')
        a[2].update(brief25='先比发出和收到的两份记录。再看少掉的字跟哪台设备有关。')
        a[7].update(brief25='先保留第一次发送的记录和回话。再试一次，这次要让两扇门都收到。')

        a=bind('091',group['091'],{0:'傍晚',1 if alt else 2:'入夜'},'last25')
        assert len(a)==(9 if alt else 11)
        for k in range(1 if alt else 2):
            a[k].update(south_gate25=k,sound_on={'0':'wind','4':'paper','8':'cloth21'} if k==0 else {'0':'water','5':'step','7':'cloth21'})
        a[1 if alt else 2].update(sound_on={'0':'water','3':'bowl'})
        field(a[2 if alt else 3],'stool bowl band key','矮凳 三只碗 灯带 备用钥匙',.359,
              '白栩说他走了楼下那道门。趁饭还热，问问上次谁用过备用钥匙，再看看第三只碗留给谁。','收好东西，听听门外是谁。')

    # Both remembrance cuts are exclusive to the ordinary chronology.
    a=bind('095',books['095'],{0:'九月一日',6:'午后',12:'九月二日',14:'九月三日',15:'入夜',16:'九月四日'},'last25')
    assert a[14].get('cuts',{}).get('3')=='cg_ashes' and a[14]['until']==7
    for k in [12,13,14]:a[k].update(stone25=k)
    a[12].update(sound_on={'0':'step','4':'tick','6':'cloth21'})
    a[13].update(sound_on={'0':'wind','4':'step','5':'latch'})
    a[14].update(sound_on={'0':'wind','4':'wind','7':'water','10':'latch'})
    assert 'cg_ashes' not in str(rare['095'])
    # The receiving desk is a different building from the emergency gate.
    # Keep the cut immediately after the order puzzle on the signed line.
    a=bind('094',books['094'],{0:'深夜',1:'23 时前后'},'last25')
    assert len(a)==17 and a[12]['cg']=='cg_threshold' and a[12]['until']==6 and len(a[12]['lines'])==11
    for k,b in enumerate(a):
        b['threshold25']=k
        if k in (1,2):move(b,'root','三号备份库 · 应急通道')
        if k>=14:move(b,'root','三号备份库 · 外廊交接桌')
    a[1].update(sound_on={'0':'signal','5':'step'})
    a[2].update(sound_on={'2':'cloth21','8':'tick'})
    a[12]['sound_on'].update({'6':'tick','8':'cloth21'})
    a[14].update(sound_on={'0':'cloth21','4':'paper'})
    a[15].update(sound_on={'0':'step','7':'tick'})
    a[16].update(sound_on={'2':'tick','4':'paper','6':'bell'})
    assert 'cg_threshold' not in str(rare['094'])

    # Validate the original beat numbers before optional decisions are spliced in.
    for group in (books,rare):
        alt=group is rare
        a=bind('097',group['097'],{0:'傍晚',7 if alt else 8:'入夜'},'last25')
        assert len(a)==(9 if alt else 12) and a[0]['bg']=='signalspine'
        a[0].update(lastshot25=0,sound_on={'0':'latch','4':'cloth21','6':'paper','9':'latch'})
        if not alt:a[1].update(lastshot25=0,sound_on={'0':'step','3':'paper'})
        field(a[1 if alt else 2],'hand loan duty cup','工具箱 借物票 值班册 搪瓷缸',.51,
            '四十七号柜里的东西，哪些能带回家？查一查借物票和箱里的刻记。','有刻记的归谁？机房还在借用的东西，下一班要找谁拿？')
        a[2 if alt else 3].update(brief25='分开办。家里的东西可以领走，站里的要交班，涉案原件另外封存。')
        move(a[4 if alt else 5],'morgue','旧冷库 · 更正公示窗')
        if not alt:
            move(a[6],'signalspine','中继站 · 寄物凳边')
            move(a[7],'relay','中继站 · 补薪窗口')
            a[7].update(sound_on={'0':'paper','5':'step'})
        else:
            move(a[5],'signalspine',a[0]['loc'])
            a[5].update(lastshot25=0)
        move(a[7 if alt else 8],'kitchen','旧港区 · 白序家玄关')
        a[-1].update(sound_on={'0':'water','5':'tick'})
        ch=group['098']
        a=bind('098',ch,{0:'上午',3 if alt else 7:'午后'},'last25')
        assert len(a)==(5 if alt else 10)
        a[0].update(lastshot25=1,sound_on={'0':'paper','5':'cloth21'})
        # The map is a private exhibit on one path. Crop to four compartments
        # in the other, including the zoomed and panned views.
        b=a[1]
        assert b.get('walker25')=='j'
        b.update(tablelens25=True)
        if alt:
            move(b,'lab','分院 · 保全桌授权区')
            b['sealed25']=True
        field(b,'due med acts bucket'+('' if alt else ' folded'),
            '到场纪要 医方附页 两份供述 移交单'+('' if alt else ' 旧站图'),.43,
            '纪行舟是接到通报才赶去的。核对到场时间，再看医方和保管员各自签了什么。','哪几件事有当事人亲口确认？哪几件事只是事后推断？')
        for k in range(2,4 if alt else 9):
            if not alt and k==6:continue
            move(a[k],ch['bg'],ch['loc'])
        if not alt:
            cut=a[6]
            assert cut['lines'][0].startswith('n|calm|九月三日') and cut['bg']=='relay'
            cut.update(date='11843.09.03',time='23:39',sound_on={'0':'signal','2':'paper','4':'latch'})
            cut['recover_room25'][2:]=[cut['date'],cut['time']]
            a[7].update(date=ch['date'])
            a[8].update(date=ch['date'],lastshot25=1,sound_on={'0':'paper','5':'latch'})
        a[-1].update(lastshot25=2,sound_on={'0':'step','6':'cloth21','7':'step'})
        press=group['099']['beats']
        assert press[-1].get('loc')=='望津印刷厂 · 待分发纸台'
        for k in ([-1] if alt else [-2,-1]):
            t=press[k]
            assert t['type']=='talk'
            t.update(last25=len(press)+k,lastshot25=3,loc=press[-1]['loc'],bg=press[-1]['bg'],time='傍晚',
                     recover_room25=[press[-1]['bg'],press[-1]['loc'],group['099']['date'],'傍晚'],
                     unpair=[j for j,line in enumerate(t['lines']) if line.startswith(('n|','s|'))],
                     sound_on={'0':'latch','1':'paper','4':'paper'} if k==-1 else {'0':'step','4':'paper'})
