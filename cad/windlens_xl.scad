// WindLens XL: FUTURE CONCEPT, not ready to build. parts: assembly, frame, xl_base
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

pole_od=88.9; pole_id=77.9;   // same 15 ft, 3 in Schedule 40 pole as the small turbine (windlens.scad has its ring and base)
// ---- required concrete base, sized by soil (docs/roadmap.md). Shown: side x deep, 4 in above ground ----
bs=762; bd=1067;
module rebar() { for(x=[-1,1],y=[-1,1]) translate([x*(bs/2-90),y*(bs/2-90),-bd+80]) cylinder(d=12.7,h=bd-30); for(z=[-bd+110:300:30]) translate([0,0,z]) difference(){ cube([bs-160,bs-160,10],center=true); cube([bs-184,bs-184,12],center=true);} }
if(part=="xl_base"){ color("Sienna") rebar();
  for(i=[0:5]) rotate(i*60+30) translate([83.5,0,-210]) { color("Silver") cylinder(d=12.7,h=375,$fn=24); color("Black") cylinder(d=38,h=10,$fn=24); }
  color("SteelBlue") translate([-135,-135,127]) cube([270,270,10]); color("Silver") translate([0,0,162]) tube(pole_id/2,pole_od/2,450);
  color("LightGray",.3) translate([-bs/2,-bs/2,-bd]) cube([bs,bs,bd+102]); }
