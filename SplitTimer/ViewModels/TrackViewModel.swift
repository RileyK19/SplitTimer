//
//  TrackViewModel.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import Foundation
import Combine
import FirebaseFirestore

class TrackViewModel: ObservableObject {
    @Published var tracks: [Track] = []
    @Published var selectedTrack: Track? = nil

    func load() {
        db.collection("tracks").getDocuments { snapshot, error in
            if let error {
                print("load tracks error: \(error)")
                return
            }
            guard let docs = snapshot?.documents else { return }
            self.tracks = docs.compactMap { doc -> Track? in
                let d = doc.data()
                guard let name = d["name"] as? String,
                      let id = UUID(uuidString: doc.documentID),
                      let createdAt = (d["created_at"] as? Timestamp)?.dateValue()
                else { return nil }
                let splitDefs = (d["splits"] as? [[String: Any]] ?? []).compactMap { s -> SplitDefinition? in
                    guard let sid = s["id"] as? String,
                          let sname = s["name"] as? String,
                          let order = s["order"] as? Int,
                          let uuid = UUID(uuidString: sid)
                    else { return nil }
                    return SplitDefinition(id: uuid, track_id: id, order: order, name: sname)
                }
                var track = Track(id: id, name: name, created_at: createdAt)
                track.splits = splitDefs.sorted { $0.order < $1.order }
                return track
            }
        }
    }

    func createTrack(name: String, splitNames: [String] = []) {
        var track = Track(id: UUID(), name: name)
        track.splits = splitNames.enumerated().map { index, splitName in
            SplitDefinition(id: UUID(), track_id: track.id, order: index, name: splitName)
        }
        tracks.append(track)
        selectedTrack = track
        save(track)
    }

    func selectTrack(_ track: Track) {
        selectedTrack = track
    }

    private func save(_ track: Track) {
        let splitData = track.splits.map { s in
            ["id": s.id.uuidString, "name": s.name, "order": s.order] as [String: Any]
        }
        db.collection("tracks").document(track.id.uuidString).setData([
            "name": track.name,
            "created_at": Timestamp(date: track.created_at),
            "splits": splitData
        ]) { error in
            if let error { print("save track error: \(error)") }
        }
    }

    func splitDefs(for track: Track) -> [SplitDefinition] {
        track.splits.sorted { $0.order < $1.order }
    }
}
