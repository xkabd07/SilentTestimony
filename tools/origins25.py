"""One question after a preliminary finding. Bind only prior same-chapter material.
A later statement, cut-scene still or notebook summary can never count as its source.
"""
QUESTIONS=[
    ('002',9,'note img intake clause','intake','哪一张原件直接记着诊所当时如何填写身份核验栏？',
     '注意是诊所自己填的那一栏。来件有署名，也可能还要补验。'),
    ('004',6,'strip badgepos intercom','intercom','有人说，塔上只有一张工牌。要证明当时有人开口答复，该附哪份原件？',
     '开关的孔和定位点都不能传话。回听彭师傅问完以后发生了什么。'),
    ('035',7,'dressing image accounted','accounted','报失的本子有没有随衣物送到？附上当时点过东西的那张单。','伤情和接送联不记衣袋里装着什么。查救援组交还过哪些东西。'),
    ('036',8,'full independent stop request','independent','要确认在场报号的人是谁，哪份材料出自认得他、当时又在场的人？',
     '找出跟他一同巡检过的那位。两台都收到声明，也不能替在场的人认脸。'),
    ('037',6,'aid signal access','access','听证人还想照原路走一遍。哪份材料记下救护班实际撤出的门？',
     '按救护班真正走过的路找。终端收到求助时，人还没到桥边。'),
    ('039',7,'ground fee share','fee','要把年度托管费从公共拨款中分出来，哪件原物同时留了两种编号？',
     '路图和灯柱号只管地点。找同一份材料上两笔钱各自的编号。'),
    ('040',5,'chime service read totals','service','哪张原件让你有理由怀疑，主控收到回应时第七席的灯仍没亮？',
     '声响和计票同源。找灯具本身最后一次接线的情况。'),
    ('040',12,'grave run felt','run','要反驳「只可能有一人走北门」，你会附当晚哪一段路线的原始记录？',
     '先查东门那晚能不能走。蜡样认不出经过的人。'),
    ('015',10,'chart scans legacy schema','legacy','报告上写着「已清除」。怎样证明舒芸这份报告沿用了模板里的值？',
     '空白模板只能说明默认填什么。要看这份报告中「处置状态」的值从哪儿来。'),
    ('049',14,'demand transfer welfare','transfer','有人想把还没送出的票补成已发件。找出写明停签后如何处理的原件。',
     '先查谁已经失去签发权。旧票和新预算分开查。'),
    ('052',12,'hab shoe lift','shoe','哪一件能解释为什么印的是甘勤的名字，签收的却是梁婧？',
     '到十一层的电梯上没有乘客名单。查包裹上谁是联系人，谁给签的字。'),
    ('061',6,'view rootdoc oldpass','oldpass','有人说，能从这个工位转交材料，就能签发死亡证明。用哪份记录反驳？',
     '领过什么和获准办理什么是两回事。查岗位的授权范围。'),
    ('055',8,'ref take transfer family','take','司机坚持自己只签过领料。汇总表上还有他的名字，拿哪份记录能核实他按下确认时看到的内容？',
     '调款签批单不能还原司机当时看见的字。查签字人自己留下的画面。'),
    ('064',6,'words ship dates','dates','哪份原件能让你查到相片在哪儿洗印，同时看出地名是后来添的？',
     '老人写过信，水箱也有去处。要查相纸号和背后的笔迹，得回到照片本身。'),
    ('066',10,'sound child glim','glim','雾里看不清第九点，那时还能收到回波吗？附一份能对上同一晚两种观测的材料。',
     '查能见度变化时仪器的记录。知道雾从哪儿来，还不能回答仪器收到了什么。'),
    ('077',7,'print temp seal','seal','要查九点四十分谁在封件上签了名，哪份材料能让你核对两个人的署名？',
     '旧指纹能用来比对身份。要找那天一起办事的人，得查两人当场签过的文件。'),
    ('071',8,'born file water pay','born','有人要求在出生登记上抹去原籍，同时注销两名孩子的出生日期。哪份材料能让你把两栏的来源分开？',
     '入境文书只管过关。查查接生人签了什么，哪一栏是另从护照抄过来的。'),
    ('072',10,'fee only time','time','有位家长确实签过名。她当时同意的到底是哪件事？请附上能看清签字栏的那页。','补贴通知写明了待遇，不记哪位家长签过字。看看签名旁边有没有标注用途。'),
    ('083',2,'grain search status stamp','stamp','S-01 旁边还剩下哪几个字？附上能让收件人亲自辨读的原物。',
     '调阅目录可以指路。编号旁边的字，还得看水蚀后留下来的那一角。'),
    ('089',8,'holes outgoing ninth rule','rule','旧册要求两项许可同时有效。哪一页写着这项规定？',
     '卡片上的签名只管一个人。翻一翻当时所有人都要遵守的条文。'),
    ('092',5,'wheel transit ttl card','ttl','两位值守都签了字。他们亲自核过轮距吗？找出写明两人签收内容的材料。',
     '量过车轮和领过封套是两件事。要看两人签名旁边的那一行。'),
    ('098',5,'bucket due med acts','due','纪行舟看到通报时，离井里发出消息已过去多久？附上注明光程估算的那页。',
     '把发出的时刻和收到的时刻分开。救治记录只管人到了以后发生的事。'),
    ('099',8,'contrast private depth redact','private','家属同意公开案号，却不愿公开住址。哪一份是他们本人的意思？',
     '草案规定可以申请。现在要找的是这家人已经提出的要求。'),
]
def apply(books):
    for chapter,index,items,answer,ask,why in QUESTIONS:
        if chapter not in books:continue
        seq=books[chapter]['beats']
        b=seq[index]
        ids=items.split()
        earlier=set()
        for row in seq[:index]:
            if row['type']=='get':earlier.add(row['id'])
            if row['type']=='field':earlier.update(q['id'] for q in row['spots'] if not q.get('optional'))
        assert b['type'] in ('sort','match') and not b.get('writ25')
        assert len(ids)==len(set(ids)) and len(ids) in (3,4) and answer in ids and set(ids)<=earlier,(chapter,ids,earlier)
        b['writ25']=dict(all=ids,answer=answer,ask=ask,why=why)
