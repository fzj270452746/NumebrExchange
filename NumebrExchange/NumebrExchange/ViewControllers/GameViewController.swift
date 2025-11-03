//
//  GameViewController.swift
//  NumebrExchange
//
//  Created by Hades on 11/2/25.
//

import UIKit

class GameViewController: UIViewController {
    
    private let difficultyMode: GameDifficultyMode
    private var gameLogicCoordinator: GameLogicCoordinator!
    private var currentLevel: Int = 1
    
    private let headerContainerView = UIView()
    private let levelLabel = UILabel()
    private let timerLabel = UILabel()
    private let upperSumLabel = UILabel()
    private let lowerSumLabel = UILabel()
    private let backButton = UIButton(type: .system)
    
    private let upperGroupContainerView = UIView()
    private let lowerGroupContainerView = UIView()
    private var upperGroupTileViews: [MahjongTileView] = []
    private var lowerGroupTileViews: [MahjongTileView] = []
    
    private var selectedUpperTileIndex: Int?
    private var selectedLowerTileIndex: Int?
    
    private var gameTimer: Timer?
    private var remainingTime: TimeInterval = 0
    
    private let backgroundImageView = UIImageView()
    
    init(difficultyMode: GameDifficultyMode) {
        self.difficultyMode = difficultyMode
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureGameViewInterface()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if gameLogicCoordinator == nil {
            initializeNewLevel()
        }
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func configureGameViewInterface() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
        
        // Background
        backgroundImageView.image = UIImage(named: "mdurj-1")
        backgroundImageView.alpha = 0.05
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)
        
