"""Estimate parameters for optional street invitations. No player or conversation data.
The neural director gives an informative starting point. The online residuals are a
discounted Gaussian approximation to a Bradley-Terry preference model. One update
per actual voluntary decision, with a single unit of weight split over alternatives.
"""
from pathlib import Path
import json, os, itertools, math
for k in ('OMP_NUM_THREADS','MKL_NUM_THREADS','OPENBLAS_NUM_THREADS'):os.environ[k]='1'
import numpy as np
P=Path(__file__).resolve().parents[1]
SEED=118421013
S=4
def softmax(z):
    a=np.exp(z-z.max(axis=-1,keepdims=True))
    return a/a.sum(axis=-1,keepdims=True)
def neural(x):
    model=json.loads((P/'source/data/policy.json').read_text(encoding='utf8'))
    for i in range(0,len(model['layers']),2):
        x=x@np.asarray(model['layers'][i])+np.asarray(model['layers'][i+1])
        if i<4:x=np.tanh(x)
    return softmax(x)
def generate(n,s,count=16,case='normal'):
    # Four changing tastes, observed indirectly via the frozen director. A set of
    # independent hidden preferences can drift in the middle of the journey.
    r=np.random.default_rng(s)
    base=r.normal(0,.83,(n,S))
    pref=r.normal(0,1.13,(n,S))
    if case=='flat': pref*=0.
    if case=='reverse': pref*=1.8
    stop=r.integers(count//3,count*2//3,size=(n,1))
    change=r.random((n,1))<.32
    history=np.full((n,4),.25)
    out=[]
    for j in range(count):
        if case=='reverse':pref=np.where(stop==j,-pref,pref)
        elif case!='flat':pref=np.where(change&(stop==j),r.normal(0,1.1,(n,4)),pref)
        features=r.beta(2.2,2.2,(n,14))
        features[:,:4]=np.minimum(1.,2.*softmax(base+.27*r.normal(size=(n,4))))
        features[:,10:14]=history
        scores=neural(features)
        context=np.log(np.maximum(.00001,scores))
        order=np.argsort(r.random((n,4)),axis=1)[:,:3]
        prior=np.take_along_axis(context,order,axis=1)
        goal=np.take_along_axis(.62*base+pref+.27*context,order,axis=1)
        prob=softmax(goal)
        action=(r.random((n,1))>prob.cumsum(axis=1)).sum(axis=1)
        history=.67*history+.33*np.eye(S)[order[np.arange(n),action]]
        out.append((order,prior,prob,action,scores))
    return out

def assess(batch,coef,refs=0,base_only=False,gate=None):
    gain,rho,var=coef
    n=batch[0][0].shape[0]
    idx=np.arange(n)
    template=np.eye(4)*var
    cov=np.repeat(template[None,:,:],n,axis=0)
    mean=np.zeros((n,4))
    counts=np.zeros((n,4))
    values=[]
    samples=[]
    odds_sum=np.zeros(n)
    for no,(order,prior,prob,pick,pp) in enumerate(batch):
        raw=mean[idx[:,None],order]+gain*prior
        adapted=softmax(raw)
        old=softmax(gain*prior)
        p=adapted
        if gate:
            weight=1/(1+np.exp(-np.clip(gate[0]+gate[1]*odds_sum,-20.,20.)))
            p=old+(adapted-old)*weight[:,None]
        sel=p.argmax(axis=-1)
        loss=-np.log(np.maximum(1e-15,p[idx,pick]))
        risk=np.sum((p-np.eye(3)[pick])**2,axis=1)
        best=prob.max(axis=1)
        values.append(np.stack((loss,risk,(sel==pick)*1.0,best-prob[idx,sel],(sel==prob.argmax(1))*1.),axis=1))
        if refs and len(samples)<refs:
            rows=range(0,min(n,3))
            for k in rows:samples.append(dict(ep=k,t=no,policies=order[k].tolist(),mass=pp[k].tolist(),mean=mean[k].tolist(),cov=cov[k].tolist(),n=counts[k].tolist(),score=p[k].tolist(),chosen=int(pick[k]),log_odds=float(odds_sum[k])))
        if base_only:continue
        odds_sum=np.clip(.98*odds_sum+np.log(adapted[idx,pick]/old[idx,pick]),-12.,12.)
        # Predictive covariance and mean before observing the current voluntary pick.
        mean*=rho
        cov=rho*rho*cov+(1-rho*rho)*template
        clear=(np.arange(3)[None,:]!=pick[:,None])
        rejected=order[clear].reshape(n,2)
        winner=order[idx,pick]
        for r in rejected.T:
            x=cov[idx,:,winner]-cov[idx,:,r]
            proj=x[idx,winner]-x[idx,r]
            odds=mean[idx,winner]-mean[idx,r]+gain*(np.log(pp[idx,winner].clip(min=.00001))-np.log(pp[idx,r].clip(min=.00001)))
            belief=1/(1+np.exp(-odds))
            curv=.5*belief*(1-belief)
            den=1+curv*proj
            mean+=x*(.5*(1-belief)/den)[:,None]
            cov-=x[:,:,None]*x[:,None,:]*(curv/den)[:,None,None]
        counts[idx,winner]+=1
    metrics=np.array(values)
    return metrics.mean(axis=0),samples
def summary(v):
    return dict(zip(['nll','brier','match_chosen','regret','match_best'],np.round(v.mean(axis=0),7).tolist()))
def main():
    batch=generate(1536,SEED)
    grid=[]
    for coef in itertools.product((.26,.42,.6,.83,1.),(.55,.76,.91,.98,1.),(.5,1.15,2.25,4.)):
        v,_=assess(batch,coef)
        grid.append((float(v[:,0].mean()),coef))
    grid.sort()
    score,coef=grid[0]
    report=dict(seed=SEED,source='synthetic changing latent preferences, no player data',calibration=1536,steps=16,grid=len(grid),validation_per_condition=4096,objective='minimum held-out episode mean negative log likelihood on calibration simulations',leaders=grid[:5])
    # A second entirely independent calibration pool combines varying and weak-signal stories.
    bags=[generate(768,SEED+101+h,case=case) for h,case in enumerate(('normal','reverse','flat'))]
    penalties=[]
    for gate in itertools.product((-1.8,-1.,-.45,0.,.55),(.55,1.,1.8)):
        averages=[assess(b,coef,gate=gate)[0][:,0].mean() for b in bags]
        penalties.append((float(np.mean(averages)),gate))
    penalties.sort()
    gate=penalties[0][1]
    report['gating']={'calibration_episodes':2304,'grid_search':len(penalties),'best':penalties[:5]}
    for h,case in enumerate(('normal','reverse','flat')):
        test=generate(4096,SEED+h+1,case=case)
        v,refs=assess(test,coef,48 if h==0 else 0,gate=gate)
        naive,_=assess(test,coef)
        vanilla,_=assess(test,(1,1,0),base_only=True)
        temp,_=assess(test,(coef[0],1,0),base_only=True)
        delta=v[:,0]-temp[:,0]
        report[case]=dict(raw=summary(vanilla),calibrated=summary(temp),adapted=summary(naive),mixed=summary(v),paired_nll_delta=float(delta.mean()),delta_ci95_halfwidth=float(1.96*delta.std(ddof=1)/np.sqrt(len(delta))))
        if refs:(P/'qa/branch_reference.json').write_text(json.dumps(refs,separators=(',',':')),'utf8')
    gain,rho,var=coef
    parms={'version':'street2','log_prior':gate[0],'evidence_gain':gate[1],'evidence_decay':.98,'gain':gain,'retention':rho,'prior_variance':var,'curiosity':.60,'repetition':1.1,'minimum_uniform_mass':.15}
    (P/'source/data/invitation.json').write_text(json.dumps(parms,indent=1),'utf8')
    (P/'qa/invitation.json').write_text(json.dumps(report,indent=2),'utf8')
    print('Selected',parms,flush=True)
    for case in ('normal','reverse','flat'):print(case,report[case],flush=True)
if __name__=='__main__':main()
