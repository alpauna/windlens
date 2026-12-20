# Parts

Only the generator's price was checked. Choose the generator and rotor first, since everything else fits around them.

**Turbine** (details and checks in the README)
- Three-phase permanent magnet generator, white 150 mm pancake type, 12 V / 200 W / 750 rpm (**not** the 24 V version). Sources: [TVC-Mall](https://www.tvcmall.com/details/permanent-magnet-generator-12v-24v-100w-200w-high-efficiency-3-phase-electric-ac-alternator-200w-12v-skuc0014543c.html), [Walmart](https://www.walmart.com/ip/Permanent-magnet-generator-200W-low-speed-12V-3-phase-gearless-permanent-AC-generator-suitable-household-wind-turbines-water-turbines-easy-carry-Can/20229709618) (specs unconfirmed)
- For the drill test: three-phase bridge rectifier, 35 A / 100 V or more, and a tachometer
- 5-blade nylon set with a hub to fit its shaft, trimmed to 542 mm across, balanced
- Mount: 5 mm rear plate (`gen_plate.dxf`); for shaft-side holes also the 5 mm front ring (`gen_ring.dxf`), four M8 female threaded spacers cut to the generator depth (67 mm), four M8 countersunk and four M8 hex screws; four 252 mm legs of 20 x 20 x 3 steel angle, four feet (`gen_foot.dxf`), M8 and M6 stainless bolts with lock nuts

**Test setup**
- 2.5 in Schedule 40 **black** pipe (2.875 in OD), threaded: one 10 ft and one 5 ft piece, plus one weldable steel coupling
- Ground screw: American Ground Screw Model 3, 3 x 63 in (IM3316) + Model 5 flange, 3 in (IF53) + three set bolts; six M12 bolts, 12 nuts; 18 in square plate or paver under it in sand
- Three 8 in helix x 66 in x 1 in rod guy anchors, galvanized (or Chance PS816); two 6 in x 48 in anchors for the temporary raising lines
- `base_plate.dxf` (10 mm), two `base_ear.dxf` (8 mm), four `base_gusset.dxf` (6 mm), removable front gusset: `front_web.dxf` (8 mm), `front_foot.dxf` (10 mm), `pole_tab.dxf` (8 mm), four M12 bolts, one 6 x 91 x 200 mm back plate, `guy_ring.dxf` (10 mm, three pieces); two 16 mm bolts
- Guys: 60 ft of 3/16 in EHS 1x7 guy strand; six 3/16 in preformed guy grips; six heavy thimbles to suit; three 1/2 x 12 in eye-and-jaw forged turnbuckles; three 5/16 in and three 1/2 in forged shackles; galvanized safety wire; tension gauge or crane scale. Rope and clips for two side lines
- Pole gussets: three 1-1/2 x 1-1/2 x 1/4 in steel tees, 7.1 ft each (needed later for the larger turbine)
- 8 ft gin pole, hand winch (1000 lb or more), come-along, crane scale, ground rod

**Lens**
- 55 gal closed-head HDPE drum, food grade
- ASA filament, about 2.5 kg; 6 mm dowels; stainless screws and large washers
- 10 in aluminium flashing, 16 ft or more; 3 mm aluminium composite sheet for the brim; rivets
- Three 40 mm steel bands

**Gate**
- 17 slats: 40 x 10 x 1.5 mm aluminium channel, 740 mm long, slotted (`slat.dxf`)
- U-channel with UHMW liner for tracks; 25 mm square tube frame; two polyester webbing belts
- Constant-force springs, 60 N total or more when shut
- 12 V winch gearmotor, about 3 N.m; cord; spool with a paid-out switch
- 12 V electromagnet, about 25 N, on a lever latch of about 8:1

**Yaw and mast**
- 412 mm of 2 in Schedule 40 for the stub; UHMW bushings; `stub_plate.dxf` (8 mm), four `stub_gusset.dxf` and four `mast_gusset.dxf` (6 mm)
- 9 in lazy Susan bearing, aluminium or stainless; spacer rings
- Steel disc (`yaw_disc.dxf`, 4 mm); stop arm (`stop_arm.dxf`, 10 mm); welded collar; three hold-down brackets
- #35 chain: 80 links round the disc; 10-tooth drive and 20-tooth sensor sprockets
- 12 V worm gearmotor, 5-6 rpm, 6 N.m or more, through a torque limiter
- 12 mm sprung pin with 12 V pull solenoid and a retracted switch
- 18 mm marine plywood or 10 mm HDPE: deck and two saddles
- 25 mm tube and 330 x 400 mm aluminium sheet for the tail

**Electrical**
- 12 V wind charge controller **with dump load**; battery; fuses; E-stop
- Freenove ESP32-S3 WROOM or a classic ESP32 dev board, ADS1115, AS5600 and magnet, 10-turn 10k pot
- Two PWM+DIR motor drivers; three logic-level MOSFET switches; two 12 V automotive relays with NC contacts
- Base station: second ESP32, INA226 board, 50 A / 75 mV shunt, small fuses
- Hall sensor and two magnets, cup anemometer, limit switches, IP65 box, cable glands
