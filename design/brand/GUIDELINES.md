# Cortex Todo brand

## The mark

**Packed**: todo chips packed edge to edge, three rows, like the widget. One idea: fit as many as possible.
The first chip carries the open circle you tap to finish a todo.

| File | Use |
|---|---|
| `packed-symbol.svg` | Master mark, black, 256 grid. Every size above 32 px |
| `packed-symbol-small.svg` | 32 px and below: two rows, no circle, so the gaps stay open |
| `icon-default.svg` / `icon-dark.svg` / `icon-tinted.svg` | Sources for the three iOS app icons in `CortexTodo/Assets.xcassets/AppIcon.appiconset` |

Construction: 256 grid, chips 40 tall with full round ends, 12 gaps, 176 wide rows from x 40 to 216, rows from y 54
(lifted 2 units above centre to sit optically centred). Circle: outer radius 10, inner 4.5, centred in the chip's round end.

Don't: add a checkmark, outline the chips, change the row rhythm, add shadows or gradients to the mark, or
put more than one circle in it.

## Colour

| Name | HEX | Use |
|---|---|---|
| Marigold | `#FFC229` | Icon background, store screenshot backgrounds, dark-mode accent |
| Ink | `#1D1B16` | Chips on marigold, headline text, widget wallpaper in screenshots |
| Amber | `#A86400` | Light-mode accent in the app (4.7:1 on white, AA) |

Ink on marigold is 10.7:1. Never set text in marigold on white (1.6:1).
Most todo apps are blue or red; marigold is the one thing to keep consistent everywhere.

## Type

DM Sans (open font licence): Bold for store headlines, Regular for subheads. Its round, open letters sit well next to
the chips. Inside the app, the system font (SF Pro) as iOS draws it. Headlines short, sentence case, no exclamation marks.

## Voice

Plain and specific, like the app. Say what it does ("Tap a circle to finish a todo"), not how it makes you feel.
No "supercharge", "seamless", "effortless", "unlock" or "productivity journey".
