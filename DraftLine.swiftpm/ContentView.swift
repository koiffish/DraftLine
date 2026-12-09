import SwiftUI
import PencilKit

struct ContentView: View {
    @StateObject private var doc = SketchDocument()
    @State private var toolPicker = PKToolPicker()
    @State private var lineMode = false
    @State private var showLayers = false
    @State private var canvasSize = CGSize.zero
    @State private var shareURL: URL?
    @State private var exportFailed = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ZStack {
                    BlueprintBackground()
                    ForEach($doc.layers) { $layer in
                        if layer.isVisible {
                            if layer.id == doc.activeID {
                                CanvasView(drawing: $layer.drawing, toolPicker: toolPicker)
                                    .id(layer.id) // a fresh canvas when you switch layers
                            } else {
                                LayerImage(drawing: layer.drawing, size: geo.size)
                            }
                        }
                    }
                    if lineMode {
                        LineTool { doc.layers[doc.activeIndex].drawing.strokes.append(.straight($0)) }
                    }
                }
                .onAppear { canvasSize = geo.size }
                .onChange(of: geo.size) { _, newSize in canvasSize = newSize }
            }
            .navigationTitle("DraftLine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Tool", selection: $lineMode) {
                        Text("Draw").tag(false)
                        Text("Line").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)
                }
                ToolbarItemGroup(placement: .primaryAction) {
                    Button { showLayers = true } label: {
                        Label("Layers", systemImage: "square.3.layers.3d")
                    }
                    .popover(isPresented: $showLayers) {
                        LayersPanel(doc: doc).frame(minWidth: 320, minHeight: 380)
                    }
                    Menu {
                        Button("PNG image") { share(asPDF: false) }
                        Button("PDF") { share(asPDF: true) }
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .onAppear { toolPicker.selectedTool = PKInkingTool(.pen, color: .white, width: 3) }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { doc.save() } // save whenever you leave the app
        }
        .sheet(isPresented: Binding(get: { shareURL != nil }, set: { if !$0 { shareURL = nil } })) {
            if let shareURL { ShareSheet(url: shareURL) }
        }
        .alert("Export failed", isPresented: $exportFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func share(asPDF: Bool) {
        shareURL = doc.export(size: canvasSize, asPDF: asPDF)
        exportFailed = shareURL == nil
    }
}

struct LayersPanel: View {
    @ObservedObject var doc: SketchDocument

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach($doc.layers) { $layer in
                        HStack(spacing: 12) {
                            Button { doc.activeID = layer.id } label: {
                                Image(systemName: layer.id == doc.activeID ? "pencil.circle.fill" : "circle")
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(layer.id == doc.activeID ? "\(layer.name), drawing on this layer" : "Draw on \(layer.name)")

                            TextField("Layer name", text: $layer.name)

                            Button { layer.isVisible.toggle() } label: {
                                Image(systemName: layer.isVisible ? "eye" : "eye.slash")
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(layer.isVisible ? "Hide \(layer.name)" : "Show \(layer.name)")
                        }
                    }
                    .onDelete(perform: doc.deleteLayers)
                } footer: {
                    Text("The first layer is at the bottom. Swipe left to delete.")
                }
            }
            .navigationTitle("Layers")
            .toolbar {
                Button { doc.addLayer() } label: { Label("Add layer", systemImage: "plus") }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
