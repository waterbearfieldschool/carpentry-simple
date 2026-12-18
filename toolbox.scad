// Carpenter's toolbox, adapted from a 1x8 plan to 1x6 lumber.
// All dimensions are in inches.
//
// Pick a view in the Customizer, or on the command line:
//   openscad -D 'view="exploded"' toolbox.scad
// ./render.sh regenerates every image. 1x8/toolbox-1x8.scad reuses this
// model with the book's original 1x8 dimensions.

/* [View] */
view = "assembled"; // [assembled, exploded, cutplan, sheet]
show_dims = true;
bw = false;         // line-art style for black and white printing

/* [Lumber - measure your actual board] */
lumber    = "1x6";  // board name, used in labels
board_w   = 5.5;    // actual width of the 1x6
board_t   = 0.75;   // actual thickness of the 1x6
stock_len = 96;     // length of the board you are cutting
kerf      = 0.125;  // width of one saw cut

/* [Box] */
box_len       = 24;    // overall length (= side length)
end_h         = 12;    // overall height of the end pieces
shoulder_gap  = 0.25;  // how far the end's shoulder sits above the side
flat_w        = 2;     // flat left at the top of the end
hole_drop     = 1;     // hole center, down from the top of the end
handle_d      = 1;     // dowel diameter

/* [Nails] */
nail_edge = 0.375;     // nail distance from edges
nail_low  = 1;         // lowest side-into-end nail, raised to miss the end nails
nail_len  = 2;         // 6d finishing nail
nail_d    = 0.1;

/* [Hidden] */
$fn = 48;

// ---------- derived dimensions ----------
shoulder_h = board_w + shoulder_gap;
taper_h    = end_h - shoulder_h;   // corner mark: distance down from the top of the end
corner_in  = (board_w - flat_w) / 2;
bottom_len = box_len - 2 * board_t;
box_w      = board_w + 2 * board_t;
hole_z     = end_h - hole_drop;

// [label, length] in the book's order, measured from the right-hand end
cuts = [["BOTTOM", bottom_len], ["SIDE", box_len], ["SIDE", box_len],
        ["END", end_h], ["END", end_h]];
function used(n) = n == 0 ? 0 : used(n - 1) + cuts[n - 1][1] + kerf;
waste = stock_len - used(len(cuts));

assert(taper_h > hole_drop, "end_h is too short for this board width");
assert(corner_in > 0, "flat_w must be smaller than board_w");
assert(waste >= 0, "stock_len is too short for all five pieces");

// ---------- text helpers ----------
function gcd(a, b) = b == 0 ? a : gcd(b, a % b);
function frac(x) =
    let (n = round(x * 16), w = floor(n / 16), r = n % 16, g = gcd(r, 16))
    r == 0 ? str(w) : str(w == 0 ? "" : str(w, "-"), r / g, "/", 16 / g);
function inch(x) = str(frac(x), "\"");
// text-size multiples from an upright dimension line to the center of its label
function side_gap(x) = 0.6 + 0.27 * len(inch(x));

echo(str("SIDE    x2  ", inch(board_w), " x ", inch(box_len)));
echo(str("BOTTOM  x1  ", inch(board_w), " x ", inch(bottom_len)));
echo(str("END     x2  ", inch(board_w), " x ", inch(end_h),
         "  (corner marks ", inch(corner_in), " in, ", inch(taper_h), " down)"));
echo(str("HANDLE  x1  ", inch(handle_d), " dowel x ", inch(box_len)));
echo(str("Left over from ", inch(stock_len), " board: ", inch(waste)));

// ---------- style ----------
font_r = "Liberation Sans:style=Regular";
font_b = "Liberation Sans:style=Bold";
ink    = bw ? [0, 0, 0] : [0.13, 0.13, 0.15];
dimc   = bw ? [0, 0, 0] : [0.10, 0.32, 0.62];
faint  = bw ? [0, 0, 0] : [0.55, 0.55, 0.58];
white  = [1, 1, 1];
c_side = bw ? white : [0.90, 0.73, 0.50];
c_end  = bw ? white : [0.80, 0.59, 0.36];
c_bot  = bw ? white : [0.95, 0.84, 0.64];
c_dow  = bw ? white : [0.60, 0.39, 0.22];
c_wst  = bw ? white : [0.80, 0.80, 0.80];
lw     = view == "sheet" ? 1.3 : 1;   // heavier lines where the box is drawn smaller
edge_d = 0.09 * lw;                   // part outlines (bw only)
dim_w  = bw ? 0.05 * lw : 0.09;       // dimension lines, relative to text size
iso    = [65, 0, 25];       // viewing angle used for the 3D views
th     = 0.04;              // thickness of drawn lines and text

