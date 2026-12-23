"""Attach review excerpts by the signed goal AND the untouched source event list.
The displayed names are independent of legacy save signatures and old recordings.
"""
import json,itertools
from pathlib import Path
SRC=Path(__file__).resolve().parents[1]/"writing/review25/timewell.json"

def compile_orders(*groups):
    def nodes(obj):
        if isinstance(obj,list):
            for v in obj: yield from nodes(v)
        if isinstance(obj,dict):
            if obj.get("type")=="order":yield obj
            for v in obj.values(): yield from nodes(v)
    rows=json.loads(SRC.read_text(encoding="utf8"))
    questions=json.loads(SRC.with_name("corroborate.json").read_text(encoding="utf8"))
    by={row["goal"]:row for row in rows}
    assert len(rows)==len(by)
    checked={}
    for row in rows:
        n=len(row["events"])
        if row["address"] in questions:
            q,pair,hint=questions[row["address"]]
            assert len(q)<=45 and len(hint)<=60 and len(set(pair))==len(pair)==2 and set(pair)<=set(range(n)),row["address"]
        items=row["items"]
        assert len(items)==n and 4<=n<=6 and len(row["question"])<=25
        assert len({label for _,_,label in items})==n
        assert all(0<len(title)<=9 and 0<len(detail)<=37 and 0<len(label)<=12 for title,detail,label in items)
        # The editorial order is always a possible route. If the record does
        # not justify one total order, accept every topological ordering.
        edges=row["edges"]
        assert all(0<=a<b<n for a,b in edges)
        assert set(itertools.chain.from_iterable(edges))==set(range(n))
        samples=list(itertools.permutations(range(n)))
        ok=[p for p in samples if all(p.index(a)<p.index(b) for a,b in edges)]
        assert 1<=len(ok)<len(samples) and ok[0]==tuple(range(n))
        for p in samples:
            if p not in ok:assert any(p.index(a)>p.index(b) for a,b in edges)
        checked[row["address"]]={"permutations":len(samples),"accepted":ok,"uses":0}
    for obj in groups:
        for b in nodes(obj):
            row=by[b["goal"]]
            assert row["events"]==b["events"],row["address"]
            b["well25"]={k:row[k] for k in ("plan","question","items","edges")}
            b["well25"]["parallel"]=len(checked[row["address"]]["accepted"])>1
            if row["address"] in questions:
                b["well25"]["proof"]=questions[row["address"]]
            desc="确定交接顺序" if row["plan"] else "还原事件经过"
            b.setdefault("brief25",f"{desc}　·　核对 {len(row['items'])} 项记录")
            checked[row["address"]]["uses"]+=1
    assert all(d["uses"] for d in checked.values()),[k for k,v in checked.items() if not v["uses"]]
    assert set(questions)<=checked.keys()
    print("Timewell",len(checked),"sets",sum(d["uses"] for d in checked.values()),"uses")
    return checked
