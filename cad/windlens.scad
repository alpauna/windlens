// WindLens parametric model. mm. Barrel axis = X, wind blows toward +X, Z up.
// Choose a part:  openscad -D 'part="lip_segment"' -o lip.stl windlens.scad
// 3D: assembly, section, gate, track_corner, shoe, lip_segment, yaw_unit, gen_mount, test_stand   2D (export .dxf): yaw_disc, deck, saddle, brim_sector, slat, track_arc, track_gusset, drum_bracket, stop_arm, gen_plate, gen_foot, base_plate, base_ear, base_gusset, pole_tab, front_web, front_foot, mast_gusset, stub_plate, stub_gusset, guy_ring
part = "assembly"; tilt = 0;
gate = 0.0;            // 0 = open (stowed on top), 1 = shut

/* measure your drum */
barrel_od = 590; wall = 9; barrel_l = 889;
/* lens */
half_angle = 11; flare_l = 430; brim_h = 100; sheet = 3;
/* rotor */
tip_gap = 15; rotor_x = barrel_l/3; blades = 5;
/* generator: 150 mm three-phase pancake. Bolt circle is scaled off a product photo: MEASURE IT */
gen_d = 150; gen_l = 67; gen_gap = 32; gen_pcd = 140;
angle_w = 20; angle_t = 3; shim = 4; plate_x = barrel_l/3 + gen_gap + gen_l;
/* printed lip */
lip_n = 12; lip_len = 60; lip_in = 28; lip_out = 14; skirt = 40;
/* yaw */
pivot_x = 455; deck_z = -385; disc_d = 237.5; disc_t = 4; gap = 26; 
// mast: 3 in Schedule 40 pipe. stub: 2.5 in Schedule 40
mast_od = 88.9; mast_id = 77.9; stub_od = 73; stub_id = 62.7; pin_r = 76; stop_r = 56; collar_r = 66; guy_h = 66; base_w = 270;
/* test setup. Ground screw: American Ground Screw Model 3 (76 x 1600) + Model 5 flange (220 dia, 6 x 14 mm on 167 mm) */
mast_l = 4572; guy_z = 4100; guy_r = 3660;   // 15 ft pole, 12 ft to anchors
 flange_pcd = 167; flange_n = 6; pole_gap = 25;   // under the pole, or its edge hits the flange bolts as it tilts
pin_hi = 260; pin_lo = 60; flange_z = 84;   // top of flange: 60 in of the 63 in screw is buried
/* gate */
slat_n = 17; slat_p = 41; slat_l = 696; slat_t = 10; gate_x = -82; bend = 60;
// track: two 1 in x 18 ga flats, 1/2 in apart, closed on the outside by a 1/2 in x 18 ga strip
tk_t = 1.2; tk_w = 25.4; tk_g = 12.7; tk_y = 376;        // tk_y: inner face of the side strip
drum_d = 200; sh_z = deck_z-15-drum_d/2; sh_x = gate_x+drum_d/2;   // torsion shaft under the front, a cable drum each side
shoe_l = 28; shoe_t = 9; shoe_out = 23; belt_y = 300;  // printed end shoes; 1 in belts from belt_y to belt_y+25
frame_x = [pivot_x-170-9-24, pivot_x+170+9];   // outer faces of the two saddles

ri = barrel_od/2 - wall; ro = barrel_od/2;
exit_r = ri + flare_l*tan(half_angle);
tail_z = 440;
$fn = 96;

module ax() rotate([0,90,0]) children();           // local Z -> X
module tube(r1,r2,h) difference(){ cylinder(r=r2,h=h); translate([0,0,-1]) cylinder(r=r1,h=h+2); }

// ---------- lip: elliptical mouth in front of the drum, skirt over the outside ----------
module lip_profile() {
  c = ri + lip_in; n = 24;                          // nose at radius c
  top = lip_out;
  polygon(concat(
    [for (i=[0:n]) let(a=90*i/n) [c - lip_in*cos(a), lip_len*sin(a)]],
    [for (i=[1:n]) let(a=90*i/n) [c + top*sin(a), lip_len*cos(a)]],
    [[ro + 0.5 + 3, -skirt], [ro + 0.5, -skirt], [ro + 0.5, 0]]));
}
module lip_ring(a=360) rotate_extrude(angle=a, $fn=180) lip_profile();
module lip_segment() {
  a = 360/lip_n; c = ri + lip_in;
  difference() {
    lip_ring(a);
    // 6 mm dowels in both end faces
    for (e=[0,a]) rotate([0,0,e]) for (p=[[c-12,14],[c+2,38]])
      translate([p[0],0,p[1]]) rotate([90,0,0]) cylinder(d=6.2,h=30,center=true,$fn=24);
    // skirt screws into the drum, slotted: HDPE moves about 3x more than ASA with temperature
    for (f=[.25,.75]) rotate([0,0,a*f]) translate([ro,0,-skirt/2]) rotate([0,90,0])
      hull() for (s=[-2,2]) translate([0,s,0]) cylinder(d=5.2,h=60,center=true,$fn=24);
  }
}

