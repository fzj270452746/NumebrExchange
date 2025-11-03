//
//  TileModel.swift
//  NumebrExchange
//
//  Created by Hades on 11/2/25.
//

import Foundation

enum TileSuitType: String, CaseIterable {
    case circles = "mdurj"
    case characters = "ftreyy"
    case bamboos = "acffse"
    
    var displayName: String {
        switch self {
        case .circles: return "Circles"
        case .characters: return "Characters"
        case .bamboos: return "Bamboos"
        }
    }
}

struct MahjongTile: Equatable, Hashable {
    let suitType: TileSuitType
    let numericValue: Int
    let uniqueIdentifier: UUID
    
    init(suitType: TileSuitType, numericValue: Int) {
        self.suitType = suitType
        self.numericValue = numericValue
        self.uniqueIdentifier = UUID()
    }
    
    var imageName: String {
        return "\(suitType.rawValue)-\(numericValue)"
    }
}

enum GameDifficultyMode: String, Codable {
    case facile = "facile"
    case arduous = "arduous"
    
    var gridRows: Int {
        switch self {
        case .facile: return 2
        case .arduous: return 3
        }
    }
    
    var gridColumns: Int {
        switch self {
        case .facile: return 4
        case .arduous: return 5
        }
    }
    
    var totalTilesCount: Int {
        // Each group has gridRows * gridColumns tiles
        return gridRows * gridColumns * 2
    }
    
    var tilesPerGroup: Int {
        return gridRows * gridColumns
    }
    
    var timerDuration: TimeInterval {
        switch self {
        case .facile: return 60.0
        case .arduous: return 90.0
        }
    }
    
    var displayName: String {
        switch self {
        case .facile: return "Easy"
        case .arduous: return "Hard"
        }
    }
}

struct LeaderboardEntry: Codable, Comparable {
    let mode: GameDifficultyMode
    let levelReached: Int
    let timestamp: Date
    
    static func < (lhs: LeaderboardEntry, rhs: LeaderboardEntry) -> Bool {
        if lhs.levelReached != rhs.levelReached {
            return lhs.levelReached > rhs.levelReached
        }
        return lhs.timestamp < rhs.timestamp
    }
}

