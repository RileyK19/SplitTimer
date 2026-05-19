//
//  Split.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import Foundation

struct Split: Codable, Identifiable {
    var id: UUID
    var run_id: UUID?
    var split_at: Date?
    var splitDef_id: UUID?

    enum CodingKeys: String, CodingKey {
        case id, run_id, split_at
        case splitDef_id = "split_def_id"  // matches DB column
    }

    init(id: UUID, run_id: UUID, split_at: Date, splitDef_id: UUID) {
        self.id = id
        self.run_id = run_id
        self.split_at = split_at
        self.splitDef_id = splitDef_id
    }

    init() {
        self.id = UUID()
        self.run_id = nil
        self.split_at = nil
        self.splitDef_id = nil
    }

    init(_ date: Date) {
        self.init()
        self.split_at = date
    }

    init(_ date: Date, _ run_id: UUID) {
        self.init()
        self.split_at = date
        self.run_id = run_id
    }

    init(_ date: Date, _ run_id: UUID, _ splitDef_id: UUID) {
        self.init()
        self.split_at = date
        self.run_id = run_id
        self.splitDef_id = splitDef_id
    }
}

struct SplitDefinition: Codable, Identifiable {
    var id: UUID
    var track_id: UUID
    var order: Int
    var name: String

    enum CodingKeys: String, CodingKey {
        case id, track_id, name
        case order = "sort_order"
    }

    init(id: UUID, track_id: UUID, order: Int, name: String) {
        self.id = id
        self.track_id = track_id
        self.order = order
        self.name = name
    }

    init(_ track: Track, _ order: Int) {
        self.id = UUID()
        self.track_id = track.id
        self.order = order
        self.name = ""
    }
}
