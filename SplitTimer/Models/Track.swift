//
//  Track.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import Foundation

struct Track: Codable, Identifiable {
    var id: UUID
    var name: String
    var created_at: Date
    var splits: [SplitDefinition]

    enum CodingKeys: String, CodingKey {
        case id, name, created_at
        case splits = "split_definitions"  // matches Supabase nested key
    }

    init(id: UUID, name: String) {
        self.id = id
        self.name = name
        self.created_at = Date.now
        self.splits = []
    }

    init(id: UUID, name: String, created_at: Date) {
        self.id = id
        self.name = name
        self.created_at = created_at
        self.splits = []
    }
}
