#!/usr/bin/env python3
"""WindLens sizing. Edit the inputs, rerun. SI units unless noted. Estimates, not test data."""
from math import pi, tan, sin, sqrt, radians, degrees
RHO = 1.225
# ---- inputs: MEASURE YOUR DRUM ----
BARREL_OD, WALL, BARREL_L = 0.590, 0.009, 0.889
TIP_GAP     = 0.015
HALF_ANGLE  = 11.0     # deg from axis; 11 = 22 deg included
FLARE_L     = 0.430    # 18 in strips less the screw lap
BRIM_H      = 0.100
CP          = 0.28     # bare small rotor
AUG         = 1.5      # assumed lens power gain (range printed below)
ELEC        = 0.75     # generator + rectifier + wiring
TSR         = 4.0
PIVOT_ARM   = 0.44     # barrel axis above yaw bearing
V_SURVIVE   = 45.0     # ~100 mph
HOUSE_W     = 3.0      # average controller + magnet + relays, estimate

ID = BARREL_OD - 2*WALL
D = ID - 2*TIP_GAP; A = pi*D*D/4
exit_d = ID + 2*FLARE_L*tan(radians(HALF_ANGLE)); brim_od = exit_d + 2*BRIM_H
print(f"Barrel ID {ID*1e3:.0f} mm | rotor D {D*1e3:.0f} mm ({D/.0254:.1f} in) | swept area {A:.3f} m2")
print(f"Rotor plane {BARREL_L/3*1e3:.0f} mm behind front edge")
print(f"Flare exit {exit_d*1e3:.0f} mm (area ratio {(exit_d/ID)**2:.2f}) | brim OD {brim_od*1e3:.0f} mm")
r1, r2 = BARREL_OD/2, BARREL_OD/2 + FLARE_L*tan(radians(HALF_ANGLE))
s = sqrt(FLARE_L**2+(r2-r1)**2); R1 = r1*s/(r2-r1)
print(f"Flare sheet pattern: arc radii {R1*1e3:.0f} / {(R1+s)*1e3:.0f} mm, total angle {degrees(2*pi*r1/R1):.1f} deg (+ 25 mm seam lap)")
print("\n m/s  mph   bare W   lens W (gain 1.2 / 1.5 / 2.0)   rpm@TSR  tip m/s")
for v in (4,5,6,8,10,12,14):
    p = .5*RHO*A*v**3*CP*ELEC
    print(f"{v:4d} {v*2.237:4.0f} {p:8.1f}   {p*1.2:6.1f} {p*1.5:6.1f} {p*2:6.1f} {TSR*v/(D/2)*60/(2*pi):15.0f} {TSR*v:8.0f}")
print("\nMonthly-mean wind -> average output (Rayleigh, mean v^3 = 1.91 Vm^3, no losses above rated)")
for v in (3,4,5,6):
    p = .5*RHO*A*1.91*v**3*CP*ELEC*AUG
    print(f"  {v} m/s: {p:5.1f} W gross, {p*24:5.0f} Wh/day, net of {HOUSE_W:.0f} W housekeeping {24*(p-HOUSE_W):5.0f} Wh/day")
q = .5*RHO*V_SURVIVE**2
front = q*1.2*pi*brim_od**2/4
side = q*1.0*(BARREL_OD*(BARREL_L+FLARE_L)+0.15)
F = max(front, side)
print(f"\nSurvival {V_SURVIVE:.0f} m/s: q {q:.0f} Pa | head-on, gate shut {front:.0f} N | side-on {side:.0f} N ({side/4.448:.0f} lbf)")
print(f"Overturning at bearing: {F*PIVOT_ARM:.0f} N.m")
print("Max mast length above the top guy/support (S.F. 1.67 on yield, static load):")
for name,od,w,fy in (("3in Sch 40 pipe (3.5 OD x .216)",.0889,.00549,241e6),
                     ("2.5in Sch 40 pipe (2.875 OD x .203)",.0730,.00516,241e6),
                     ("2.5in OD x .120 tube",.0635,.00305,241e6),
                     ("2.5in OD x .065 fence post",.0635,.00165,241e6)):
    S = pi*(od**4-(od-2*w)**4)/(32*od); M = S*fy/1.67
    print(f"  {name:38s} {M:5.0f} N.m -> {max(0,M/F-PIVOT_ARM):.1f} m")
