//
//  TimerViewModel.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import Combine
import Foundation
import QuartzCore
import UIKit
import FirebaseCore
internal import FirebaseFirestoreInternal

class TimerViewModel: ObservableObject {
    @Published var splits: [Split] = []
    var splitDefs: [SplitDefinition] = []
    var startTime: Date? = nil
    @Published var displayTime: TimeInterval = 0
    var track: Track
    var run: Run
    private var displayLink: CADisplayLink?
    private let haptics = UIImpactFeedbackGenerator(style: .medium)
    @Published var isStarted: Bool = false

    var isFinished: Bool {
        !splitDefs.isEmpty && splits.count >= splitDefs.count
    }

    init(_ track: Track) {
        self.splits = []
        self.startTime = nil
        self.displayTime = 0
        self.displayLink = nil
        self.track = track
        self.run = Run(track)
        self.splitDefs = []

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIScene.didActivateNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        UIApplication.shared.isIdleTimerDisabled = false
    }

    convenience init(_ track: Track, _ user_name: String) {
        self.init(track)
        run.user_name = user_name
    }

    func start() {
        isStarted = true
        startTime = Date()
        run.started_at = Date()
        UIApplication.shared.isIdleTimerDisabled = true
        haptics.prepare()
        startDisplayLink()
    }

    private func startDisplayLink() {
        displayLink?.invalidate()
        displayLink = CADisplayLink(target: self, selector: #selector(tick))
        displayLink?.add(to: .main, forMode: .common)
    }

    @objc private func appDidBecomeActive() {
        guard isStarted && !isFinished else { return }
        startDisplayLink()
    }

    @objc func tick() {
        guard let start = startTime else { return }
        displayTime = Date().timeIntervalSince(start)
    }

    func press() {
        guard splits.count < splitDefs.count else { return }
        if splits.count + 1 == splitDefs.count {
            finishWithoutSaving()
        } else {
            split()
        }
    }

    func split() {
        guard splits.count < splitDefs.count - 1 else { return }
        haptics.impactOccurred()
        splits.append(Split(Date(), run.id, splitDefs[splits.count].id))
    }

    func finishWithoutSaving() {
        haptics.impactOccurred(intensity: 1.0)
        if splits.count < splitDefs.count {
            splits.append(Split(Date(), run.id, splitDefs[splits.count].id))
        }
        run.ended_at = Date()
        displayLink?.invalidate()
        displayLink = nil
        UIApplication.shared.isIdleTimerDisabled = false
    }

    func finish() {
        finishWithoutSaving()
        save()
    }

    func save() {
        run.splits = splits
        Task { await persist() }
    }

    private func persist() async {
        // save run
        db.collection("runs").document(run.id.uuidString).setData([
            "track_id": run.track_id?.uuidString ?? "",
            "user_name": run.user_name ?? "",
            "started_at": Timestamp(date: run.started_at ?? Date()),
            "ended_at": Timestamp(date: run.ended_at ?? Date())
        ]) { error in
            if let error { print("save run error: \(error)") }
        }

        // save splits
        for split in splits {
            guard let splitAt = split.split_at else { continue }
            db.collection("splits").document(split.id.uuidString).setData([
                "run_id": split.run_id?.uuidString ?? "",
                "split_def_id": split.splitDef_id?.uuidString ?? "",
                "split_at": Timestamp(date: splitAt)
            ]) { error in
                if let error { print("save split error: \(error)") }
            }
        }
    }
}
