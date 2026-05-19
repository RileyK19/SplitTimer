//
//  Run.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import Foundation

struct Run: Codable, Identifiable {
    var id: UUID
    var track_id: UUID?
    var user_name: String?
    var started_at: Date?
    var ended_at: Date?
    var splits: [Split] = []

    enum CodingKeys: String, CodingKey {
        case id, track_id, user_name, started_at, ended_at
        // splits intentionally omitted — not a DB column
    }

    init(id: UUID, track_id: UUID, started_at: Date, ended_at: Date, user_name: String) {
        self.id = id
        self.track_id = track_id
        self.started_at = started_at
        self.ended_at = ended_at
        self.user_name = user_name
        self.splits = []
    }

    init() {
        self.id = UUID()
        self.track_id = nil
        self.user_name = nil
        self.started_at = nil
        self.ended_at = nil
        self.splits = []
    }

    init(_ track: Track) {
        self.init()
        self.track_id = track.id
    }

    init(_ track: Track, runnerName: String) {
        self.init(track)
        self.user_name = runnerName
    }
}
