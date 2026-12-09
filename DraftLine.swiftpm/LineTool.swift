import SwiftUI

/// Drag to draw a straight line that snaps to the grid, whole millimetres and 15° angles.
struct LineTool: View {
    var onCommit: (Blueprint.Line) -> Void
    @State private var line: Blueprint.Line?

    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { line = Blueprint.snappedLine(from: $0.startLocation, to: $0.location) }
                    .onEnded { _ in
                        if let line, line.lengthMM > 0 { onCommit(line) }
                        line = nil
                    }
            )
            .overlay {
                if let line {
                    Path { path in
                        path.move(to: line.start)
                        path.addLine(to: line.end)
                    }
                    .stroke(.white, lineWidth: 3)

                    Text("\(Int(line.lengthMM)) mm · \(Int(line.angleDegrees))°")
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(.black.opacity(0.7), in: .rect(cornerRadius: 6))
                        .position(x: line.end.x, y: line.end.y - 28)
                }
            }
            .accessibilityLabel("Line tool. Drag to draw a straight line.")
    }
}
