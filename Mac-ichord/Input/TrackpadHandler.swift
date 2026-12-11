//
//  TrackpadHandler.swift
//  Mac-ichord
//
//  Created by Evan Liu on 2026-12-10.
//

import Foundation
import OpenMultitouchSupport

final class TrackpadHandler {
    private let manager = OMSManager.shared
    private var listeningTask: Task<Void, Never>?

    var onPositionChanged: ((CGPoint?) -> Void)?

    func start() {
        guard listeningTask == nil else { return }

        listeningTask = Task { [manager] in
            for await touchData in manager.touchDataStream {
                // Use the first finger currently touching the trackpad.
                let touch = touchData.first {
                    $0.state == .touching || $0.state == .making
                }

                if let touch {
                    let position = CGPoint(
                        x: CGFloat(touch.position.x),
                        y: CGFloat(touch.position.y)
                    )

                    await MainActor.run {
                        self.onPositionChanged?(position)
                    }
                } else {
                    await MainActor.run {
                        self.onPositionChanged?(nil)
                    }
                }
            }
        }

        manager.startListening()
        print("Global trackpad listening started")
    }

    func stop() {
        manager.stopListening()
        listeningTask?.cancel()
        listeningTask = nil
    }
}
