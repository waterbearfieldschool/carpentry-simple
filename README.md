# Carpentry Simple: Toolbox

A classic open toolbox with a dowel handle, built from one board, a dowel and
a handful of nails. The design comes from a woodworking book, and
this repo turns it into a parametric [OpenSCAD](https://openscad.org) model
with printable shop drawings: dimensioned 3D views, a board layout, an
end-piece template and a cut list.

There are two versions:

| | **1x8: the original design** | 1x6: a smaller adaptation |
|---|---|---|
| Overall size | 24" × 8-3/4" × 12" high | 24" × 7" × 12" high |
| Inside | 22-1/2" × 7-1/4" × 6-1/2" deep | 22-1/2" × 5-1/2" × 4-3/4" deep |
| Lumber | one 8-foot 1x8 | one 8-foot 1x6 |
| Drawings | [`1x8/renders/`](1x8/renders/) | [`renders/`](renders/) |

## The 1x8 toolbox

This is the toolbox as the book designed it. The wider board gives a roomier
box, about 6-1/2" deep inside.

![1x8 toolbox, assembled](1x8/renders/assembled.png)

![1x8 toolbox, exploded](1x8/renders/exploded.png)

**Print these for the shop:**

- [`1x8/renders/bw/toolbox-bw.pdf`](1x8/renders/bw/toolbox-bw.pdf): four
  letter-size, black and white pages. Page 1 has everything on one sheet.
- [`1x8/renders/sheet.pdf`](1x8/renders/sheet.pdf): the same one-page
  sheet in color.

The drawings aren't full size, so measure from the numbers rather than
tracing them.

### Cut list

Lumber is one 1x8 (actual 3/4" × 7-1/4"), 8 feet long.

| Part | Qty | Size | Notes |
|---|---|---|---|
| Side | 2 | 7-1/4" × 24" | Square cuts |
| Bottom | 1 | 7-1/4" × 22-1/2" | Fits between the two ends |
| End | 2 | 7-1/4" × 12" | Saw off the top corners, drill the handle hole |
| Handle | 1 | 1" dowel × 24" | Glued into the end holes |
| Nails | 24 | 6d finishing (2") | 3 per end, 9 per side |

All five pieces fit on one 96" board with only 7/8" to spare, allowing 1/8"
for each saw cut. Check that the board is a full 8 feet and that its ends are
square and free of splits before you start.

![1x8 board layout, end template and cut list](1x8/renders/cutplan.png)

### Building it

1. **Cut the pieces.** Cut the bottom and both sides first, since those
   lengths have to be right. If you run short, make both ends slightly under
   12" and the same as each other; the box will still fit together.
2. **Mark the ends.** On each end, measure 4-1/2" down from the top and
   2-1/2" in from each side, and connect the marks. Mark the hole center 1"
   below the top, centered side to side.
3. **Drill the handle holes.** Drill before sawing the corners, while the
   piece is square and easy to clamp. Use a 1" spade or Forstner bit with
   scrap clamped behind the piece to stop splintering. Dowels vary in size,
   so test the hole in scrap first.
4. **Saw off the corners** along the pencil lines.
5. **Nail the ends to the bottom** with three nails through each end into the
   bottom, 3/8" from the edges.
6. **Nail on the sides** with nine nails each, 3/8" from the edges. Put the
   lowest nail into each end **1" up from the bottom edge, not 3/8"**. At
   3/8" it would run into the nail joining that end to the bottom.
7. **Glue in the handle.** Put a few drops of glue in each hole and slide
   the dowel through.

## The 1x6 version

If you only have 1x6 lumber, the same box works with a narrower board. The
length, end height and bottom length stay the same:

| Part | Qty | Size |
|---|---|---|
| Side | 2 | 5-1/2" × 24" |
| Bottom | 1 | 5-1/2" × 22-1/2" |
| End | 2 | 5-1/2" × 12" |
| Handle | 1 | 1" dowel × 24" |

The only marking change is on the ends: measure **6-1/4" down** and **1-3/4"
in** for the corner cuts. This keeps a 2" flat at the top and starts the
angled cuts just above the sides. The handle sits 5" above the sides, so
there's room for your hand.

Drawings: [`renders/bw/toolbox-bw.pdf`](renders/bw/toolbox-bw.pdf)
(black and white) and [`renders/sheet.pdf`](renders/sheet.pdf) (color).

![1x6 toolbox, assembled](renders/assembled.png)

## Using the model

| File | What it is |
|---|---|
| `toolbox.scad` | The model, set up for 1x6 lumber |
| `1x8/toolbox-1x8.scad` | Loads `toolbox.scad` with the book's 1x8 dimensions |
| `render.sh` | Redraws all images and PDFs |
| `renders/`, `1x8/renders/` | Color images and `sheet.pdf` |
| `renders/bw/`, `1x8/renders/bw/` | Black and white letter pages and `toolbox-bw.pdf` |

Open either `.scad` file in OpenSCAD and press F5 to explore the box in 3D.
In `toolbox.scad`, the Customizer panel's `view` setting switches between the
assembled, exploded, cut plan and one-page sheet views, and `bw` shows the
black and white style. To see those views of the 1x8 box, add a line such as
`view = "exploded";` or `bw = true;` at the end of `1x8/toolbox-1x8.scad`.

If your boards or dowel measure differently, change the settings at the top
of `toolbox.scad`, such as `board_w`, `board_t`, `handle_d` and `end_h`. The
1x8 file sets only its own board width and corner marks, so most other
changes apply to both versions. The dimensions, cut list and board layout all
update to match.

To redraw the images and PDFs:

```sh
./render.sh        # both versions, about a minute
./render.sh 1x8    # just the 1x8 version
./render.sh 1x6    # just the 1x6 version
```

`render.sh` needs OpenSCAD (tested with 2021.01), ImageMagick and bash, and it
draws with OpenGL, so it needs a display.
