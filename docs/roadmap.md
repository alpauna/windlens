# Roadmap

**Phase 1: one-barrel turbine** on the 15 ft x 2.5 in pole. Test for several months.

> **Phase 2 is a FUTURE CONCEPT. It is not ready to build**, and no phase 2 part should be cut from these files.

**Phase 2: two-barrel (2x diameter) turbine** on the same pole, with stronger guys. Concept only: `sizing/sizing_xl.py`, `cad/windlens_xl.scad`.

## Move to phase 2 only when phase 1 shows
- Logged wind and power for at least 3 months, with the cone and brim on and off for at least two weeks each
- The gate shut fully every time, including power cuts and one real blow over 30 mph
- The brake stopped the rotor every time, and no cable twist or yaw faults were left unexplained
- Guys held tension, and no anchor crept
- No cracks at the pole coupling, guy ring, top gussets or hinge

## Same pole, bigger head

| Wind | Side load | Plain pole, % of allowable | Worst guy |
|---|---|---|---|
| 55 mph | 207 lbf | 49% | 794 lbf |
| 70 mph | 335 lbf | 80% | 975 lbf |
| 100 mph | 684 lbf | **162%** | 1470 lbf |

Stronger guys do not fix this, because the pole bends most at the guy ring and the wires can't support what is above it. Long gussets do.

### Long gussets at the top
![gussets](../cad/out/xl_pole_gussets.png)

- Six 1-1/2 x 1/4 in steel flat bars, 7.1 ft long, welded along the pole every 60°. They run from 2.30 m (7.5 ft) up to 110 mm (4.3 in) below the top.
- They must be long. At 100 mph the plain pole is over its limit from the guy ring down to about 2.5 m, so short gussets at the ring would only move the weak spot.
- The bars run **unbroken through slots in the guy ring** (`part="guy_ring_xl"`), midway between the guys so the shackles clear. Weld the ring to the pole and bars.
- Pole load at the guy ring in 100 mph drops from about 160% to **72%** of allowable.
- 3/16 in fillet welds, both sides, 2 in long every 6 in, continuous for the last 4 in at each end and at the ring. Alternate sides so the pole doesn't bow. Keep the tapered ends: square ones start cracks. This weld pattern is a starting point for the reviewer, not a calculated design.
- They add about 25 kg (55 lb).

**Still lower it when winds over 55 mph are forecast, or when nobody is there to do it.** The gussets fix the pole only. The anchors in wet ground, the stub and the 5 + 10 ft joint remain limits: at 100 mph that joint is at 61% if its weld is as strong as the pipe, but 127% on the threads alone. Have a qualified person check that weld.

## Change for phase 2
- Guys: 1/4 in EHS (6650 lb) with matching 1/4 in grips and thimbles, about 500 lbf pretension. Keep the 1/2 in turnbuckles (2200 lb) and check the top shackles' rating
- Anchors: pull-test each to 1200 lbf. In wet sand add a second anchor per guy, or go to 10 in
- Raising: line pull about 880 lbf with the gussets, against 320, so a 2000 lb winch and a stronger gin pole
- New head: slewing bearing or trailer hub, larger stub, generator of about 500 W at 400-500 rpm, 24 V system

Static estimates only. Have someone qualified check them.
