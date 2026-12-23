"""Thin hinged guide, detent, damped copper seat, prism registration and liner.
Reproducible synthesis, without voice, field recordings or downloaded samples.
"""
from contact_sound import bus, touch, rustle, store

def render():
    a=bus(.60)
    rustle(a,.0,.245,.56,-.11,1368,7391)
    for j in range(5):
        touch(a,.008+.019*j,-.11+j*.04,1342.-j*119.,.086-j*.007,.027)
    rustle(a,.095,.288,.43,.02,213,4475)
    touch(a,.229,.1,318.,.091,.052)
    store("opfold22",a,.023,.22,.14)

    a=bus(.43)
    touch(a,.0,.06,363.,.095,.033)
    touch(a,.007,.02,1518.,.043,.059)
    touch(a,.031,.01,756.,.071,.023)
    rustle(a,.013,.07,.29,.0,764,2654)
    store("opseat22",a,.021,.242,.17)

    a=bus(.296)
    touch(a,.001,-.04,1814.,.37,.022)
    touch(a,.007,-.11,926.,.23,.017)
    rustle(a,.0,.051,.74,.04,953,3992)
    store("optooth22",a,.014,.172,.11)

    a=bus(.49)
    for k in range(2):
        touch(a,.001+k*.036,.18-k*.39,1091.-k*1.33,.077,.114)
        touch(a,.028+k*.036,.18-k*.39,551.+k*1.28,.092,.085)
    touch(a,.0,.04,274.,.2,.034)
    store("opjoin22",a,.023,.27,.28)

    a=bus(.636)
    touch(a,.0,.42,579.,.12,.033)
    for k in range(8):
        rustle(a,.014+.032*k,.123,.41,.39-.054*k,821.-k*61,7102-287*k)
    rustle(a,.11,.29,.46,.11,159,1608)
    touch(a,.338,-.21,212.,.134,.046)
    store("opturn22",a,.024,.246,.13)

if __name__=="__main__":
    render()