module label(s, size, h = "center", v = "center", c = ink, bold = false)
    color(c) linear_extrude(th)
        text(s, size = size, font = bold ? font_b : font_r, halign = h, valign = v);

// Turn flat children to face the standard viewing angle.
module facing() rotate(iso) children();

// Dimension line along +X, from 0 to len. Extension lines run `ext` in Y
// back toward the part (`ext2` for the far end). `up` places the text and
// `turn` keeps it upright.
module dim(len, ext = 1, s = 0.8, up = 1, turn = 0, txt = undef, ext2 = undef) {
    t = s * dim_w;
    a = min(s * 0.7, len * 0.3);
    over = -sign(ext) * s * 0.35;
    color(dimc) linear_extrude(th) {
        translate([a / 2, -t / 2]) square([len - a, t]);
        polygon([[0, 0], [a, a * 0.28], [a, -a * 0.28]]);
        translate([len, 0]) polygon([[0, 0], [-a, a * 0.28], [-a, -a * 0.28]]);
        for (e = [[0, ext], [len, is_undef(ext2) ? ext : ext2]]) {
            reach = e[1] - sign(ext) * s * 0.25;
            translate([e[0] - t / 2, min(over, reach)]) square([t, abs(reach - over)]);
        }
    }
    translate([len / 2, up * s]) rotate(turn)
        label(is_undef(txt) ? inch(len) : txt, s, c = dimc, bold = true);
}

// ---------- part outlines, drawn only in bw mode ----------
module rod(a, b) hull() for (p = [a, b]) translate(p) sphere(d = edge_d, $fn = 10);

module loop(pts, z) for (i = [0 : len(pts) - 1]) {
    a = pts[i];
    b = pts[(i + 1) % len(pts)];
    rod([a[0], a[1], z], [b[0], b[1], z]);
}

// Edges of the polygon `pts` extruded to height h.
module prism_edges(pts, h) if (bw) color(ink) {
    loop(pts, 0);
    loop(pts, h);
    for (p = pts) rod([p[0], p[1], 0], [p[0], p[1], h]);
}

function rect(x, y) = [[0, 0], [x, 0], [x, y], [0, y]];
function ring(d, n = 32) = [for (i = [0 : n - 1]) d / 2 * [cos(360 * i / n), sin(360 * i / n)]];

// ---------- parts, each modeled in its assembled position ----------
end_pts = [[0, 0], [board_w, 0], [board_w, shoulder_h],
           [board_w - corner_in, end_h], [corner_in, end_h], [0, shoulder_h]];

module end_2d(hole = true) difference() {
    polygon(end_pts);
    if (hole) translate([board_w / 2, hole_z]) circle(d = handle_d);
}

module end_piece(x) translate([x, board_t, 0]) rotate([90, 0, 90]) {
    color(c_end) linear_extrude(board_t) end_2d();
    prism_edges(end_pts, board_t);
    if (bw) color(ink) translate([board_w / 2, hole_z, 0])
        for (z = [0, board_t]) loop(ring(handle_d), z);
}

module side_piece(y) translate([0, y, 0]) {
    color(c_side) cube([box_len, board_t, board_w]);
    prism_edges(rect(box_len, board_t), board_w);
}

module bottom_piece() translate([board_t, board_t, 0]) {
    color(c_bot) cube([bottom_len, board_w, board_t]);
    prism_edges(rect(bottom_len, board_w), board_t);
}

module handle() translate([0, box_w / 2, hole_z]) {
    color(c_dow) rotate([0, 90, 0]) cylinder(d = handle_d, h = box_len);
    if (bw) color(ink) {
        rotate([90, 0, 90]) for (z = [0, box_len]) loop(ring(handle_d), z);
        // the dowel's two outlines as seen from the standard viewing angle
        n = [0, -cos(iso[0]), -sin(iso[0]) * cos(iso[2])];
        for (k = [-1, 1]) {
            q = k * n / norm(n) * handle_d / 2;
            rod(q, q + [box_len, 0, 0]);
        }
    }
}

module nail(proud) {
    cylinder(d = nail_d, h = nail_len + proud, $fn = 16);
    if (bw) cylinder(d = 0.17 * lw, h = proud, $fn = 20);   // larger printed head
}

// Nails through the left end, pointing +X into the bottom.
module nails_end(proud = 0.03) color(ink)
    for (y = [board_t + nail_edge, box_w / 2, box_w - board_t - nail_edge])
        translate([-proud, y, board_t / 2]) rotate([0, 90, 0]) nail(proud);

