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

- **I-shaped:** three 1-1/2 x 1-1/2 x 1/4 in steel tees, 7.1 ft long, with the stem welded to the pole every 120°. Flange, stem and pole wall work together like an I-beam. They run from 2.30 m (7.5 ft) up to 110 mm (4.3 in) below the top.
- They must be long. At 100 mph the plain pole is over its limit from the guy ring down to about 2.5 m, so short gussets at the ring would only move the weak spot.
- The tees run **unbroken through slots in the guy ring** (`part="guy_ring_xl"`), 60° from the guys. Weld the ring to the pole and tees.
- 3/16 in fillet welds, both sides of the stem, 2 in long every 6 in, continuous for the last 4 in at each end and at the ring. Alternate between tees so the pole doesn't bow. Keep the tapered ends: square ones start cracks. This weld pattern is a starting point for the reviewer, not a calculated design.

| At the guy ring, 100 mph | Bending, % of allowable | Added steel |
|---|---|---|
| Plain pole | about 160% | - |
| Six flat bars | 72% | 25 kg |
| **Three I-gussets** | **63%** | 23 kg |

**Twisting (torsion).** The I-gussets add only about 1.4% twist stiffness, since open shapes resist twist poorly. The round pipe carries it: about 925 N.m (680 ft-lb) with the head locked in a 100 mph side wind, 28% of what the pipe allows. That assumes the wind load acts 0.3 m off the mast, which the new head design must confirm. The twist has to be held elsewhere:
- **The 5 + 10 ft coupling** could unscrew without its full weld all round.
- **The ground screw** could turn in soft ground, so phase 2 **requires a concrete base** instead.

### Concrete base: required, sized by soil
![base](../cad/out/xl_base.png)

| Soil at the bottom of the hole | Block (square x depth) | Concrete | 80 lb bags |
|---|---|---|---|
| Stiff clay: a thumb barely dents it | 24 in x 36 in | 0.49 yd3 | 22 |
| **Soft or wet clay**: a thumb pushes in easily | **30 in x 36 in** | 0.77 yd3 | 35 |
| Dense or loose sand, dry and drained | 24 in x 48 in | 0.64 yd3 | 29 |
| **Waterlogged loose sand**: water stands in the hole | **36 in x 42 in** | 1.28 yd3 | 58 |

- **Size for the wettest it gets, not the day you dig.** Clay that is stiff in summer can be soft in spring, so use the soft-clay size unless a soil test says otherwise. Mixed layers: use the larger block.
- These are minimums. Go deeper if your frost line is lower. Fill, peat, soft mud or clay that swells and cracks badly needs a soil engineer.
- Each size keeps bearing under typical code values, resists 2.5 times the estimated twist, and resists tipping 2 times over while raising. The soil strengths are assumed, not measured.
- Block stands 4 in above ground, top sloped to shed water. 3000 psi or stronger. Four No. 4 uprights with No. 4 square ties every 12 in, 3 in of cover.
- Six 1/2 in galvanized anchor bolts, at least 12 in deep with a nut and washer at the bottom, on the same 167 mm (6.57 in) circle, so the phase 1 base plate bolts straight on. Set them with a template. Keep the two front ones under 25 mm above the plate.
- Cast in a conduit for the cable. Keep the ground rod. Let it cure 7 days at least before raising anything, 28 days for full strength.
- Keep it on the same centre so the guy distances don't change: take the ground screw out first. The base does not replace the guys.
- Call 811 before digging, and don't leave the hole open or climb into it.

**Still lower it when winds over 55 mph are forecast, or when nobody is there to do it.** The gussets fix the pole only. The anchors in wet ground, the stub and the 5 + 10 ft joint remain limits: at 100 mph that joint is at 61% if its weld is as strong as the pipe, but 127% on the threads alone. Have a qualified person check that weld.

## Change for phase 2
- Base: concrete, sized by soil as above. The ground screw is for phase 1 only
- Guys: 1/4 in EHS (6650 lb) with matching 1/4 in grips and thimbles, about 500 lbf pretension. Keep the 1/2 in turnbuckles (2200 lb) and check the top shackles' rating
- Anchors: pull-test each to 1200 lbf. In wet sand add a second anchor per guy, or go to 10 in
- Raising: line pull about 870 lbf with the gussets, against 410, so a 2000 lb winch and a stronger gin pole
- New head: slewing bearing or trailer hub, larger stub, generator of about 500 W at 400-500 rpm, 24 V system

Static estimates only. Have someone qualified check them.
