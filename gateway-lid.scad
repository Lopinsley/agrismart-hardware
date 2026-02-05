// AgriSmart Gateway - COUVERCLE SEUL
// À exporter séparément pour impression

/* [Dimensions - doivent correspondre au boîtier] */
inner_length = 114;
inner_width = 74;
wall = 3;
outer_length = inner_length + 2*wall;
outer_width = inner_width + 2*wall;

lid_lip = 2;
lid_tolerance = 0.3;

antenna_hole_diameter = 6.5;

$fn = 50;

module rounded_box(l, w, h, r=3) {
    hull() {
        for (x = [r, l-r]) {
            for (y = [r, w-r]) {
                translate([x, y, 0])
                    cylinder(h=h, r=r);
            }
        }
    }
}

module lid() {
    lid_inner_length = inner_length + lid_lip - lid_tolerance*2;
    lid_inner_width = inner_width + lid_lip - lid_tolerance*2;
    
    difference() {
        union() {
            // Dessus du couvercle
            rounded_box(outer_length, outer_width, wall, r=5);
            
            // Lèvre d'emboîtement
            translate([wall - lid_lip/2 + lid_tolerance, 
                       wall - lid_lip/2 + lid_tolerance, 
                       -lid_lip + 0.01])
                rounded_box(lid_inner_length, lid_inner_width, lid_lip, r=2);
        }
        
        // Trous antennes (LoRa + GSM)
        translate([outer_length/4, outer_width/2, -lid_lip - 1])
            cylinder(d=antenna_hole_diameter, h=wall + lid_lip + 2);
        translate([outer_length*3/4, outer_width/2, -lid_lip - 1])
            cylinder(d=antenna_hole_diameter, h=wall + lid_lip + 2);
        
        // Ventilation sur le dessus
        for (i = [0 : 3]) {
            translate([outer_length/2 - 20 + i*12, outer_width - 15, -lid_lip - 1])
                hull() {
                    cylinder(d=2, h=wall + lid_lip + 2);
                    translate([0, 8, 0]) cylinder(d=2, h=wall + lid_lip + 2);
                }
        }
    }
}

// Rendu orienté pour impression (face plate vers le bas)
rotate([180, 0, 0])
    translate([0, 0, -wall])
        lid();
