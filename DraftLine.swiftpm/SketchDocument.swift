import SwiftUI
import PencilKit

struct Layer: Identifiable {
    var id = UUID()
    var name: String
    var drawing = PKDrawing()
    var isVisible = true
}

/// The open sketch: its layers, which one you're drawing on, saving and exporting.
final class SketchDocument: ObservableObject {
    @Published var layers: [Layer]
    @Published var activeID: UUID

    init() {
        let first = Layer(name: "Layer 1")
        layers = [first]
        activeID = first.id
        load()
    }

    var activeIndex: Int { layers.firstIndex { $0.id == activeID } ?? 0 }

    func addLayer() {
        let layer = Layer(name: "Layer \(layers.count + 1)")
        layers.append(layer)
        activeID = layer.id
    }

    func deleteLayers(at offsets: IndexSet) {
        guard layers.count > offsets.count else { return } // always keep at least one layer
        layers.remove(atOffsets: offsets)
        if !layers.contains(where: { $0.id == activeID }) { activeID = layers[0].id }
    }

    // MARK: Saving

    private struct SavedLayer: Codable {
        var name: String
        var isVisible: Bool
        var drawing: Data
    }

    private var fileURL: URL { URL.documentsDirectory.appending(path: "sketch.json") }

    func save() {
        let saved = layers.map { SavedLayer(name: $0.name, isVisible: $0.isVisible, drawing: $0.drawing.dataRepresentation()) }
        do {
            try JSONEncoder().encode(saved).write(to: fileURL, options: .atomic)
        } catch {
            print("Save failed: \(error)")
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return } // first launch: nothing saved yet
        do {
            let saved = try JSONDecoder().decode([SavedLayer].self, from: data)
            guard !saved.isEmpty else { return }
            layers = try saved.map { Layer(name: $0.name, drawing: try PKDrawing(data: $0.drawing), isVisible: $0.isVisible) }
            activeID = layers[0].id
        } catch {
            // Keep the unreadable file so the next save can't overwrite your old sketch.
            let backup = URL.documentsDirectory.appending(path: "sketch-unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: fileURL, to: backup)
            print("Load failed, moved old file to \(backup.lastPathComponent): \(error)")
        }
    }

    // MARK: Exporting

    /// Renders the visible layers on blueprint paper to a PNG or PDF file and returns where it is.
    @MainActor
    func export(size: CGSize, asPDF: Bool) -> URL? {
        let renderer = ImageRenderer(content: SketchImage(layers: layers, size: size))
        let url = FileManager.default.temporaryDirectory.appending(path: asPDF ? "Sketch.pdf" : "Sketch.png")
        if asPDF {
            // shortcut: strokes go into the PDF as a sharp image, not vector lines; switch to drawing PKStroke paths if you need to edit the PDF in CAD
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return nil }
            renderer.render { _, draw in
                pdf.beginPDFPage(nil)
                draw(pdf)
                pdf.endPDFPage()
            }
            pdf.closePDF()
            return url
        }
        renderer.scale = 2
        guard let png = renderer.uiImage?.pngData(), (try? png.write(to: url)) != nil else { return nil }
        return url
    }
}

/// One layer's drawing as a flat picture, used for layers you're not drawing on and for export.
struct LayerImage: View {
    let drawing: PKDrawing
    let size: CGSize

    var body: some View {
        var image = UIImage()
        // Light mode stops PencilKit swapping white ink for black when the iPad is in dark mode.
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            image = drawing.image(from: CGRect(origin: .zero, size: size), scale: 3)
        }
        return Image(uiImage: image).accessibilityHidden(true)
    }
}

/// Everything you can see, flattened: paper plus visible layers.
struct SketchImage: View {
    let layers: [Layer]
    let size: CGSize

    var body: some View {
        ZStack {
            BlueprintBackground()
            ForEach(layers.filter(\.isVisible)) { LayerImage(drawing: $0.drawing, size: size) }
        }
        .frame(width: size.width, height: size.height)
    }
}
