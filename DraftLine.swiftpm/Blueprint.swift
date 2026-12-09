import SwiftUI

/// The blueprint paper: grid size, real-world scale and the snapping maths.
enum Blueprint {
    static let paper = Color(red: 0.11, green: 0.29, blue: 0.53)
    static let gridSpacing: CGFloat = 40   // one major square on screen, in points
    static let mmPerSquare: CGFloat = 10   // one major square = 10 mm
    static var pointsPerMM: CGFloat { gridSpacing / mmPerSquare }
    static let angleStep: Double = 15      // lines snap to 0°, 15°, 30°, ...

    struct Line {
        var start: CGPoint
        var end: CGPoint
        var lengthMM: Double
        var angleDegrees: Double
    }

    /// Snaps a point to the nearest minor grid line (every 2 mm).
    static func snapToGrid(_ p: CGPoint) -> CGPoint {
        let step = gridSpacing / 5
        return CGPoint(x: (p.x / step).rounded() * step, y: (p.y / step).rounded() * step)
    }

    /// A line from a drag: start on the grid, length in whole mm, angle in 15° steps.
    static func snappedLine(from a: CGPoint, to b: CGPoint) -> Line {
        let start = snapToGrid(a)
        let dx = Double(b.x - start.x)
        let dy = Double(start.y - b.y) // screen y points down; flip it so 90° means up
        let angle = (atan2(dy, dx) * 180 / .pi / angleStep).rounded() * angleStep
        let length = (hypot(dx, dy) / Double(pointsPerMM)).rounded()
        let radians = angle * .pi / 180
        let end = CGPoint(x: start.x + CGFloat(cos(radians) * length) * pointsPerMM,
                          y: start.y - CGFloat(sin(radians) * length) * pointsPerMM)
        let shownAngle = (angle + 360).truncatingRemainder(dividingBy: 360)
        return Line(start: start, end: end, lengthMM: length, angleDegrees: shownAngle)
    }

    static func selfCheck() {
        let flat = snappedLine(from: CGPoint(x: 1, y: 2), to: CGPoint(x: 101, y: 3))
        assert(flat.start == .zero && flat.lengthMM == 25 && flat.angleDegrees == 0)
        let up = snappedLine(from: .zero, to: CGPoint(x: 0, y: -40))
        assert(up.lengthMM == 10 && up.angleDegrees == 90)
        let diagonal = snappedLine(from: .zero, to: CGPoint(x: -30, y: 31))
        assert(diagonal.angleDegrees == 225)
    }
}

/// Blue paper with a 2 mm minor grid and a 10 mm major grid.
struct BlueprintBackground: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Blueprint.paper))
            let minor = Blueprint.gridSpacing / 5
            var minorLines = Path()
            var majorLines = Path()
            for x in stride(from: 0, through: size.width, by: minor) {
                let isMajor = Int((x / minor).rounded()) % 5 == 0
                if isMajor {
                    majorLines.move(to: CGPoint(x: x, y: 0)); majorLines.addLine(to: CGPoint(x: x, y: size.height))
                } else {
                    minorLines.move(to: CGPoint(x: x, y: 0)); minorLines.addLine(to: CGPoint(x: x, y: size.height))
                }
            }
            for y in stride(from: 0, through: size.height, by: minor) {
                let isMajor = Int((y / minor).rounded()) % 5 == 0
                if isMajor {
                    majorLines.move(to: CGPoint(x: 0, y: y)); majorLines.addLine(to: CGPoint(x: size.width, y: y))
                } else {
                    minorLines.move(to: CGPoint(x: 0, y: y)); minorLines.addLine(to: CGPoint(x: size.width, y: y))
                }
            }
            context.stroke(minorLines, with: .color(.white.opacity(0.12)), lineWidth: 0.5)
            context.stroke(majorLines, with: .color(.white.opacity(0.3)), lineWidth: 1)
        }
        .accessibilityHidden(true)
    }
}
