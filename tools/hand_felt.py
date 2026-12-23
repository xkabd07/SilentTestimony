"""Three close contacts heard on the work surface. Entirely procedural."""
from personal_foley import bake
from small_sounds import touch, rustle
from mix import bus, t, grain, place, np, TAU, shot


def render():
    a = bus(.39)
    # Three engraved ridges, not a generic 'successful' sound.
    dur = .176
    x = t(dur)
    drag = grain(dur, 636, 5867)*np.sin(np.pi*x/dur)**.64
    place(a, drag, .002, .135, .02)
    for i,when in enumerate([.023,.068,.109]):
        p = -.08+.08*i
        touch(a,when,p,469+42*i,.064,.043)
        rustle(a,when,.025,.41,p,1362,7381)
    touch(a,.136,.06,1010,.031,.062)
    bake('groove21',a,.025,.213,.12)
    # Pull, weave at maximum tension, then a softer seat on return.
    a=bus(.98)
    rustle(a,.001,.094,.37,.51,496,5890)
    rustle(a,.083,.39,.39,.17,408,5329)
    rustle(a,.167,.48,.32,-.08,186,1066)
    for i in range(4):
        touch(a,.047+.029*(i**1.7),.3-i*.086,392.-i*49,.049-i*.007,.06)
    touch(a,.572,-.143,466,.046,.091)
    bake('cloth21',a,.028,.219,.13)
    a=bus(1.31)
    # Only one strike from the window movement. The fork and the case
    # resonate at different frequencies, with a short, soft release.
    for f,dur,strength in [(1389.,.34,.124),(2170.,.187,.045),(3863.,.165,.039),(674.,.109,.08)]:
        place(a,shot(f,1.11,.0016,dur),.005,strength,-.21)
    touch(a,.002,-.21,316,.27,.085)
    touch(a,.036,-.21,1107.,.073,.09)
    rustle(a,.016,.075,.25,-.14,183,4549)
    bake('clockpair21',a,.037,.35,.28)


if __name__=='__main__':
    render()
