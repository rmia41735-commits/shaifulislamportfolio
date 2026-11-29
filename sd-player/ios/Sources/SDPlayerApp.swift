import SwiftUI
import UniformTypeIdentifiers
import MobileVLCKit

final class Playback: ObservableObject {
    let player = VLCMediaPlayer()
    @Published var filename = "Choose a local media file"
    @Published var error: String?
    private var scopedURL: URL?
    private var pendingURL: URL?
    private var ready = false
    func attach(_ view: UIView) {
        player.drawable = view
        ready = true
        if let url = pendingURL { pendingURL = nil; open(url) }
    }
    func open(_ url: URL) {
        guard url.isFileURL else { error = "Only local files are accepted."; return }
        guard ready else { pendingURL = url; return }
        stop()
        error = nil
        let scoped = url.startAccessingSecurityScopedResource()
        if scoped { scopedURL = url }
        guard FileManager.default.isReadableFile(atPath: url.path) else {
            stop()
            error = "File is not readable. Download it locally and choose it again."
            return
        }
        filename = url.lastPathComponent
        player.media = VLCMedia(url: url)
        player.play()
    }
    func stop() {
        player.stop()
        player.media = nil
        scopedURL?.stopAccessingSecurityScopedResource()
        scopedURL = nil
    }
    deinit {
        player.stop()
        scopedURL?.stopAccessingSecurityScopedResource()
    }
}
struct VideoSurface: UIViewRepresentable {
    let playback: Playback
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black
        playback.attach(view)
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
@main struct SDPlayerApp: App {
    @StateObject private var playback = Playback()
    @State private var choosing = false
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 16) {
                Text("SD PLAYER").font(.largeTitle.bold())
                VideoSurface(playback: playback).aspectRatio(16/9, contentMode: .fit)
                Text(playback.filename).lineLimit(2)
                if let error = playback.error { Text(error).foregroundColor(.red) }
                HStack {
                    Button("Choose media") { choosing = true }
                    Button("Play / Pause") {
                        if playback.player.isPlaying { playback.player.pause() }
                        else { playback.player.play() }
                    }
                    Button("Stop") { playback.stop() }
                }.buttonStyle(.bordered)
                Text("Local playback • No media uploads").font(.caption)
            }.padding()
            .fileImporter(isPresented: $choosing, allowedContentTypes: [.movie, .audio, UTType(filenameExtension: "mkv") ?? .data, UTType(filenameExtension: "webm") ?? .data, UTType(filenameExtension: "avi") ?? .data]) { result in
                switch result {
                case .success(let url): playback.open(url)
                case .failure(let error): playback.error = error.localizedDescription
                }
            }
            .onOpenURL { playback.open($0) }
        }
    }
}
