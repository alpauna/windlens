# WindLens: 55-gallon wind lens turbine

A shrouded 12 V turbine in a plastic drum, with a drop gate for storms and a powered, locking mast bearing that cannot wind up its cables. **Status: a first design on paper.** The control logic passes simulated tests and the firmware compiles. The web page was tested with made-up data. Nothing has been built or tested in wind. Loads are static estimates, so have someone qualified check the structure before you build it.

Write-up: https://alshowto.com/diy-wind-lens-turbine-55-gallon-drum/

![open](cad/out/assembly_open.png)

| File | What it is |
|---|---|
| `sizing/sizing.py` | Power, rpm, storm load, mast and chain numbers. Edit the inputs, rerun |
| `cad/windlens.scad` | Parametric model. `cad/out/` has the printable lip (STL) and flat parts (DXF) |
| `firmware/` | ESP32 code. `include/control.h` is the logic, `test/` runs it on a PC |
| `docs/wiring.md`, `docs/bom.md` | Wiring and parts |
| `firmware/web/index.html` | The monitoring page |

## Dimensions (typical drum; measure yours first)

| | mm | in |
|---|---|---|
| Drum inside / outside diameter | 572 / 590 | 22.5 / 23.2 |
| Rotor diameter (15 mm tip gap) | 542 | 21.3 |
| Rotor plane behind drum's front edge | 296 | 11.7 |
| Cone | 11° per side (22° total), 430 long | 17 |
| Cone exit diameter | 739 | 29.1 |
| Brim | 100 wide, at 90° to the axis, 939 OD | 4 wide, 37 OD |
| Mast position behind front edge | about 455; find the real balance point | 18 |

**The 22°** is the total angle. 22° on *each* side is steep enough that the air is likely to separate from the wall, and at this length it would open to about 36 in. To try it, set `half_angle = 22` and shorten `flare_l` to about 200.

**The brim.** Kyushu University's compact wind lenses used a brim of 10% of throat diameter (57 mm here) and reported 1.9-2.4x the power of the bare rotor, with more from longer cones and taller brims. 100 mm is my compromise: a taller brim also catches more storm wind.

## What to expect

| Wind | Bare rotor | With lens (gain 1.2 to 2.0) |
|---|---|---|
| 5 m/s (11 mph) | 4 W | 5-7 W |
| 8 m/s (18 mph) | 15 W | 18-30 W |
| 10 m/s (22 mph) | 30 W | 36-59 W |
| 12 m/s (27 mph) | 51 W | 62-103 W |

At a 5 m/s *average* that is about 250 Wh/day at 1.5x gain, less roughly 70 Wh/day for the controller. At a 3 m/s average it uses more than it makes. Log your wind at mast height before spending much.

## Generator and rotor

