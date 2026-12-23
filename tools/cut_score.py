"""The red index. Linear, non-looping 24 bars at 72 BPM for the 80 second cut.
Reprises the game's five-note progression and missing-second motif.
Uses the same locally cached CC0 orchestral samples and analytic instruments.
"""
from music import Score,C,DB,space,filt,SR,signal,sf,np,osc,t,env,place,grain,rms,pan,math,json,hashlib,P,TAU,random
from portable import hashfile
def render(dest):
    for name in ['piano','grand','violin','cello','harp','pizz','clar','wood','bell']:assert DB[name],name
    score=Score('red_index',72,24,1.34,.24)
    rng=np.random.default_rng(22113)
    s=score
    harmony='fm es bm cs dm es fm c bm as ds cs fm es dm cs dm e as f9 bm cs fm fm'.split()
    drive=[.76,.9,.27,.17,.46,.61,.65,.76,.84,1.,1.,.18,.32,.62,.82,.71,.85,.97,1.,1.,.16,.12,.19,.0]
    actor=['harp','felt','clar','piano','piano','chime','felt','pizz','clar','violin','violin','felt','piano','clar','harp','cello','violin','violin','violin','grand','clar','piano','harp','bell']
    melody=[
     [(0,73,1.17),(1.5,76,.45),(2,80,1.15),(3.5,76,.42)],
     [(0,78,1.41),(2,76,.78),(3,71,.52)],
     [(.25,66,2.91)],[(1.5,68,.74)],
     [(0,73,1.6),(1.5,76,.51),(2,80,1.99)],
     [(.5,78,1.15),(2,76,1.22),(3.5,71,.46)],
     [(0,73,2.1),(3,69,.7)],[(0,68,.88),(1.5,68,.48),(2,64,.87),(3,56,.76)],
     [(.5,66,1.32),(2.,69,.89),(3.0,73,1.25)],
     [(.5,71,1.16),(1.7,69,.76),(2.5,68,1.25)],
     [(0,66,1.51),(2,64,.68),(3,62,.63)],
     [(0,61,2.66)],[(.5,61,1.51),(2.5,64,.45),(3,68,.81)],
     [(0,69,2.22),(2.6,71,1.31)],[(0,73,1.23),(1.5,76,.92),(3.,78,.83)],
     [(0,56,2.48),(2.75,53,.94)],
     [(0,69,1.32),(1.5,73,.48),(2,76,1.57),(3.5,73,.43)],
     [(0,71,1.24),(1.5,76,.48),(2,80,1.62),(3.5,83,.46)],
     [(0,81,1.32),(1.5,80,.63),(2.35,76,1.02),(3.5,73,.46)],
     [(0,68,1.72),(2,69,.83),(3,68,.85)],
     [(0,66,2.84)],[(1,64,1.),(2.5,61,.83)],
     [(0,61,1.83),(1.5,64,.64),(2,68,2.64)],[(0,73,2.52)]]
    x=s.x
    for j,k in enumerate(harmony):
        a=drive[j]
        c=C[k]
        voice=actor[j]
        s.melody(j,melody[j],voice,.115+a*.205)
        if j<23:
            s.air(j,c[1:4],.047+.086*a,beats=3.9 if j not in (1,10,19) else 2.85)
        if j not in [2,3,11,20,21,23]:
            s.note('cello',c[0]+12,j,0,2.31+.84*a,.135+.069*a)
            s.note('sub',c[0]-12 if c[0]>=42 else c[0],j,0,3.03,.19+a*.16,strict=True)
        if a>.4:
            for i,q in enumerate([0,2,1,3,4,1,2,3]):
                if (i in [3,7] and j in [1,4,5,7,10,13,15,19]) or (i%2 and a<.72):continue
                s.note('harp' if (i%2 or j<5) else 'pizz',c[q]+(12 if i in [1,2,4,5] else 0),j,i*.5,.83 if i%2 else .62,.078+.16*a*(1.21 if i in [0,3,6] else .73),side=-.27 if i%2 else .24)
            for beat in ([0,1.5,2.75] if a<.8 else [0,.75,1.5,2.5,3,3.5]):
                if beat>=3.5 and j in [1,10,19]:continue
                s.note('ticktock',83 if beat%1==0 else 78,j,beat,.21,.102*a,side=.22 if beat<2 else -.22,strict=True)
        if j in [9,10,16,17,18,19]:
            for beat in [0,1.5,2]:
                s.note('grand',c[0]+(12 if beat==1.5 else 0),j,beat,1.14,.21*a,strict=True)
            for m in [0,1.5,2.5,3.5]:
                if j==19 and m>=2.5:continue
                s.note('wood',c[2]+(12 if m>=2 else 0),j,m,.5,.14*a)
        if j in [0,4,8,16,18,22]:
            s.note('piano',c[4]+12,j,.01,3.1,.21,side=-.05)
            s.note('bell',c[4]+24,j,.038,3.3,.25,side=.26)
        if j in [20,22]:
            for i,v in enumerate(c):
                s.note('piano',v if i<3 else v+12,j,i*.063,3.9,.188 if i<3 else .132,side=.25-.1*i)
        if j in [0,4,6,8,9,10,13,14,16,17,18,19,22]:
            for beat in ([0,2.5] if j in [9,16,18,19] else [0]):
                tt=t(.84)
                tone=(.126+.042*a)*np.sin(TAU*(59*tt+2.42*(1-np.exp(-tt*25))))*np.exp(-tt*7.5)
                wet=filt(rng.normal(size=tt.shape),[400,3500],'bandpass')*np.exp(-tt*70)*.082
                place(x,(tone+wet)*env(.84,.002,.15),s.bar*j+s.beat*beat,.6+a*.35)
    for down,sec in [(4,1.54),(8,.8),(11,1),(16,1.71),(20,1.56),(22,.92)]:
        tt=t(sec)
        for ch in [0,1]:
            rush=filt(rng.normal(size=len(tt)),[530+ch*20,4300],'bandpass')
            x[int(SR*(down*s.bar))-len(tt):int(SR*(down*s.bar)),ch]+=rush*.049*env(sec,.14,.024)*(tt/sec)**3
    y=space(x,1.83,.257,False,32)
    y=filt(filt(y,15500,'lowpass',2),34,'highpass',2).astype('float32')
    y*=env(80,.007,1.81)[:,None]
    y=np.tanh(y*.095/rms(y)*1.42)*.70
    assert y.shape==(80*44100,2) and np.isfinite(y).all()
    sf.write(dest/'score.flac',y,44100,subtype='PCM_24')
    score_data=dict(cue='红菱 / Red Index',length=80,bpm=72,time_signature='4/4',events=score.notes,
       instruments=list(sorted(set(k[0] for k in score.notes))),
       sha256=hashfile(dest/'score.flac'),peak=float(np.max(np.abs(y))),rms=float(rms(y)))
    (dest/'score.json').write_text(json.dumps(score_data,ensure_ascii=False,indent=1),'utf8')
    print('CUE',len(score.notes),'notes',score_data['rms'],'rms',score_data['sha256'],flush=True)
if __name__=='__main__':
    import sys
    folder=P/'qa'/sys.argv[1]
    folder.mkdir(exist_ok=True)
    assert not (folder/'score.flac').exists()
    render(folder)
