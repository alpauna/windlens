// WindLens XL: FUTURE CONCEPT, not ready to build. parts: assembly, frame, pole_top, xl_base
// two drums slit, opened and joined round three steel rings. mm. Axis = X, wind toward +X.
part="assembly"; $fn=160;
id=1161; wall=9; L=800; gap=12; bar_t=6.35; bar_w=38; rotor_x=270; mid_x=385; tip=20;
half=11; fl=600; brim=115; ex=id+2*fl*tan(half); ro=id/2+wall;
module ax() rotate([0,90,0]) children();
module tube(r1,r2,h) difference(){ cylinder(r=r2,h=h); translate([0,0,-1]) cylinder(r=r1,h=h+2); }
module ring(x,c="Orange") color(c) translate([x,0,0]) ax() tube(id/2-bar_t,id/2,bar_w);
module half_shell(s) ax() difference(){ tube(id/2,ro,L); translate([-1000,s>0?-2000+gap/2:-gap/2,-1]) cube([2000,2000,L+2]); }
module stringer(a) color("DimGray") rotate([a,0,0]) translate([0,-20,ro]) difference(){ cube([L,40,40]); translate([-1,4,4]) cube([L+2,40,40]); }
module rotor() translate([rotor_x,0,0]) { color("DimGray"){ ax() cylinder(d=160,h=30,center=true); difference(){ translate([-12,0,0]) sphere(d=150); translate([15,-100,-100]) cube(200); }}
 color("White") for(i=[0:4]) rotate([i*72,0,0]) hull(){ translate([0,0,70]) rotate([0,0,35]) cube([6,95,1],center=true); translate([0,0,id/2-tip-1]) rotate([0,0,75]) cube([4,55,1],center=true);} }
module gen() { color("WhiteSmoke") translate([rotor_x+35,0,0]) ax() cylinder(d=210,h=80); color("SteelBlue") translate([mid_x,0,0]) ax() cylinder(d=230,h=6);
 color("SlateGray") for(a=[45:90:315]) rotate([a,0,0]) translate([mid_x+6,-16,60]) difference(){ cube([32,32,id/2-bar_t-60]); translate([4,4,-1]) cube([40,40,1000]); } }
module shell(){ color("RoyalBlue",.95) half_shell(1); color("CornflowerBlue",.95) half_shell(-1); }
module lip() color("DarkOrange") ax() rotate_extrude() translate([id/2+12,0]) difference(){ scale([1,1.5]) circle(r=45); translate([-100,0]) square([200,100]); }
module flare() color("Silver") translate([L,0,0]) ax() difference(){ cylinder(r1=id/2+2,r2=ex/2+2,h=fl); translate([0,0,-.1]) cylinder(r1=id/2,r2=ex/2,h=fl+.2);}
module brimd() color("Gainsboro") translate([L+fl,0,0]) ax() tube(ex/2,ex/2+brim,3);
module frame(){ ring(0); ring(mid_x-bar_w/2+20); ring(L-bar_w); for(a=[0:60:300]) stringer(a+90); }
if(part=="assembly"){ shell(); frame(); rotor(); gen(); lip(); flare(); brimd(); }
else if(part=="frame"){ frame(); rotor(); gen(); color("RoyalBlue") half_shell(-1); }
else if(part=="chk") intersection(){ rotor(); union(){ gen(); frame(); shell(); } }

// ---- 15 ft x 2.5 in pole with three long I-gussets (1-1/2 x 1-1/2 x 1/4 in steel tee, stem to the pole), from 2.30 m up to 110 mm below the top ----
pole_od=73; bar_h=38.1; bar_lo=2300; bar_hi=4462; guy_z=4100; guy_h=58;
module xl_ring_2d() difference(){ union(){ circle(d=pole_od+30); for(a=[60,180,300]) rotate(a) hull(){ circle(r=30); translate([guy_h,0]) circle(r=17);} }
  circle(d=pole_od+.6); for(a=[60,180,300]) rotate(a) translate([guy_h,0]) circle(d=11);
  for(a=[0:120:240]) rotate(a) { translate([0,-3.5]) square([120,7]); translate([pole_od/2+bar_h-7,-20]) square([60,40]); } }   // slots: tees run straight through
module bars() for(a=[0:120:240]) rotate(a) {
  translate([pole_od/2,3.175,0]) rotate([90,0,0]) linear_extrude(6.35) polygon([[0,bar_lo],[4,bar_lo],[bar_h,bar_lo+150],[bar_h,bar_hi-60],[4,bar_hi],[0,bar_hi]]);
  translate([pole_od/2+bar_h-6.35,0,0]) rotate([90,0,90]) linear_extrude(6.35) polygon([[-6,bar_lo+150],[6,bar_lo+150],[19,bar_lo+220],[19,bar_hi-100],[6,bar_hi-60],[-6,bar_hi-60],[-19,bar_hi-100],[-19,bar_lo+220]]); }
module guys_() for(a=[60,180,300]) rotate(a) translate([guy_h,0,guy_z-4]) rotate([0,180-41,0]) cylinder(d=30,h=150,$fn=24);
module pole() tube(pole_od/2-5.16,pole_od/2,4572);
if(part=="pole_top"){ color("Silver") pole(); color("Orange") bars(); color("SteelBlue") translate([0,0,guy_z-5]) linear_extrude(10) xl_ring_2d();
  color("Black") for(a=[60,180,300]) rotate(a) translate([guy_h,0,guy_z-8]) rotate([0,180-41,0]) cylinder(d=6.35,h=1500,$fn=16); }
else if(part=="chk_bars") intersection(){ bars(); union(){ guys_(); translate([0,0,guy_z-5]) linear_extrude(10) xl_ring_2d(); } }
else if(part=="guy_ring_xl") xl_ring_2d();

// ---- required concrete base, sized by soil (docs/roadmap.md). Shown: side x deep, 4 in above ground ----
bs=762; bd=1067;
module rebar() { for(x=[-1,1],y=[-1,1]) translate([x*(bs/2-90),y*(bs/2-90),-bd+80]) cylinder(d=12.7,h=bd-30); for(z=[-bd+110:300:30]) translate([0,0,z]) difference(){ cube([bs-160,bs-160,10],center=true); cube([bs-184,bs-184,12],center=true);} }
if(part=="xl_base"){ color("Sienna") rebar();
  for(i=[0:5]) rotate(i*60+30) translate([83.5,0,-210]) { color("Silver") cylinder(d=12.7,h=375,$fn=24); color("Black") cylinder(d=38,h=10,$fn=24); }
  color("SteelBlue") translate([-120,-120,127]) cube([240,240,10]); color("Silver") translate([0,0,162]) tube(pole_od/2-5.16,pole_od/2,450);
  color("LightGray",.3) translate([-bs/2,-bs/2,-bd]) cube([bs,bs,bd+102]); }
