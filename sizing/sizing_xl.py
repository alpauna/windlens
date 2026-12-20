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

# ---- long I-gussets: steel tees, stem welded to the pole, so flange + stem + pole wall act as an I ----
po, pw = 73.0, 5.16; Ip = pi*(po**4-(po-2*pw)**4)/64
top, joint, lo_bar, hi_bar = 4.572, 1.524, 2.30, 4.572-0.11
Mz = lambda z: M0*z/gh if z <= gh else F0*(hub-z)
def rib(n, h, t, b):                               # n ribs, total height h, thickness t, flange width b (0 = flat bar)
    web = h-(t if b else 0); parts = [(web*t, po/2+web/2, t*web**3/12)] + ([(b*t, po/2+h-t/2, b**3*t/12)] if b else [])
    I = Ip + n/2*sum(a*r*r+i for a, r, i in parts); area = sum(a for a,_,_ in parts)
    Jadd = n*(web*t**3 + b*t**3)/3
    return I/(po/2+h)*241/1.67/1000, n*area*(hi_bar-lo_bar)*7850/1e6, Jadd
print(f"\nGussets at 100 mph. Plain pole {M0/P0*100:.0f}% at the guy ring, over its limit down to {gh*P0/M0:.2f} m; just below the gussets {Mz(lo_bar)/P0*100:.0f}%")
for name, a in (("six flat bars 1-1/2 x 1/4", (6,38.1,6.35,0)), ("three tees 1-1/2 x 1-1/2 x 1/4", (3,38.1,6.35,38.1)), ("six tees 1-1/2 x 1-1/2 x 1/4", (6,38.1,6.35,38.1))):
    m, kg, J = rib(*a)
    print(f"  {name:32s} bending {M0/m*100:3.0f}% | {kg:3.0f} kg | raising line {(M+G*kg*(hi_bar+lo_bar)/2)/a_/4.448 if (a_:=gin*gr/(gin**2+gr**2)**.5) else 0:.0f} lbf | twist stiffness +{J/(2*Ip)*100:.1f}%")
Tall = 0.4*241*2*Ip/(po/2)/1000; arm = 0.30        # arm: ASSUMED offset of the side load from the mast with the head locked
print(f"  torsion: plain pipe allows {Tall:.0f} N.m; locked head at 100 mph about {F0*arm:.0f} N.m ({F0*arm*.7376:.0f} ft-lb) = {F0*arm/Tall*100:.0f}%")
print(f"  5+10 ft joint bending {Mz(joint)/P0*100:.0f}% as full pipe, {Mz(joint)/1215*100:.0f}% on threads alone | 2 in stub still {F0*ARM/S0*100:.0f}%")

# ---- REQUIRED for the large one: concrete base, sized by soil ----
gv = gh/(gh*gh+gr*gr)**.5; T100 = (F0*hub + drag*2.286)/gh/ang/4.448
down = G*(HEAD_KG+PIPE_KG+23) + 4.448*gv*max(3*T0, T0+T100)
tq = F0*arm; shear = F0*(hub-gh)/gh + drag/2
pull = 870*4.448; UP = 0.102                       # raising line pull, N; block stands 4 in above ground
# allowable bearing psf | side grip kPa for clay (top 0.3 m ignored) | strength cu kPa | sand: unit weight kN/m3, K0*tan(delta), Kp | buoyancy factor
SOILS = {"stiff clay": (1500, 25, 50, None, 1), "soft or wet clay": (1000, 10, 12, None, 1),
         "dense, dry sand": (2000, 0, 0, (18, .20, 3.7), 1), "loose sand, drained": (1500, 0, 0, (16, .18, 2.8), 1),
         "loose sand, waterlogged": (1000, 0, 0, (9, .18, 2.5), .58)}
def block(side, deep, soil):
    qa, grip, cu, sand, buoy = SOILS[soil]; W = side*side*(deep+UP)*2350*G
    tw = W*buoy*.30*.38*side; tip = W*buoy*side/2
    if sand:
        g, kt, kp = sand; g *= 1e3
        tw += 4*side*deep*.5*g*deep*kt*side/2; tip += .5*kp*g*deep**2*side*deep/3
    else:
        d = deep-.3; tw += 4*side*d*grip*1e3*side/2; tip += 2*cu*1e3*side*d*d/2
    return W, (W+down)/side**2/47.88/qa, tw/tq, tip/(pull*(deep+UP+.07))
print("\nConcrete base by soil: smallest block with bearing under 100%, twist 2.5x, tipping while raising 2x")
for soil in SOILS:
    best = min(((sd*sd*(dp+4), sd, dp) for sd in (24,30,36,42,48) for dp in (36,42,48)
        if (lambda r: r[1] <= 1 and r[2] >= 2.5 and r[3] >= 2)(block(sd*.0254, dp*.0254, soil))), default=None)
    if not best: print(f"  {soil}: none"); continue
    v, sd, dp = best; W, b, t_, r_ = block(sd*.0254, dp*.0254, soil); ft3 = v/1728
    print(f"  {soil:24s} {sd} x {sd} in, {dp} in deep | {ft3/27:.2f} yd3, {ft3/.6:.0f} bags of 80 lb, {W/4.448:.0f} lbf | bearing {b*100:.0f}%, twist {t_:.1f}x, raising {r_:.1f}x")
print(f"  six 1/2 in anchor bolts on 167 mm circle: {tq/.0835/6/4.448 + shear/6/4.448:.0f} lbf shear each; side force at base {shear/4.448:.0f} lbf")

# ---- phase 2 electrics, 24 V ----
tipr = D/2; per = TSR_RUN/tipr*60/(2*pi)          # rpm per m/s when loaded
close, trip = 1000*.271/tipr, 1200*.271/tipr      # same blade tip speed as the small one's limits
vc = close/per; pc = .5*RHO*A*vc**3*CP*ELEC
w_ = trip*2*pi/60; R_DUMP = 1.0
print(f"\n24 V electrics: tip radius {tipr*1e3:.0f} mm, {per:.0f} rpm per m/s | close {close:.0f} rpm, trip {trip:.0f} rpm ({w_*tipr:.0f} m/s tip)")
print(f"  at the closing speed ({vc*2.237:.0f} mph): {pc*1.2:.0f}-{pc*2:.0f} W, {pc*2/26:.0f} A at 26 V (12 V would be {pc*2/13:.0f} A)")
print(f"  charging should start near 11-15 mph: 26 V DC no-load at {per*5:.0f}-{per*6.7:.0f} rpm")
print(f"  dump {R_DUMP} ohm at 28.8 V: {28.8/R_DUMP:.0f} A, {28.8**2/R_DUMP:.0f} W = {28.8**2/R_DUMP/(pc*2):.1f}x the most the turbine should make")
print(f"  pull on a 0.25 kg blade at trip: {.25*.5*tipr*w_*w_/4.448:.0f} lbf")