// ---------- 2D cut parts ----------
module yaw_disc_2d() difference() {                 // 4 mm steel, welded-collar mount (a stock floor flange fouls the pin). #35 chain, 80 links, wraps the rim
  circle(d=disc_d, $fn=240);
  circle(d=stub_od+3);
  for (i=[0:23]) rotate(i*15) translate([pin_r,0]) circle(d=12.5, $fn=32);   // index pin
  for (i=[0:3]) rotate(i*90+7.5) translate([stop_r,0]) circle(d=8.5, $fn=24);   // mast flange; one also takes the fixed stop pin
  for (i=[0:5]) rotate(i*60+7.5) translate([104,0]) circle(d=5.5, $fn=24);  // lazy susan
}
module stop_arm_2d() difference() {                 // 10 mm steel, floats on the stub
  union(){ circle(d=90); translate([0,-8]) square([64,16]); }
  circle(d=stub_od+1.5);
}
module deck_2d() difference() {
  translate([-210,-190]) square([420,380]);
  circle(d=stub_od+1);
  translate([pin_r,0]) circle(d=13);
  translate([0,137.5]) circle(d=22); translate([0,-153]) circle(d=14);   // drive 10T, sensor 20T
  for (a=[45,180,315]) rotate(a) for (y=[-9,9]) translate([145,y]) circle(d=6.5,$fn=24);   // hold-down brackets
  rotate(135) translate([stop_r,0]) circle(d=8.5,$fn=24);                                    // moving stop pin
  for (x=[-87,87], y=[-87,87]) translate([x,y]) circle(d=8.5,$fn=24);                     // stub plate
  for (s=[-170,170], y=[-150,150]) translate([s,y]) circle(d=8.5,$fn=24);
}
// Top joints. Mast side (still): collar under the steel disc. Barrel side (turns): stub through a plate on the deck.
module mast_gusset_2d() polygon([[8,0],[21,0],[21,-10],[6,-90],[0,-90],[0,-8]]);            // 6 mm, 4 off
module stub_gusset_2d() polygon([[8,0],[58,0],[58,8],[8,34],[0,34],[0,8]]);                  // 6 mm, 4 off
module stub_plate_2d() difference() {                // 8 mm steel, on top of the deck
  translate([-102,-102]) square(204);
  circle(d=stub_od+1);
  translate([57,-19]) square([60,38]);               // clears the lock pin solenoid
  for (x=[-87,87], y=[-87,87]) translate([x,y]) circle(d=8.5,$fn=24);
}
module mast_gussets() for (i=[0:3]) rotate(52.5+i*90) translate([mast_od/2,3,-18-gap-disc_t-12]) rotate([90,0,0]) linear_extrude(6) mast_gusset_2d();
module stub_gussets() for (i=[0:3]) rotate(45+i*90) translate([stub_od/2,3,8]) rotate([90,0,0]) linear_extrude(6) stub_gusset_2d();
module saddle_2d() difference() {
  translate([-230,deck_z]) square([460,deck_z*-1-90]);
  circle(r=ro+1.5);
  for (y=[-200,200]) translate([y,deck_z+12]) circle(d=8.5,$fn=24);   // gate cross tube
}
module brim_sector_2d() difference() {              // 6 off, butt joints over splice plates
  intersection(){ difference(){ circle(r=exit_r+brim_h,$fn=240); circle(r=exit_r,$fn=240);} polygon([[0,0],[2000,0],[1000,1732]]); }
  for (a=[4,18,30,42,56]) rotate(a) translate([exit_r+14,0]) circle(d=5.2,$fn=24);
}
module slat_2d() difference() {                     // web of 40x10x1.5 aluminium channel
  square([slat_l,40]);
  for (i=[0:6]) translate([65+i*(slat_l-130-60)/6,14]) hull(){ translate([6,6]) circle(r=6,$fn=24); translate([54,6]) circle(r=6,$fn=24);}
  for (x=[10, slat_l-10]) translate([x,20]) circle(d=4.5,$fn=24);                         // shoe screws
  for (x=[slat_l/2-belt_y-12.5, slat_l/2+belt_y+12.5]) translate([x,20]) circle(d=4.9,$fn=24);  // 3/16 belt rivets
}
// slat in its own frame: length on X, travel on Y, Z+ = web side, toward the drum (and the inside of the bend)
module slat3d() { color("Goldenrod") translate([-slat_l/2,-20,0]) difference() { union() { translate([0,0,3.5]) linear_extrude(1.5) slat_2d(); for (y=[0,38.5]) translate([0,y,-5]) cube([slat_l,1.5,10]); } }
  color("Teal") for (m=[0,1]) mirror([m,0,0]) translate([belt_y,-20.5,5]) cube([25,41,1.5]);        // webbing belt
  color("Ivory") for (m=[0,1]) mirror([m,0,0]) shoe(); }
