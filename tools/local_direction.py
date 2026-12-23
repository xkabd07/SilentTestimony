"""Small object interactions and wardrobe cues on stable story nodes.
No beat insertion. A branch, replay or legacy save can change an array offset.
"""
def install(book,rare):
    tags={}
    def cue(ch,at,kind,guard,**fields):
        beat=book[ch]['beats'][at]
        assert beat['type']==kind and guard in str(beat), (ch,at,guard)
        assert not (fields.keys() & beat.keys()), (ch,at,fields)
        beat.update(fields)
        tags[f'{ch}:{at}']=fields
        return beat
    for i,typ,guard,part in [(7,'match','伤情','sign'),(8,'talk','接救人签收夹','receipt'),(9,'talk','灯背面','lamp'),(10,'talk','画的轨道','rail'),(11,'talk','把外套锁好','lock'),(12,'choice','stay','seat'),(13,'talk','清晨','morning')]:
        cue('030',i,typ,guard,wardrobe=part)
    cue('011',4,'talk','银戒指',cuts={'3':'threadlight20'},until=5)
    cue('001',3,'talk','三号接头',cuts={'7':'waterleaf20'},sound_on={'2':'signal','7':'pencil'})
    cue('001',44,'talk','退回格',cuts={'3':'coauthor20'},sound_on={'5':'paper'})
    cue('064',4,'talk','一边膝盖上绑了块护垫',cuts={'0':'wellman20'},until=4)
    cue('011',7,'talk','江其远',remote={'1':'江其远'})
    # Actions occur after the materials are available, before the original 
    # reasoning or at the moment of examining the original item.
    for ch,i,kind,anchor,study in (
        ('084',3,'field','reading','readerfocus'),
        ('064',3,'link','建国叙事','rivertext'),
        ('064',6,'sort','相片在北辰洗印','wellproof'),
        ('068',5,'link','第十一版','astrometry'),
        ('039',9,'link','登记冲突','custodygap'),
        ('011',3,'field','photo','exposure'),
        ('007',5,'field','compare','pressure'),('012',13,'talk','shut_end','custody'),
        ('018',1,'field','prints','grain'),('022',6,'link','预留','vacancy'),
        ('030',7,'match','实际接救','sleeve'),('032',5,'match','航标','parallax')):
        b=cue(ch,i,kind,anchor,study=study)
        if kind=='field':
            (obj,)=tuple(e for e in b['spots'] if e['id']==anchor)
            obj['study']=study
    # Only in the alternate transport record. The ordinary report has
    # different exhibits and must remain playable without the inspection.
    ch=rare['092']['beats']
    assert ch[1]['type']=='field' and [x['id'] for x in ch[1]['spots']]==['outside','original','extract','second']
    # Reveal the writer's full interpretation only after the player measures.
    ch[1]['spots'][1]['unread']='保全员留存的井内原位照，带有拍摄时的标尺。左轮印偏斜，轮距待复测。'
    ch[1]['spots'][2]['unread']='送审件标注轮距四十二厘米，认定只有一人入井。附件第二页缺失，比例尚未核实。'
    ch[1]['spots'][3]['unread']='井内专用板车的槽位印痕和轮距登记在册。借用栏由内井下层工与门外转运工分别签过。'
    assert ch[2]['type']=='link' and ch[2]['goal']=='检查唯一入井结论是否能执行'
    assert 'study' not in ch[2] and not any(b.get('study')=='trackglass' for b in book['092']['beats'])
    ch[2]['study']='trackglass'
    tags['rare/092:2']={'study':'trackglass'}
    return tags

