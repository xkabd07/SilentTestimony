"""Silent Testimony: acoustic sampling, synthetic Foley and a two-channel offline room.
No MIR, style transfer or generated audio service. Sample source VSCO 2 Community Edition CC0.
Run mix.py for Foley and ambience, music.py for the score."""
import os
for k in ('OMP_NUM_THREADS','MKL_NUM_THREADS','OPENBLAS_NUM_THREADS'): os.environ[k]='1'
import numpy as np, soundfile as sf, json, hashlib, sys, math
from scipy import signal
from pathlib import Path
from functools import lru_cache
P=Path(__file__).resolve().parents[1]; LIB=P/'audio/samples'; OUT=P/'source/audio';OUT.mkdir(exist_ok=True,parents=True)
SR=44100;TAU=math.tau
R=np.random.default_rng(1140706)
def t(duration):return np.arange(round(duration*SR))/SR
def env(d,a=.003,rel=.05):
 x=t(d)
 return np.minimum(1,x/max(.0001,a))*np.minimum(1,(d-x)/max(rel,.0001))
def osc(hz,d,level=1,detune=0,phase=0):return level*np.sin(TAU*t(d)*(hz+detune)+phase)
def filt(x,edge,mode='lowpass',order=2):
 return signal.sosfilt(signal.butter(order,edge,btype=mode,fs=SR,output='sos'),x,axis=0)
def rms(x):return np.sqrt(np.mean(x*x)+1e-14)
def norm(x,g=.15):
 return x*(g/(rms(x)+1e-7))
def grain(d,lo=100,hi=2100,db=.25):
 a=filt(R.standard_normal(len(t(d))),[lo,hi],'bandpass')
 return norm(a,db)
def pan(x,pos):
 if x.ndim==1:x=np.repeat(x[:,None],2,axis=1)
 return x*np.sqrt([1-pos,1+pos])
def shot(f,d,attack=.002,tau=.085):
 return osc(f,d)*env(d,attack,min(.02,d/3))*np.exp(-t(d)/tau)
def place(bus,x,point,scale=1.,side=0.,wrap=False):
 a=round(SR*point)
 x=pan(x,side)*scale
 if wrap:
  a%=len(bus)
  while len(x):
   k=min(len(x),len(bus)-a)
   bus[a:a+k]+=x[:k]
   a=0;x=x[k:]
 else:
  if a<0: x=x[-a:];a=0
  k=min(len(x),len(bus)-a)
  if k>0:bus[a:a+k]+=x[:k]
def space(x,decay=.78,amount=.17,circular=False,seed=317):
 n=round(SR*decay)
 rng=np.random.default_rng(seed)
 y=x.copy()
 for c in range(2):
  a=rng.normal(size=n)*np.exp(-np.arange(n)/SR/decay*6.)
  a[:int((.019+.004*c)*SR)]=0
  a=filt(a,[225,6250],'bandpass',1)
  a/=np.linalg.norm(a)
  for m,r in enumerate([.031,.054,.078,.118]):
   if int(SR*r)<len(a):a[round(SR*r)+c*76]+=.48/(1+.25*m)
  wet=signal.oaconvolve(x[:,c]*.79+x[:,1-c]*.21,a)
  y[:,c]+=amount*wet[:len(y)]
  if circular:y[:len(wet)-len(y),c]+=amount*wet[len(y):]
 return y