# gate friction vs closing spring
w,h = .70,.62
for v in (15,25,45):
    print(f"Gate slide friction at {v} m/s (mu .2, shut): {.2*.5*RHO*v*v*w*h:.0f} N")
# torsion spring on a shaft under the front, 1/8 in cable to each side of the bottom slat, like a garage door
travel, F_shut = .705, 60.                         # gate travel (m), total pull wanted when shut (N)
print("Torsion spring: rate needed for 60 N shut, by drum size and preload")
for dd in (.15, .20, .25):
    t = travel/(pi*dd)
    for n0 in (2, 3):
        k = F_shut*dd/2/n0
        print(f"  {dd*1000:.0f} mm drums: {t:.2f} turns of travel | preload {n0} turns: {k:.2f} N.m/turn ({k*8.85:.0f} in-lb/turn), {F_shut*(n0+t)/n0:.0f} N when open")
F_open = F_shut*(2+travel/(pi*.2))/2
print(f"  winch must pull about {F_open:.0f} N plus friction; magnet latch (25 N x 8) holds {25*8/F_open:.1f}x that")
# track: 18 ga flat as a ledge, shoes pressed on it by the wind on the shut gate
Fg = 1.2*.5*RHO*45**2*.70*.62*(1-.17)          # 17% of each slat is slots
per = Fg/2/17; Mflat = per/28*13               # N.mm per mm of flat, load 13 mm from the welded edge
print(f"Track at 45 m/s: {Fg:.0f} N on the gate, {per:.0f} N per shoe, 18 ga flat {Mflat/(1.2**2/6):.0f} MPa (mild steel yields near 250)")
p = 9.525; N=80; pd = p/sin(pi/N)
print(f"\nYaw: #35 chain, {N} links on ring PD {pd:.1f} mm; 10T drive = 8:1, 20T sensor = 4:1 (680 deg = {680*4/360:.1f} pot turns)")
print(f"Cell: 6 N.m gearmotor -> {6*8:.0f} N.m at mast, chain pull {48/(pd/2000):.0f} N; 5.6 rpm -> {5.6/8*6:.1f} deg/s")
m = [("barrel (cut)",8.5,.445),("lip",3.0,-.02),("gate+tracks",6.0,-.03),("rotor+generator",5.0,.33),
     ("flare+brim",3.5,1.20),("tail boom+fin",2.0,1.70),("cradle+yaw+electronics",10,.45)]
M=sum(a for _,a,_ in m); print(f"Estimated head mass {M:.0f} kg, balance point {sum(a*x for _,a,x in m)/M*1e3:.0f} mm behind front edge")

# ---- test setup: 15 ft pole, 3 guys to 3 anchors, clay ----
from math import atan2, cos
MAST_T, GUY_H, GUY_R = 4.572, 4.10, 3.66          # pole, guy ring height, anchor distance (12 ft)
HEAD_KG, PIPE_KG, PIPE_OD = 40, 52, 0.0889             # 3 in Schedule 40
GIN = 2.4                                         # gin pole, 8 ft
hub = MAST_T + PIVOT_ARM + 0.07
print(f"\nTest setup: barrel axis {hub:.2f} m ({hub/.3048:.1f} ft) up, guys at {GUY_H} m to anchors {GUY_R} m out")
def guy(v):
    k = (v/V_SURVIVE)**2; f = F*k; drag = 1.2*q*k*PIPE_OD*MAST_T
    H = (f*hub + drag*MAST_T/2)/GUY_H             # base treated as a hinge; one guy takes it all at worst
    return f, H/sin(atan2(GUY_R, GUY_H)), f*(hub-GUY_H)
