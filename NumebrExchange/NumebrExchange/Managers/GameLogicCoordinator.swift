//
//  GameLogicCoordinator.swift
//  NumebrExchange
//
//  Created by Hades on 11/2/25.
//

import Foundation

class GameLogicCoordinator {
    private var upperGroupTiles: [MahjongTile] = []
    private var lowerGroupTiles: [MahjongTile] = []
    private let difficultyMode: GameDifficultyMode
    
    init(difficultyMode: GameDifficultyMode) {
        self.difficultyMode = difficultyMode
    }
    
    func generateInitialGameState() -> (upperGroup: [MahjongTile], lowerGroup: [MahjongTile]) {
        var attempts = 0
        let maxAttempts = 20
        
        while attempts < maxAttempts {
            let result = generateInitialGameStateRecursive(depth: 0)
            
            // Verify final result has even total sum
            let upperSum = calculateGroupSum(result.upperGroup)
            let lowerSum = calculateGroupSum(result.lowerGroup)
            let totalSum = upperSum + lowerSum
            
            if totalSum % 2 == 0 {
                // Verify difference is also even for balanceability
                let difference = abs(upperSum - lowerSum)
                if difference % 2 == 0 {
                    return result
                } else {
                    
                }
            } else {
                
            }
            
            attempts += 1
        }
        
        // If we can't generate valid state, return last attempt (shouldn't happen)

        return generateInitialGameStateRecursive(depth: 0)
    }
    