// Nails through the front side, pointing +Y into the ends and the bottom.
module nails_side(proud = 0.03) color(ink) {
    zs = [nail_low, (nail_low + board_w - nail_edge) / 2, board_w - nail_edge];
    pts = concat([for (x = [nail_edge, box_len - nail_edge], z = zs) [x, z]],
                 [for (i = [1:3]) [box_len * i / 4, board_t / 2]]);
    for (p = pts) translate([p[0], -proud, p[1]]) rotate([-90, 0, 0]) nail(proud);
}

module all_nails() {
    nails_end();
    translate([box_len, 0, 0]) mirror([1, 0, 0]) nails_end();
    nails_side();
    translate([0, box_w, 0]) mirror([0, 1, 0]) nails_side();
}

// ---------- 3D views ----------
// Dimension text that faces the viewer, offset [right, up] from a 3D point.
module dim_label(at, off, len, s) translate(at) facing() translate(off)
    label(inch(len), s, c = dimc, bold = true);

module assembled(s = 0.9) {
    end_piece(0);
    end_piece(box_len - board_t);
    side_piece(0);
    side_piece(box_w - board_t);
    bottom_piece();
    handle();
    all_nails();

    if (show_dims) {
        // front: overall length and side height
        translate([0, 0, -2]) rotate([90, 0, 0]) dim(box_len, 2, s, txt = "");
        dim_label([box_len / 2, 0, -2], [-0.3, -1.1], box_len, s);
        translate([-1.6, 0, 0]) rotate([90, 0, 0]) rotate(90) dim(board_w, -1.6, s, txt = "");
        dim_label([-1.6, 0, board_w / 2], [-2, 0], board_w, s);
        // right end: overall width and height
        translate([box_len, 0, -2]) rotate([90, 0, 90]) dim(box_w, 2, s, txt = "");
        dim_label([box_len, box_w / 2, -2], [1.1, -0.8], box_w, s);
        translate([box_len, box_w + 1.8, 0]) rotate([90, 0, 90]) rotate(90)
            dim(end_h, 1.8, s, txt = "", ext2 = 1.8 + board_t + corner_in);
        dim_label([box_len, box_w + 1.8, end_h / 2], [s * side_gap(end_h), 0], end_h, s);
        // handle callout
        translate([box_len * 0.45, box_w / 2, hole_z + handle_d / 2]) facing() {
            color(dimc) linear_extrude(th) square([s * dim_w, 1.7]);
            translate([0, 2.4])
                label(str("HANDLE: ", inch(handle_d), " dowel x ", inch(box_len)),
                      s, c = dimc, bold = true);
        }
    }
}

module dashed(len, s) color(faint)
    for (x = [0 : s : len - s / 2]) translate([x, 0, 0])
        rotate([0, 90, 0]) cylinder(d = s * 0.14, h = s * 0.55, $fn = 8);

module exploded(s = 0.9) {
    // a wider board needs the front side pulled further out to keep the bottom in view
    dx = 7.5; dy = 9 + 2 * max(0, board_w - 5.5); dyb = 9; dz = 4.5;

    bottom_piece();
    translate([-dx, 0, 0]) { end_piece(0); nails_end(); }
    translate([dx, 0, 0]) end_piece(box_len - board_t);
    translate([0, -dy, 0]) { side_piece(0); nails_side(); }
    translate([0, dyb, 0]) side_piece(box_w - board_t);
    translate([0, 0, dz]) handle();

    // assembly guides
    for (y = [board_t, box_w - board_t]) {
        translate([board_t - dx, y, board_t]) dashed(dx, 0.7);
        translate([box_len - board_t, y, board_t]) dashed(dx, 0.7);
    }
    for (x = [board_t, box_len - board_t]) {
        translate([x, board_t - dy, board_t]) rotate(90) dashed(dy, 0.7);
        translate([x, box_w - board_t, board_t]) rotate(90) dashed(dyb, 0.7);
    }