for v in (10, 15, 25, 35, 45):
    f, T, M = guy(v)
    print(f"  {v} m/s ({v*2.237:3.0f} mph): side load {f:5.0f} N, worst guy {T:5.0f} N ({T/4.448:4.0f} lbf), mast bending at ring {M:5.0f} N.m")
T = guy(V_SURVIVE)[1]
ANCHOR_L = 1.60                                   # 66 in anchor, eye just above ground, in line with the guy
depth = ANCHOR_L*sin(atan2(GUY_H, GUY_R))
print(f"Helical guy anchors {ANCHOR_L} m long ({depth:.1f} m deep): ultimate pull, and safety factor at {V_SURVIVE:.0f} m/s")
for d in (4, 6, 8):
    A_h = pi*(d*.0254)**2/4; out = []
    # clay: 9*cu*A.  sand: unit weight*depth*Nq*A, Nq 15 loose / 30 dense, buoyant weight when flooded
    for name, qh in (("soft/wet clay", 9*25e3), ("stiff clay", 9*50e3),
                     ("loose wet sand", 9e3*depth*15), ("loose sand", 17e3*depth*15), ("dense sand", 18e3*depth*30)):
        out.append(f"{name} {qh*A_h/4.448:.0f} lbf SF {qh*A_h/T:.1f}")
    print(f"  {d} in: " + " | ".join(out))
down = 9.81*(HEAD_KG+PIPE_KG) + T*cos(atan2(GUY_R, GUY_H))
print(f"Push-down on the base at {V_SURVIVE:.0f} m/s: {down:.0f} N ({down/4.448:.0f} lbf) plus guy preload")
M = 9.81*(HEAD_KG*hub + PIPE_KG*MAST_T/2); arm = GIN*GUY_R/sqrt(GIN**2+GUY_R**2)
print(f"Raising: {M:.0f} N.m at the hinge -> winch line {M/arm:.0f} N ({M/arm/4.448:.0f} lbf) with a {GIN} m gin pole")

# ---- pole joint: 10 ft + 5 ft, steel coupling, threaded then welded ----
_, _, Mr = guy(V_SURVIVE); w = 1.2*q*PIPE_OD
root, bore = .0889-2*.00254, .0779                 # 3 in NPT, 8 threads/in, 2.5 mm deep
allow = pi*(root**4-bore**4)/(32*root)*241e6/1.67
print(f"Pole joint: threads alone (weld ignored) allow {allow:.0f} N.m")
for name, x in (("5 ft piece at the bottom", 1.524), ("10 ft piece at the bottom", 3.048)):
    Mx = Mr*x/GUY_H + w*x*(GUY_H-x)/2
    print(f"  {name}: {Mx:.0f} N.m at the joint in {V_SURVIVE:.0f} m/s, {Mx/allow*100:.0f}% of allowable")

# ---- guy pretension (TIA-222: 7-15% of breaking strength; tower makers use about 10%) ----
BREAK, T0 = 3990, 350.                              # 3/16 EHS strand, lbf
Hh = guy(V_SURVIVE)[1]/4.448                        # lbf along one guy if the other two were slack
worst = max(Hh, T0 + 2/3*Hh)                        # three equal guys, all still taut
vert = sin(atan2(GUY_H, GUY_R))
print(f"\nGuys: pretension {T0:.0f} lbf = {T0/BREAK*100:.0f}% of breaking | allowed {.07*BREAK:.0f}-{.15*BREAK:.0f} lbf")
print(f"  worst guy at {V_SURVIVE:.0f} m/s {worst:.0f} lbf, strand SF {BREAK/worst:.1f}, 1/2 in turnbuckle (2200 lb WLL) used {worst/2200*100:.0f}%")
print(f"  push-down on base {9.81*(HEAD_KG+PIPE_KG)/4.448 + 3*T0*vert:.0f} lbf")
for t in (6, 10):
    M = worst*4.448*vert*21.5; print(f"  guy ring {t} mm thick: bending {M/(50*t*t/6):.0f} MPa at the pole (mild steel yields near 250)")
