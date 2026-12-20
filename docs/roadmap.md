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
- New head: slewing bearing or trailer hub, and a larger stub
- Blades, generator, controller and battery: see below

Static estimates only. Have someone qualified check them.

## Blades and 24 V electrics
Prices and stock seen on 2026-12-19. **Don't buy these yet:** phase 1 may change the choices.

**Why 24 V:** this rotor should make 250-420 W at its 26 mph closing speed. That is about 16 A at 24 V against 32 A at 12 V, so the cable down the mast wastes about a quarter as much power.

### Blades
**Pick: a five-blade, 550 mm nylon-fiber set with its own hub**, trimmed to a **560 mm tip radius** (1121 mm across, 20 mm tip gap).
- Example: [FLTXNY 550 mm, 3 or 5 blades](https://54energy.net/products/factory-nylon-fiber-blades-for-horizontal-wind-turbine-550mm-600mm-650mm-750mm-800mm-900mm-wind-generator-accessories-diy-blades), $176.64, **sold out** when checked. The same style is sold under many names.
- **550 mm is the blade, not the rotor.** With the hub it will be wider than the barrel allows. Ask the seller for the assembled diameter, hub bore and bolt pattern, maximum rpm and rotation direction. None of the listings I could read give them.
- Trim all five in one jig, round the tips, match weights to 0.1 g, then balance on the hub. Trimming voids any rating.
- No published speed limit, so keep the tips as slow as on phase 1: gate shuts at **480 rpm**, trips at **580 rpm**. At that speed a 0.25 kg blade pulls on its bolts with about 60 lbf.

### Generator
About 500 W, 24 V, three-phase, rated 400-500 rpm. **Not chosen yet:** listings disagree on speed and rarely give dimensions. On the drill test with a rectifier and no load, look for 26 V DC at about 205-275 rpm. The phase 1 generator is too small and too fast.

### Controller
**Pick: [PowerHome PH-WTC-800](https://www.powerhome.com/800w-wind-turbine-controller), 24/48 V, $121.65.**

| | Page says | Needed |
|---|---|---|
| Battery | 24 V / 48 V, automatic | 24 V |
| Current | 40 A | about 16 A |
| Peak power at 24 V | 1000 W or less | about 420 W |
| Turbine input | three-wire, up to 90 V AC | three-phase |
| Charge / turbine limit voltage | 29 V / 28.8 V | suits 24 V lead-acid |
| Manual brake | yes | yes |

- **Connect the battery before the turbine**, always. It picks 24 or 48 V from the battery it sees.
- The page doesn't say whether a dump resistor is included or what happens if the battery is disconnected. Ask. At 0.35 kg it can't burn off much heat by itself.

**So add a separate dump load:** a voltage-triggered diversion controller rated 40 A or more, set to about 28.8 V, feeding a **1 ohm, 1000 W** resistor. It takes about 29 A and 830 W, twice what the turbine should make. Mount it on metal, in free air, away from the battery. Set it so it and the main controller don't fight over the same voltage.

### Battery and the rest
- Two matched 12 V, 100 Ah AGM batteries in series, with a 40 A fuse at the battery. For LiFePO4, check that the 29 V charge setting is allowed. Its protection circuit can disconnect suddenly, which unloads the rotor, so the dump load must work without the battery.
- A 24 V to 12 V converter, 20 A or more, so the existing 12 V motors, latch, pin, relays and ESP32 supplies carry over.
- Brake relays rated for the new generator's short-circuit current.
- The INA226 sensor still works (36 V maximum). Its shunt stays.
- Firmware: `rpmClose = 480`, `rpmTrip = 580`, `battMax = 30.4`, `battMin = 21.0`. The 100k/10k battery divider can stay: 30.4 V reads as 2.8 V. `rpmBrakeOk` must drop to about 190.