module shoe() {                                      // print in ASA, 2 off per slat, one #8 or M4 screw each
  translate([slat_l/2,0,0]) rotate([0,90,0]) linear_extrude(shoe_out) hull() for (y=[-1,1]) translate([0,y*(shoe_l-shoe_t)/2]) circle(d=shoe_t,$fn=32);
  difference() { translate([slat_l/2-20,-18,-4.5]) cube([20.01,36,8]); translate([slat_l/2-10,0,-6]) cylinder(d=3.3,h=12,$fn=16); } }
module track_2d() {   // corner piece of the side strip: cut from 18 ga sheet, also the form to wrap the flats round
  difference() { circle(r=bend+tk_g/2,$fn=180); circle(r=bend-tk_g/2,$fn=180); translate([-200,-200]) square([400,200]); translate([-200,-1]) square([200,201]); } }
module track_gusset_2d() polygon([[0,0],[45,0],[0,45]]);   // 3 mm, fills the inside corner of the support tubes

// ---------- assembly bits ----------
module barrel() color("RoyalBlue",0.9) ax() tube(ri,ro,barrel_l);
module lip() color("DarkOrange") rotate([0,-90,0]) lip_ring();
module flare() color("Silver") translate([barrel_l,0,0]) ax() difference() {
  cylinder(r1=ri+2,r2=exit_r+2,h=flare_l); translate([0,0,-.1]) cylinder(r1=ri,r2=exit_r,h=flare_l+.2); }
