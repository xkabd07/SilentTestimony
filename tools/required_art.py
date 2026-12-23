"""Hard requirements for playfield art in both the source and staged chapter.
An incomplete region library must not silently switch to an earlier room.
"""
from pathlib import Path
import json,struct
def require(what,why):
    if not what:raise ValueError(why)

def need_regions(demo=False):
    regions={'echoitem'+str(n) for n in (1,2,3)}|{'echoextra'+str(n) for n in (1,2,3)}
    regions|={kind+str(i) for kind in ('folk','relic','closet') for i in range(1,2 if demo else 9)}
    regions|={'lunchcase','stitchproof','warptape'}
    if not demo:regions|={'stand'+str(i) for i in (1,2,3,4)}
    return regions

def prologue_textures(folder):
    import re
    script=(Path(folder)/'world'/'shifts.gd').read_text('utf-8-sig')
    code=script.split('func wake25(',1)[1].split('func home_sounds25(',1)[0]
    names=set(re.findall(r'(?:cut|photo|draw_tex)\(\s*"([a-z0-9_]+)"',code))
    expected={'sling23','dawn23','elbow25','temple24','standby25','floorlisten25','sleeveup25'}
    if not expected<=names:raise RuntimeError(('Wake shot list changed',sorted(expected-names)))
    return names

