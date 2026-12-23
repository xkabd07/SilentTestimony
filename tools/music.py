"""Original chamber score for Wangjin. 4/4 at concert pitch, tempo maps and voicings internal.
Render at 44.1 kHz. MIDI-key references, no downloaded songs or loops."""
from mix import *
import re, random
from fractions import Fraction
from collections import defaultdict
DB=defaultdict(dict)
def midi(s,oct1):
 m=re.match('([A-G])(#?)([0-9])',s)
 return (int(m[3])+oct1)*12+'C D EF G A B'.index(m[1])+(m[2]=='#')
for p in sorted(LIB.rglob('*.wav')):
 s=p.stem.split('_')
 if s[0]=='Player':key='piano' if s[1]=='dyn1' else 'grand';pitch=21+2*int(s[-1])
 elif s[0]=='susvib':key='cello';pitch=midi(s[1],2)
 elif s[0]=='ViolaEns':key='pizz';pitch=midi(s[2],2)
 elif s[0]=='KSHarp':key='harp';pitch=midi(s[1],1)
 elif s[0]=='LLVln':key='violin';pitch=midi(s[2],1)
 elif s[0]=='DCClar':key='clar';pitch=midi(s[2],2)
 elif s[0]=='LDFlute':key='flute';pitch=midi(s[2],2)
 elif s[0]=='Marimba':key='wood';pitch=midi(s[3],2)
 elif s[0]=='glock':key='bell';pitch=midi(s[-1],2)
 else: continue
 DB[key][pitch]=p
def midi_hz(n):return 440.*2**((n-69)/12)
@lru_cache(64)
def raw(p):
 a,r=sf.read(p,dtype='float32',always_2d=True,frames=SR*9)
 assert r==SR
 if a.shape[1]==1:a=np.repeat(a,2,axis=1)
 peak=np.max(np.abs(a),axis=1)
 start=max(0,np.argmax(peak>peak.max()*.008)-425)
 a=a[start:]
 # Preserve full attacks with a shared loudness reference.
 lev=np.sqrt(np.mean(a[:int(SR*1.15)]**2))
 a*=.156/max(lev,.00051)
 return a
@lru_cache(100)
def pitched(key,n):
 if key in DB:
  near=min(DB[key],key=lambda k:abs(k-n))
  a=raw(DB[key][near])
  ratio=Fraction(2**((near-n)/12)).limit_denominator(82)
  if ratio.denominator!=ratio.numerator:
   a=signal.resample_poly(a,ratio.numerator,ratio.denominator,axis=0)
  if key=='piano':
   a=filt(a,4450,'lowpass',1).astype('float32')
  return a
 x=t(7.).astype('float32')
 f=midi_hz(n)
 a=[]
 for q in [-1,1]:
  z=TAU*f*x
  if key=='felt':
   wave=(np.sin(z+.017*q)+.23*np.sin(z*2.0008+.3)+.12*np.sin(z*3.0018))*np.exp(-x*1.21)
   wave+=np.sin(z*5.002+.12*q)*np.exp(-x*11)*.18
  elif key=='chime':
   wave=(np.sin(z+.006*q)+.32*np.sin(2.002*z+.05*q)*np.exp(-x*5)+.124*np.sin(3.141*z+.23*q)*np.exp(-x*6))*np.exp(-x*1.59)
  elif key=='sub':
   wave=np.sin(z)+.16*np.sin(z*2+.35)*np.exp(-x*3.)
   wave*=np.exp(-x*1.24)
  elif key=='ticktock':
   wave=np.sin(z+np.sin(z*2.003)*np.exp(-x*58.)*.88)*np.exp(-x*13)
  else:
   wave=.41*np.sin(z+.58*q*np.sin(TAU*x*.17))+.385*np.sin(z*(1+.00221*q))+.19*np.sin(z*2-.64*q)+.074*np.cos(z*3.*(1-.00162*q))
   wave*=(.63+.17*np.cos(TAU*x*.35+q*.61)+.09*np.cos(TAU*x*.52+.49+q*.67))
  a.append(wave*(.36 if key=='pad' else .25))
 return np.array(a,dtype='float32').T