module brim() color("Gainsboro") translate([barrel_l+flare_l,0,0]) ax() tube(exit_r,exit_r+brim_h,sheet);
module rotor() translate([rotor_x,0,0]) {
  color("DimGray") { ax() cylinder(d=110,h=20,center=true); translate([-8,0,0]) scale([1.1,1,1]) difference(){ sphere(d=gen_d); translate([0,-100,-100]) cube(200); } }
  color("White") for (i=[0:blades-1]) rotate([i*360/blades,0,0])
    hull(){ translate([0,0,45]) rotate([0,0,35]) cube([6,62,1],center=true); translate([0,0,ri-tip_gap-1]) rotate([0,0,72]) cube([4,40,1],center=true); }
  color("WhiteSmoke") { translate([gen_gap,0,0]) ax() cylinder(d=gen_d,h=gen_l); ax() cylinder(d=17,h=gen_gap); }
}
// ---------- generator mount: round plate, four steel angle legs in an X, feet bolted through drum and band ----------
rod_r = 88; front_ring = true;                      // front ring + 4 spacers: only needed if the generator's holes are on its shaft face
module gen_face_2d(hole) difference() {              // slots take bolt circles from 100 to 148 mm, four holes at 90 degrees
  union() { circle(d=gen_d+14); for (i=[0:3]) rotate(22.5+i*90) hull() { translate([rod_r,0]) circle(r=12); translate([60,0]) circle(r=16); } }
  circle(d=hole);
  for (i=[0:3]) rotate(i*90) hull() for (x=[50,74]) translate([x,0]) circle(d=8.5,$fn=24);   // generator
  for (i=[0:3]) rotate(22.5+i*90) translate([rod_r,0]) circle(d=8.5,$fn=24);                 // spacers
}
module gen_plate_2d() difference() {                // 5 mm steel, rear. Hole: wires, bearing cap
  gen_face_2d(44);
  for (i=[0:3]) rotate(45+i*90) for (r=[36,64]) translate([r,0]) circle(d=6.5,$fn=24);                // legs
}
module gen_ring_2d() gen_face_2d(60);               // 5 mm steel, shaft side. Countersink the four spacer holes on the rotor side
module gen_front() translate([plate_x-gen_l,0,0]) ax() {
  color("Orange") translate([0,0,-5]) linear_extrude(5) gen_ring_2d();
  color("Silver") for (i=[0:3]) rotate(22.5+i*90) translate([rod_r,0,0]) cylinder(d=15,h=gen_l,$fn=6);
  color("Black") for (i=[0:3]) rotate(i*90) translate([gen_pcd/2,0,-5-4.4]) cylinder(d=14,h=4.4,$fn=24);
}
module gen_foot_2d() difference() {                 // 4 mm steel, rolled to the drum's inside radius
  translate([-35,-20]) square([70,40]);
  for (y=[-24,24]) translate([y,0]) circle(d=8.5,$fn=24);
}
leg_r0 = 26; leg_r1 = ri - shim - 4;                // leg runs from here to the back of the foot
module gen_leg() difference() {                     // lies along +X, flat leaf on z=0, other leaf pointing downstream (+z)
  union(){ translate([leg_r0,-angle_w/2,0]) cube([leg_r1-leg_r0,angle_w,angle_t]); translate([leg_r0,angle_w/2-angle_t,0]) cube([leg_r1-leg_r0,angle_t,angle_w]); }
  for (r=[36,64]) translate([r,-1.5,-1]) cylinder(d=6.5,h=angle_t+2,$fn=24);
}
module front_ring_off() translate([plate_x,0,0]) ax() { linear_extrude(5) gen_plate_2d(); for (i=[0:3]) rotate(45+i*90) translate([0,0,5]) gen_leg(); }
module gen_mount() { if (front_ring) gen_front(); translate([plate_x,0,0]) ax() {
  color("SteelBlue") linear_extrude(5) gen_plate_2d();
  for (i=[0:3]) rotate(45+i*90) { color("SlateGray") translate([0,0,5]) gen_leg();
    color("SteelBlue") intersection(){ translate([0,0,5-10]) difference(){ cylinder(r=ri-shim,h=40); translate([0,0,-1]) cylinder(r=ri-shim-4,h=42);} translate([0,-35,-20]) cube([400,70,80]); }
    color("Black") for (w=[-24,24]) rotate(w/ri*57.3) translate([ri-shim-12,0,15]) rotate([0,90,0]) cylinder(d=8,h=shim+12+wall+3+8,$fn=24); }
} }
module bands() color("DarkSlateGray") for (x=[plate_x-5, pivot_x+170, 730]) translate([x,0,0]) ax() tube(ro,ro+3,40);
module tail() {
  color("LightSlateGray") translate([715,0,tail_z]) ax() cylinder(d=26,h=1200);
  color("DarkSlateGray") translate([735,-15,ro]) cube([30,30,tail_z-ro]);
  color("Crimson") translate([1640,-2,tail_z-200]) cube([330,4,400]);
}
// slat position along the track: s=0 bottom of opening, climbing, round the bend, back along the top
module on_track(s) {
  zc = 352; bot = -352; up = zc-bot; arc = PI*bend/2;
  if (s < up) translate([gate_x,0,bot+s]) children();
  else if (s < up+arc) translate([gate_x+bend,0,zc]) rotate([0,(s-up)/arc*90,0]) translate([-bend,0,0]) children();
  else translate([gate_x+bend+s-up-arc,0,zc+bend]) rotate([0,90,0]) children();
}
module curtain() for (i=[0:slat_n-1])
  on_track((1-gate)*(slat_n*slat_p+8) + i*slat_p + 20) rotate([90,0,90]) slat3d();