def bus(d):return np.zeros((round(SR*d),2),dtype=np.float32)
def export(name,x,loop=False,target=.09,peak=.81,cutoff=40):
 # Offset compensation, soft peak guard, DC protection and deterministic loop length.
 x=filt(x,cutoff,'highpass',2) if cutoff else x
 if loop:
  half=min(round(.02*SR),len(x)//20)
  start=x[:half].copy()
  end=x[-half:].copy()
  # Do not drop frames in the loop. Blend a quiet bridge at the boundary.
  blend=(np.sin(np.linspace(-np.pi/2,np.pi/2,half))*.5+.5)[:,None]
  diff=(x[0]-x[-1])*.5
  x[:half]-=diff*(1-blend)
  x[-half:]+=diff*blend
 else:
  n=min(800,len(x)//5)
  x[-n:]*=np.linspace(1,0,n)[:,None]
 x*=min(target/rms(x),peak*1.39/(np.max(np.abs(x))+1e-9))
 x=peak*np.tanh(x/peak)
 with sf.SoundFile(OUT/(name+'.ogg'),mode='w',samplerate=SR,channels=2,format='OGG',subtype='VORBIS',compression_level=.24) as handle:
  for a in range(0,len(x),8192):handle.write(x[a:a+8192])
 print(name,f'{len(x)/SR:.2f}s','rms',round(20*np.log10(rms(x)),2),'peak',round(np.abs(x).max(),3),flush=True)
def transient(kind):
 a=bus(1.)
 if kind=='water':
  a=bus(1.02)
  x=t(.66)
  drop=np.sin(TAU*(621*x+2088*x*x))*np.exp(-x*38)+.17*np.sin(TAU*(1750*x+842*x*x))*np.exp(-x*12)
  place(a,drop*env(.66,.0007,.12),.016,.45,.01)
  for f,k in [(768,.13),(1151,.048),(2133,.04),(3255,.035)]:
   place(a,shot(f,.91,.001,.135),.022,k)
  place(a,grain(.18,460,4100,.21)*env(.18,.002,.138)*np.exp(-t(.18)*29),.11,.31)
 if kind=='bell':
  a=bus(4.56)
  for base in [0.,2.49]:
   for i in range(4):
    d=.186 if i<3 else .57
    x=(osc(589,d)+osc(882,d,.29)+osc(1176,d,.135))*env(d,.004,.086 if i<3 else .135)
    place(a,x,base+.204*i,.235,0)
    place(a,shot(197,.5,.002,.06),base+.206*i,.2,-.11)
    place(a,grain(.064,1510,6500,.23)*env(.064,.002,.05),base+.204*i,.47,.15)
 if kind in ['paper','pencil','return','ink']:
  d={'paper':.64,'pencil':.39,'ink':.24,'return':.38}[kind]
  a=bus(d+.14)
  for j in range(16 if kind=='paper' else 6):
   width=R.uniform(.015,.27)*d
   stamp=R.uniform(.04,.78)*d
   fr=R.uniform(1200,3800)
   skin=grain(width,fr-1100,fr+1400,.23)*env(width,width*.15,width*.73)
   place(a,skin,stamp,R.uniform(.04,.38),-.43+.83*stamp/d)
  x=t(d)
  place(a,grain(d,240,1270,.105)*env(d,d*.22,d*.63)*(.75+.26*np.cos(TAU*x*5.)),.012,.91 if kind=='paper' else .49)
  if kind=='ink': place(a,shot(631,d,.003,.026),.018,.14)
 if kind in ['stamp','step','heat','wheel','break']:
  a=bus(.95 if kind!='break' else 1.69)
  repeats={'step':[.0,.083],'stamp':[.005,.033,.158],'heat':[.04,.12,.17,.39],'wheel':[.01,.06],'break':[.0,.055,.063,.16,.31,.471,.53]}[kind]
  for k,b in enumerate(repeats):
   lo=440 if kind in ['heat','wheel'] else 67 if kind in ['step','stamp'] else 285
   duration=.33 if kind in ['step','stamp'] else .17
   x=t(duration)
   body=grain(duration,lo,lo*2+435,.37)+.49*grain(duration,1300,5456,.27)+.29*osc(lo+45,duration)
   place(a,body*env(duration,.0007,.11)*np.exp(-x*(39 if kind=='stamp' else 24)),b,1./(1+.65*k),R.uniform(-.13,.13))
   if kind in ['heat','wheel','break']:place(a,shot([1199,913,1402,2021][k%4],.24,.001,.065),b,.19)
  if kind=='step':place(a,grain(.29,170,1533,.116)*env(.29,.035,.20),.058,.41,-.14)
 if kind in ['bowl','tick']:
  a=bus(.33 if kind=='tick' else 1.3)
  for j,(f,v) in enumerate([(792,.35),(1342,.3),(2921,.28),(3542,.06),(5814,.18)]):
   place(a,shot(f,.24 if kind=='tick' else 1.1,.001,.014 if kind=='tick' else .145/(j+1)**.36),.01,v)
  if kind=='bowl': place(a,shot(509,.3,.001,.02),.15,.25)
 if kind in ['wind','train','shift']:
  dur={'wind':3.66,'train':4.6,'shift':1.25}[kind]
  a=bus(dur)
  for c in [-.71,.71]:
   x=t(dur)
   z=grain(dur,120,1900,.17)+grain(dur,44,141,.2)
   if kind=='train':
    z+=.12*signal.chirp(x,279,dur,162)+.13*signal.chirp(x,835,dur,493)
    for m in range(5):
     place(a,shot(127,.6,.002,.107),.8+.366*m,.21)
   if kind=='shift': z+=signal.chirp(x,654,dur,87)*.09
   place(a,z*env(dur,dur*.47,dur*.48),0.,.7,c)
 if kind=='heart':
  a=bus(1.76)
  for i in [0,.27,.82,1.11]:
   place(a,shot(65,.41,.02,.076)+grain(.41,37,147,.34)*np.exp(-t(.41)*16),i,.47)
 return a
def foley():
 for name in ['water','bell','stamp','step','heat','wheel','break','bowl','heart','paper','pencil','return','ink','wind','train','shift','tick']:
  x=transient(name)
  export(name,space(x,.46,.14),False,{'step':.043,'tick':.026,'bell':.092,'paper':.047,'water':.039}.get(name,.068),.60)
 for i,(name,notes) in enumerate(dict(tap=[81,88],type=[82],link=[74,81,85],focus=[66,71],scan=[67,74,78,79],confirm=[74,81,88,90],clue=[62,74,78,83],fault=[51,52],achieve=[62,69,78,81,88],prompt=[64,73],signal=[86,79,86],move=[72]).items()):
  d=.08 if name in ['move','type'] else .18 if name=='tap' else .92
  buf=bus(d)
  for j,n in enumerate(notes):
   hz=440*2**((n-69)/12)
   k=.012 if d<=.18 else .092
   e=.036 if d<=.18 else .13
   if name=='type':e=.009
   x=shot(hz,d,.002,e)+.21*shot(hz*2.002,d,.003,e*.72)
   place(buf,x,k*j,.19/(1+.33*j),-.25+.12*j)
  place(buf,grain(.05,920,4360)*env(.05,.001,.044),0,.23)
  export(name,space(buf,.39,.13),False,.024 if name in ['tap','move','type'] else .056,.45)
 for k,name in enumerate(['inside','machine','rain']):
  d=36
  a=bus(d)
  for m in [-.76,.76]:
   x=t(d)
   unit=grain(d,44,206,.24)+grain(d,200,880,.07)
   if k==1: unit+=osc(69,d,.23)+osc(139,d,.10)+osc(278,d,.046)+grain(d,980,1600,.035)
   if k==2: unit+=grain(d,509,4700,.22)+grain(d,3300,7911,.078)
   place(a,unit*(.74+.2*np.cos(TAU*x/d*4+m)+.052*np.sin(TAU*x/d*17.+m*2)),0,.6,m)
  for j in range(640 if k==2 else 14):
   l=R.uniform(.027,.09)
   ring=R.uniform(1300,4660) if k==2 else R.uniform(120,560)
   sig=(grain(l,700,5991)+.54*shot(ring,l,.001,.008))*np.exp(-t(l)*81.)*env(l,.001,.01)
   place(a,sig,R.uniform(0,d),R.uniform(.06,.8) if k==2 else .15,R.uniform(-.9,.9),True)
  export(name,a,True,[.028,.031,.032][k],.55)
if __name__=='__main__': foley()