    if (show_dims) {
        translate([box_len / 2, -dy - 0.05, board_w / 2]) rotate([90, 0, 0])
            label(str("SIDE  ", inch(box_len), " x ", inch(board_w)), s * 1.15, bold = true);
        translate([box_len / 2, box_w + dyb - board_t - 0.05, board_w * 0.6]) rotate([90, 0, 0])
            label("SIDE", s * 1.15, bold = true);
        translate([box_len / 2, box_w * 0.56 + max(0, board_w - 5.5) * 0.5, board_t + 0.02])
            label(str("BOTTOM  ", inch(bottom_len), " x ", inch(board_w)), s * 1.15, bold = true);
        translate([box_len + dx + 0.02, box_w / 2, shoulder_h * 0.62]) rotate([90, 0, 90]) {
            label("END", s * 1.15, bold = true);
            translate([0, -s * 1.8]) label(inch(end_h), s * 0.95);
            translate([0, -s * 3.2]) label(str("x ", inch(board_w)), s * 0.95);
        }
        translate([board_t - dx + 0.02, box_w / 2, shoulder_h * 0.62]) rotate([90, 0, 90])
            label("END", s * 1.15, bold = true);
        translate([box_len * 0.62, box_w / 2, hole_z + dz]) facing() translate([0, 3])
            label(str("HANDLE  ", inch(handle_d), " dowel x ", inch(box_len)),
                  s * 1.05, bold = true);
    }
}

// ---------- flat drawings ----------
module outline(w = 0.12) color(ink) linear_extrude(th * 2)
    difference() { children(); offset(delta = -w) children(); }

// The 1x6 laid out as on p. 56 of the book: waste at the left, bottom at the right.
module board_layout(s = 1.3) {
    function tone(n) = n == "SIDE" ? c_side : n == "END" ? c_end : c_bot;
    for (i = [0 : len(cuts) - 1]) {
        L = cuts[i][1];
        translate([stock_len - used(i) - L, 0, 0]) {
            color(tone(cuts[i][0])) linear_extrude(th) square([L, board_w]);
            outline() square([L, board_w]);
            translate([L / 2, board_w / 2, 2 * th]) label(cuts[i][0], s * 1.15, bold = true);
            translate([0, -2.2, 0]) dim(L, 2.2, s, up = -1.1);
        }
    }
    if (waste > 0) {
        color(c_wst) linear_extrude(th) square([waste, board_w]);
        color(faint) linear_extrude(th * 2) intersection() {
            square([waste, board_w]);
            for (k = [-board_w : 0.9 : waste]) translate([k, 0]) rotate(45) square([20, 0.1]);
        }
        outline() square([waste, board_w]);
        translate([0.5, board_w + 1, 0])
            label(str("waste ", inch(waste)), s * 0.8, h = "left", c = faint);
    }
    translate([0, board_w + 2.2, 0]) dim(stock_len, -2.2, s, up = 1.1,
        txt = str("one ", lumber, " (actual ", inch(board_t), " x ", inch(board_w), "), ",
                  inch(stock_len), " long, with ", inch(kerf), " allowed per saw cut"));
}

// End piece with every mark needed to cut and drill it.
module end_template(s = 0.56) {
    color(c_end) linear_extrude(th) end_2d();
    outline(0.05) end_2d();
    // the corners that get sawn off
    color(faint) linear_extrude(th) for (m = [0, 1])
        translate([m * board_w, 0]) mirror([m, 0])
            polygon([[0, shoulder_h], [0, end_h], [corner_in, end_h],
                     [corner_in, end_h - 0.04], [0.04, end_h - 0.04], [0.04, shoulder_h]]);
    // without color, hatch the waste corners so they don't read as part of the end
    if (bw) color(ink) linear_extrude(th) intersection() {
        difference() { square([board_w, end_h]); end_2d(hole = false); }
        for (k = [-end_h : 0.4 : board_w]) translate([k, 0]) rotate(45) square([2 * end_h, 0.025]);
    }
    // hole center cross
    color(ink) linear_extrude(th * 2) translate([board_w / 2, hole_z]) {
        square([handle_d * 1.5, 0.04], center = true);
        square([0.04, handle_d * 1.5], center = true);
    }
    translate([board_w / 2, shoulder_h * 0.45, 2 * th]) label("END", s * 1.5, bold = true);

    // across the top: corner, flat, corner
    translate([0, end_h + 0.9]) dim(corner_in, -0.9, s, up = 1);
    translate([corner_in, end_h + 0.9]) dim(flat_w, -0.9, s, up = 1);
    translate([board_w - corner_in, end_h + 0.9]) dim(corner_in, -0.9, s, up = 1);
    // left: taper and shoulder
    translate([-0.9, shoulder_h]) rotate(90) dim(taper_h, -0.9, s, up = 2.1, turn = -90);
    translate([-0.9, 0]) rotate(90) dim(shoulder_h, -0.9, s, up = 2.1, turn = -90);
    // right: hole drop, then overall height
    translate([board_w + 0.9, hole_z]) rotate(90)
        dim(hole_drop, 0.9 + board_w / 2 - handle_d, s, up = -1.2, turn = -90);
    translate([board_w + 2.9, 0]) rotate(90) dim(end_h, 2.9, s, up = -side_gap(end_h), turn = -90);
    translate([0, -0.9]) dim(board_w, 0.9, s, up = -1.1);
    // hole note, tucked beside the taper
    translate([board_w / 2, hole_z - 1.2, 2 * th])
        label(str(inch(handle_d), " hole*"), s * 0.7);
}

