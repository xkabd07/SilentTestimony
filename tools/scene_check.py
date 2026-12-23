"""Validate the distributed dialogue/camera index. Never inspects manuscript folders."""
from pathlib import Path
from collections import Counter
import hashlib, json, sys, re
P=Path(__file__).resolve().parents[1]
source=P/'source'
read=lambda p:json.loads(Path(p).read_text('utf-8-sig'))
variants={
'passageguard30':['doorway25','doorrest25'],
'lampside30':['shelter25','sheltercel25','polarward25'],
'messpair25':['messbreath25','offercel25'],
'triage25':['carelook25','ferrycrew25','sleepferry25'],
'librarypass25':['librarypass25speech','hollycourt25','eclipsegallery25','timewell25'],
'sockcorners':['travelkit25'],
'deskpair25':['deskread25','deskpair25speech','deskread25speech','registrar25','homeport'],
'courtesy25':['courtesy25speech'],
'cabinpair25':['cabinglance25','cabinpair25speech','westdock25'],
'liftlevel25':['liftpair25','liftlevel25speech'],
'bedtray25':['restbay25','bedpause25','bedside25'],
'bedgrip25':['bedgrip25speech'],
'thirdstep25':['thirdwrap25','thirdeyes25','thirdlanding25'],
'cg_blackharbor':['lastflood'],
'cg_lastmeal':['unpassed','spoonpivot'],
'cg_threshold':['leadingpalm','liftfingers','laystill'],
'cg_home':['holdthekey'],
'halflinen':['linenoffer','linenshare'],
'echocg1':['echocaught'],
'echocg3':['echogive','echogaze'],
'wakecg':['wakeclosed'],
'doorcg':['bellplate22','morninghand22'],
'papercg':['sourceloom22','copyreeds22'],
'transit':['skyseat22','wakeclip22','wakehand22','wakepress22'],
'coauthor20':['leafcourt22','jisign22','bracing22','doublet22'],
'soupcg':['quiettable22','bootwell22','pulledcase22','serving22','cuphold22','soupfloat22','cufflight22'],
'saltcg':['readingbow22','opalfilm22','lastwindow22','sip','landing22','lastcall22','lastcall22speech','couriershoes22','wetflight22']}
guards={'cabinpair25':'接驳舱','liftlevel25':'电梯','bedtray25':'向国洲','bedgrip25':'杯','thirdstep25':'第三级台阶','yellowline':'没碰那道黄线','cg_lastmeal':'萝卜汤','cg_blackharbor':'白灯','cg_firstrecord':'自行车','cg_threshold':'肩旁','cg_home':'钥匙','cg_ashes':'木纹','outerflap':'外兜','seamtogether':'护肩','frozenpocket':'外兜','cornerheavy':'透明档板','waxledge':'旧蜡','halfentry':'半个名字','sockcorners':'袜子'}
guards["deskpair25"]="意见稿"
variants['seamtogether']=['nightvote25','nightbooth25','huainight25','presswheel25','jammed25','nightticket25','nightroll25']
variants['seamtogether']+=['fleetdesk25','fleetout25','handover25']
variants['seamtogether']+=['quorumbay25','tideshelf25']
variants['seamtogether']+=['proxyvault25','rollporch25','northforum25','westrail25','procession25','stoneproof25']
guards["librarypass25"]="借书证"
def inspect(books,rare,strict=True):
    rows=[];fail=[];assets={};clocks=0
    def resource(key,category='art',where=''):
        if not key:return
        ext='png' if category=='art' else 'ogg'
        path=source/category/(key+'.'+ext)
        if key not in assets:
            if not path.is_file():fail.append(('missing',key,where))
            else: assets[key]=hashlib.sha256(path.read_bytes()).hexdigest()
    for alt,group in [(False,books),(True,rare)]:
        for ch,episode in group.items():
            for i,b in enumerate(episode.get("beats",[])):
                if b.get('type')!='talk':continue
                place=('r' if alt else '')+ch+'@'+str(i)
                lines=b.get('lines',[])
                for field in ('unpair','cuts','sound_on','dates','places','switches','remote'):
                    for k in b.get(field,{}):
                        if int(k) not in range(len(lines)):fail.append(('index',place,field,k))
                if not (b.get('cg') or b.get('cuts') or b.get('sound_on')):continue
                if not lines:fail.append(('empty',place))
                if 'until' in b and b['until'] not in range(1,len(lines)+1):fail.append(('until',place,b['until'],len(lines)))
                key=b.get('cg','')
                for n,line in enumerate(lines):
                    key=b.get('cuts',{}).get(str(n),key)
                    if n==b.get('until',-1):key=''
                    sound=b.get('sound_on',{}).get(str(n),'')
                    if sound:resource(sound,'audio',place)
                    if not key:continue
                    if alt and key in ['cg_threshold','cg_ashes','leadingpalm','liftfingers','laystill']:fail.append(('rare',place,key))
                    resource(key,'art',place)
                    for cel in variants.get(key,[]):resource(cel,'art',place)
                    if key in guards and (n==0 or str(n) in b.get('cuts',{})):
                        clue='勺' if key=='cg_lastmeal' and n==8 else guards[key]
                        if clue not in line:fail.append(('wrong dialogue',place,key,n,clue,line[:35]))
                        else:clocks+=1
                    rows.append(dict(at=place,line=n,picture=key,actor=line.split('|')[0],sound=sound))
    for f in ('drymates','dockpackets','brinebag','claimport','tugstern','ironeye','dockspec','tidalgrip','ballastfoot','velvetslots','mandateroom','charterdesk','votiveledger','mintdeck','teachtop','calmkit','gaugearc','bowstand','yellowlinespeech','assayhall','assaytable','assaykit','assaylens','seaframe','niboffer','nibkit','signingrail','proofcgspeech','reedeyes','leafclamp','indexshards'):resource(f)
    for f in ('mirrorcase','mirrorwings','parallaxrack','dualspool','paperboat','shipfolio','skyfolio','violetwax','civicset','stationkit','seattrace','windmark','stationpass','housekit','civicring','silkbed','restlens','shuttleback','shuttledetail','ledgerpad','scopeplate','tapepage','exhibits1','exhibits2','exhibits3','exhibits4'):resource(f)
    for f in ['gingkohall','signalspine','smallcase','seating','pearls','hookpart','hookfield','caseheart','caseheartspeech','hookcouple','hookcouplespeech']:resource(f)
    for data,ch,clue,spot,cut in [(books,'039','旧漆','plate',''),(books,'097','木楔','hand','caseheart'),(rare,'097','木楔','hand','caseheart'),(books,'100','钥匙钩平了没有','shared','hookcouple')]:
        slots=[i for i,b in enumerate(data[ch]['beats']) for o in b.get("spots",[]) if o.get('id')==spot and o.get('tool')=='kept' and clue in o['lines'][0]]
        if len(slots)!=1:fail.append(('kept',ch,clue))
        else:
            clocks+=1
            if cut:rows.append(dict(at=('r' if data is rare else '')+ch+'@'+str(slots[0])+':'+spot,line=0,picture=cut,actor='n' if ch=='097' else 'j',sound='pocketseam' if ch=='097' else 'joinhands'))
    for name in ('homepass25','homepass25speech','nightseal25','jiangward25','jiangward25speech','wutong25','eastgate25','searail25','skyseat22'):
        resource(name)
    for name in ('palminn25','stillexit25','stilllab25','stilldesk25','hengroom25','warmalley25'):
        resource(name)
    resource('draftiron')
    resource('beforebend25')
    resource('stepdown25')
    resource('foursleeves25')
    for key in ['quaykey25','brushreturn25','canalfoot25','canaltest25','quayshuttle25']:resource(key)
    resource('scalefile25')
    for key in ['passage25','stretcher25','riverstove25','nearread25','riverwatch25','riverservice25','riverwatch25speech','riverservice25speech']:resource(key)
    for key in ['routelab25','rainrail25','routevault25','returnsign25','movefile25','firstslip25','firstslip25speech']:resource(key)
    for key in ['ownword25','visitorpane25','visitorpane25speech','tomorrow25','tomorrow25speech']:
        resource(key)
    for key in ['frostlane25','frostdock25','frostbench25','delivered25','twobowls25','twobowls25speech']:
        resource(key)
    for key in ['spares25','riverfish25','checkin25','staystep25','staystep25speech','roomservice25','red23speech']:
        resource(key)
    for key in ['coachcall25','coachcall25speech','loadbank25','supperfold25','supperfold25speech','northcoach25','keeper25','keeper25speech']:
        resource(key)
    locs=[(i,o) for i,b in enumerate(books['075']['beats']) for o in b.get("spots",[]) if o.get('id')=='base' and '四张测量纸条依照船头方向' in o['lines'][0]]
    if len(locs)!=1:fail.append(('dialogue','075','draftiron'))
    else:
        clocks+=1
        rows.append(dict(at='075@'+str(locs[0][0])+':base',line=0,picture='draftiron',actor='n',sound='pocketseam'))
    clue='两人的纸在桌上搭了一指宽。白序先把纪行舟的笔递给了他。'
    cuts=[(i,b) for i,b in enumerate(books['008']['beats']) if b.get('type')=='sort' and len(b.get('done',[]))>2 and b['done'][2].endswith(clue)]
    if len(cuts)!=1:fail.append(('dialogue','008','niboffer',clue))
    else:
        clocks+=1
        rows.append(dict(at='008@'+str(cuts[0][0]),line=2,picture='niboffer',actor='n',sound='pencil'))
    for f in ('gauge','transmission','datumcg','nest','metrology','earlyvisitor','apronporch','aprondetail','staffcounter','mealcounter','waitingpair','heshiftspeech','spareseat','freenote','mealhold','mealwalk','heshift','feeslot','ticketbag','mealtray','swallows','stair27','mealport','feeport','twinprint','loaderbefore','loaderhand','cargo','cargoscene','railbed','transferkit','chassisdown','magbed','dockstylus','carbonport','sealfiber','homeport','threebowls','lowcell','skyseat22','wakeclip22','wakehand22','wakepress22'):resource(f)
    for f in ("sightplate","dockreturn","crimp","rackfit","railfull","railfree","wheelhome"):resource(f,"audio","cargo")
    for f in ("feestring","feeclip","feeprint","leafup","rainwipe","mealclick","mealrise","placard"):resource(f,"audio","neighbors")
    result=dict(ok=not fail,errors=fail,channels=len(books)+len(rare),checked=len(rows),cues=clocks,assets=len(assets),by_scene=dict(Counter(r['picture'] for r in rows)),manifest=assets,entries=rows)
    (P/'qa/camera-audit.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print("Direction audit:",len(rows),"presentations,",clocks,"continuity checks,",len(assets),"media,",len(fail),"issues")
    if strict and fail:raise ValueError(fail[:8])
    return result
if __name__=='__main__':
    directory=source/'data'
    inspect({p.stem:read(p) for p in (directory/'book').glob('*.json')},read(directory/'rare.json'))