**Pick: the white 150 mm three-phase pancake generator, 12 V / 200 W, 750 rpm** ([listing](https://www.tvcmall.com/details/permanent-magnet-generator-12v-24v-100w-200w-high-efficiency-3-phase-electric-ac-alternator-200w-12v-skuc0014543c.html), $72.97 before shipping on 2026-12-19; sold under many names). It is small enough to sit in the airflow and its speed suits a 21 in rotor.

Second source: [Walmart, 200 W 12 V three-phase](https://www.walmart.com/ip/Permanent-magnet-generator-200W-low-speed-12V-3-phase-gearless-permanent-AC-generator-suitable-household-wind-turbines-water-turbines-easy-carry-Can/20229709618). It looks like the same type, but its speed, size and bolt pattern are unconfirmed, so check for 750 rpm, a pancake body and face mounting holes. **Order the 12 V version, not 24 V**: on a 12 V battery the 24 V winding would hold the rotor near half speed and stall it in good wind.

Why not a lower-speed one? A generator that reaches 12 V at 300 rpm (such as the foot-mounted WindZilla) pins this small rotor near that speed on a 12 V battery and stalls it in good wind.

**Check it before cutting any steel:**
1. Spin it with a drill and tachometer, wired through a rectifier with no load. It should reach 12-13 V DC between about 450 and 600 rpm. If not, don't use it.
2. Measure the bolt circle, body diameter, shaft and thread. **The 140 mm bolt circle in the model is scaled from a photo.** Update `gen_*` in `windlens.scad`.
3. See whether the four holes are free, or hold the screws that join the case halves. If they hold it together, replace them one at a time with longer ones.
4. Short all three wires and turn the shaft by hand: it should fight back strongly. That is your brake.

**Rotor.** I found no ready-made 5-blade rotor of 542 mm. "550 mm" blade sets are 550 mm *per blade*, over 1.1 m across. The practical route is to trim such a set with a hub that fits your shaft: cut all five from one jig to a 271 mm tip radius, round the ends, and match weights to 0.1 g before balancing on the hub. Expect about 85 rpm per m/s. Trimming ends any maker's rating, so treat every early run as a blade-failure test and stay out of line with the rotor.

### Steel angle mount
![mount](cad/out/gen_mount.png)

- `gen_plate.dxf`: 5 mm rear plate. Its slots take any four-hole pattern at 90° on a 100-148 mm bolt circle (M8 or smaller, with wide washers).
- `gen_ring.dxf`: matching 5 mm front ring with a 60 mm centre hole, for generators whose holes are on the **shaft side**.

  | Holes are on | Fit |
  |---|---|
  | Back | Rear plate only. Leave the ring and spacers off |
  | Shaft side | Bolt the ring to that face, then tie it to the rear plate with four M8 threaded spacers outside the body |
  | Both | Rear plate is enough. The ring is optional extra support |

  - Cut the spacers to the measured distance between the two faces (67 mm on the drawing). Use countersunk M8 screws at the ring end, set flush, and thread-locker.
  - The ring and its low-head bolts take up about 9.5 mm in front of the generator. Keep **at least 10 mm** between them and the nearest part of the blades, so nothing on the blades within about 20 mm of the generator's face. If your hub can't give that, don't use the ring.
  - Generator screws must not go deeper than its threaded holes, or they can hit the windings.
- Four legs of 20 x 20 x 3 mm steel angle (3/4 x 3/4 x 1/8 in works), 252 mm long, in an X. Two M6 bolts each at 10 and 38 mm from the inner end.
- `gen_foot.dxf`: four 4 mm feet, rolled to the drum's inside curve and welded to the legs. Two M8 bolts each go through foot, drum wall and outer steel band.
- A 4 mm shim space behind each foot centres the rotor. Plate front-face position: about 395 mm behind the drum's front edge (67 mm deep generator). Don't drill the drum until the hub is in hand: the shaft is only 31 mm long, so the hub sets the final position.
- Prime and paint, or galvanize. Use lock nuts and check them after the first day.
- Legs block about 7% of the airflow. They sit well behind the blades to limit noise.

## Test setup: 15 ft guyed pole
![stand](cad/out/test_stand.png)

A 15 ft pole of 3 in **Schedule 40** pipe (3.5 in actual outside diameter) (a 5 ft and a 10 ft piece) on a hinged base and a 3 in x 63 in ground screw. Three guys run from one ring, 4.1 m (13.5 ft) up, to three ground anchors 12 ft out and 120° apart. The barrel centre is about 16.7 ft up.

| Wind | Side load on head | Wind load on worst guy, before pretension |
|---|---|---|
| 15 m/s (34 mph) | 128 N | 66 lbf |
| 25 m/s (56 mph) | 355 N | 184 lbf |
| 45 m/s (100 mph) | 1151 N | 596 lbf |

**The guys hold it up, not the ground screw.** Never let it stand without all three. Static loads only; have someone qualified review it.

### The pole: 5 ft + 10 ft, screwed and welded
The 3 in pipe is more than this turbine needs. It is sized so the same pole can later carry the [larger one](docs/roadmap.md) without long gussets.

**Put the 5 ft piece at the bottom.** Bending is greatest near the guy ring and fades toward the hinge. In a 100 mph wind the joint then carries about 32% of what the threads alone can take, against 50% the other way up. The weld is extra margin.

- Use a **steel** coupling. Common malleable-iron ones are cast, and crack when welded like steel.
- Buy black pipe. Galvanized gives off toxic zinc fumes when welded; if that's all you have, strip the zinc well back and weld outdoors with a respirator.
- Tighten the threads fully, dry and free of oil or tape. Check both pieces are in line, tack at four points, check again, then run a full fillet round both ends of the coupling. Prime and paint.
- Ream the cut ends inside so nothing can chafe the cable.
- Cut the threads off the top end: the stub bushings need a clean bore, and the steel disc's collar welds there.

### The ground screw
**Pick: American Ground Screw Model 3, 3 in x 63 in (IM3316), with the Model 5 six-hole circle flange for 3 in (IF53) and its set of three bolts.** Seen at [Tolutions Supply](https://tolutionssupply.com/products/model-3-icc-certified-ground-screw) on 2026-12-19 for $77.81 + [$23.25](https://tolutionssupply.com/products/model-5-six-hole-flange) + [$6.24](https://tolutionssupply.com/products/icc-bolts-for-ground-screw) = $107.30 before shipping.

It fits: the maker's drawing shows a 220 mm flange, 8 mm thick, with six 14 mm holes on a **167 mm circle**. The slots in `base_plate.dxf` are centred on that. Use M12 bolts.

| Load in a 100 mph wind | Needed | Allowed, silty sand | Allowed, sandy clay |
|---|---|---|---|
| Push-down | about 990 lbf with guy tension | 2450 lbf | 8129 lbf |
| Sideways at the base | about 120 lbf | 1774 lbf | 2360 lbf |

The allowed loads are from its certification report, [ICC-ES ESR-4226](https://icc-es.org/wp-content/uploads/report-directory/ESR-4226.pdf), for firm ground. Soft wet clay and loose sand hold less.

- Bury 60 in, leaving 3 in above ground, so call 811 for a 5 ft depth.
- Stiff clay will likely need a rented driver or a pilot hole. Don't exceed 4829 ft-lb.
- Order the **3 in** flange, not the 4.5 in. The Model 7, with eight slots, doesn't line up with this plate.
- Have the parts in hand and lay the flange on the plate drawing before cutting steel.

### Anchors for clay and sand
**Pick: three 8 in helix x 66 in anchors with a 1 in rod, hot-dip galvanized** ([Lifting.com](https://lifting.com/earth-anchor-helix-1x8x66.html), $77.99 each on 2026-12-19, in stock). Utility suppliers sell the same size as Chance PS816. The seller's ratings have no safety factor built in:

| Soil class | 6 in x 66 in | **8 in x 66 in** | 8 in margin over 747 lbf |
|---|---|---|---|
| 5: stiff clay, medium-dense coarse sand | 6500 lb | **11000 lb** | 15x |
| 6: firm clay, loose to medium sand | 5000 lb | **9000 lb** | 12x |
| 7: soft or lake clay, loose fine sand, fill | 2500 lb | **6000 lb** | 8x |

My own cautious estimates for *waterlogged* ground, which those classes don't cover, are far lower:

| Soil | 6 in | **8 in** |
|---|---|---|
| Soft, wet clay | 923 lbf (1.3x) | **1640 lbf (2.2x)** |
| Loose, waterlogged sand | 661 lbf (0.9x) | **1175 lbf (1.6x)** |

That wet case is why I chose 8 in over the cheaper 6 in. **The pull test below decides, not these tables.**

**Screwing them in**
- Start each one 12 ft from the pole, leaning *away* from the top of the pole so the rod lines up with its guy, about 49° up from level. More than 5° off line greatly weakens it.
- Turn it with a long steel bar through the eye. Firm ground takes about 1000 ft-lb: two people pushing 100 lb each on a 10 ft bar. Soak hard clay the day before, or rent a driver.
- Stop with the eye just above the ground. Don't dig a hole for it, and don't back it out to adjust.

### Guys and turnbuckles
![layout](docs/guy-layout.svg)

Based on TIA-222 (the US tower standard) as reported in secondary sources, ASME B30.26 and tower-maker practice. I have not read the standards themselves, and this is not a code certification.

**Where things go**
1. One turnbuckle per guy, at the **bottom**, between the anchor eye and the strand. Never at the top or mid-span.
2. Everything in one straight line: anchor rod, shackle, turnbuckle, strand, to within 5°. Turnbuckles must not be side-loaded or bent round anything.
3. Keep the turnbuckle and shackle above soil, mulch and standing water.
4. Guy A sits opposite the way the pole lowers; B and C are 60° either side of the fall line. All three anchors are 12 ft out and level with each other.
5. Fit all three the same way round (eye down, jaw up), so they tighten in the same direction.
6. One guy to one anchor, one unspliced strand per guy, a thimble at every loop.

**Hardware for each guy**
- 3/16 in **EHS guy strand**, 1x7, galvanized, 3990 lb breaking strength. Finished guy 18 ft from ring to anchor eye, about 15.5 ft of that strand. Cut after trial fitting
- Top: 5/16 in forged shackle through the guy ring, heavy thimble, 3/16 in preformed guy grip
- Bottom: preformed grip and heavy thimble on the pin of a **1/2 x 12 in forged, galvanized eye-and-jaw turnbuckle** (2200 lb working load), then a 1/2 in forged shackle: pin through the turnbuckle eye, bow through the anchor eye. Check both fit before ordering all three
- Use rated hardware marked with its size and load. No hardware-store open-hook turnbuckles

**If you use U-bolt clips instead of preformed grips: "never saddle a dead horse."** The saddle goes on the live, loaded side. The U-bolt goes on the dead end, the cut tail. All clips face the same way. For 3/16 in forged clips the published minimum is 2 per end, 3-3/4 in of tail turned back, nuts at 7.5 ft-lb; I'd fit 3. Those figures, and their 80% strength rating, are for wire *rope*, so use preformed grips on EHS strand if you can. Retighten under tension and again after a day. Forged clips only, not cast malleable ones.

**Tensioning** (calm day, pole pinned and guys on)
1. Start with each turnbuckle about 3/4 open and both threads fully engaged through the body ends.
2. Snug all three by hand. Plumb the pole with a level on two sides.
3. Go round A, B, C adding one or two turns at a time. Hold the strand so it doesn't twist.
4. Stop at **350 lbf each** (9% of breaking strength; the standard's range is 7-15%, or 280-600 lbf). All three within 10%: 315 to 385 lbf.
5. Measure it with a tension gauge made for 3/16 in strand. Or hook a come-along and crane scale across the turnbuckle, and read the scale as the turnbuckle just goes slack.
6. Check plumb again. The turnbuckle should finish near half open, with threads visible inside both ends. If it runs out of travel, re-make the strand end.
7. **Safety wire:** run galvanized wire through the eye, the body and the jaw in a figure-eight, and twist it off. It stops the body unscrewing; it isn't a backup for strength. Wire both shackle pins too.

**Recheck** tension, plumb and safety wire after 24 hours, after the first strong wind, monthly while testing, and after heavy rain, drought or frost. Replace any bent turnbuckle or rusted or kinked strand.

In a 100 mph wind the worst guy reaches about **747 lbf**: 5.3x margin on the strand, and a third of the turnbuckle's rating.

### Soil notes
- **Clay** softens when wet, and cracks and shrinks when dry. Test it wet. Re-check guy tension after heavy rain, drought and frost. The helix must sit below frost depth.
- **Sand** loses about half its grip when waterlogged. Don't dig or loosen it; screw straight in. Put an 18 in square steel plate or paver under the base flange, since the pole pushes down with about 990 lbf.
- If an anchor fails the test, use a bigger one (10 in x 66 in or 96 in) or add a second, at least 3 ft away.

### Putting it up
1. **Call 811 first** (free in the US) to mark buried lines. The screw and anchors go about 5 ft down. Keep the pole at least 30 ft from any overhead power line, on every side it could fall.
2. Drive the ground screw plumb. Bolt on `base_plate.dxf` (10 mm) with nuts above and below the flange to level it. The two `base_ear.dxf` ears (8 mm) and a 200 mm back plate are welded on, with four `base_gusset.dxf` gussets (6 mm) outside the ears. Weld the gussets to the ears and plate only, **never to the pole**, or it can't tilt. Bolt up the pole and flange dry first to check wrench room.

   ![base](cad/out/base.png)

   **Removable front gusset** (red): weld `front_web.dxf` to `front_foot.dxf`, and `pole_tab.dxf` to the pole. The gusset then bolts on with two M12 bolts through the tab and two into tapped holes in the base plate. It closes the open side of the hinge box and takes the rattle out.
   - Fit it **last**, after both 16 mm hinge bolts are in and the guys are tensioned. **Take it off first** before lowering. Tag it "REMOVE BEFORE TILTING".
   - It doesn't replace the guys or the lower hinge bolt.
   - Leave 25 mm between the pole and the base plate, and keep the two front flange bolts under 25 mm tall, or the pole's edge hits them as it tilts.
   - Weld the pole tab with the gusset bolted in place, so the holes line up.

3. Drive the three guy anchors, then two temporary ones directly in line with the hinge bolt, one each side. Guy A, opposite the fall side, also anchors the winch.
4. **Pull-test every guy anchor** along its guy line with a come-along and crane scale: **1000 lbf** for 5 minutes. It must not creep.
5. With the pole down on a 2 ft trestle, fit the head. Lock it turned sideways so the brim clears the ground. Shut the gate and leave the rotor shorted.
6. Raise it with an 8 ft gin pole at the base and a hand winch rated 1000 lb or more. The line pull starts at about 355 lbf. **The temporary lines on the hinge axis stop it falling sideways**; the normal guys go slack on the way up and won't. Don't lift it by hand.
7. Pin the lower 16 mm bolt, then tension the guys as set out above. `guy_ring.dxf` (**10 mm**, one piece) is welded to the pole all round, both faces. Slide it on before welding the top collar. Don't drill the pole for a bolt here: this is where it bends most.
8. Cable leaves through a grommeted hole near the base, with a drip loop. Drive a ground rod and bond the pole to it.

Keep everyone **35 ft back** while raising or lowering it, and whenever the rotor is free to turn. Lower it if winds over 55 mph are forecast, or when you'll be away.

## Web page

`http://windlens.local` on your Wi-Fi: live readings, 24 h of charts, faults in plain words. View only.

- The page runs on a **second ESP32 at the mast base**, beside the battery power sensor. The barrel unit only broadcasts its status and accepts no connections, so nothing on the network can move the turbine.
- JSON for Home Assistant: `/api/status` and `/api/history`.
- The last chart plots watts against wind speed. Record a few days with the cone and brim on, then off, to see what the lens really adds.
- Anyone on your Wi-Fi can view it, and there is no password. Don't forward it to the internet.
- Charts restart empty after a power cut. Total energy is saved hourly.

## How it protects itself

Every output off is the safe state, so a power cut, crash or cut cable shuts it down.

1. **Dump load.** The wind charge controller sheds power when the battery is full.
2. **Gate.** Shuts at 13 m/s (29 mph) or 1000 rpm. Reopens after 10 min below 10 m/s.
3. **Rotor short.** Normally-closed relays *in the head* short the three phases, so a break in the mast cable still brakes the rotor.
4. **Trip at 1200 rpm**, battery disconnected or over-voltage, or a failed sensor: gate and brake together, latched until someone presses reset.

The rpm limits are low because the blades below have no published maximum. Raise `rpmClose` and `rpmTrip` in `control.h` only with a real rating in hand. They cap output in strong wind: at 85 rpm per m/s, 1000 rpm is about 12 m/s (26 mph).

### Gate
Seventeen slotted aluminium channel slats on two webbing belts run in side tracks in front of the lip and stow on top of the drum. A torsion spring pulls it **shut**; a winch pulls it open until a latch catches, held by a small electromagnet. The winch then pays its cord back out, and the rotor stays braked until switches prove both steps. Losing power releases the latch.

![gate](cad/out/gate.png)

**Slats.** 40 x 10 x 1.5 mm aluminium channel, 696 mm long (`slat.dxf`). The flat web faces the drum and the legs face the wind. Seven slots in each slat (about 17% open) drain rain and let snow fall through when the gate is stowed on top, and take some load off a shut gate. The rotor is shorted whenever the gate is shut, so the air that leaks through doesn't matter.

**Belts.** Two 1 in polyester webbing belts run across the back of the slats, 300 mm out from the centre each side, with one 3/16 in aluminium rivet and a backing washer per slat. Melt the rivet holes with a hot nail so the webbing can't fray. Use polyester, not nylon, because nylon stretches when wet. The belts are the hinges: they sit on the inside of the bend, so the slats fan open going round it instead of pinching. Leave about 150 mm of belt past the top slat for the winch cord.

**Shoes.** A straight 40 mm slat can't turn a 60 mm radius corner inside a 1/2 in slot: it would need a corner of about 160 mm radius. So the slats stop short of the track, and a printed ASA shoe (`shoe.stl`, 2 per slat, 100% infill) pushes into each channel end, held by one #8 or M4 screw. Only the shoe's rounded 28 x 9 mm head runs in the slot. It turns the corner with about 2.4 mm to spare, and the aluminium never touches the steel.

### Tracks
![track corner](cad/out/track_corner.png)
![track section](cad/out/track_section.png)

Each track is built **from flat stock and welded**, with no bent tube:
- Two **1 in x 18 ga** flats, bent the easy way round the corner, held **1/2 in apart** by a **1/2 in x 18 ga** strip along their outer edges. That makes a U with the slot facing the gate.
- The side strip is straight on the two runs. Bending a 1/2 in strip edgeways round a 60 mm radius would buckle it, so cut the corner piece from 18 ga sheet (`track_arc.dxf`). It also serves as the form: tack it in, then wrap the inner flat round its inside edge and the outer flat round its outside edge, tacking as you go.
- Weld short stitches on the **outside corners only**, and grind off anything that shows inside the slot. Line both inside faces with 1 in UHMW tape.
- The track runs down the front, round the corner and 735 mm back along the top, about 1.6 m per flat.
- It is backed by the **25 mm square tube** frame, all straight pieces: a front post, a top rail, uprights at the saddles and a bottom rail. Where the post meets the rail, a 3 mm `track_gusset.dxf` fills the inside corner and carries the curved part.

At 100 mph the wind puts about 536 N on the shut gate: 16 N per shoe, and only about 31 MPa in the 18 ga flat. The tube frame takes the rest.

### Spring
It works like a garage door, but pulls the gate **down**. A torsion spring sits on a **1 in shaft** under the front of the frame. The shaft runs in two flange bearings on `drum_bracket.dxf` plates (6 mm), with an **8 in (200 mm) cable drum at each end**. A **1/8 in cable** runs from each drum straight up into the bottom of each track to the bottom slat's shoe. Opening the gate pays the cable out and winds the spring. Because both drums are on one shaft, both sides pull equally, and the gate can't rack in its tracks.

Large drums suit a spring that is stronger than this needs. The whole travel is only about 1.1 turns on 200 mm drums, so the pull rises little between shut and open:

| Drum | Travel | Preload | Spring rate needed | Pull when shut / open |
|---|---|---|---|---|
| 150 mm | 1.5 turns | 3 turns | 13 in-lb per turn | 60 / 90 N |
| **200 mm** | **1.1 turns** | **3 turns** | **18 in-lb per turn** | **60 / 82 N** |
| 200 mm | 1.1 turns | 2 turns | 27 in-lb per turn | 60 / 94 N |
| 250 mm | 0.9 turns | 3 turns | 22 in-lb per turn | 60 / 78 N |

- **Get the spring's rate before buying drums.** Garage-door springs are listed by wire size, inside diameter and length, or by "inch-pounds per turn". The drum size follows from that: drum radius = rate x preload turns / 60 N.
- With a 3 N.m winch, keep the spool under 25 mm radius to pull about 95 N. The latch holds about twice the open pull.
- Close early. Sliding friction on the shut gate rises from about 12 N at 15 m/s to 108 N at 45 m/s, and the spring must win at the start of every close.
- **Wind the spring with proper winding bars**, never screwdrivers, and with the gate shut and the cables slack. Even a small torsion spring hurts badly if it gets away.

### Cable twist
The motor is at the mast, not on the tail. A motorised tail only steers while wind is blowing, and can't hold a heading or reliably drive the barrel the long way round. The tail fin stays, fixed, to ease the load on the motor.

- A self-locking worm gearmotor turns the head by chain, following a wind vane.
- A sprung pin locks the head to the mast whenever it isn't turning. Power retracts it.
- A 10-turn potentiometer reads true twist, even after a power cut.
- If following the wind would pass 270°, the head goes the other way round and untwists. In calm it untwists past 180°.
- Backups: limit switches at ±300°, then a steel stop at about ±340°. The cable needs slack for one full turn each way.

### Mast
The lazy Susan carries **weight only**. A **2.5 in Schedule 40** stub (2.875 in OD), 412 mm long, runs 350 mm down from the underside of the deck, inside the mast in two UHMW bushings. It takes the tipping load, about 510 N·m in a 45 m/s (100 mph) wind. Three brackets under the steel disc stop uplift.

**Fitting the stub.** There is only about 2.5 mm between the stub and the mast bore all round, and real pipe varies. Measure both first, grind the weld seam inside the mast smooth over the top 400 mm, and have the bushings cut to about 0.25 mm clearance per side. The stub must turn freely by hand.

**Which lazy Susan.** Its opening must be at least **172 mm (6.8 in)** and its outside about 228 mm (9 in), because the lock pin passes through it. Some 9 in bearings have only a 4.5 in opening and will not fit.

**Top gussets** (orange below, all 6 mm):
- *Barrel side:* the stub is welded to `stub_plate.dxf` (8 mm), which bolts on top of the deck, with four `stub_gusset.dxf` at 45°. Both weld only to the stub and plate. The cable comes out of the stub with about 1.7 in to bend, so leave its edge smooth and bushed.
- *Mast side:* four `mast_gusset.dxf` under the collar, welded to the mast and collar, midway between the disc bolts so a wrench fits. Keep weld spatter out of the mast bore, since the bushings run there.

![top](cad/out/yaw_unit.png)
![deck](cad/out/yaw_top.png)

Maximum mast above the top guy ring, static load only:

| Pipe | Length |
|---|---|
| **3 in Schedule 40 (3.5 in OD)** | **3.1 m (10 ft)** |
| 2.5 in Schedule 40 (2.875 in OD) | 1.7 m (5.6 ft) |
| 2.5 in OD, 0.120 wall | 0.6 m (2 ft) |
| 2.5 in OD fence post, 0.065 wall | 0.2 m: don't |

Buy **pipe**, not tube: "3 in" tube with a 0.120 in wall is weaker than 2.5 in Schedule 40 pipe. The stub fits only Schedule 40. Gusts, vibration and ice aren't included, so have someone qualified check the mast, guys and footing. Don't mount it on a house.

## Build order

1. Measure the drum. Use one that never held anything hazardous; fumes in a drum can explode when cut. Update `sizing.py` and `windlens.scad`.
2. Cut out both ends just inside the rims, leaving the rims for stiffness.
3. Fit the steel bands, then the generator mount. Check tip gap all round with the drum strapped in its saddles.
4. Print 12 lip segments in ASA, standing on the skirt, 4 walls, 30% infill. Try one on the drum first: if the rim is fatter than the wall, change the skirt. Join with 6 mm dowels and ASA slurry, smooth, paint. Leave the slotted screws slightly loose for expansion.
5. Cone: **ten** 10 in × 18 in flashing strips, overlapped. (Eight can't reach round a 29 in opening.) Add the brim in six sectors with splice plates, notched for the tail boom.
6. Build the yaw unit on the bench. The steel disc needs a welded collar no wider than 132 mm; a stock floor flange blocks the lock pin. Pin one chain link to the disc.
7. Weld the gate frame and tracks (see Tracks), rivet the belts, fit the shoes, then the shaft, drums, cables and spring. Add a drain hole at the drum's low point.
8. Find the balance point with everything fitted, then place the saddles.

## Commissioning: in this order, rotor blades OFF until step 5

1. Bench-power the head. Confirm every output is off during reset and with the ESP32 unplugged.
2. Centre the cable and set `POT_CENTRE`. Turn the head by hand and confirm clockwise (from above) reads positive. Set `VANE_ZERO` and `VANE_SIGN`.
3. Trip each limit switch, unplug each sensor, hold the pin. Each must fault.
4. Cut power with the gate open, 20 times. It must shut fully in under 4 s every time, including with about 12 N of drag on the slats. Tune `MAGNET_HOLD`.
5. Fit blades, on the ground and tied down, in light wind. Compare rpm with a handheld tachometer. Test the brake at low rpm, then step up.
6. Pull-test the anchors, then raise it. For the first month set `windClose` to 8 m/s and lower it by hand before storms.

Press E-stop and confirm the rotor has stopped before going near it. Ground the mast for lightning.

## Testing the firmware
```
cd firmware/test
g++ -std=c++17 -I../include test_control.cpp -o /tmp/t && /tmp/t
g++ -std=c++17 -I../include test_base.cpp -o /tmp/t && /tmp/t

cd ..
cp secrets.ini.example secrets.ini       # then put your Wi-Fi name and password in it
pio run -t upload                        # barrel unit, Freenove S3   (classic: -e esp32dev)
pio run -e base_s3 -t upload             # base station, Freenove S3  (classic: -e base_esp32dev)
```

## Future concept: two barrels, twice the diameter
**Not ready to build.** After several months of testing this one, the plan is a 46 in version: two drums opened up and joined around three steel rings, on the same pole with stronger guys and a concrete base. See [`docs/roadmap.md`](docs/roadmap.md).

![concept](cad/out/xl_assembly.png)

## License
MIT, see `LICENSE`. Designed with Claude, Anthropic's AI assistant.

## Sources
- Ohya & Karasudani, *Energies* 2010, 3(4), 634: https://www.mdpi.com/1996-1073/3/4/634
- Starting idea: https://www.youtube.com/watch?v=24RDNfUzL9Q (shows no measured data)
