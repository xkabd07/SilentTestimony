"""Location-specific atmospheres & physical listening tests. Original synthesis, no recorded dialogue."""
from mix import *
def hit(name,partials,material,tail=.72,style=0):
 d=tail; u=t(d); a=bus(d)
 for i,(hz,tau,level) in enumerate(partials):
  bend=0 if style==0 else 0.003*np.exp(-u*7)
  yy=level*np.sin(TAU*hz*u*(1.+bend))*env(d,.001,.10)*np.exp(-u/tau)
  place(a,yy,.0019*i,1,(i%2*2-1)*.18)
 p=grain(.20,*material,db=.38)*env(.20,.0008,.09)*np.exp(-t(.2)*66.)
 place(a,p,.001,1.1)
 if style==2:
  for n in range(1,7):place(a,p,n*.034,.44/n)
 export(name,space(a,.49,.139),False,.08,.57)
def atmosphere(name,d,base):
 a=bus(d); u=t(d)
 for ch in [0,1]:
  for low,high,lvl,depth,rate in base:
   mod=1.+depth*np.cos(rate*TAU*u/d+R.uniform(0,6.28))
   a[:,ch]+=grain(d,low,high,lvl)*mod
 return a
def leaves():
 d=30.
 a=atmosphere('park',d,[(48,243,.056,.25,2),(208,2940,.036,.41,5),(3810,8850,.007,.5,7)])
 for i in range(13):
  n=R.uniform(.41,2.03); u=t(n)
  leaf=grain(n,2443,6556,.061)*np.sin(np.pi*u/n)**1.3*(.66+.26*np.cos(46*u)+.1*np.sin(121*u))
  place(a,leaf,R.uniform(0,d),.5,R.uniform(-.92,.92),True)
 for time1,hz in [(3.12,1851.),(17.81,2469.),(27.1,1998.)]:
  p=R.uniform(-.77,.77)
  for k in range(2):
   u=t(.24)
   chirp=np.sin(TAU*(hz*u+(518.1-69*k)*u*u+8.*u*np.sin(49*u)))*np.sin(np.pi*u/.24)**2
   place(a,chirp,time1+.305*k,.013,p,True)
 export('leafwind',space(a,1.22,.09,True),True,.017,.21)
def docks():
 d=29.;u=t(d)
 a=atmosphere('docks',d,[(38,157,.094,.19,4),(219,629,.04,.28,6),(830,4240,.026,.20,5)])
 for i in range(11):
  z=R.uniform(1.3,2.88);q=t(z)
  lap=(.45*grain(z,210,870)+.25*grain(z,680,4862))*np.sin(np.pi*q/z)**1.8
  place(a,lap,i*2.64+.02,.39,.82*np.sin(i*2.3),True)
 x=t(3.84)
 signal1=sum(.6**i*osc((i+1)*124.,3.84) for i in range(5))*env(3.84,.73,1.3)
 place(a,signal1,6.9,.025,.62,True)
 export('quay',space(a,1.9,.15,True),True,.020,.24)
def town():
 d=26.
 a=atmosphere('metro',d,[(39,105,.102,.31,2),(174,804,.042,.17,5),(888,4290,.026,.20,5)])
 for time1 in [1,16,23.5]:
  x=t(5.1)
  transit=np.sin(TAU*(224*x-1.55*x*x))*.12+.35*grain(5.1,103,1720,.61)+grain(5.1,810,6020,.045)
  transit*=np.sin(np.pi*x/5.1)**1.3
  for c in [0,1]:
   a[(round(time1*SR)+np.arange(len(x)))%len(a),c]+=transit*.31*np.sqrt(.14+(.72*x/5.1 if c else .72*(1.-x/5.1)))
  for k in range(8):
   place(a,shot(88,.22,.005,.07)+shot(318,.20+.02,.004,.023),time1+1.88+k*.159,.022,.3-k*.05,True)
 export('citywind',space(a,1.25,.18,True),True,.018,.26)
if __name__=='__main__':
 hit('copper',[(761,.38,.83),(1051,.26,.58),(1592,.195,.49),(3388,.11,.28),(4058,.069,.16)],(2275,6900),1.48)
 hit('knock',[(157,.061,.64),(312,.052,.77),(818,.033,.47),(1392,.027,.21)],(182,2901),.33,1)
 hit('clack',[(367,.031,.77),(677,.052,1.),(1431,.014,.34),(2899,.013,.16)],(891,6108),.31,1)
 hit('latch',[(194,.27,.82),(423,.26,.94),(1033,.17,.59),(1852,.16,.26),(2757,.07,.17)],(565,4856),1.54,2)
 hit('traylid',[(278,.29,.82),(419,.25,.70),(682,.32,.61),(892,.16,.49),(2805,.074,.16)],(679,4611),1.32,1)
 hit('tile',[(191,.065,.74),(571,.044,.64),(922,.035,.42),(1741,.046,.34)],(411,2627),.345,1)
 leaves();docks();town()

