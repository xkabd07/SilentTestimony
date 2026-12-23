"""Small CPU classifier for a narrative planner. No player logs, services, or proprietary weights.
Distil a synthetic author policy including interaction effects. Independent RNGs for train, calibration,
and validation. The runtime never uses the teacher or writes dialogue. Re-run on any Python + NumPy.
"""
import os
for k in ('OMP_NUM_THREADS','MKL_NUM_THREADS','OPENBLAS_NUM_THREADS'): os.environ[k]='1'
from pathlib import Path
import numpy as np, json, hashlib
P=Path(__file__).resolve().parents[1]
SEED=118421006
TAGS=['public','partner','local','quiet']
FEATS=['document','cooperate','community','protect','press','explore','restraint','trust','voluntary','uncertainty','last_public','last_partner','last_local','last_quiet']
def players(n,seed):
 r=np.random.default_rng(seed)
 # Vary narratively coherent personas, including ambivalent and counter-stereotypical players.
 kind=r.integers(4,size=n)
 latent=r.logistic(0,1,(n,4))*.67+np.eye(4)[kind]*r.uniform(.1,1.8,(n,1))
 x=r.beta(1.45,1.45,(n,len(FEATS)))
 x[:,:4]=1/(1+np.exp(-latent))
 x[:,7]=(.53*x[:,7]+.47*x[:,1]).clip(0,1)
 x[:,10:14]=.65*x[:,10:14]+.35*x[:,:4]
 # A small fraction of players have no previous route history
 x[r.random(n)<.12,10:14]=.25
 return x

def utility(x):
 d,c,l,p,f,e,a,t,v,u,pd,pc,pl,pp=x.T
 y=np.array([
  2.28*d + .58*f + .43*a + 1.3*pd + .52*d*f - .72*p + .27*u + .3,
  2.38*c + .75*t + .4*a + 1.28*pc + .36*c*t + .44*u - .25*l,
  2.28*l + .63*e + .52*v + 1.3*pl + .44*l*e - .24*f + .29*p,
  2.39*p + .51*(1-v) + .46*a + 1.42*pp + .3*p*a - .35*d + .22*(1-u)
 ]).T
 return y
def softmax(x):
 x=x-x.max(1,keepdims=True)
 y=np.exp(x)
 return y/y.sum(1,keepdims=True)
def train():
 rng=np.random.default_rng(SEED+1)
 train=players(24576,SEED)
 val=players(6000,SEED+2)
 # logits rather than forced hard labels allow close preferences to stay close.
 targets=softmax(utility(train)*2.15)
 sizes=[len(FEATS),20,12,4]
 z=[]
 for a,b in zip(sizes,sizes[1:]):z+=[rng.normal(size=(a,b))*np.sqrt(2/(a+b)),np.zeros(b)]
 def forward(x):
  A=np.tanh(x@z[0]+z[1])
  B=np.tanh(A@z[2]+z[3])
  return A,B,softmax(B@z[4]+z[5])
 first=[np.zeros_like(w) for w in z]
 second=[w.copy() for w in first]
 it=0
 stat=[]
 for epoch in range(42):
  for rows in np.array_split(rng.permutation(len(train)),96):
   x=train[rows]
   A,B,pred=forward(x)
   dc=(pred-targets[rows])/len(x)
   db=dc@z[4].T*(1-B*B)
   da=db@z[2].T*(1-A*A)
   it+=1
   lr=.006 if epoch<20 else .002 if epoch<35 else .0005
   for i,grad in enumerate([x.T@da,da.sum(0),A.T@db,db.sum(0),B.T@dc,dc.sum(0)]):
    first[i]=.9*first[i]+.1*grad
    second[i]=.999*second[i]+.001*grad**2
    z[i]-=lr*(first[i]/(1-.9**it))/(np.sqrt(second[i]/(1-.999**it))+1e-8)
  if epoch in (0,9,19,34,41):
   ref=utility(val)
   guess=forward(val)[2]
   stat.append(dict(epoch=epoch+1,top1=float((ref.argmax(1)==guess.argmax(1)).mean()),top1_route=float((ref[:,:3].argmax(1)==guess[:,:3].argmax(1)).mean()),average_abs_error=float(np.abs(softmax(ref*2.15)-guess).mean())))
 weights=[w.round(7).tolist() for w in z]
 model=dict(version='1.0',feature_order=FEATS,targets=TAGS,layers=weights,activation='tanh',size=sizes)
 data=json.dumps(model,ensure_ascii=False,separators=(',',':'))
 (P/'source/data/policy.json').write_text(data,'utf-8')
 (P/'qa').mkdir(exist_ok=True)
 stats=dict(seed=SEED,source='synthetic authored preference utility; no human data',parameters=sum(w.size for w in z),training=len(train),validation=len(val),teacher_class_counts=np.bincount(ref.argmax(1)).tolist(),predicted_class_counts=np.bincount(guess.argmax(1)).tolist(),epochs=stat,sha256=hashlib.sha256(data.encode()).hexdigest(),bytes=len(data.encode()))
 (P/'qa/route_training.json').write_text(json.dumps(stats,indent=2),'utf-8')
 print(json.dumps(stats))
 z=[np.asarray(w) for w in weights]
 (P/'qa/route_reference.json').write_text(json.dumps([{'x':list(x),'p':list(forward(x[None])[2][0])} for x in val[:128]]),'utf-8')
if __name__=='__main__': train()