def require_regions(folder,demo=False,require_pivots=True):
    root=Path(folder)
    def read(name):return json.loads((root/'data'/(name+'.json')).read_text('utf-8-sig'))
    def dimensions(name):
        path=root/'art'/(name+'.png')
        with path.open('rb') as stream:
            header=stream.read(24)
            require(header[:8]==b'\x89PNG\r\n\x1a\n',path)
            return struct.unpack('>II',header[16:24])
    def within(spec,m,why):
        x,y,w,h=spec
        require(all(type(t)==int for t in spec) and min(x,y)>=0 and min(w,h)>=12 and x+w<=m[0] and y+h<=m[1],(why,m,spec))
    if 'func wake25(' in (root/'world/shifts.gd').read_text('utf-8-sig'):
        for sheet in sorted(prologue_textures(root)):
            wh=dimensions(sheet)
            if sheet.endswith('25'):require(wh==(1672,941),('Wake cel registration',sheet,wh))
    keys=need_regions(demo)
    for suffix in "abcde":
        require(dimensions("register25"+suffix)==(1536,1024),"Archive cells use a 512-pixel grid")
    atlas=read('stands')
    missing=sorted(keys-set(atlas))
    require(not missing,('Missing exploration, market or reconstruction sprite regions',missing))
    for name in keys:
        regions=atlas[name]
        require(len(regions)==3,name)
        m=dimensions(name)
        for r in regions:within(r,m,name)
    areas=read('interiors')
    require(set(areas)=={'1','2','3'},'three connected investigations')
    for k,v in areas.items():
        require(len(v['rooms'])==3 and 'secret' in v and len(v['links'])==3 and len(v['agents'])==2,k)
        for s in 'abcd':
            w,h=dimensions('annex'+k+s)
            require(w>h>399,(k,s,w,h))
    for name in ('leafwrite20','waterleaf20','lidleaf20','leafpush20','sleeprig','articulation','trig','jrig','homerig','pipecheek20','grating20','nest','shuttledetail','shuttleback','gauge','duo1','lunchmat','xuworkarm','doublefold'):
        dimensions(name)
    if (root/'world/pickups24.gd').exists():
        for key in ('witness23','quiet23','return24','temple24','apogee24','sidelight24')+(() if demo else ('supper24',)):
            require(dimensions(key)==(1672,941),('New camera register',key,dimensions(key)))
    if (root/'world/medical_seals.gd').exists():
        if (root/'world/enamel_trace.gd').exists():
            require(dimensions("seampick22")== (1839,855),"Finger contact registration")
            require(dimensions("clinicstock22")== (1609,977),"Two clinical folds, bottom-right ink and both guide rails")
            require(dimensions("clinicaltray22")== (1672,941),"Intact B-114 sleeve in the optical tray")
        if (root/'world/site_reading.gd').exists():
            require(dimensions("aperture22")== (1254,1254),"Polarizer registration")
            for key,expected in {"couriershoes22":(1254,1254),"soupfloat22":(1448,1086),"quiettable22":(1860,846),"lastwindow22":(1859,846),"morninghand22":(1448,1086),"sourceloom22":(1254,1254),"jisign22":(1931,814),"wakehand22":(941,1672),"wakepress22":(941,1672)}.items():
                require(dimensions(key)==expected,("Cel dimensions",key))
            for key in ("witness22","tidestep22","fingerprint22","cradle22","lightdock22","keel22","bodycg","crown","dovetail22","rainsound22","serving22","cuphold22","cufflight22","landing22","lastcall22","lastcall22speech","wetflight22","bootwell22","pulledcase22","bellplate22","readingbow22","opalfilm22","copyreeds22","leafcourt22","bracing22","doublet22","skyseat22","wakeclip22"):
                require(dimensions(key)==((1671 if key=="witness22" else 1672),941),('Plate registration',key))
            optics=read('optics')
            require(set(optics)=={'001.seal','001.boots','001.palm'},'Three site-specific plates')
            placed={e['id'] for b in read('book/001')['beats'] for e in b.get('spots',[]) if e.get('tool')=='optic'}
            require({'001.'+k for k in placed}==set(optics),'Evidence and scene registration differ')
            for key,meta in optics.items():
                require(len(meta['targets'])==2 and dimensions(meta['art'])[1]==941,('No actual plate',key))
                for x,y,w,h,*_ in meta['targets']:
                    require(w>0 and h>0 and w<x<1-w and h<y<1-h,(key,x,y,w,h))
            for rig in set(read('pivots'))|{e[0] for group in read('pivots').values() for e in group}:
                require('mipmaps/generate=true' in (root/'art'/(rig+'.png.import')).read_text(),('Unfiltered gait atlas',rig))
        checks={
            (1672,941):'belongings21 palmrest21 hushbench21 seamclosing21 seamclosing21speech',
            (1254,1254):'nibscan21 sampledial21',
            (2172,724):'fingerpath21 shuttledetail shuttleback',
            (1536,1024):'pocketlip21 shipfolio21',
            (941,1672):'holdj21',(1774,887):'drawloop21'}
        if not demo:
            checks[(1672,941)]+=' rightbrace21 rightbrace21speech'
            checks[(1536,1024)]+=' bowplates21'
            checks[(1859,846)]='tugstern'
        for d,names in checks.items():
            for name in names.split():require(dimensions(name)==d,('Wrong prop or hand registration',name,dimensions(name),d))
        require((root/'stream.gdextension').is_file(),'Missing MovieWriter descriptor')
        require((root/'TestimonyFilm.x86_64.dll').is_file(),'Missing local movie writer')
    if 'galleycell25' in (root/'world/return_net.gd').read_text('utf-8-sig'):
        require(dimensions('galleycell25')==(1859,846),'The reader, water outlet and drip tray must match the galley wall')
        require(dimensions('linenright25')==(1024,1536),'Front-right and back-right stationary cels')
    require(dimensions('throat20')==dimensions('pinchpair20')==(1254,1254),'Shoe atlas or bed changed')
    require(dimensions('sluicehand20')==(941,1672) and dimensions('gutter20')==(1672,941),'Check the red saddle and the lip above the tray')
    require(dimensions('seats20')==(2172,724) and dimensions('cradle20')==(1672,941),'The support and its seats must match')
    require(dimensions('grip20')==dimensions('pinch20')==(941,1672),'The two fingertips must meet the brass pins')
    for sheet in ('touchbase20','touchproof20','touchalley20'):
        require(dimensions(sheet)==(1254,1254),('Wrong scale for evidence detail',sheet))
    require(dimensions('bifolio20')==(1672,941),'The two-way file must include both clasps')
    for hand in ('jicanon20','baicanon20'):
        require(dimensions(hand)==(1254,1254),('Wrong nib location',hand))
    for cel in ('coauthor20','coquiet20','cospeak20','pagetouch20','quietfile20','courtcounter20'):
        require(dimensions(cel)==(1672,941),('Misregistered signing cel',cel))
    for cel in "housecall20 reread20 table23 treatyleaf20 subpoena20 bayform20 caller20 mapinlet20 recalllid20 dinnerlid20".split():
        require(dimensions(cel)==((1671 if cel=='bayform20' else 1672),941),('Unexpected choice cut registration',cel))
    if not demo:
        records=read('inspections')
        require(len(records)==166 and sum(len(v['anchors']) for v in records.values())==590,'source records missing')
        unique=set()
        for ref,row in records.items():
            sheet,spec,tip=row['model']
            within(spec,dimensions(sheet),ref)
            require(len(tip)>0,ref)
            unique.add(sheet)
        for key in ['wipetrace','threadtrace','twocolor','glovepair','cottonloop','stamploom','soundcomb']:
            require(dimensions(key)==(1586,992),('mismatched inspection frame',key))
        require(dimensions('slope')==(1859,846),'mismatched occlusion model')
        require(dimensions('lastshift25')==(1672,941),'Last shift shot registration')
        require(dimensions('recordslate25')==(1859,846),'Wrong archive tray')
        required_rooms={v for grp in read('districts').values() for v in grp.values()}
        for name in required_rooms:
            w,h=dimensions(name)
            require(w>=1280 and h>=600,('room',name,w,h))
        require(len(required_rooms)>=54,'districts incomplete')
        print('PHYSICAL EVIDENCE',len(records),'readings,',len(unique),'atlases,',len(required_rooms),'locations')
    pivot_count=0
    if require_pivots:
        pivots=read('pivots')
        for key in ('sleeprig','articulation','trig','jrig','homerig','xrig25'):
            require(key in pivots,key)
        for k,cels in pivots.items():
            require(len(cels)==10,k)
            for entry in cels:
                within(entry[1:5],dimensions(entry[0]),entry)
                pivot_count+=1
    print('REQUIRED ART',root.name,len(keys),'sprite groups, 12 backgrounds,',pivot_count,'turn cels',flush=True)
    return True

def check_visits(data,deep=''):
    entries=data.get('interiors',{})
    screens=[x['at'] for x in data['scenes']]
    for k in ('1','2','3'):
        require(any('_field_room'+k+'_' in name for name in screens),('no wide scene entered',k))
        if not deep:continue
        require(len(deep)==3 and k in entries,('missing route',k))
        e=entries[k]
        require(e.get('choice')==int(deep[int(k)-1]),('wrong keepsake',k,e))
        require(e.get('door') and e.get('egg') and e.get('replied') and len(set(e.get('seen',[])))==3 and e.get('pairs'),('missing investigation',k,e))
        require(any('_field_room'+k+'_3_' in name for name in screens),('secret room',k))
        require(any('_field_room'+k+'_'+str(r)+'_1_' in name for name in screens for r in range(3)),('second viewpoint absent',k))
    return True

if __name__=='__main__':require_regions(Path(__file__).resolve().parents[1]/'source')