module cut_table(s = 1.2) {
    cols = [0, 11, 15.5, 34];
    rows = [
        ["SIDE",   "2", str(inch(board_w), " x ", inch(box_len)), "Square cuts"],
        ["BOTTOM", "1", str(inch(board_w), " x ", inch(bottom_len)), "Fits between the two ends"],
        ["END",    "2", str(inch(board_w), " x ", inch(end_h)), "Saw corners, drill handle hole"],
        ["HANDLE", "1", str(inch(handle_d), " dowel x ", inch(box_len)), "Glue into the end holes*"]];
    tones = [c_side, c_bot, c_end, c_dow];
    rh = s * 2.1;
    swatch = bw ? 0 : 2.2;   // room for the color key
    width = 60;

    label("CUT LIST", s * 1.3, h = "left", bold = true);
    translate([0, -rh * 1.3, 0]) {
        for (c = [0:3]) translate([cols[c] + (c == 0 ? swatch : 0), 0, 0])
            label(["Part", "Qty", "Width x length", "Notes"][c], s * 0.9, h = "left",
                  v = "baseline", c = faint, bold = true);
        translate([0, -rh * 0.5, 0]) color(ink) linear_extrude(th) square([width, 0.12]);
        for (r = [0:3]) translate([0, -rh * (r + 1.05), 0]) {
            if (!bw) color(tones[r]) linear_extrude(th) translate([0, -s * 0.5]) square(s);
            for (c = [0:3]) translate([cols[c] + (c == 0 ? swatch : 0), -s * 0.5, 0])
                label(rows[r][c], s, h = "left", v = "baseline", bold = c != 3);
            translate([0, -rh * 0.5, 0]) color(faint) linear_extrude(th) square([width, 0.05]);
        }
    }
    translate([0, -rh * 6.5, 0]) {
        label(str("Nails: 24 of 6d finishing (", inch(nail_len), "), set ", inch(nail_edge),
                  " from edges: 3 per end, 9 per side."), s * 0.82, h = "left");
        translate([0, -s * 1.5, 0])
            label(str("Set the lowest side-into-end nail ", inch(nail_low),
                      " up, so it misses the end-into-bottom nails."), s * 0.82, h = "left");
        translate([0, -s * 3, 0])
            label("* Dowels vary in size. Test the hole in scrap wood first.", s * 0.82, h = "left");
    }
}

// Cut plan: x 0..96, y 0..43
module cutplan() {
    translate([0, 33.5 - max(0, board_w - 5.5), 0]) board_layout();   // a wider board grows downward
    translate([5, 2.5, 0]) scale([1.7, 1.7, 1]) end_template();
    translate([34, 22, 0]) cut_table();
}

// The same drawings arranged to fill a letter page: x 0..96, y -5..53
module cutplan_page() {
    translate([0, 43.5, 0]) board_layout();
    tx = max(39, 8 + 2.6 * (board_w + 4.2) + 3);   // clear of the template's labels
    translate([8, 0, 0]) scale([2.6, 2.6, 1]) end_template();
    translate([tx, 27, 0]) scale([1, 1, 1] * min(0.95, (96 - tx) / 60)) cut_table();
}

// Printable one-page sheet, x -6..102, y -4..80
module sheet() {
    translate([0, 76.5, 0]) label(str("TOOLBOX FROM ", lumber, " LUMBER"), 2.4, h = "left", bold = true);
    translate([96, 76.5, 0])
        label(str("Overall: ", inch(box_len), " long x ", inch(box_w), " wide x ",
                  inch(end_h), " high"), 1.4, h = "right");
    translate([0, 74.2, 0]) color(ink) linear_extrude(th) square([96, 0.15]);
    translate([5, 54.5, 0]) scale(1.35) rotate([-iso[0], 0, 0]) rotate(-iso[2]) assembled();
    translate([59.5, 55.5, 0]) scale(1.02) rotate([-iso[0], 0, 0]) rotate(-iso[2]) exploded();
    cutplan();
}

if (view == "assembled") assembled();
else if (view == "exploded") exploded();
else if (view == "cutplan") { if (bw) cutplan_page(); else cutplan(); }
else if (view == "sheet") sheet();
else assert(false, "view must be assembled, exploded, cutplan or sheet");
