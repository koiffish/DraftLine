# DraftLine

An iPad app for sketching ideas for my personal engineering projects. It mixes freehand Apple Pencil drawing with a few CAD-style precision tools on a blueprint-style canvas.

I'm building it for my own use. It isn't on the App Store.

**Status:** first version. It hasn't been run on a real iPad yet.

[PLACEHOLDER: screenshot of the app]

## Features

- **Blueprint canvas:** blue paper with a 2 mm minor grid and a 10 mm major grid.
- **Freehand drawing** with Apple Pencil, using Apple's PencilKit (pens, pencil, marker, eraser, lasso, undo).
- **Ruler:** the ruler built into the PencilKit tool picker, for straight strokes at any angle.
- **Line tool:** drag to draw a straight line that starts on the grid, snaps to whole millimetres and 15° angles, and shows its length and angle as you draw.
- **Layers:** add, rename, hide, delete, and pick which layer you draw on.
- **Export** as PNG or PDF through the iPad share sheet.
- **Autosave** whenever you leave the app.

## Running it

### On iPad with Swift Playgrounds (free, no expiry)

1. Install [Swift Playgrounds](https://apps.apple.com/app/swift-playgrounds/id908519492) from the App Store.
2. On this page, tap **Code → Download ZIP**, then open the ZIP in the Files app to unzip it.
3. Open `DraftLine.swiftpm` in Swift Playgrounds and tap **Run**.

### On a Mac with Xcode

1. Clone the repo and open `DraftLine.swiftpm` in Xcode.
2. Plug in your iPad, choose it as the run destination and press Run.
   With a free Apple ID the app stops opening after 7 days, so you need to run it again from Xcode.

## How the code is organised

All the code is in `DraftLine.swiftpm/`:

| File | What it does |
|------|--------------|
| `DraftLineApp.swift` | App entry point |
| `ContentView.swift` | Main screen, toolbar, layers panel, export |
| `CanvasView.swift` | Wraps Apple's PencilKit canvas for SwiftUI |
| `LineTool.swift` | The snapping line tool |
| `Blueprint.swift` | Grid, scale and snapping maths, plus a self-check |
| `SketchDocument.swift` | Layers, saving, loading and export |

## Known limits

- One sketch at a time. Exporting is how you keep a copy.
- The canvas is the size of the screen, with no zooming or panning yet.
- Lines made with the line tool can't be undone with the undo button. Use the eraser instead.
- PDF export contains a sharp image of your drawing, not vector lines.

## Licence

[MIT](LICENSE)
