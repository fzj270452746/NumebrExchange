//
//  LeaderboardDataManager.swift
//  NumebrExchange
//
//  Created by Hades on 11/2/25.
//

import Foundation

class LeaderboardDataManager {
    static let shared = LeaderboardDataManager()
    
    private let userDefaults = UserDefaults.standard
    private let facileKey = "LeaderboardFacileMode"
    private let arduousKey = "LeaderboardArduousMode"
    
    private init() {}
    
    func saveLeaderboardEntry(mode: GameDifficultyMode, levelReached: Int) {
        var entries = fetchLeaderboardEntries(for: mode)
        entries.append(LeaderboardEntry(mode: mode, levelReached: levelReached, timestamp: Date()))
        entries.sort()
        
        // Keep top 50 entries
        if entries.count > 50 {
            entries = Array(entries.prefix(50))
        }
        
        let key = mode == .facile ? facileKey : arduousKey
        if let encoded = try? JSONEncoder().encode(entries) {
            userDefaults.set(encoded, forKey: key)
        }
    }
    
    func fetchLeaderboardEntries(for mode: GameDifficultyMode) -> [LeaderboardEntry] {
        let key = mode == .facile ? facileKey : arduousKey
        guard let data = userDefaults.data(forKey: key),
              let entries = try? JSONDecoder().decode([LeaderboardEntry].self, from: data) else {
            return []
        }
        return entries.sorted()
    }
    
    func getHighestLevel(for mode: GameDifficultyMode) -> Int {
        let entries = fetchLeaderboardEntries(for: mode)
        return entries.first?.levelReached ?? 0
    }
}


