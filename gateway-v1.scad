// AgriSmart Gateway Enclosure V1
// Boîtier pour ESP32 LoRa + SIM800L + Batterie LiPo
// Fixation poteau incluse
// Dimensions externes: 120 x 80 x 45mm

/* [Dimensions principales] */
// Dimensions internes
inner_length = 114;  // X
inner_width = 74;    // Y
inner_height = 40;   // Z

// Épaisseur parois
wall = 3;

// Dimensions externes calculées
outer_length = inner_length + 2*wall;  // 120mm
outer_width = inner_width + 2*wall;    // 80mm
outer_height = inner_height + wall;    // 43mm (sans couvercle)

/* [Couvercle] */
lid_height = 5;
lid_tolerance = 0.3;
lid_lip = 2;  // Lèvre d'emboîtement

/* [Fixation poteau] */
pole_bracket_width = 25;
pole_bracket_height = 60;
pole_bracket_thickness = 4;
pole_hole_diameter = 6;  // Pour colliers ou vis
pole_hole_spacing = 40;

/* [Ouvertures] */
// USB (côté court)
usb_width = 12;
usb_height = 8;
usb_z_offset = 5;

// Passe-câbles capteurs (côté long)
cable_hole_diameter = 8;
cable_holes_count = 3;
cable_holes_spacing = 25;

// Trous antennes (dessus couvercle)
antenna_hole_diameter = 6.5;  // Pour SMA
antenna_spacing = 40;

// Ventilation
vent_slot_width = 2;
vent_slot_length = 15;
vent_count = 5;

/* [Supports internes] */
pcb_standoff_height = 5;
pcb_standoff_diameter = 6;
pcb_hole_diameter = 2.5;  // Pour vis M2.5

// Positions ESP32 (environ 50x25mm)
esp32_standoffs = [
    [15, 15],
    [15, 40],
    [55, 15],
    [55, 40]
];

// Positions SIM800L (environ 25x23mm)
sim800_standoffs = [
    [75, 20],
    [75, 40],
    [95, 20],
    [95, 40]
];

/* [Rendu] */
$fn = 50;

// ============================================
// MODULES
// ============================================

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

module box_base() {
    difference() {
        // Coque externe
        rounded_box(outer_length, outer_width, outer_height, r=5);
        
        // Évidement interne
        translate([wall, wall, wall])
            rounded_box(inner_length, inner_width, inner_height + 10, r=3);
        
        // Rebord pour couvercle (lèvre)
        translate([wall - lid_lip/2, wall - lid_lip/2, outer_height - lid_lip])
            rounded_box(inner_length + lid_lip, inner_width + lid_lip, lid_lip + 10, r=3);
        
        // Port USB (face avant Y=0)
        translate([outer_length/2 - usb_width/2, -1, wall + usb_z_offset])
            cube([usb_width, wall + 2, usb_height]);
        
        // Passe-câbles capteurs (face arrière Y=outer_width)
        for (i = [0 : cable_holes_count - 1]) {
            translate([outer_length/2 + (i - 1) * cable_holes_spacing, 
                       outer_width - wall/2, 
                       outer_height/2])
                rotate([90, 0, 0])
                    cylinder(d=cable_hole_diameter, h=wall + 2, center=true);
        }
        
        // Ventilation (face latérale X=0)
        for (i = [0 : vent_count - 1]) {
            translate([-1, outer_width/2 - (vent_count-1)*5 + i*10, outer_height/2])
                rotate([0, 90, 0])
                    hull() {
                        cylinder(d=vent_slot_width, h=wall + 2);
                        translate([vent_slot_length, 0, 0])
                            cylinder(d=vent_slot_width, h=wall + 2);
                    }
        }
    }
}

module pcb_standoff(pos) {
    translate([wall + pos[0], wall + pos[1], wall]) {
        difference() {
            cylinder(d=pcb_standoff_diameter, h=pcb_standoff_height);
            translate([0, 0, -1])
                cylinder(d=pcb_hole_diameter, h=pcb_standoff_height + 2);
        }
    }
}

module standoffs() {
    // Standoffs ESP32
    for (pos = esp32_standoffs) {
        pcb_standoff(pos);
    }
    
    // Standoffs SIM800L
    for (pos = sim800_standoffs) {
        pcb_standoff(pos);
    }
}

module pole_bracket() {
    difference() {
        // Plaque de fixation
        translate([outer_length, (outer_width - pole_bracket_width)/2, 0])
            cube([pole_bracket_thickness, pole_bracket_width, pole_bracket_height]);
        
        // Trous pour colliers/vis (haut et bas)
        translate([outer_length - 1, outer_width/2, pole_bracket_height - 10]) 
            rotate([0, 90, 0])
                cylinder(d=pole_hole_diameter, h=pole_bracket_thickness + 2);
        
        translate([outer_length - 1, outer_width/2, 10]) 
            rotate([0, 90, 0])
                cylinder(d=pole_hole_diameter, h=pole_bracket_thickness + 2);
        
        // Fente pour sangle/collier large
        translate([outer_length - 1, outer_width/2, pole_bracket_height/2])
            rotate([0, 90, 0])
                hull() {
                    translate([0, -8, 0]) cylinder(d=4, h=pole_bracket_thickness + 2);
                    translate([0, 8, 0]) cylinder(d=4, h=pole_bracket_thickness + 2);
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
        
        // Trous antennes
        translate([outer_length/4, outer_width/2, -1])
            cylinder(d=antenna_hole_diameter, h=wall + 2);
        translate([outer_length*3/4, outer_width/2, -1])
            cylinder(d=antenna_hole_diameter, h=wall + 2);
        
        // Ventilation sur le dessus
        for (i = [0 : 3]) {
            translate([outer_length/2 - 20 + i*12, outer_width - 15, -1])
                hull() {
                    cylinder(d=2, h=wall + 2);
                    translate([0, 8, 0]) cylinder(d=2, h=wall + 2);
                }
        }
    }
}

// ============================================
// ASSEMBLAGE
// ============================================

// Boîtier principal
module main_enclosure() {
    box_base();
    standoffs();
    pole_bracket();
}

// Pour export STL séparé
// Décommenter ce que tu veux exporter:

// BOITIER (base + supports + fixation poteau)
main_enclosure();

// COUVERCLE (à imprimer séparément)
// Décalé pour visualisation
translate([0, outer_width + 20, lid_height])
    rotate([180, 0, 0])
        lid();

// ============================================
// POUR EXPORT STL
// ============================================
// 1. Commenter tout sauf main_enclosure() → exporter "gateway-base.stl"
// 2. Commenter tout sauf lid() → exporter "gateway-lid.stl"
