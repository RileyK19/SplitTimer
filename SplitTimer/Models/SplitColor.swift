//
//  SplitColor.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/19/26.
//

import Foundation
import SwiftUI

enum SplitColor {
    case purple, green, yellow, neutral

    var color: Color {
        switch self {
        case .purple: return .purple
        case .green: return .green
        case .yellow: return .yellow
        case .neutral: return .secondary
        }
    }

    static func compute(
        splitAt: Date,
        runStart: Date,
        splitDefId: UUID?,
        overallBest: [UUID: TimeInterval],
        personalBest: [UUID: TimeInterval]
    ) -> SplitColor {
        guard let defId = splitDefId else { return .neutral }
        let current = splitAt.timeIntervalSince(runStart)

        if let best = overallBest[defId], current >= best {
            return .yellow
        }
        if let best = personalBest[defId], current >= best {
            return .yellow
        }
        if let best = personalBest[defId], let best2 = overallBest[defId] {
            if current <= best2 {
                return .purple
            } else if current <= best {
                return .green
            }
            return .yellow
        }
        return .purple
    }
}
