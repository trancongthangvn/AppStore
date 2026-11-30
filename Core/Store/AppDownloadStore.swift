import Observation
import SwiftUI

/// Centralized `@Observable` store (iOS 17+) synchronizing download progress and installed
/// states (`AppActionState`) across Today, Games, Apps, Search, and App Detail by `AppItem.id`.
@Observable
@MainActor
final class AppDownloadStore {
    /// Current action states keyed by `AppItem.id`.
    private(set) var states: [UUID: AppActionState] = [:]

    /// Tracks apps currently in the brief initial spinning handshake phase before progress fills.
    private(set) var preparingAppIDs: Set<UUID> = []

    /// Incremented each time a download finishes so views can trigger `.sensoryFeedback(.success, ...)`.
    private(set) var completionCounters: [UUID: Int] = [:]

    @ObservationIgnored
    private var activeTasks: [UUID: Task<Void, Never>] = [:]

    /// Returns the synchronized state for `appID`, falling back to the app's default state.
    func state(for appID: UUID, fallback: AppActionState) -> AppActionState {
        states[appID] ?? fallback
    }

    /// Indicates whether the app is in its initial connecting/spinner phase.
    func isPreparing(_ appID: UUID) -> Bool {
        preparingAppIDs.contains(appID)
    }

    /// Monotonic counter incremented when a download completes for `appID`.
    func completionCount(for appID: UUID) -> Int {
        completionCounters[appID] ?? 0
    }

    /// Starts a simulated ~1.5s download that survives view dismissal and tab switches.
    func startDownload(for appID: UUID, initialState: AppActionState) {
        activeTasks[appID]?.cancel()

        withAnimation(.snappy(duration: 0.25)) {
            preparingAppIDs.insert(appID)
            states[appID] = .downloading(progress: 0)
        }

        activeTasks[appID] = Task { @MainActor [weak self] in
            // Brief spinning handshake (~0.25s)
            do {
                try await Task.sleep(nanoseconds: 250_000_000)
            } catch {
                return
            }

            guard let self, !Task.isCancelled else { return }

            withAnimation(.snappy(duration: 0.2)) {
                _ = self.preparingAppIDs.remove(appID)
            }

            // Smooth 0% -> 100% progress sweep (~1.25s; total ~1.5s)
            let totalSteps = 25
            let stepDurationNs: UInt64 = 50_000_000

            for step in 1...totalSteps {
                do {
                    try await Task.sleep(nanoseconds: stepDurationNs)
                } catch {
                    return
                }

                guard !Task.isCancelled else { return }

                let progress = Double(step) / Double(totalSteps)
                self.states[appID] = .downloading(progress: progress)
            }

            guard !Task.isCancelled else { return }

            withAnimation(.snappy(duration: 0.3)) {
                self.states[appID] = .open
            }
            self.completionCounters[appID, default: 0] += 1
            self.activeTasks[appID] = nil
        }
    }

    /// Cancels an active download and restores the app's initial action state.
    func cancelDownload(for appID: UUID, initialState: AppActionState) {
        activeTasks[appID]?.cancel()
        activeTasks[appID] = nil

        withAnimation(.snappy(duration: 0.25)) {
            preparingAppIDs.remove(appID)
            states[appID] = initialState
        }
    }
}