// track pieces as [offset toward the outside of the bend from the slot centre, thickness, y from, y to]
tk_parts = [[-tk_g/2-tk_t, tk_t, tk_y+tk_t-tk_w, tk_y+tk_t], [tk_g/2, tk_t, tk_y+tk_t-tk_w, tk_y+tk_t], [-tk_g/2, tk_g, tk_y, tk_y+tk_t]];
tk_top = 352+bend; tk_run = 735; ty = tk_y+tk_t;   // ty: outside face of the track, where the support tubes sit
module track_side(cut=false) for (k=[0:2]) let(p=tk_parts[k]) if (!(cut && k==1)) {
  translate([gate_x-p[0]-p[1],p[2],deck_z]) cube([p[1],p[3]-p[2],352-deck_z]);
  translate([gate_x+bend,0,352]) rotate([-90,0,0]) rotate([0,0,180]) translate([0,0,p[2]]) rotate_extrude(angle=90) translate([bend+p[0],0]) square([p[1],p[3]-p[2]]);
  translate([gate_x+bend,p[2],tk_top+p[0]]) cube([tk_run,p[3]-p[2],p[1]]); }
module track_frame() {
  translate([gate_x-12.5,ty,deck_z]) cube([25,25,tk_top+12.5-deck_z]);                  // front post
  translate([gate_x-12.5,ty,tk_top-12.5]) cube([bend+tk_run+12.5,25,25]);                // top rail
  translate([gate_x+12.5,ty,tk_top-12.5]) rotate([90,0,0]) rotate([0,0,-90]) translate([0,0,-3]) linear_extrude(3) track_gusset_2d();
  for (x=frame_x) translate([x,ty,deck_z]) cube([24,25,tk_top-12.5-deck_z]);              // uprights
  translate([gate_x-12.5,ty,deck_z]) cube([frame_x[1]-gate_x+24+12.5,25,25]); }           // bottom rail
module drum_bracket_2d() difference() {   // 6 mm, 2 off: welded under the bottom rail, outside the track
  translate([gate_x-12.5,0]) square([drum_d+45, deck_z-(sh_z-drum_d/2-45)]);
  translate([sh_x,deck_z-sh_z]) circle(d=26,$fn=48);
  for (a=[45,135,225,315]) translate([sh_x,deck_z-sh_z]) rotate(a) translate([50.5,0]) circle(d=14,$fn=24); }   // UCF205-16 1 in 4-bolt flange bearing, 71.4 mm bolt square: check yours
module spring_unit() {
  bz = sh_z-drum_d/2-45;                                                                    // lower cross tube
  color("DarkSlateGray") { for (m=[0,1]) mirror([0,m,0]) translate([0,ty+25,deck_z]) rotate([90,0,0]) mirror([0,1,0]) linear_extrude(6) drum_bracket_2d();
    translate([sh_x-12.5,-ty-25,bz]) cube([25,2*ty+50,25]); translate([sh_x-3,-170,bz+25]) cube([6,40,sh_z-bz-35]); }  // spring anchor plate
  color("Silver") translate([sh_x,-ty-60,sh_z]) rotate([-90,0,0]) cylinder(d=25.4,h=2*ty+120);    // 1 in shaft
  color("DimGray") for (m=[0,1]) mirror([0,m,0]) { translate([sh_x,tk_y-20,sh_z]) rotate([-90,0,0]) cylinder(d=drum_d,h=16); translate([sh_x,ty+31,sh_z]) rotate([-90,0,0]) cylinder(d=90,h=22); }
  color("OrangeRed") translate([sh_x,-150,sh_z]) rotate([-90,0,0]) tube(14,26,300);                // torsion spring
  color("Black") for (m=[0,1]) mirror([0,m,0]) translate([gate_x,tk_y-12,sh_z]) cylinder(d=3.2,h=deck_z-sh_z+25); }   // 1/8 in cables into the track
module tracks() { spring_unit(); for (m=[0,1]) mirror([0,m,0]) { color("SlateGray") track_side(); color("DarkSlateGray") track_frame(); }
  // cross tubes, bolted to the saddle faces, carry the whole gate frame
  color("DarkSlateGray") for (x=frame_x) translate([x,-ty,deck_z]) cube([24,2*ty,24]); }
module wind_sensors() translate([650,300,0]) { color("DarkSlateGray") cylinder(d=20,h=760);
  color("Black") translate([0,0,760]) { cylinder(d=40,h=45); for (a=[0,120,240]) rotate(a) translate([55,0,35]) sphere(d=38); translate([0,0,-60]) { translate([-70,-10,0]) cube([150,20,8]); translate([60,-2,0]) cube([60,4,60]);} } }
