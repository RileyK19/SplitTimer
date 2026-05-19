//
//  HistoryViewModel.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import Foundation
import Combine
import FirebaseFirestore

class HistoryViewModel: ObservableObject {
    @Published var runs: [Run] = []

    func load() {
        db.collection("runs")
            .order(by: "started_at", descending: true)
            .getDocuments { snapshot, error in
                if let error {
                    print("load runs error: \(error)")
                    return
                }
                guard let docs = snapshot?.documents else { return }

                let runIds = docs.compactMap { $0.documentID }
                var fetchedRuns: [Run] = docs.compactMap { doc -> Run? in
                    let d = doc.data()
                    guard let runId = UUID(uuidString: doc.documentID),
                          let trackId = UUID(uuidString: d["track_id"] as? String ?? "")
                    else { return nil }
                    var run = Run()
                    run.id = runId
                    run.track_id = trackId
                    run.user_name = d["user_name"] as? String
                    run.started_at = (d["started_at"] as? Timestamp)?.dateValue()
                    run.ended_at = (d["ended_at"] as? Timestamp)?.dateValue()
                    return run
                }

                // fetch splits for all runs
                db.collection("splits")
                    .whereField("run_id", in: runIds)
                    .getDocuments { splitSnapshot, error in
                        if let error {
                            print("load splits error: \(error)")
                            return
                        }
                        let allSplits: [Split] = (splitSnapshot?.documents ?? []).compactMap { doc -> Split? in
                            let d = doc.data()
                            guard let id = UUID(uuidString: doc.documentID),
                                  let runId = UUID(uuidString: d["run_id"] as? String ?? ""),
                                  let splitAt = (d["split_at"] as? Timestamp)?.dateValue()
                            else { return nil }
                            let defId = UUID(uuidString: d["split_def_id"] as? String ?? "")
                            return Split(splitAt, runId, defId ?? UUID())
                        }

                        // attach splits to their runs
                        for i in fetchedRuns.indices {
                            fetchedRuns[i].splits = allSplits.filter {
                                $0.run_id == fetchedRuns[i].id
                            }
                        }

                        DispatchQueue.main.async {
                            self.runs = fetchedRuns
                        }
                    }
            }
    }

    func splits(for run: Run) -> [Split] {
        run.splits
    }

    func bestTimes(overall: Bool, name: String? = nil) -> [UUID: TimeInterval] {
        var best: [UUID: TimeInterval] = [:]
        let filtered = overall ? runs : runs.filter { $0.user_name == name }
        for run in filtered {
            guard let runStart = run.started_at else { continue }
            for split in run.splits {
                guard let defId = split.splitDef_id,
                      let splitAt = split.split_at else { continue }
                let time = splitAt.timeIntervalSince(runStart)
                if best[defId] == nil || time < best[defId]! {
                    best[defId] = time
                }
            }
        }
        return best
    }
}
