"""Apply mechanics to the exact screenplay spots without writing to the drafts."""
from pathlib import Path
import json,hashlib
P=Path(__file__).resolve().parents[1]
# Episode, branch, scene locator, item, assertion, icon xy, stage replacement.
KEYS=[
 ('039',False,'槐安 · 长明厅','plate','旧漆','gingkohall',{'plate':(919,487),'lamps':(121,288),'count':(108,589),'clock':(390,487)}),
 ('097',False,'中继站 · 私物与借用件清点台','hand','木楔','signalspine',{'hand':(614,588),'loan':(355,581),'duty':(467,585),'cup':(928,602)}),
 ('097',True,'中继站 · 私物与借用件清点台','hand','木楔','signalspine',{'hand':(614,588),'loan':(355,581),'duty':(467,585),'cup':(928,602)}),
 ('100',False,'水泥巷新住处 · 玄关和窗边','shared','钥匙钩平了没有','loft',{'shared':(220,397),'desk':(363,401),'yard':(796,597)})]
def apply(books,rare):
    from blocking import HOME_MARKS,feasible
    report=[]
    for ch,alt,where,key,clue,plate,anchors in KEYS:
        entry=(rare if alt else books)[ch]
        n=[i for i,b in enumerate(entry['beats']) if b.get('type')=='field' and b.get('loc')==where]
        assert len(n)==1,(ch,alt,n)
        field=entry['beats'][n[0]]
        assert {v['id'] for v in field['spots']}==set(anchors)
        part=next(v for v in field['spots'] if v['id']==key)
        assert clue in part['lines'][0] and 'tool' not in part,(key,part)
        part['tool']='kept'
        if ch=='097':
            entry['bg']=plate
            for b in entry['beats']:
                if b.get('bg')=='tower':b['bg']=plate
        field['bg']=plate
        assert feasible(list(anchors.values()))
        HOME_MARKS[where]={k:(a,b,'n') for k,(a,b) in anchors.items()}
        report.append({'chapter':ch,'branch':'rare' if alt else 'book','beat':n[0],'spot':key,'anchor':clue,'bg':plate,'positions':anchors,'sha256':hashlib.sha256(json.dumps(part['lines'],ensure_ascii=False).encode()).hexdigest()})
    assert not any(b.get('loc')==KEYS[-1][2] and b.get('type')=='field' for b in rare['100']['beats'])
    return report
