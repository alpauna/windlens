#!/usr/bin/env python3
"""WindLens XL: two drums slit lengthwise, opened up and joined round three steel rings. CONCEPT. Estimates, not test data."""
from math import pi, tan, radians, atan2, sin
RHO, G = 1.225, 9.81
# ---- inputs: MEASURE YOUR DRUMS ----
DRUM_OD, WALL, SHELL_L = 0.590, 0.009, 0.800     # length left after both rolled ends are cut off
SEAM_GAP, BAR_T, BAR_W = 0.012, 0.00635, 0.0381  # gap at each of 2 seams (room to expand); ring bar 1/4 x 1-1/2 in
TIP_GAP, HALF_ANGLE, FLARE_L, BRIM_H = 0.020, 11.0, 0.600, 0.115
CP, ELEC, TSR_RUN = 0.28, 0.75, 2.4              # loaded tip-speed ratio, same as the small one's 85 rpm per m/s
ARM, HEAD_KG, V = 0.80, 115, 45.0
panel = pi*(DRUM_OD-WALL)
ID = (2*panel + 2*SEAM_GAP)/pi - WALL; D = ID-2*TIP_GAP; A = pi*D*D/4
ex = ID+2*FLARE_L*tan(radians(HALF_ANGLE)); brim = ex+2*BRIM_H
print(f"Each drum opens to a {panel*1e3:.0f} mm strip | shell ID = ring OD {ID*1e3:.0f} mm ({ID/.0254:.1f} in) | small one 572")
print(f"Ring bar cut length {pi*(ID-BAR_T)*1e3:.0f} mm, {pi*(ID-BAR_T)*BAR_T*BAR_W*7850:.1f} kg each")
print(f"Rotor {D*1e3:.0f} mm ({D/.0254:.1f} in), area {A:.2f} m2 = {A/.2307:.1f}x | cone exit {ex*1e3:.0f} | brim OD {brim*1e3:.0f} mm")
R = (DRUM_OD-WALL)/2; print(f"Bending strain opening the plastic out: {WALL/2*(1/R-1/(ID/2))*100:.1f}% | growth per panel over 40 C: {panel*1.5e-4*40*1e3:.0f} mm")
print("  m/s mph  bare W  lens W (1.2 / 1.5 / 2.0)  rpm")
for v in (5,8,10,11,12):
    p=.5*RHO*A*v**3*CP*ELEC; print(f"  {v:3d} {v*2.237:3.0f} {p:7.0f} {p*1.2:7.0f} {p*1.5:5.0f} {p*2:5.0f} {TSR_RUN*v/(D/2)*60/(2*pi):10.0f}")
for v in (3,4,5): 
    p=.5*RHO*A*1.91*v**3*CP*ELEC*1.5; print(f"  mean {v} m/s: {24*p:.0f} Wh/day gross at 1.5x, less about 100 for controls")
q=.5*RHO*V*V
def loads(b):
    return max(q*1.2*pi*b*b/4, q*((DRUM_OD*2)*(SHELL_L+FLARE_L)+.3))
allow=lambda od,w: pi*(od**4-(od-2*w)**4)/(32*od)*241e6/1.67
hub,gh,gr=4.572+ARM+.07,4.10,3.66
for name,b in (("with brim",brim),("brim off",ex)):
    F=loads(b); T=F*hub/gh/sin(atan2(gr,gh))/4.448; T2=max(T,350+2/3*T)
    print(f"{V:.0f} m/s, {name}: side load {F:.0f} N ({F/4.448:.0f} lbf), tipping at bearing {F*ARM:.0f} N.m, worst guy on the 15 ft pole {T2:.0f} lbf, pole bending at guy ring {F*(hub-gh):.0f} N.m")
for n,o,w in (("2 in Sch 40 stub",.0603,.00391),("2.5 in Sch 40",.0730,.00516),("3.5 in Sch 40",.1016,.00574),("4 in Sch 40",.1143,.00602)): print(f"  allowable {n}: {allow(o,w):.0f} N.m")
print("Wet-ground 8 in anchor, ultimate: sand 1175, clay 1640 lbf")

# ---- phase 2: same 15 ft x 2.5 in pole as the small turbine, 1/4 in EHS guys (6650 lb) ----
PIPE_KG, T0 = 39, 500.                            # 1/4 in strand pretension 7.5%
F0 = loads(brim); ang = sin(atan2(gr, gh)); M0 = F0*(hub-gh); P0 = allow(.0730, .00516); S0 = allow(.0603, .00391)
drag = 1.2*q*.073*4.572
print("\nSame 2.5 in pole, XL head:")
for mph in (40, 55, 70, 100):
    k = (mph/2.237/V)**2; T = (F0*hub + drag*2.286)*k/gh/ang/4.448
    print(f"  {mph:3d} mph: side {F0*k/4.448:4.0f} lbf | pole at guy ring {M0*k/P0*100:3.0f}% of allowable | 2 in stub {F0*ARM*k/S0*100:3.0f}% | worst guy {max(T, T0+2/3*T):5.0f} lbf")
print(f"  pole reaches its allowable at {V*(P0/M0)**.5*2.237:.0f} mph, 2 in stub at {V*(S0/(F0*ARM))**.5*2.237:.0f} mph")
M = G*(HEAD_KG*hub + PIPE_KG*2.286); gin = 2.4; a = gin*gr/(gin**2+gr**2)**.5
print(f"  raising line {M/a/4.448:.0f} lbf (small one 321) | push-down on base {(G*(HEAD_KG+PIPE_KG)/4.448 + 3*T0*gh/(gh*gh+gr*gr)**.5):.0f} lbf of 2450 allowed in silty sand")

# ---- long gussets: six 1-1/2 x 1/4 in flat bars welded along the pole, through the guy ring ----
t, h, po, pw, n = 6.35, 38.1, 73.0, 5.16, 6
Ip = pi*(po**4-(po-2*pw)**4)/64; d = po/2+h/2
I = Ip + n/2*(t*h**3/12 + t**3*h/12 + t*h*d*d); Mg = I/(po/2+h)*241/1.67/1000   # N.m, same 1.67 margin as above
top, joint = 4.572, 1.524
Mz = lambda z: M0*z/gh if z <= gh else F0*(hub-z)
low = gh*P0/M0; lo_bar, hi_bar = 2.30, top-0.11
print(f"\nGussets at 100 mph: plain pole {M0/P0*100:.0f}% at the guy ring -> {M0/Mg*100:.0f}% with gussets")
print(f"  plain pole is over its limit down to {low:.2f} m, so run them from {lo_bar} m to {hi_bar:.2f} m ({(hi_bar-lo_bar)/.3048:.1f} ft); plain pole just below: {Mz(lo_bar)/P0*100:.0f}%")
kg = n*(hi_bar-lo_bar)*t*h*7850/1e6
print(f"  added steel {kg:.0f} kg; raising line {(M+G*kg*(hi_bar+lo_bar)/2)/a/4.448:.0f} lbf | 5+10 ft joint {Mz(joint)/allow(.0730,.00516)*100:.0f}% as full pipe, {Mz(joint)/1215*100:.0f}% on threads alone")
print(f"  2 in stub still {F0*ARM/S0*100:.0f}%: needs the new head")