module yaw_unit() translate([pivot_x,0,deck_z]) {
  color("BurlyWood") translate([0,0,-18]) linear_extrude(18) deck_2d();
  z = -18-gap;
  color("Silver") translate([0,0,-18-gap]) tube(86,114,gap);                       // lazy susan + spacer rings
  color("SteelBlue") translate([0,0,z-disc_t]) linear_extrude(disc_t) yaw_disc_2d();
  color("Black") translate([0,0,z-disc_t/2-4]) tube(disc_d/2,disc_d/2+9,8);          // chain
  color("Red") translate([0,0,z+8]) linear_extrude(10) stop_arm_2d();
  color("Gray") { translate([0,0,-18-350]) tube(stub_id/2,stub_od/2,350+18+8+36); translate([0,0,z-disc_t-12]) tube(mast_id/2,collar_r,12); translate([0,0,z-disc_t-mast_l]) tube(mast_id/2,mast_od/2,mast_l); }
  color("SteelBlue") linear_extrude(8) stub_plate_2d();
  color("DarkOrange") { mast_gussets(); stub_gussets(); }
  color("Green") { translate([0,137.5,z-disc_t/2-3]) cylinder(d=32,h=6); translate([0,137.5,z]) cylinder(d=10,h=gap+18); translate([-30,110,0]) cube([60,60,70]); }
  color("Purple") { translate([0,-153,z-disc_t/2-3]) cylinder(d=62,h=6); translate([0,-153,z]) cylinder(d=6,h=gap+18); translate([0,-153,0]) cylinder(d=24,h=30); }
  color("Gold") translate([pin_r,0,z-disc_t]) { cylinder(d=12,h=70); translate([-15,-15,gap+22]) cube([30,30,38]); }
  color("DarkOrange") for (a=[45,180,315]) rotate(a) { translate([132,-15,z-12]) cube([6,30,gap+12]); translate([132,-15,-18-6]) cube([24,30,6]); translate([106,-15,z-disc_t-9]) cube([32,30,5]); }
}
module cradle() { color("BurlyWood") for (s=[-170,170]) translate([pivot_x+s+9,0,0]) rotate([90,0,-90]) linear_extrude(18) saddle_2d();
  color("DarkOliveGreen") translate([pivot_x-150,-186,deck_z]) cube([110,80,50]); }
module assembly() { barrel(); lip(); flare(); brim(); rotor(); gen_mount(); bands(); tail(); curtain(); tracks(); wind_sensors(); cradle(); yaw_unit(); }

// ---------- tilt-down test stand. Origin = ground at the mast ----------
module base_plate_2d() difference() {               // 10 mm steel, bolts to the ground screw flange
  translate([-base_w/2,-base_w/2]) square(base_w);
  for (y=[-22,22]) translate([-mast_od/2-71,y]) circle(d=10.2,$fn=24);                // tap M12 for the front gusset
  for (i=[0:flange_n-1]) rotate(i*360/flange_n+30) hull() for (d=[-12,12]) translate([flange_pcd/2+d,0]) circle(d=13.5,$fn=24);
}
module base_ear_2d() difference() {                 // 8 mm steel, 2 off, welded upright on the plate
  translate([-48,0]) square([96,300]);
  for (z=[pin_lo,pin_hi]) translate([0,z]) circle(d=16.5,$fn=32);
}
module base_gusset_2d() polygon([[12,0],[70,0],[70,12],[12,150],[0,150],[0,12]]);   // 6 mm steel, 4 off. Clipped corner clears the ear weld
module base_gussets() for (m=[0,1]) mirror([0,m,0]) for (x=[-32,32])                // outside each ear, either side of the bolts
  translate([x-3,mast_od/2+9,10]) rotate([90,0,90]) linear_extrude(6) base_gusset_2d();