        // Header
        headerContainerView.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        headerContainerView.layer.cornerRadius = 12
        headerContainerView.layer.shadowColor = UIColor.black.cgColor
        headerContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        headerContainerView.layer.shadowOpacity = 0.2
        headerContainerView.layer.shadowRadius = 4
        headerContainerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerContainerView)
        
        levelLabel.font = UIFont.boldSystemFont(ofSize: 20)
        levelLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        levelLabel.textAlignment = .center
        levelLabel.translatesAutoresizingMaskIntoConstraints = false
        headerContainerView.addSubview(levelLabel)
        
        timerLabel.font = UIFont.boldSystemFont(ofSize: 24)
        timerLabel.textColor = UIColor(red: 0.8, green: 0.3, blue: 0.2, alpha: 1.0)
        timerLabel.textAlignment = .center
        timerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerContainerView.addSubview(timerLabel)
        
        backButton.setTitle("← Back", for: .normal)
        backButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        backButton.setTitleColor(UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0), for: .normal)
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        headerContainerView.addSubview(backButton)
        
        upperSumLabel.font = UIFont.boldSystemFont(ofSize: 18)
        upperSumLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        upperSumLabel.textAlignment = .center
        upperSumLabel.numberOfLines = 1
        upperSumLabel.adjustsFontSizeToFitWidth = true
        upperSumLabel.minimumScaleFactor = 0.7
        upperSumLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(upperSumLabel)
        
        lowerSumLabel.font = UIFont.boldSystemFont(ofSize: 18)
        lowerSumLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        lowerSumLabel.textAlignment = .center
        lowerSumLabel.numberOfLines = 1
        lowerSumLabel.adjustsFontSizeToFitWidth = true
        lowerSumLabel.minimumScaleFactor = 0.7
        lowerSumLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(lowerSumLabel)
        
        // Tile containers
        upperGroupContainerView.translatesAutoresizingMaskIntoConstraints = false
        upperGroupContainerView.clipsToBounds = false // Ensure tiles are not clipped
        view.addSubview(upperGroupContainerView)
        
        lowerGroupContainerView.translatesAutoresizingMaskIntoConstraints = false
        lowerGroupContainerView.clipsToBounds = false // Ensure tiles are not clipped
        view.addSubview(lowerGroupContainerView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            headerContainerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            headerContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            headerContainerView.heightAnchor.constraint(equalToConstant: 80),
            
            levelLabel.topAnchor.constraint(equalTo: headerContainerView.topAnchor, constant: 12),
            levelLabel.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
            
            timerLabel.topAnchor.constraint(equalTo: levelLabel.bottomAnchor, constant: 8),
            timerLabel.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
            
            backButton.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 16),
            backButton.centerYAnchor.constraint(equalTo: headerContainerView.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 80),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Upper sum label - ensure it's fully visible with proper constraints
            upperSumLabel.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: 8),
            upperSumLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            upperSumLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
            upperSumLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            upperSumLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 20),
            
            // Upper group container
            upperGroupContainerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            upperGroupContainerView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            upperGroupContainerView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
            upperGroupContainerView.topAnchor.constraint(equalTo: upperSumLabel.bottomAnchor, constant: 8),
            
            // Lower group container
            lowerGroupContainerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            lowerGroupContainerView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            lowerGroupContainerView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
            lowerGroupContainerView.topAnchor.constraint(equalTo: upperGroupContainerView.bottomAnchor, constant: 16),
            
            // Lower sum label - ensure it's fully visible above safe area bottom
            lowerSumLabel.topAnchor.constraint(equalTo: lowerGroupContainerView.bottomAnchor, constant: 8),
            lowerSumLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            lowerSumLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
            lowerSumLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            lowerSumLabel.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            lowerSumLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 20)
        ])
    }
    
    private func initializeNewLevel() {
        gameLogicCoordinator = GameLogicCoordinator(difficultyMode: difficultyMode)
        let gameState = gameLogicCoordinator.generateInitialGameState()
        
        // Verify tile counts
        let expectedTilesPerGroup = difficultyMode.tilesPerGroup

        
        if gameState.upperGroup.count != expectedTilesPerGroup {

        }
        
        if gameState.lowerGroup.count != expectedTilesPerGroup {

        }
        
        levelLabel.text = "Level \(currentLevel)"
        remainingTime = difficultyMode.timerDuration
        updateTimerDisplay()
        
        setupTileViews(upperTiles: gameState.upperGroup, lowerTiles: gameState.lowerGroup)
        updateSumLabels()
        
        startGameTimer()
    }
    
    private func setupTileViews(upperTiles: [MahjongTile], lowerTiles: [MahjongTile]) {
        // Clear existing views
        upperGroupTileViews.forEach { $0.removeFromSuperview() }
        lowerGroupTileViews.forEach { $0.removeFromSuperview() }
        upperGroupTileViews.removeAll()
        lowerGroupTileViews.removeAll()
        
        let rows = difficultyMode.gridRows
        let columns = difficultyMode.gridColumns
        let tilesPerGroup = difficultyMode.tilesPerGroup
        
        // Calculate tile size based on available space
        let availableWidth = view.bounds.width - 32 // 16px padding on each side
        let spacing: CGFloat = 8
        
        // Calculate available height for tiles
        // Account for header, sum labels, and spacing in compatibility mode
        let headerHeight: CGFloat = 80 + 10 // Header height + top margin
        let upperSumLabelHeight: CGFloat = 24 // Upper sum label height
        let lowerSumLabelHeight: CGFloat = 24 // Lower sum label height
        let spacingBetweenLabels: CGFloat = 8 // Spacing between label and container
        let spacingBetweenGroups: CGFloat = 16 // Spacing between two groups
        let bottomPadding: CGFloat = 20 // Bottom padding for safe area
        
        let availableHeight = view.bounds.height - view.safeAreaInsets.top - view.safeAreaInsets.bottom - headerHeight - upperSumLabelHeight - lowerSumLabelHeight - spacingBetweenLabels * 2 - spacingBetweenGroups - bottomPadding
        let maxHeightPerGroup = availableHeight / 2 // Each group can use half the available height
        
        let totalSpacing = CGFloat(columns - 1) * spacing
        let tileWidth = (availableWidth - totalSpacing) / CGFloat(columns)
        
        // Calculate tile height based on available height per group
        let maxTileHeightFromWidth = tileWidth * 1.2
        let maxTileHeightFromHeight = (maxHeightPerGroup - CGFloat(rows - 1) * spacing) / CGFloat(rows)
        let tileHeight = min(maxTileHeightFromWidth, maxTileHeightFromHeight, 140)
        
        // Ensure tile height is not too small
        let minTileHeight: CGFloat = 60
        let finalTileHeight = max(tileHeight, minTileHeight)
        
        if tileHeight < minTileHeight {

        }
        
        // Calculate container dimensions
        let containerWidth = CGFloat(columns) * tileWidth + totalSpacing
        // Calculate height to accommodate all rows: rows * tileHeight + (rows - 1) * spacing
        let containerHeight = CGFloat(rows) * finalTileHeight + CGFloat(rows - 1) * spacing
        
        // Remove existing width and height constraints if any
        var upperWidthConstraints: [NSLayoutConstraint] = []
        var upperHeightConstraints: [NSLayoutConstraint] = []
        var lowerWidthConstraints: [NSLayoutConstraint] = []
        var lowerHeightConstraints: [NSLayoutConstraint] = []
        
        // Find constraints in container views
        upperGroupContainerView.constraints.forEach { constraint in
            if constraint.firstAttribute == .width {
                upperWidthConstraints.append(constraint)
            } else if constraint.firstAttribute == .height {
                upperHeightConstraints.append(constraint)
            }
        }
        
        lowerGroupContainerView.constraints.forEach { constraint in
            if constraint.firstAttribute == .width {
                lowerWidthConstraints.append(constraint)
            } else if constraint.firstAttribute == .height {
                lowerHeightConstraints.append(constraint)
            }
        }
        
        // Find constraints in parent view
        view.constraints.forEach { constraint in
            if constraint.firstItem === upperGroupContainerView || constraint.secondItem === upperGroupContainerView {
                if constraint.firstAttribute == .width || constraint.secondAttribute == .width {
                    upperWidthConstraints.append(constraint)
                } else if constraint.firstAttribute == .height || constraint.secondAttribute == .height {
                    upperHeightConstraints.append(constraint)
                }
            }
            if constraint.firstItem === lowerGroupContainerView || constraint.secondItem === lowerGroupContainerView {
                if constraint.firstAttribute == .width || constraint.secondAttribute == .width {
                    lowerWidthConstraints.append(constraint)
                } else if constraint.firstAttribute == .height || constraint.secondAttribute == .height {
                    lowerHeightConstraints.append(constraint)
                }
            }
        }
        
        // Deactivate existing constraints
        upperWidthConstraints.forEach { $0.isActive = false }
        upperHeightConstraints.forEach { $0.isActive = false }
        lowerWidthConstraints.forEach { $0.isActive = false }
        lowerHeightConstraints.forEach { $0.isActive = false }
        
        // Update container width and height constraints
        upperGroupContainerView.widthAnchor.constraint(equalToConstant: containerWidth).isActive = true
        upperGroupContainerView.heightAnchor.constraint(equalToConstant: containerHeight).isActive = true
        lowerGroupContainerView.widthAnchor.constraint(equalToConstant: containerWidth).isActive = true
        lowerGroupContainerView.heightAnchor.constraint(equalToConstant: containerHeight).isActive = true
        
        // Find and update top constraint for upper group
        var topConstraint: NSLayoutConstraint?
        view.constraints.forEach { constraint in
            if (constraint.firstItem === upperGroupContainerView && constraint.secondItem === upperSumLabel) ||
               (constraint.secondItem === upperGroupContainerView && constraint.firstItem === upperSumLabel) {
                if constraint.firstAttribute == .top || constraint.secondAttribute == .top {
                    topConstraint = constraint
                }
            }
        }
        
        // Find lower group constraint
        var lowerTopConstraint: NSLayoutConstraint?
        view.constraints.forEach { constraint in
            if (constraint.firstItem === lowerGroupContainerView && constraint.secondItem === upperGroupContainerView) ||
               (constraint.secondItem === lowerGroupContainerView && constraint.firstItem === upperGroupContainerView) {
                if constraint.firstAttribute == .top || constraint.secondAttribute == .top {
                    lowerTopConstraint = constraint
                }
            }
        }
        
        // Calculate vertical spacing to center the groups, but ensure labels are visible
        // In compatibility mode, we need to be more careful about spacing
        let screenAvailableHeight = view.bounds.height - view.safeAreaInsets.top - view.safeAreaInsets.bottom - headerHeight - upperSumLabelHeight - lowerSumLabelHeight - spacingBetweenLabels * 2
        let groupsTotalHeight = containerHeight * 2 + spacingBetweenGroups // Two groups + spacing
        let topOffset = max(8, min(16, (screenAvailableHeight - groupsTotalHeight) / 2)) // Cap at reasonable values for compatibility mode
        
        // Update the constraint between upperSumLabel and upperGroupContainerView
        if let existingConstraint = topConstraint {
            existingConstraint.constant = topOffset
        } else {
            // Find and update any existing constraint
            view.constraints.forEach { constraint in
                if (constraint.firstItem === upperGroupContainerView && constraint.secondItem === upperSumLabel) ||
                   (constraint.secondItem === upperGroupContainerView && constraint.firstItem === upperSumLabel) {
                    if constraint.firstAttribute == .top || constraint.secondAttribute == .top {
                        constraint.constant = topOffset
                    }
                }
            }
        }
        
        // Update the constraint between upperGroupContainerView and lowerGroupContainerView
        if let existingLowerTopConstraint = lowerTopConstraint {
            existingLowerTopConstraint.constant = spacingBetweenGroups
        } else {
            // Find and update any existing constraint
            view.constraints.forEach { constraint in
                if (constraint.firstItem === lowerGroupContainerView && constraint.secondItem === upperGroupContainerView) ||
                   (constraint.secondItem === lowerGroupContainerView && constraint.firstItem === upperGroupContainerView) {
                    if constraint.firstAttribute == .top || constraint.secondAttribute == .top {
                        constraint.constant = spacingBetweenGroups
                    }
                }
            }
        }
        
        // Ensure we have exactly tilesPerGroup tiles for each group
        guard upperTiles.count >= tilesPerGroup && lowerTiles.count >= tilesPerGroup else {

            return
        }
        
        // Upper group - each group displays all its tiles in gridRows x gridColumns layout
        let upperTilesToDisplay = Array(upperTiles[0..<tilesPerGroup])
        for (index, tile) in upperTilesToDisplay.enumerated() {
            let row = index / columns
            let col = index % columns
            
            let tileView = MahjongTileView()
            tileView.configureWithTile(tile)
            tileView.tag = index
            tileView.translatesAutoresizingMaskIntoConstraints = false
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(upperTileTapped(_:)))
            tileView.addGestureRecognizer(tapGesture)
            
            upperGroupContainerView.addSubview(tileView)
            upperGroupTileViews.append(tileView)
            
            NSLayoutConstraint.activate([
                tileView.widthAnchor.constraint(equalToConstant: tileWidth),
                tileView.heightAnchor.constraint(equalToConstant: finalTileHeight),
                tileView.leadingAnchor.constraint(equalTo: upperGroupContainerView.leadingAnchor, constant: CGFloat(col) * (tileWidth + spacing)),
                tileView.topAnchor.constraint(equalTo: upperGroupContainerView.topAnchor, constant: CGFloat(row) * (finalTileHeight + spacing))
            ])
        }
        
        // Lower group - each group displays all its tiles in gridRows x gridColumns layout
        let lowerTilesToDisplay = Array(lowerTiles[0..<tilesPerGroup])
        for (index, tile) in lowerTilesToDisplay.enumerated() {
            let row = index / columns
            let col = index % columns
            
            let tileView = MahjongTileView()
            tileView.configureWithTile(tile)
            tileView.tag = index
            tileView.translatesAutoresizingMaskIntoConstraints = false
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(lowerTileTapped(_:)))
            tileView.addGestureRecognizer(tapGesture)
            
            lowerGroupContainerView.addSubview(tileView)
            lowerGroupTileViews.append(tileView)
            
            NSLayoutConstraint.activate([
                tileView.widthAnchor.constraint(equalToConstant: tileWidth),
                tileView.heightAnchor.constraint(equalToConstant: finalTileHeight),
                tileView.leadingAnchor.constraint(equalTo: lowerGroupContainerView.leadingAnchor, constant: CGFloat(col) * (tileWidth + spacing)),
                tileView.topAnchor.constraint(equalTo: lowerGroupContainerView.topAnchor, constant: CGFloat(row) * (finalTileHeight + spacing))
            ])
        }
        
        // Verify all tiles are displayed

        
        if upperGroupTileViews.count != tilesPerGroup {

        }
        
        if lowerGroupTileViews.count != tilesPerGroup {

        }
        
        assert(upperGroupTileViews.count == tilesPerGroup, "Upper group should have \(tilesPerGroup) tiles, but has \(upperGroupTileViews.count)")
        assert(lowerGroupTileViews.count == tilesPerGroup, "Lower group should have \(tilesPerGroup) tiles, but has \(lowerGroupTileViews.count)")
    }
    
    @objc private func backButtonTapped() {
        gameTimer?.invalidate()
        
        // Save to leaderboard only if level > 1 when returning to home
        if currentLevel > 1 {
            LeaderboardDataManager.shared.saveLeaderboardEntry(mode: difficultyMode, levelReached: currentLevel)
        }
        
        dismiss(animated: true)
    }
    
    @objc private func upperTileTapped(_ gesture: UITapGestureRecognizer) {
        guard let tileView = gesture.view as? MahjongTileView else { return }
        let index = tileView.tag
        
        tileView.animateTap()
        
        if let selectedIndex = selectedUpperTileIndex {
            if selectedIndex == index {
                // Deselect
                upperGroupTileViews[selectedIndex].isSelected = false
                selectedUpperTileIndex = nil
            } else {
                // Reselect
                upperGroupTileViews[selectedIndex].isSelected = false
                tileView.isSelected = true
                selectedUpperTileIndex = index
            }
        } else {
            // Select
            tileView.isSelected = true
            selectedUpperTileIndex = index
            
            // Check if lower tile is selected
            if let lowerIndex = selectedLowerTileIndex {
                performTileSwap(upperIndex: index, lowerIndex: lowerIndex)
            }
        }
    }
    
    @objc private func lowerTileTapped(_ gesture: UITapGestureRecognizer) {
        guard let tileView = gesture.view as? MahjongTileView else { return }
        let index = tileView.tag
        
        tileView.animateTap()
        
        if let selectedIndex = selectedLowerTileIndex {
            if selectedIndex == index {
                // Deselect
                lowerGroupTileViews[selectedIndex].isSelected = false
                selectedLowerTileIndex = nil
            } else {
                // Reselect
                lowerGroupTileViews[selectedIndex].isSelected = false
                tileView.isSelected = true
                selectedLowerTileIndex = index
            }
        } else {
            // Select
            tileView.isSelected = true
            selectedLowerTileIndex = index
            
            // Check if upper tile is selected
            if let upperIndex = selectedUpperTileIndex {
                performTileSwap(upperIndex: upperIndex, lowerIndex: index)
            }
        }
    }
    
    private func performTileSwap(upperIndex: Int, lowerIndex: Int) {
        gameLogicCoordinator.swapTilesBetweenGroups(upperIndex: upperIndex, lowerIndex: lowerIndex)
        
        // Update tile views
        let upperTiles = gameLogicCoordinator.getCurrentUpperGroup()
        let lowerTiles = gameLogicCoordinator.getCurrentLowerGroup()
        
        upperGroupTileViews[upperIndex].configureWithTile(upperTiles[upperIndex])
        lowerGroupTileViews[lowerIndex].configureWithTile(lowerTiles[lowerIndex])
        
        // Deselect
        upperGroupTileViews[upperIndex].isSelected = false
        lowerGroupTileViews[lowerIndex].isSelected = false
        selectedUpperTileIndex = nil
        selectedLowerTileIndex = nil
        
        updateSumLabels()
        
        // Check win condition
        if gameLogicCoordinator.checkIfGroupsAreBalanced() {
            handleLevelCompletion()
        }
    }
    
    private func updateSumLabels() {
        let upperSum = gameLogicCoordinator.calculateGroupSum(gameLogicCoordinator.getCurrentUpperGroup())
        let lowerSum = gameLogicCoordinator.calculateGroupSum(gameLogicCoordinator.getCurrentLowerGroup())
        let totalSum = upperSum + lowerSum
        
        // CRITICAL: Verify total sum is even (should always be true since swaps don't change total sum)
        if totalSum % 2 != 0 {

            // This should never happen, but log it for debugging
        }
        
        upperSumLabel.text = "Upper Sum: \(upperSum)"
        lowerSumLabel.text = "Lower Sum: \(lowerSum)"
        
        // Color coding
        if upperSum == lowerSum {
            upperSumLabel.textColor = UIColor(red: 0.2, green: 0.7, blue: 0.3, alpha: 1.0)
            lowerSumLabel.textColor = UIColor(red: 0.2, green: 0.7, blue: 0.3, alpha: 1.0)
        } else {
            upperSumLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
            lowerSumLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        }
    }
    
    private func startGameTimer() {
        gameTimer?.invalidate()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.remainingTime -= 0.1
            
            if self.remainingTime <= 0 {
                self.handleTimeExpired()
            } else {
                self.updateTimerDisplay()
            }
        }
    }
    
    private func updateTimerDisplay() {
        let seconds = Int(remainingTime)
        let milliseconds = Int((remainingTime - Double(seconds)) * 10)
        timerLabel.text = String(format: "%d.%01d", seconds, milliseconds)
        
        if remainingTime < 5 {
            timerLabel.textColor = UIColor(red: 0.9, green: 0.2, blue: 0.2, alpha: 1.0)
        } else {
            timerLabel.textColor = UIColor(red: 0.8, green: 0.3, blue: 0.2, alpha: 1.0)
        }
    }
    
    private func handleLevelCompletion() {
        gameTimer?.invalidate()
        
        // Don't save to leaderboard here - only save when returning to home or failing
        currentLevel += 1
        
        let alertView = CustomAlertView()
        alertView.configureAlert(
            title: "Level Complete!",
            message: "Congratulations! You've completed level \(currentLevel - 1). Starting level \(currentLevel)...",
            buttonTitles: ["Continue"],
            actions: [{ [weak self] in
                alertView.dismiss()
                self?.initializeNewLevel()
            }]
        )
        alertView.show(in: view)
    }
    
    private func handleTimeExpired() {
        gameTimer?.invalidate()
        
        // Save current progress only if level > 1 when game fails
        if currentLevel > 1 {
            LeaderboardDataManager.shared.saveLeaderboardEntry(mode: difficultyMode, levelReached: currentLevel)
        }
        
        let alertView = CustomAlertView()
        alertView.configureAlert(
            title: "Time's Up!",
            message: "You reached level \(currentLevel). Better luck next time!",
            buttonTitles: ["Retry", "Back to Menu"],
            actions: [
                { [weak self] in
                    alertView.dismiss()
                    self?.restartGame()
                },
                { [weak self] in
                    alertView.dismiss()
                    self?.dismiss(animated: true)
                }
            ]
        )
        alertView.show(in: view)
    }
    
    private func restartGame() {
        currentLevel = 1
        selectedUpperTileIndex = nil
        selectedLowerTileIndex = nil
        gameTimer?.invalidate()
        initializeNewLevel()
    }
    
    deinit {
        gameTimer?.invalidate()
    }
}

