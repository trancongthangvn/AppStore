import SwiftUI
import AVFoundation

// MARK: - Preview Video Layer

/// Rules for when preview videos may auto-play (mirrors the App Store's own behaviour).
enum AppPreviewVideoPolicy {
    static func isAutoplayAllowed(reduceMotion: Bool) -> Bool {
        !reduceMotion && !ProcessInfo.processInfo.isLowPowerModeEnabled
    }
}

/// Plays one muted, looping preview video, fading in once its first frame is ready and pausing
/// whenever it scrolls off screen. Place it over a static poster.
struct AppPreviewVideoPlayer: View {
    let url: URL

    @State private var isReady = false
    @State private var isOnScreen = false

    var body: some View {
        LoopingVideoPlayer(
            url: url,
            isPlaying: isOnScreen,
            onReady: { isReady = true }
        )
        .opacity(isReady ? 1 : 0)
        .animation(.easeOut(duration: 0.45), value: isReady)
        .allowsHitTesting(false)
        .onAppear { isOnScreen = true }
        .onDisappear { isOnScreen = false }
    }
}

/// Muted, looping App Preview video laid over a static banner/poster.
///
/// The static artwork underneath stays visible until the first video frame is ready, then the
/// video cross-fades in. Nothing is shown when the app has no preview or autoplay is not allowed.
struct AppPreviewVideoLayer: View {
    let trackId: Int?
    let storeURL: URL?
    var isEnabled: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var videoURL: URL?

    init(app: AppItem, isEnabled: Bool = true) {
        self.trackId = app.isCustomApp ? nil : app.trackId
        self.storeURL = app.storeURL
        self.isEnabled = isEnabled
    }

    private var canAutoplay: Bool {
        isEnabled && AppPreviewVideoPolicy.isAutoplayAllowed(reduceMotion: reduceMotion)
    }

    var body: some View {
        ZStack {
            if let videoURL, canAutoplay {
                AppPreviewVideoPlayer(url: videoURL)
            }
        }
        .task(id: trackId) {
            guard canAutoplay, let trackId else { return }
            videoURL = await AppPreviewVideoService.shared.videoURL(trackId: trackId, storeURL: storeURL)
        }
    }
}

// MARK: - Looping Player (AVPlayerLayer)

private final class PlayerContainerView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }

    var playerLayer: AVPlayerLayer {
        // swiftlint:disable:next force_cast
        layer as! AVPlayerLayer
    }
}

private struct LoopingVideoPlayer: UIViewRepresentable {
    let url: URL
    let isPlaying: Bool
    let onReady: @MainActor @Sendable () -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.backgroundColor = .clear
        view.playerLayer.videoGravity = .resizeAspectFill
        context.coordinator.attach(url: url, to: view, onReady: onReady)
        context.coordinator.setPlaying(isPlaying)
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        context.coordinator.setPlaying(isPlaying)
    }

    static func dismantleUIView(_ uiView: PlayerContainerView, coordinator: Coordinator) {
        coordinator.tearDown(view: uiView)
    }

    @MainActor
    final class Coordinator {
        private var player: AVQueuePlayer?
        private var looper: AVPlayerLooper?
        private var readyObservation: NSKeyValueObservation?
        private var wantsPlay = false

        func attach(url: URL, to view: PlayerContainerView, onReady: @escaping @MainActor @Sendable () -> Void) {
            // Muted preview must never interrupt the user's music or podcasts.
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])

            let item = AVPlayerItem(url: url)
            item.preferredPeakBitRate = 3_000_000
            item.preferredMaximumResolution = CGSize(width: 1080, height: 1920)

            let queue = AVQueuePlayer()
            queue.isMuted = true
            queue.preventsDisplaySleepDuringVideoPlayback = false
            looper = AVPlayerLooper(player: queue, templateItem: item)
            player = queue
            view.playerLayer.player = queue

            readyObservation = view.playerLayer.observe(\.isReadyForDisplay, options: [.initial, .new]) { layer, _ in
                let ready = layer.isReadyForDisplay
                if ready {
                    Task { @MainActor in onReady() }
                }
            }
        }

        func setPlaying(_ shouldPlay: Bool) {
            wantsPlay = shouldPlay
            if shouldPlay {
                player?.play()
            } else {
                player?.pause()
            }
        }

        func tearDown(view: PlayerContainerView) {
            player?.pause()
            readyObservation?.invalidate()
            readyObservation = nil
            looper?.disableLooping()
            looper = nil
            view.playerLayer.player = nil
            player = nil
        }
    }
}