// Removable front gusset. 2D parts: X = distance out from the pole's surface, Y = height above the base plate.
module pole_tab_2d() difference() {                  // 8 mm, welded to the pole
  translate([0,60]) square([46,110]);
  for (z=[85,145]) translate([26,z]) circle(d=13,$fn=24);
}
module front_web_2d() difference() {                 // 8 mm, welded upright on the foot
  polygon([[14,10],[81,10],[81,30],[46,170],[8,170],[8,16]]);
  for (z=[85,145]) translate([26,z]) hull() for (d=[-4,4]) translate([0,d]) circle(d=13,$fn=24);
}
module front_foot_2d() difference() {                // 10 mm, two M12 into tapped holes in the base plate
  union() { translate([14,-18]) square([48,36]); translate([62,-36]) square([19,72]); }
  for (y=[-22,22]) translate([71,y]) circle(d=13.5,$fn=24);
}
module on_front() translate([-mast_od/2,0,0]) mirror([1,0,0]) children();
module pole_tab() on_front() translate([0,0,0]) rotate([90,0,0]) linear_extrude(8) pole_tab_2d();
module front_gusset() on_front() { translate([0,8,0]) rotate([90,0,0]) linear_extrude(8) front_web_2d(); linear_extrude(10) front_foot_2d(); }
module guy_ring_2d() difference() {                 // 10 mm steel, one piece, welded to the pole all round, both faces
  circle(d=2*guy_h+34); circle(d=mast_od+1);
  for (a=[0,120,240]) rotate(a) translate([guy_h,0]) circle(d=11,$fn=24);
}
module stand() {
  color("Peru",0.35) translate([0,0,-12]) cylinder(r=guy_r+400,h=10);
  color("Silver") { translate([0,0,-1524]) { cylinder(d1=8,d2=76,h=300); translate([0,0,300]) cylinder(d=76,h=1300); }
    for (i=[0:8]) translate([0,0,-1400+i*90]) cylinder(d=120,h=5); translate([0,0,flange_z-8]) cylinder(d=220,h=8); }
  translate([0,0,flange_z]) { color("SteelBlue") linear_extrude(10) base_plate_2d();
    color("DarkOrange") base_gussets();
    translate([0,0,10]) { color("Crimson") front_gusset(); color("Gray") pole_tab(); color("Black") on_front() for (z=[85,145]) translate([26,0,z]) rotate([90,0,0]) cylinder(d=12,h=44,center=true,$fn=24); }
    color("SlateGray") for (y=[-mast_od/2-1-8, mast_od/2+1]) translate([0,y+8,10]) rotate([90,0,0]) linear_extrude(8) base_ear_2d();
    color("SlateGray") translate([48,-mast_od/2-9,10]) cube([6,mast_od+18,200]);           // back plate; mast tilts over this side
    color("Black") for (z=[pin_lo,pin_hi]) translate([0,70,10+z]) rotate([90,0,0]) cylinder(d=16,h=140); }
  color("DarkOrange") translate([0,0,flange_z+10+pole_gap+1524-52]) tube(mast_od/2,53,108);   // welded pipe coupling, 5 ft piece below
  color("SteelBlue") translate([0,0,guy_z]) linear_extrude(10) rotate(60) guy_ring_2d();
  color("Black") for (a=[60,180,300]) rotate(a) hull() { translate([guy_h,0,guy_z]) sphere(d=12,$fn=8); translate([guy_r,0,0]) sphere(d=12,$fn=8); }
  color("Silver") for (a=[60,180,300]) rotate(a) translate([guy_r,0,0]) rotate([0,-41,0]) { translate([0,0,-1600]) cylinder(d=25.4,h=1676); translate([0,0,-1540]) cylinder(d=203,h=8); }
}
module test_stand() { stand(); translate([-pivot_x,0,flange_z+10+pole_gap+mast_l-(deck_z-18-gap-disc_t)]) assembly(); }

if (part=="assembly") assembly();
else if (part=="test_stand") test_stand();
else if (part=="base_plate") base_plate_2d();
else if (part=="base_ear") base_ear_2d();
else if (part=="guy_ring") guy_ring_2d();
else if (part=="chk_tilt") intersection() {   // front gusset off, lower bolt out. -D tilt=0..90
  translate([0,0,flange_z+10+pin_hi]) rotate([0,tilt,0]) translate([0,0,-pin_hi]) { translate([0,0,pole_gap]) tube(mast_id/2,mast_od/2,900); pole_tab(); }
  translate([0,0,flange_z]) { linear_extrude(10) base_plate_2d(); base_gussets(); for (y=[-mast_od/2-1-8, mast_od/2+1]) translate([0,y+8,10]) rotate([90,0,0]) linear_extrude(8) base_ear_2d();
    translate([48,-mast_od/2-9,10]) cube([6,mast_od+18,200]); for (i=[0:5]) rotate(i*60+30) translate([flange_pcd/2,0,10]) cylinder(d=24,h=25); } }
else if (part=="chk_base") intersection() { translate([0,0,flange_z]) for (i=[0:5]) rotate(i*60+30) translate([flange_pcd/2,0,10.01]) cylinder(d=27,h=60);   // 19 mm socket
  translate([0,0,flange_z]) { base_gussets(); translate([0,0,10]) { front_gusset(); pole_tab(); } for (y=[-mast_od/2-1-8, mast_od/2+1]) translate([0,y+8,10]) rotate([90,0,0]) linear_extrude(8) base_ear_2d(); translate([48,-mast_od/2-9,10]) cube([6,mast_od+18,200]); } }
