"""Finger pressure, ink channel, spring cover, and the two archive rails.
Synthesis from seed and a few resonant modes. No external recordings.
"""
from personal_foley import bake
from small_sounds import touch, rustle
from mix import bus, t, grain, env, place, np, TAU, R


def nib(width, index, pan):
    length = .128 + width
    a = bus(length + .138)
    x = t(length)
    travelling = np.clip(x / length, 0, 1)
    pressure = np.sin(np.pi * travelling) ** .91
    slip = np.sin((21 + 9 * index) * travelling + 1.52 * np.sin(7 * travelling))
    pressure *= .82 + .14 * slip + .106 * np.sin(53.4 * travelling)
    brush = grain(length, 1492, 6808) * pressure
    tip = np.cumsum((1570 + 470 * pressure + 56 * slip) * TAU / 44100.)
    wet = np.sin(tip + np.sin(1.67 * tip)) * grain(length, 140, 1900, .08)
    place(a, brush + wet * pressure, .002, .29, pan)
    touch(a, .002, pan, 507. + 29. * index, .019, .026)
    touch(a, length - .002, pan, 341., .0098, .029)
    bake('nibmark'+str(index), a, .022, .22, .17)


def render():
    for i, width in enumerate([.025, .08, .118, .058]):
        nib(width, i, -.21 if i < 2 else .22)
    a = bus(.39)
    rustle(a, 0., .107, .41, .22, 480, 5577)
    for when, freq, amp in [(.009, 853., .05), (.06, 648., .169), (.077, 2190., .115), (.093, 283., .083)]:
        touch(a, when, .25, freq, amp, .064)
    bake('nibcap', a, .032, .287, .25)
    a = bus(.53)
    for i, pan in enumerate([-.26, .21]):
        when = .063 * i
        touch(a, when, pan, 508 + 423 * i, .173, .089)
        touch(a, when+.031, pan, 1710, .052, .061)
        rustle(a, when, .051, .18, pan, 171, 3502)
    bake('filetwin', a, .031, .267, .26)
    a=bus(.7)
    for j in range(3):
        rustle(a, .102*j, .132, .28, .21, 1138, 7767)
        touch(a, .104*j+.021, .21, 754 + j*354, .055, .131)
    bake('workpetal',a,.023,.213,.2)


if __name__=='__main__':
    render()
