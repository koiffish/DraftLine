import SwiftUI
import PencilKit

/// Apple's PencilKit canvas for the layer you're drawing on.
struct CanvasView: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    let toolPicker: PKToolPicker

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.drawing = drawing
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.overrideUserInterfaceStyle = .light // stop PencilKit swapping white ink for black in dark mode
        canvas.delegate = context.coordinator
        toolPicker.addObserver(canvas)
        toolPicker.setVisible(true, forFirstResponder: canvas)
        DispatchQueue.main.async { canvas.becomeFirstResponder() } // the tool picker only shows once the canvas is on screen
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        context.coordinator.parent = self
        // shortcut: only notices strokes added or removed from outside (the line tool); compare whole drawings if other edits get missed
        if canvas.drawing.strokes.count != drawing.strokes.count { canvas.drawing = drawing }
    }

    static func dismantleUIView(_ canvas: PKCanvasView, coordinator: Coordinator) {
        coordinator.parent.toolPicker.removeObserver(canvas)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: CanvasView
        init(_ parent: CanvasView) { self.parent = parent }

        func canvasViewDrawingDidChange(_ canvas: PKCanvasView) {
            parent.drawing = canvas.drawing
        }
    }
}

extension PKStroke {
    /// A dead-straight pen stroke along a snapped line.
    static func straight(_ line: Blueprint.Line, color: UIColor = .white, width: CGFloat = 3) -> PKStroke {
        let dx = line.end.x - line.start.x
        let dy = line.end.y - line.start.y
        let steps = max(2, Int(hypot(dx, dy) / 4)) // PencilKit smooths between points, so give it plenty along the line
        let points = (0...steps).map { i -> PKStrokePoint in
            let t = CGFloat(i) / CGFloat(steps)
            return PKStrokePoint(location: CGPoint(x: line.start.x + dx * t, y: line.start.y + dy * t),
                                 timeOffset: TimeInterval(i) * 0.001,
                                 size: CGSize(width: width, height: width),
                                 opacity: 1, force: 1, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: color), path: PKStrokePath(controlPoints: points, creationDate: Date()))
    }
}