else if (part=="chk_head_pin") intersection() { translate([pin_r,0,-18-gap-disc_t-30]) { cylinder(d=12,h=100); translate([-15,-15,gap+52]) cube([30,30,38]); }
  union() { translate([0,0,-18-gap]) tube(86,114,gap); translate([0,0,-18-gap-disc_t-12]) tube(mast_id/2,collar_r,12); mast_gussets(); stub_gussets(); linear_extrude(8) stub_plate_2d(); translate([0,0,-18]) linear_extrude(18) deck_2d(); translate([0,0,-18-gap-disc_t]) linear_extrude(disc_t) yaw_disc_2d(); translate([0,0,-18-gap+8]) linear_extrude(10) rotate(180) stop_arm_2d(); } }
else if (part=="chk_stop") intersection() { translate([0,0,-18-gap+8]) linear_extrude(10) circle(d=90); for (a=[0:30:330]) rotate(a) translate([stop_r,0,-18-gap]) cylinder(d=8,h=gap); }
else if (part=="chk_wrench") intersection() { for (i=[0:3]) rotate(i*90+7.5) translate([stop_r,0,-18-gap-disc_t-12-40]) cylinder(d=19,h=40); union() { mast_gussets(); translate([0,0,-700]) cylinder(d=mast_od,h=700); } }
else if (part=="mast_gusset") mast_gusset_2d();
else if (part=="stub_plate") stub_plate_2d();
else if (part=="stub_gusset") stub_gusset_2d();
else if (part=="base_gusset") base_gusset_2d();
else if (part=="pole_tab") pole_tab_2d();
else if (part=="front_web") front_web_2d();
else if (part=="front_foot") front_foot_2d();
else if (part=="base") intersection() { union() { stand(); color("Gray") translate([0,0,flange_z+10+pole_gap]) tube(mast_id/2,mast_od/2,500); } translate([0,0,250]) cube([300,300,420],center=true); }
else if (part=="section") { difference(){ union(){barrel(); lip(); flare(); brim();} translate([-500,-2000,-1000]) cube([3000,2000,2000]); } rotor(); gen_mount(); tail(); curtain(); cradle(); yaw_unit(); }
else if (part=="lip_segment") lip_segment();
else if (part=="yaw_unit") translate([-pivot_x,0,-deck_z]) yaw_unit();
else if (part=="gen_mount") { gen_mount(); rotor(); %translate([rotor_x+20,0,0]) ax() tube(ri,ro,140); }
else if (part=="gen_plate") gen_plate_2d();
else if (part=="gen_foot") gen_foot_2d();
else if (part=="gen_ring") gen_ring_2d();
else if (part=="chk_front_rotor") intersection() { gen_front(); rotor(); }
else if (part=="chk_front_legs") intersection() { gen_front(); translate([.01,0,0]) { front_ring_off(); } }
else if (part=="yaw_disc") yaw_disc_2d();
else if (part=="stop_arm") stop_arm_2d();
else if (part=="deck") deck_2d();
else if (part=="saddle") saddle_2d();
else if (part=="brim_sector") brim_sector_2d();
else if (part=="slat") slat_2d();
else if (part=="track_arc") track_2d();
else if (part=="drum_bracket") drum_bracket_2d();
else if (part=="track_gusset") track_gusset_2d();
else if (part=="shoe") translate([-slat_l/2,0,0]) shoe();
else if (part=="gate") { curtain(); tracks(); %barrel(); }
else if (part=="gate_rear") { curtain(); tracks(); }
else if (part=="track_corner") intersection() { union() { curtain(); for (m=[0,1]) mirror([0,m,0]) { color("SlateGray") track_side(true); color("DarkSlateGray") track_frame(); } }
  translate([gate_x-60,240,240]) cube([260,200,260]); }
else if (part=="chk_gate") intersection() { curtain(); union() { for (m=[0,1]) mirror([0,m,0]) { track_side(); track_frame(); } barrel(); lip(); bands(); cradle(); wind_sensors(); gen_mount(); } }

echo(leg_length=leg_r1-leg_r0, plate_behind_front=plate_x, blockage_pct=100*4*angle_w*(ri-gen_d/2)/(PI*(ri*ri-gen_d*gen_d/4)));