PLACES={'piano':-.06,'grand':-.13,'cello':.17,'violin':-.3,'clar':.13,'flute':-.17,'harp':.34,'wood':-.26,'pizz':-.32,'bell':.25,'sub':0,'ticktock':.08}
GAINS={'violin':.78,'flute':.64,'clar':.84,'bell':.38,'cello':.90,'pizz':.61,'wood':.64,'harp':.77}
class Score:
 def __init__(self,id,bpm,bars,reverb=1.4,send=.27):
  self.id=id;self.bar=240./bpm;self.length=bars;self.beat=self.bar/4
  self.x=bus(self.bar*bars)
  self.notes=[]
  self.r=random.Random(id)
  self.reverb=reverb;self.send=send
 def note(self,voice,n,bar,beat=0,duration=1.,level=.4,side=None,strict=False):
  if not n:return
  pos=(bar*4+beat)*self.beat+(0 if strict else self.r.uniform(-.017,.017))
  vol=level*GAINS.get(voice,1.)*(1 if strict else self.r.uniform(.93,1.035))
  a=pitched(voice,int(n))
  sus=voice in ('cello','violin','flute','clar')
  attack=.26 if voice=='pad' else .079 if sus else .006 if voice in ('sub','felt','chime') else .001
  rel=.45 if voice=='pad' or sus else .3 if voice in ('piano','grand','harp','bell','felt','chime') else .07
  length=min(len(a),int((self.beat*duration+rel)*SR))
  astr=min(length//3,max(5,int(attack*SR)))
  rstr=min(length//2,int(rel*SR))
  wave=a[:length].copy()
  wave[:astr]*=(.5-.5*np.cos(np.linspace(0,math.pi,astr)))[:,None]
  wave[-rstr:]*=(.5+.5*np.cos(np.linspace(0,math.pi,rstr)))[:,None]
  if sus: wave*=np.linspace(.83,.99,length,dtype='float32')[:,None]
  if side==None: side=PLACES.get(voice,0)+self.r.uniform(-.055,.055)
  place(self.x,wave,pos,vol,side,True)
  self.notes.append((voice,n,bar,beat,duration,round(level,3)))
 def air(self,bar,chord,gain=.19,voice='pad',beats=4.02):
  for j,v in enumerate(chord): self.note(voice,v,bar,j*.019,beats,gain/(1+j*.17),(-.31,.41,-.16,.27,.18)[j%5])
 def melody(self,bar,notes,voice,level=.31):
  for a in notes: self.note(voice,a[1],bar,a[0],a[2],level*(a[3] if len(a)>3 else 1.))
 def finish(self,target=.114):
  y=self.x
  delay=self.beat*3/4
  for rep in (1,2):
   k=round(SR*delay*rep)
   y+=np.roll(y[:,::-1],k,axis=0)*(.085 if rep==1 else .039)
  y=space(y,self.reverb,self.send,True)
  y=filt(y,13200,'lowpass',2).astype('float32')
  export(self.id,y,True,target,.73,31)
  (P/'audio'/('score_'+self.id+'.json')).write_text(json.dumps({'beats_per_min':60/self.beat,'bars':self.length,'events':self.notes},separators=(',',':')),'utf-8')
# Open-string voicings and short asymmetric answers: a missing second is the recurrent motif.
C={
 'fm':[42,49,56,57,61], 'dm':[38,45,52,54,61], 'a':[33,45,52,59,61], 'e':[40,47,56,59,64],
 'bm':[35,42,50,54,61], 'ds':[38,45,49,54,59], 'c':[37,44,52,56,59], 'cs':[37,44,53,59,61],
 'gs':[44,47,52,56,59], 'es':[40,47,54,57,61], 'as':[37,45,52,57,59], 'df':[42,45,52,54,62],
 'da':[33,45,50,54,59], 'f9':[42,49,52,56,61], 'g':[43,47,50,54,59], 'bb':[34,41,50,53,57],
 'gm':[43,50,57,58,62],'f':[41,48,55,57,60], 'cm':[36,43,50,51,58], 'd7':[38,45,54,60,62],
 'eb':[39,46,53,55,62], 'am':[33,40,48,55,59], 'em':[40,47,55,59,62],'b7':[35,42,51,57,59],
 'do':[36,43,52,55,59], 'an':[33,40,52,55,62], 'dd':[38,45,53,57,60], 'sus':[40,47,53,57,60]
}
def chamber(id,bpm,prog,lead,solo,mode=0):
 track=Score(id,bpm,32,1.85 if mode!=1 else 1.2,.32 if mode!=1 else .22)
 for b in range(32):
  act=b//8;j=b%8;name=prog[(b if len(prog)==32 else j+8*int(act%2==1))%len(prog)]
  c=C[name]
  ch=[c[1]+12,c[2]+12,c[3]+12,c[4]+12]
  dynamic=(.74,.86,1.,.82)[act]*(.78 if j in [3,7] else 1.)
  if act in [1,2] or (b%4==0 and mode!=1):track.air(b,c[1:4],.16*dynamic)
  if j not in [3,7] or b==15:track.note('piano',c[0],b,0,3.6,.31*dynamic)
  if b%4!=3 or act!=0: track.note('piano',c[1],b,.059,2.3,.17*dynamic)
  if act in [1,2] or (act==3 and j<=5):
   track.note('cello',c[0]+(12 if c[0]<40 else 0),b,.05,3.75 if j not in (3,7) else 2.6,.17*dynamic)
  # The right-hand pattern changes at the return, leaving space for acoustics.
  pattern=[(.5,1),(.99,2),(1.67,3),(2.5,1),(3.5,0)]
  if mode==1: pattern=[(.85,2),(1.47,1),(2.96,2),(3.54,3)]
  if mode==2: pattern=[(.67,2),(1.32,1),(2.0,2),(2.67,3),(3.33,4)]
  if mode==3: pattern=[(.51,1),(1.02,3),(2.53,2)]
  if b%4==3:pattern=pattern[:2]
  if b%4==2:pattern=pattern[1:]
  if b==31:pattern=pattern[:1]
  for h,(step,n) in enumerate(pattern):
   voice='harp' if (act in [1,2] and (mode==2 or h%3==2)) else 'piano'
   track.note(voice,c[n],b,step,2.25,.19*dynamic*(1 if h%2==0 else .76))
  if act in [2,3] and j<6:
   track.note('piano',ch[2]-12,b,2.,1.8,.18)
   if j%2==1:track.note('piano',ch[0],b,2.09,1.55,.14)
  phrase=lead[j+(8 if act in [1,3] else 0)]
  lead_voice='piano' if act in [0,3] else solo[act-1]
  if j==7 and act==3 and mode in (0,3):phrase=phrase[:1]
  track.melody(b,phrase,lead_voice,.395*dynamic if lead_voice=='piano' else .249*dynamic)
  if act==2:
   for o,p,d,*v in phrase:
    if p<79:track.note('piano',p-12,b,o+.11,d*.88,.16*dynamic)
   track.note('harp',ch[j%4],b,3.5,3.,.145)
  if mode==1 and act!=0 and j!=7:
   track.note('pizz',c[2],b,1.,.43,.11)
   track.note('pizz',c[4],b,3.,.45,.12)
  if mode in (0,2) and j in [0,5] and b not in [0,29]: track.note('bell',ch[(2+j)%4]+12,b,1.98,2.25,.099)
  if mode==3 and j in [0,4]:track.note("chime",ch[1]+12,b,.5,3.,.11)
 track.finish(.108)

def themes():
 global TRACKS
 TRACKS={
 'theme':(72,'dm es fm c bm as ds cs dm e as f9 bm c ds es',[
 [(0,73,1.3), (1.5,76,.5,.75),(2,80,1.75)],[(.5,78,1.3),(2,76,1.),(3,71,.73)],
 [(0,73,2.5), (3,69,.86,.8)],[(0,68,2.5), (2.7,64,1.05,.68)],
 [(.5,66,1.34),(2.,69,.9),(3,73,1.25)],[(.5,71,1.1),(1.7,69,.69),(2.5,68,1.38)],
 [(0,66,1.8),(2,64,.82),(3,62,1.)],[(0,61,2.66)],
 [(0,69,1.3),(1.5,73,.5),(2,76,1.65)],[(0,71,1.27),(1.5,76,.4),(2,80,1.7)],
 [(0,81,1.3),(1.5,80,.49),(2,76,1.4),(3.5,73,.47)],[(0,68,2.18),(2.45,69,.82),(3.5,68,.5)],
 [(0,66,1.93),(2.,73,1.83)],[(.25,71,1.15),(1.5,69,.48),(2,68,1.76)],
 [(0,66,1.12),(1.5,69,.46),(2,76,1.86)],[(0,71,2.33),(3,68,.69)]],['clar','violin'],0),
 'home':(76,'a as dm es a as bm es dm as bm e fm c dm es',[
 [(.62,64,.65,.77),(1.5,69,1.13),(3,71,.64)],[(.0,73,2.1),(2.75,71,.73),(3.5,69,.47)],
 [(0,66,1.),(1.5,64,.48),(2,62,1.4)],[(.5,59,.7),(1.55,61,.42),(2.,64,1.64)],
 [(.5,61,.37),(1,64,.79),(2,69,1.08),(3.5,73,.4)],[(0,76,1.52),(2.,73,1.34)],
 [(0,71,.95),(1.04,69,.86),(2.,66,1.59)],[(0,64,1.75)],
 [(.0,69,1.3),(1.5,71,.38),(2.,73,1.6)],[(0,76,.81),(1.,73,.53),(1.7,71,1.),(3.,69,.6)],
 [(.18,66,1.3),(1.77,69,1.7)],[(0.,68,1.23),(1.5,66,.42),(2.0,64,1.64)],
 [(0,61,2.),(2.5,64,1.1)],[(0.,68,1.1),(1.4,71,.46),(2.,73,.5),(3.,76,.92)],
 [(0,78,1.24),(1.45,76,.38),(2.0,73,1.23),(3.39,71,.54)],[(0,69,2.26)]],['clar','piano'],1),
 'sea':(64,'bb f gm eb cm gm eb f gm f eb bb cm eb f d7',[
 [(0,65,1.65),(2,69,1.7)],[(.04,67,.86),(1,65,.56),(2,60,1.54)],
 [(.36,62,1.6),(2.66,65,.47),(3.33,67,.61)],[(.0,70,2.74)],
 [(0,72,1.4),(1.5,70,.39),(2.,67,1.75)],[(0.,65,1.81),(2.0,62,1.66)],
 [(0,63,.94),(1.2,65,.68),(2,67,1.48)],[(0,60,2.)],
 [(0,70,.98),(1,74,1.82),(3,77,.74)],[(0,79,1.56),(2.,77,1.4)],
 [(0,75,1.4),(1.8,74,.77),(3.,70,.77)],[(0,69,2.),(2.03,65,1.44)],
 [(0.,63,1.71),(2,67,.95),(3.,70,.78)],[(0.,74,1.5),(2,75,1.5)],
 [(0,72,1.07),(1.51,70,.46),(2.,69,1.64)],[(0.,66,1.67),(2,62,1.7)]],['flute','violin'],2),
 'after':(62,'do g am em f do dd g do em f an dd am f g',[
 [(0,76,2.06),(2.5,79,1.35)],[(0,74,1.25),(1.8,71,1.96)],[(0,72,3.6)],[(0.,67,2.)],
 [(1,69,1.35),(2.5,72,1.46)],[(0,76,1.37),(1.67,74,.68),(2.67,72,1.12)],
 [(0,69,1.76),(2,65,1.58)],[(0,67,2.62)],
 [(0,64,.88),(1,67,.8),(2,71,1.52)],[(0,74,1.54),(2,71,1.62)],
 [(.42,69,.43),(.99,72,.88),(2,76,1.68)],[(0.,74,1.35),(1.5,72,.3),(2,69,1.48)],
 [(.33,65,1.61),(2.48,72,1.23)],[(0,71,.98),(1.,69,1.06),(2.25,67,1.3)],
 [(0,65,.92),(1,64,.93),(2,60,1.38)],[(0,59,2.73)]],['violin','clar'],3)}
 for key,(bpm,h,mel,solo,kind) in TRACKS.items():
  if len(sys.argv)>1 and key not in sys.argv[1:]:continue
  chamber(key,bpm,h.split(),mel,solo,kind)
if __name__=='__main__':themes()

# Five evidence states and three late-game palettes: phase-locked procedural underscoring.
UNDERSCORE={
 'noir':(79,'fm c dm es bm as ds cs fm gs a e ds c bm cs','clar',[73,68,66,64,71,69,66,65,68,71,73,76,74,68,66,61],'.x..x..x',.89),
 'lab':(88,'am sus f em dd em f g do an dd em dd an f g','chime',[64,65,69,67,65,64,60,59,62,64,69,71,72,69,65,62],'x...x.x.',.47),
 'pulse':(111,'em g an b7 do am em b7 em dd do b7 am g fm b7','pizz',[64,67,69,63,64,60,59,63,67,65,64,63,69,71,69,71],'x.xx.x.x',1.),
 'trial':(96,'bm as dm cs fm e ds c bm ds f9 e as dm es cs','violin',[66,69,73,68,69,71,74,73,71,69,68,64,61,62,64,65],'x..x..x.',.84),
 'hush':(57,'dm as e fm bm df ds c dm fm bm c ds bm c cs','piano',[69,64,68,61,59,61,62,64,66,68,69,71,73,66,64,61],'........',.12),
 'abyss':(69,'gm eb bb d7 cm eb d7 gm cm bb f gm cm d7 gm d7','flute',[67,70,74,69,67,70,69,62,60,62,65,67,63,62,70,66],'x...x...',.55),
 'assembly':(90,'am em do g f do dd e am sus f do f g an e','clar',[69,71,72,74,69,67,65,68,69,76,77,72,69,74,76,71],'x..x..x.',.68),
 'signalnight':(82,'fm f9 c bm dm fm gs e fm c bm ds dm as e cs','violin',[73,76,71,66,69,68,64,71,73,71,69,66,62,64,59,61],'.x....x.',.71)}
def underscore(key,params):
 bpm,h,solo,notes,pattern,drive=params
 prog=h.split()
 track=Score(key,bpm,40,2.55 if key in ('abyss','hush') else 1.45,.2 if drive>.7 else .275)
 for bar in range(40):
  j=bar%8; part=bar//8; i=bar%16; c=C[prog[i]]; lead=notes[i]
  dyn=[.59,.83,.66,1.,.63][part]
  if bar%8==7:dyn*=.66
  track.air(bar,[c[0]+12,c[2],c[4]],.182*dyn)
  if (bar%4==0 or (part in (1,3) and j%2==0)) and key not in ('hush','lab'):
   track.note('cello',c[0]+12 if c[0]<39 else c[0],bar,0.,3.32,.135*dyn)
  if part!=4:
   track.note('sub',c[0]-12 if c[0]>38 else c[0],bar,.0,1.6,.35*drive*dyn,0,True)
  if j!=7 and key!='hush':
   for m,hit in enumerate(pattern):
    if hit=='.' or (part==0 and m%3==2) or (part==4 and m>=4):continue
    pitch=c[[1,3,4,2,3,1,4,2][m]]
    voice='pizz' if key in ('trial','assembly','noir') else 'ticktock'
    if key in ('lab','pulse'):voice='wood' if m%2==0 else 'felt'
    track.note(voice,pitch,bar,m/2.,.58,.194*dyn*drive,-.24+.06*m)
    if key in ('pulse','trial') and m%3==0:
     track.note('sub',pitch-12,bar,m/2.,.29,.152*dyn,0,True)
  if key=='lab' and j%2==1:
   track.note('ticktock',c[1]+24,bar,3.25,.5,.082,-.44)
   track.note('chime',c[2]+24,bar,3.625,1.2,.046,.48)
  if key in ['abyss','signalnight'] and j in (1,4):
   for step in (0.,.42,1.26):
    track.note('chime',lead+12,bar,step,1.66,.071*dyn,.5-step*.8)
  if key in ['trial','assembly','pulse'] and part in [1,3]:
   for m in (0,1,3,4,6):
    track.note('wood',c[m%4],bar,m*.5,.84,.135*dyn)
   if j%2==0:track.note('harp',c[3]+12,bar,3.125,2.,.142)
  if part==0:
   if j not in (2,3,7):
    track.note('piano' if key!='lab' else 'felt',lead,bar,.42,1.56,.185*dyn)
    if j%2==0:track.note('piano',c[3],bar,2.75,1.93,.166*dyn)
  elif part in (1,3):
   if j not in (3,7):
    track.note(solo,lead,bar,.03,2.76,.132*dyn if solo!='piano' else .25*dyn)
   if j in (1,2,5,6):track.note('piano',c[2]+12,bar,2.98,1.06,.147*dyn)
   if j in [2,6]:
    track.note('piano',c[1]+12,bar,3.68,1.29,.125*dyn)
  elif part==2:
   track.note('piano',c[0]+12,bar,.0,3.34,.194*dyn)
   if j not in (3,7):
    track.note('piano',lead,bar,1.47,1.82,.238*dyn)
    track.note('harp',c[3]+12,bar,2.92,2.12,.178*dyn)
  else:
   track.note('piano',c[1],bar,.09,3.66,.207*dyn)
   if j%2==0:
    track.note('piano',lead,bar,1.32,2.14,.186*dyn)
    track.note('chime',lead+12,bar,1.35,2.31,.062*dyn)
  if key=='hush':
   if j in (0,3,5):track.note('cello',c[1],bar,1.06,3.45,.132*dyn)
   if j in (1,5):track.note('piano',c[4]+12,bar,3.25,2.25,.118)
  if key in ('noir','abyss','lab') and j%2==1 and j!=7:
   track.note('harp',c[4],bar,1.5,2.24,.17*dyn)
   track.note('felt',c[2]+12,bar,2.25,1.14,.117*dyn)
 track.finish(.095 if key not in ('abyss','hush') else .082)
if __name__=='__main__':
 for name in UNDERSCORE:
  if len(sys.argv)>1 and name not in sys.argv[1:]:continue
  underscore(name,UNDERSCORE[name])