    private func generateInitialGameStateRecursive(depth: Int) -> (upperGroup: [MahjongTile], lowerGroup: [MahjongTile]) {
        // Prevent infinite recursion
        guard depth < 10 else {
            // Fallback: use simple split without balancing
            return generateSimpleFallback()
        }
        
        let tilesPerGroup = difficultyMode.tilesPerGroup
        let totalTilesNeeded = difficultyMode.totalTilesCount
        
        // Generate enough tiles (allow duplicates since each tile has unique UUID)
        // We need totalTilesNeeded tiles, so generate enough base tiles and replicate if needed
        var baseTiles: [MahjongTile] = []
        for suitType in TileSuitType.allCases {
            for value in 1...9 {
                baseTiles.append(MahjongTile(suitType: suitType, numericValue: value))
            }
        }
        
        // CRITICAL: Generate enough tiles to select from
        // If we need more tiles than available, create duplicates
        var allTiles: [MahjongTile] = []
        let tilesNeeded = max(totalTilesNeeded, baseTiles.count * 2) // Ensure we have enough
        
        while allTiles.count < tilesNeeded {
            allTiles.append(contentsOf: baseTiles)
        }
        
        // CRITICAL: Ensure we select tiles with even total sum
        // Try multiple times to find tiles with even total sum
        var selectedTiles: [MahjongTile] = []
        var selectedTilesSum = 0
        var selectionAttempts = 0
        let maxSelectionAttempts = 200 // Increased attempts
        
        while selectionAttempts < maxSelectionAttempts {
            allTiles.shuffle()
            let candidateTiles = Array(allTiles.prefix(totalTilesNeeded))
            let candidateSum = candidateTiles.reduce(0) { $0 + $1.numericValue }
            
            if candidateSum % 2 == 0 {
                selectedTiles = candidateTiles
                selectedTilesSum = candidateSum
                break
            }
            selectionAttempts += 1
        }
        
        // If we couldn't find tiles with even sum after many attempts, regenerate
        if selectedTiles.isEmpty || selectedTilesSum % 2 != 0 {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Ensure we have exactly the right number of tiles
        guard selectedTiles.count == totalTilesNeeded else {
            // Fallback: regenerate if count mismatch
            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Verify total sum is even (we already checked above, but verify again)
        let verifiedSum = selectedTiles.reduce(0) { $0 + $1.numericValue }
        guard verifiedSum % 2 == 0 else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Split into two groups - ensure no overlap
        var upperGroup = Array(selectedTiles[0..<tilesPerGroup])
        var lowerGroup = Array(selectedTiles[tilesPerGroup..<totalTilesNeeded])
        
        // Ensure both groups have exactly tilesPerGroup tiles
        guard upperGroup.count == tilesPerGroup && lowerGroup.count == tilesPerGroup else {
            // Fallback: regenerate if count mismatch
            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Calculate sums and adjust if needed
        var upperSum = calculateGroupSum(upperGroup)
        var lowerSum = calculateGroupSum(lowerGroup)
        var totalSum = upperSum + lowerSum
        
        // Verify total sum is still even (should be, since we checked before)
        guard totalSum % 2 == 0 else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Balance the groups using swaps (maintains tile count constraint)
        // Since total sum is even, we can balance by swapping tiles appropriately
        var balanceAttempts = 0
        let maxBalanceAttempts = 500 // Increased attempts since swaps are more constrained
        
        while upperSum != lowerSum && balanceAttempts < maxBalanceAttempts {
            guard !upperGroup.isEmpty && !lowerGroup.isEmpty else { break }
            
            let difference = upperSum - lowerSum
            
            if difference > 0 {
                // Upper sum is higher, need to swap a larger upper tile with a smaller lower tile
                if let swapIndices = findBestSwapToReduceDifference(
                    upperGroup: upperGroup,
                    lowerGroup: lowerGroup,
                    currentDifference: difference
                ) {
                    // Swap tiles
                    let temp = upperGroup[swapIndices.upperIndex]
                    upperGroup[swapIndices.upperIndex] = lowerGroup[swapIndices.lowerIndex]
                    lowerGroup[swapIndices.lowerIndex] = temp
                } else {
                    // Fallback: random swap
                    let upperIndex = Int.random(in: 0..<upperGroup.count)
                    let lowerIndex = Int.random(in: 0..<lowerGroup.count)
                    let temp = upperGroup[upperIndex]
                    upperGroup[upperIndex] = lowerGroup[lowerIndex]
                    lowerGroup[lowerIndex] = temp
                }
            } else {
                // Lower sum is higher, need to swap a larger lower tile with a smaller upper tile
                // Note: when we pass reversed groups, the returned indices are relative to the parameters
                if let swapIndices = findBestSwapToReduceDifference(
                    upperGroup: lowerGroup,
                    lowerGroup: upperGroup,
                    currentDifference: abs(difference)
                ) {
                    // Swap tiles (note: swapIndices.upperIndex is into lowerGroup, swapIndices.lowerIndex is into upperGroup)
                    let temp = lowerGroup[swapIndices.upperIndex]
                    lowerGroup[swapIndices.upperIndex] = upperGroup[swapIndices.lowerIndex]
                    upperGroup[swapIndices.lowerIndex] = temp
                } else {
                    // Fallback: random swap
                    let upperIndex = Int.random(in: 0..<upperGroup.count)
                    let lowerIndex = Int.random(in: 0..<lowerGroup.count)
                    let temp = upperGroup[upperIndex]
                    upperGroup[upperIndex] = lowerGroup[lowerIndex]
                    lowerGroup[lowerIndex] = temp
                }
            }
            
            upperSum = calculateGroupSum(upperGroup)
            lowerSum = calculateGroupSum(lowerGroup)
            balanceAttempts += 1
            
            // Verify tile counts are still correct
            guard upperGroup.count == tilesPerGroup && lowerGroup.count == tilesPerGroup else {

                return generateInitialGameStateRecursive(depth: depth + 1)
            }
        }
        
        // Final verification: ensure groups are balanced
        upperSum = calculateGroupSum(upperGroup)
        lowerSum = calculateGroupSum(lowerGroup)
        totalSum = upperSum + lowerSum
        
        // Verify total sum is still even
        guard totalSum % 2 == 0 else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // If still not balanced after all attempts, regenerate
        if upperSum != lowerSum {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Ensure groups are different (swap between groups)
        var differenceAttempts = 0
        let maxDifferenceAttempts = 50
        
        while areGroupsIdentical(upperGroup, lowerGroup) && differenceAttempts < maxDifferenceAttempts {
            guard !upperGroup.isEmpty && !lowerGroup.isEmpty else { break }
            
            let randomIndex1 = Int.random(in: 0..<upperGroup.count)
            let randomIndex2 = Int.random(in: 0..<lowerGroup.count)
            
            // Swap tiles between groups
            let temp = upperGroup[randomIndex1]
            upperGroup[randomIndex1] = lowerGroup[randomIndex2]
            lowerGroup[randomIndex2] = temp
            
            differenceAttempts += 1
        }
        
        // Verify groups have correct tile counts before storing
        guard upperGroup.count == tilesPerGroup && lowerGroup.count == tilesPerGroup else {
            // Fallback: regenerate if count mismatch
            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Verify groups are balanced before storing
        upperSum = calculateGroupSum(upperGroup)
        lowerSum = calculateGroupSum(lowerGroup)
        totalSum = upperSum + lowerSum
        
        guard upperSum == lowerSum && totalSum % 2 == 0 else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // Store initial state (balanced with even total sum)
        self.upperGroupTiles = upperGroup
        self.lowerGroupTiles = lowerGroup
        
        // Perform random swaps to make sums unequal
        // Note: Swaps don't change total sum, so it will remain even
        performRandomSwaps()
        
        // Final verification before returning
        guard upperGroupTiles.count == tilesPerGroup && lowerGroupTiles.count == tilesPerGroup else {
            // Fallback: regenerate if count mismatch
            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // CRITICAL: Verify final state is balanceable (total sum is even, difference is even)
        let finalUpperSum = calculateGroupSum(upperGroupTiles)
        let finalLowerSum = calculateGroupSum(lowerGroupTiles)
        let finalTotalSum = finalUpperSum + finalLowerSum
        let finalDifference = abs(finalUpperSum - finalLowerSum)
        
        // CRITICAL: Verify tile counts before any further operations
        guard upperGroupTiles.count == tilesPerGroup && lowerGroupTiles.count == tilesPerGroup else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // CRITICAL: Total sum must be even (swaps don't change total sum, so this should always be true)
        guard finalTotalSum % 2 == 0 else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // If difference is odd (when total is even), we cannot balance - adjust or regenerate
        if finalDifference % 2 != 0 {

            // Try to adjust by swapping tiles with same parity
            adjustOddDifference()
            
            // Re-check after adjustment
            let newUpperSum = calculateGroupSum(upperGroupTiles)
            let newLowerSum = calculateGroupSum(lowerGroupTiles)
            let newDifference = abs(newUpperSum - newLowerSum)
            let newTotalSum = newUpperSum + newLowerSum
            
            // Verify tile counts after adjustment
            guard upperGroupTiles.count == tilesPerGroup && lowerGroupTiles.count == tilesPerGroup else {

                return generateInitialGameStateRecursive(depth: depth + 1)
            }
            
            if newTotalSum % 2 != 0 || newDifference % 2 != 0 {

                return generateInitialGameStateRecursive(depth: depth + 1)
            }
        }
        
        // ABSOLUTE FINAL VERIFICATION before returning
        let absoluteFinalUpperSum = calculateGroupSum(upperGroupTiles)
        let absoluteFinalLowerSum = calculateGroupSum(lowerGroupTiles)
        let absoluteFinalTotalSum = absoluteFinalUpperSum + absoluteFinalLowerSum
        let absoluteFinalDifference = abs(absoluteFinalUpperSum - absoluteFinalLowerSum)
        
        // CRITICAL: Total sum MUST be even, and difference MUST be even for balanceability
        guard absoluteFinalTotalSum % 2 == 0 else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        guard absoluteFinalDifference % 2 == 0 else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        
        // CRITICAL: Groups MUST have different sums at game start (player needs to balance them)
        if absoluteFinalUpperSum == absoluteFinalLowerSum {

            // Try to force a swap to make sums different
            if !upperGroupTiles.isEmpty && !lowerGroupTiles.isEmpty {
                // Find tiles with different values and swap them
                var swapped = false
                for upperIndex in 0..<upperGroupTiles.count {
                    for lowerIndex in 0..<lowerGroupTiles.count {
                        let upperTile = upperGroupTiles[upperIndex]
                        let lowerTile = lowerGroupTiles[lowerIndex]
                        if upperTile.numericValue != lowerTile.numericValue {
                            let temp = upperGroupTiles[upperIndex]
                            upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                            lowerGroupTiles[lowerIndex] = temp
                            swapped = true
                            break
                        }
                    }
                    if swapped { break }
                }
                
                // Re-check after swap
                let newUpperSum = calculateGroupSum(upperGroupTiles)
                let newLowerSum = calculateGroupSum(lowerGroupTiles)
                
                if newUpperSum == newLowerSum {

                    return generateInitialGameStateRecursive(depth: depth + 1)
                }
                // If swap succeeded and sums are now different, continue to final verification
            } else {
                return generateInitialGameStateRecursive(depth: depth + 1)
            }
        }
        
        // Final verification after potential swap
        let finalUpperSumCheck = calculateGroupSum(upperGroupTiles)
        let finalLowerSumCheck = calculateGroupSum(lowerGroupTiles)
        
        // CRITICAL: Verify tile counts before returning
        guard upperGroupTiles.count == tilesPerGroup && lowerGroupTiles.count == tilesPerGroup else {

            return generateInitialGameStateRecursive(depth: depth + 1)
        }
        

        
        return (upperGroupTiles, lowerGroupTiles)
    }
    
    private func generateSimpleFallback() -> (upperGroup: [MahjongTile], lowerGroup: [MahjongTile]) {
        let tilesPerGroup = difficultyMode.tilesPerGroup
        let totalTilesNeeded = difficultyMode.totalTilesCount
        
        var attempts = 0
        let maxAttempts = 50
        
        while attempts < maxAttempts {
            // Generate enough tiles (allow duplicates since each tile has unique UUID)
            var baseTiles: [MahjongTile] = []
            for suitType in TileSuitType.allCases {
                for value in 1...9 {
                    baseTiles.append(MahjongTile(suitType: suitType, numericValue: value))
                }
            }
            
            // Generate enough tiles to select from
            var allTiles: [MahjongTile] = []
            let tilesNeeded = max(totalTilesNeeded, baseTiles.count * 2)
            while allTiles.count < tilesNeeded {
                allTiles.append(contentsOf: baseTiles)
            }
            
            allTiles.shuffle()
            let selectedTiles = Array(allTiles.prefix(totalTilesNeeded))
            
            // CRITICAL: Verify we have exactly the right number of tiles
            guard selectedTiles.count == totalTilesNeeded else {

                attempts += 1
                continue
            }
            
            // Check if total sum is even
            let totalSum = selectedTiles.reduce(0) { $0 + $1.numericValue }
            if totalSum % 2 != 0 {
                attempts += 1
                continue
            }
            
            let upperGroup = Array(selectedTiles[0..<tilesPerGroup])
            let lowerGroup = Array(selectedTiles[tilesPerGroup..<totalTilesNeeded])
            
            // CRITICAL: Verify groups have correct counts
            guard upperGroup.count == tilesPerGroup && lowerGroup.count == tilesPerGroup else {

                attempts += 1
                continue
            }
            
            // Verify groups have correct count and total sum is even
            let upperSum = calculateGroupSum(upperGroup)
            let lowerSum = calculateGroupSum(lowerGroup)
            let finalTotalSum = upperSum + lowerSum
            
            if upperGroup.count == tilesPerGroup && lowerGroup.count == tilesPerGroup && finalTotalSum % 2 == 0 {
                self.upperGroupTiles = upperGroup
                self.lowerGroupTiles = lowerGroup
                
                // Ensure groups have different sums
                var upperSum = calculateGroupSum(upperGroupTiles)
                var lowerSum = calculateGroupSum(lowerGroupTiles)
                
                // If sums are equal, perform swaps to make them different
                if upperSum == lowerSum {
                    var swapAttempts = 0
                    while upperSum == lowerSum && swapAttempts < 50 {
                        guard !upperGroupTiles.isEmpty && !lowerGroupTiles.isEmpty else { break }
                        
                        // Find tiles with different values and swap them
                        var swapped = false
                        for upperIndex in 0..<upperGroupTiles.count {
                            for lowerIndex in 0..<lowerGroupTiles.count {
                                let upperTile = upperGroupTiles[upperIndex]
                                let lowerTile = lowerGroupTiles[lowerIndex]
                                if upperTile.numericValue != lowerTile.numericValue {
                                    let temp = upperGroupTiles[upperIndex]
                                    upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                                    lowerGroupTiles[lowerIndex] = temp
                                    swapped = true
                                    break
                                }
                            }
                            if swapped { break }
                        }
                        
                        if swapped {
                            upperSum = calculateGroupSum(upperGroupTiles)
                            lowerSum = calculateGroupSum(lowerGroupTiles)
                        }
                        swapAttempts += 1
                    }
                }
                
                // Verify sums are different before returning
                let finalUpperSum = calculateGroupSum(upperGroupTiles)
                let finalLowerSum = calculateGroupSum(lowerGroupTiles)
                
                // CRITICAL: Verify tile counts before returning
                guard upperGroupTiles.count == tilesPerGroup && lowerGroupTiles.count == tilesPerGroup else {

                    attempts += 1
                    continue
                }
                
                if finalUpperSum != finalLowerSum {
                    return (upperGroupTiles, lowerGroupTiles)
                }
            }
            
            attempts += 1
        }
        
        // Last resort: return something anyway, but ensure we have enough tiles
        var baseTiles: [MahjongTile] = []
        for suitType in TileSuitType.allCases {
            for value in 1...9 {
                baseTiles.append(MahjongTile(suitType: suitType, numericValue: value))
            }
        }
        
        // Generate enough tiles to select from
        var allTiles: [MahjongTile] = []
        let tilesNeeded = max(totalTilesNeeded, baseTiles.count * 2)
        while allTiles.count < tilesNeeded {
            allTiles.append(contentsOf: baseTiles)
        }
        
        allTiles.shuffle()
        let selectedTiles = Array(allTiles.prefix(totalTilesNeeded))
        
        // CRITICAL: Verify we have exactly the right number of tiles
        guard selectedTiles.count == totalTilesNeeded else {

            // This should never happen, but if it does, try to pad with duplicates
            var paddedTiles = selectedTiles
            while paddedTiles.count < totalTilesNeeded {
                paddedTiles.append(contentsOf: baseTiles.prefix(totalTilesNeeded - paddedTiles.count))
            }
            let finalTiles = Array(paddedTiles.prefix(totalTilesNeeded))
            let upperGroup = Array(finalTiles[0..<tilesPerGroup])
            let lowerGroup = Array(finalTiles[tilesPerGroup..<totalTilesNeeded])
            self.upperGroupTiles = upperGroup
            self.lowerGroupTiles = lowerGroup
            return (upperGroupTiles, lowerGroupTiles)
        }
        
        let upperGroup = Array(selectedTiles[0..<tilesPerGroup])
        let lowerGroup = Array(selectedTiles[tilesPerGroup..<totalTilesNeeded])
        
        self.upperGroupTiles = upperGroup
        self.lowerGroupTiles = lowerGroup
        
        // CRITICAL: Verify tile counts before proceeding
        guard upperGroupTiles.count == tilesPerGroup && lowerGroupTiles.count == tilesPerGroup else {

            // Try to fix by regenerating
            return generateInitialGameStateRecursive(depth: 0)
        }
        
        // Ensure groups have different sums
        var upperSum = calculateGroupSum(upperGroupTiles)
        var lowerSum = calculateGroupSum(lowerGroupTiles)
        
        // If sums are equal, perform swaps to make them different
        if upperSum == lowerSum {
            var swapAttempts = 0
            while upperSum == lowerSum && swapAttempts < 50 {
                guard !upperGroupTiles.isEmpty && !lowerGroupTiles.isEmpty else { break }
                
                // Find tiles with different values and swap them
                var swapped = false
                for upperIndex in 0..<upperGroupTiles.count {
                    for lowerIndex in 0..<lowerGroupTiles.count {
                        let upperTile = upperGroupTiles[upperIndex]
                        let lowerTile = lowerGroupTiles[lowerIndex]
                        if upperTile.numericValue != lowerTile.numericValue {
                            let temp = upperGroupTiles[upperIndex]
                            upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                            lowerGroupTiles[lowerIndex] = temp
                            swapped = true
                            break
                        }
                    }
                    if swapped { break }
                }
                
                if swapped {
                    upperSum = calculateGroupSum(upperGroupTiles)
                    lowerSum = calculateGroupSum(lowerGroupTiles)
                }
                swapAttempts += 1
            }
        }
        
        return (upperGroupTiles, lowerGroupTiles)
    }
    
    private func findBestTileToMove(from group: [MahjongTile], targetSum: Int, currentSum: Int) -> Int? {
        let difference = currentSum - targetSum
        
        for (index, tile) in group.enumerated() {
            if tile.numericValue == difference {
                return index
            }
        }
        
        // Find closest match
        var bestIndex: Int?
        var bestDifference = Int.max
        
        for (index, tile) in group.enumerated() {
            let newDifference = abs((currentSum - tile.numericValue) - targetSum)
            if newDifference < bestDifference {
                bestDifference = newDifference
                bestIndex = index
            }
        }
        
        return bestIndex
    }
    
    private func findBestSwapToReduceDifference(
        upperGroup: [MahjongTile],
        lowerGroup: [MahjongTile],
        currentDifference: Int
    ) -> (upperIndex: Int, lowerIndex: Int)? {
        // When swapping upperTile and lowerTile:
        // New difference = (upperSum - upperTile + lowerTile) - (lowerSum - lowerTile + upperTile)
        //                 = upperSum - lowerSum - 2 * (upperTile - lowerTile)
        //                 = currentDifference - 2 * (upperTile - lowerTile)
        // To reduce difference, we want: 2 * (upperTile - lowerTile) ≈ currentDifference
        // So: upperTile - lowerTile ≈ currentDifference / 2
        
        // Try to find a swap that exactly halves the difference
        for (upperIndex, upperTile) in upperGroup.enumerated() {
            for (lowerIndex, lowerTile) in lowerGroup.enumerated() {
                let swapDiff = upperTile.numericValue - lowerTile.numericValue
                let newDifference = abs(currentDifference - 2 * swapDiff)
                
                // If this swap would exactly balance, return it
                if newDifference == 0 {
                    return (upperIndex, lowerIndex)
                }
            }
        }
        
        // Find best approximation
        var bestSwap: (upperIndex: Int, lowerIndex: Int)?
        var bestNewDifference = Int.max
        
        for (upperIndex, upperTile) in upperGroup.enumerated() {
            for (lowerIndex, lowerTile) in lowerGroup.enumerated() {
                let swapDiff = upperTile.numericValue - lowerTile.numericValue
                let newDifference = abs(currentDifference - 2 * swapDiff)
                
                // Only consider swaps that reduce the difference
                if newDifference < currentDifference && newDifference < bestNewDifference {
                    bestNewDifference = newDifference
                    bestSwap = (upperIndex, lowerIndex)
                }
            }
        }
        
        return bestSwap
    }
    
    private func areGroupsIdentical(_ group1: [MahjongTile], _ group2: [MahjongTile]) -> Bool {
        guard group1.count == group2.count else { return false }
        
        let sorted1 = group1.sorted { $0.numericValue < $1.numericValue }
        let sorted2 = group2.sorted { $0.numericValue < $1.numericValue }
        
        return sorted1.elementsEqual(sorted2) { $0.numericValue == $1.numericValue && $0.suitType == $1.suitType }
    }
    
    private func performRandomSwaps() {
        // Perform random swaps to make sums unequal
        // The groups start balanced (equal sums), we need to swap tiles to make them different
        
        var upperSum = calculateGroupSum(upperGroupTiles)
        var lowerSum = calculateGroupSum(lowerGroupTiles)
        
        // If already different, ensure we have enough swaps to make it interesting
        if upperSum != lowerSum {
            // Already different, just do a few random swaps
            let swapCount = min(2, min(upperGroupTiles.count, lowerGroupTiles.count))
            for _ in 0..<swapCount {
                let upperIndex = Int.random(in: 0..<upperGroupTiles.count)
                let lowerIndex = Int.random(in: 0..<lowerGroupTiles.count)
                let temp = upperGroupTiles[upperIndex]
                upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                lowerGroupTiles[lowerIndex] = temp
            }
            return
        }
        
        // Groups are equal, need to make them different
        // Perform multiple random swaps with different values to create varied differences
        var swapCount = Int.random(in: 3...8) // Random number of swaps between 3 and 8
        swapCount = min(swapCount, min(upperGroupTiles.count, lowerGroupTiles.count))
        
        for _ in 0..<swapCount {
            // Find multiple candidate swaps with different values
            var candidates: [(upperIndex: Int, lowerIndex: Int, valueDiff: Int)] = []
            
            for upperIndex in 0..<upperGroupTiles.count {
                for lowerIndex in 0..<lowerGroupTiles.count {
                    let upperTile = upperGroupTiles[upperIndex]
                    let lowerTile = lowerGroupTiles[lowerIndex]
                    
                    // Only consider swaps with different values
                    if upperTile.numericValue != lowerTile.numericValue {
                        let valueDiff = abs(upperTile.numericValue - lowerTile.numericValue)
                        candidates.append((upperIndex, lowerIndex, valueDiff))
                    }
                }
            }
            
            if candidates.isEmpty {
                break
            }
            
            // Randomly select from candidates (prefer moderate differences for variety)
            // Filter candidates with value difference >= 2 for more variety
            let filteredCandidates = candidates.filter { $0.valueDiff >= 2 }
            let candidatesToUse = filteredCandidates.isEmpty ? candidates : filteredCandidates
            
            if let selectedCandidate = candidatesToUse.randomElement() {
                let temp = upperGroupTiles[selectedCandidate.upperIndex]
                upperGroupTiles[selectedCandidate.upperIndex] = lowerGroupTiles[selectedCandidate.lowerIndex]
                lowerGroupTiles[selectedCandidate.lowerIndex] = temp
            }
        }
        
        // Verify sums are different after swaps
        upperSum = calculateGroupSum(upperGroupTiles)
        lowerSum = calculateGroupSum(lowerGroupTiles)
        
        // If still equal after swaps, force a swap with different values
        if upperSum == lowerSum && !upperGroupTiles.isEmpty && !lowerGroupTiles.isEmpty {
            // Find ANY tiles with different values and swap them
            var swapped = false
            for upperIndex in 0..<upperGroupTiles.count {
                for lowerIndex in 0..<lowerGroupTiles.count {
                    let upperTile = upperGroupTiles[upperIndex]
                    let lowerTile = lowerGroupTiles[lowerIndex]
                    
                    // Swap only if tiles have different values (ensures sums become different)
                    if upperTile.numericValue != lowerTile.numericValue {
                        let temp = upperGroupTiles[upperIndex]
                        upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                        lowerGroupTiles[lowerIndex] = temp
                        swapped = true
                        break
                    }
                }
                if swapped { break }
            }
            
            // If we couldn't swap (all tiles have same value), regenerate
            if !swapped {
                // This shouldn't happen with diverse tiles, but handle it
                return
            }
        }
        
        // Verify final state: total sum must be even (swaps don't change total sum)
        // If total sum is even and groups have same count, difference must be even for balanceability
        var finalUpperSum = calculateGroupSum(upperGroupTiles)
        var finalLowerSum = calculateGroupSum(lowerGroupTiles)
        var finalTotalSum = finalUpperSum + finalLowerSum
        var finalDifference = abs(finalUpperSum - finalLowerSum)
        
        // CRITICAL: Total sum must be even (swaps don't change total sum, so this should always be true)
        // But we verify anyway
        guard finalTotalSum % 2 == 0 else {

            
            // This is a critical error - something went wrong. Just return without fixing
            // The calling function should handle this by regenerating
            return
        }
        
        // If difference is odd (when total is even), we cannot balance - adjust by swapping tiles with same parity
        var adjustmentAttempts = 0
        let maxAdjustmentAttempts = 10
        
        while finalDifference % 2 != 0 && adjustmentAttempts < maxAdjustmentAttempts {
            adjustOddDifference()
            
            finalUpperSum = calculateGroupSum(upperGroupTiles)
            finalLowerSum = calculateGroupSum(lowerGroupTiles)
            finalTotalSum = finalUpperSum + finalLowerSum
            finalDifference = abs(finalUpperSum - finalLowerSum)
            
            adjustmentAttempts += 1
            
            // Verify total sum is still even after adjustment
            guard finalTotalSum % 2 == 0 else {

                break
            }
        }
        
        // Final verification
        finalUpperSum = calculateGroupSum(upperGroupTiles)
        finalLowerSum = calculateGroupSum(lowerGroupTiles)
        finalTotalSum = finalUpperSum + finalLowerSum
        finalDifference = abs(finalUpperSum - finalLowerSum)
        
        if finalTotalSum % 2 != 0 {

        }
        
        if finalDifference % 2 != 0 {

        }
        
        // CRITICAL: Ensure groups have different sums after swaps
        if finalUpperSum == finalLowerSum {

            // Force a swap with different values
            var swapped = false
            for upperIndex in 0..<upperGroupTiles.count {
                for lowerIndex in 0..<lowerGroupTiles.count {
                    let upperTile = upperGroupTiles[upperIndex]
                    let lowerTile = lowerGroupTiles[lowerIndex]
                    if upperTile.numericValue != lowerTile.numericValue {
                        let temp = upperGroupTiles[upperIndex]
                        upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                        lowerGroupTiles[lowerIndex] = temp
                        swapped = true
                        break
                    }
                }
                if swapped { break }
            }
            
            if !swapped {

            }
        }
    }
    
    private func balanceGroupsToTarget(targetSum: Int) {
        // Emergency: balance groups to target sum using swaps (maintains tile count)
        // This should never be called if swaps are working correctly
        var upperSum = calculateGroupSum(upperGroupTiles)
        var lowerSum = calculateGroupSum(lowerGroupTiles)
        
        var attempts = 0
        let maxAttempts = 100
        
        while (upperSum != targetSum || lowerSum != targetSum) && attempts < maxAttempts {
            guard upperGroupTiles.count == difficultyMode.tilesPerGroup && 
                  lowerGroupTiles.count == difficultyMode.tilesPerGroup else {

                return
            }
            
            let upperDiff = upperSum - targetSum
            let lowerDiff = lowerSum - targetSum
            
            if upperDiff > 0 && lowerDiff < 0 {
                // Upper is too high, lower is too low - swap to reduce difference
                if let swapIndices = findBestSwapToReduceDifference(
                    upperGroup: upperGroupTiles,
                    lowerGroup: lowerGroupTiles,
                    currentDifference: upperDiff - lowerDiff
                ) {
                    let temp = upperGroupTiles[swapIndices.upperIndex]
                    upperGroupTiles[swapIndices.upperIndex] = lowerGroupTiles[swapIndices.lowerIndex]
                    lowerGroupTiles[swapIndices.lowerIndex] = temp
                } else {
                    // Fallback: random swap
                    let upperIndex = Int.random(in: 0..<upperGroupTiles.count)
                    let lowerIndex = Int.random(in: 0..<lowerGroupTiles.count)
                    let temp = upperGroupTiles[upperIndex]
                    upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                    lowerGroupTiles[lowerIndex] = temp
                }
            } else if upperDiff < 0 && lowerDiff > 0 {
                // Upper is too low, lower is too high - swap to reduce difference
                if let swapIndices = findBestSwapToReduceDifference(
                    upperGroup: lowerGroupTiles,
                    lowerGroup: upperGroupTiles,
                    currentDifference: lowerDiff - upperDiff
                ) {
                    let temp = lowerGroupTiles[swapIndices.upperIndex]
                    lowerGroupTiles[swapIndices.upperIndex] = upperGroupTiles[swapIndices.lowerIndex]
                    upperGroupTiles[swapIndices.lowerIndex] = temp
                } else {
                    // Fallback: random swap
                    let upperIndex = Int.random(in: 0..<upperGroupTiles.count)
                    let lowerIndex = Int.random(in: 0..<lowerGroupTiles.count)
                    let temp = upperGroupTiles[upperIndex]
                    upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                    lowerGroupTiles[lowerIndex] = temp
                }
            } else {
                // Already balanced or can't balance
                break
            }
            
            upperSum = calculateGroupSum(upperGroupTiles)
            lowerSum = calculateGroupSum(lowerGroupTiles)
            attempts += 1
            
            // Verify tile counts are still correct
            guard upperGroupTiles.count == difficultyMode.tilesPerGroup && 
                  lowerGroupTiles.count == difficultyMode.tilesPerGroup else {

                return
            }
        }
    }
    
    private func adjustOddDifference() {
        // Find tiles with same parity (both odd or both even) and swap them
        // This changes the difference by an even amount: diff = (upperTile - lowerTile) * 2
        var swapped = false
        for upperIndex in 0..<upperGroupTiles.count {
            for lowerIndex in 0..<lowerGroupTiles.count {
                let upperTile = upperGroupTiles[upperIndex]
                let lowerTile = lowerGroupTiles[lowerIndex]
                
                // Check if tiles have same parity (both odd or both even)
                let upperParity = upperTile.numericValue % 2
                let lowerParity = lowerTile.numericValue % 2
                
                if upperParity == lowerParity && upperTile.numericValue != lowerTile.numericValue {
                    // Swap tiles with same parity - this changes difference by even amount
                    let temp = upperGroupTiles[upperIndex]
                    upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
                    lowerGroupTiles[lowerIndex] = temp
                    swapped = true
                    break
                }
            }
            if swapped { break }
        }
        
        if !swapped {

        }
    }
    
    func swapTilesBetweenGroups(upperIndex: Int, lowerIndex: Int) {
        guard upperIndex < upperGroupTiles.count && lowerIndex < lowerGroupTiles.count else {
            return
        }
        
        let temp = upperGroupTiles[upperIndex]
        upperGroupTiles[upperIndex] = lowerGroupTiles[lowerIndex]
        lowerGroupTiles[lowerIndex] = temp
    }
    
    func calculateGroupSum(_ tiles: [MahjongTile]) -> Int {
        return tiles.reduce(0) { $0 + $1.numericValue }
    }
    
    func getCurrentUpperGroup() -> [MahjongTile] {
        return upperGroupTiles
    }
    
    func getCurrentLowerGroup() -> [MahjongTile] {
        return lowerGroupTiles
    }
    
    func checkIfGroupsAreBalanced() -> Bool {
        let upperSum = calculateGroupSum(upperGroupTiles)
        let lowerSum = calculateGroupSum(lowerGroupTiles)
        return upperSum == lowerSum
    }
}

