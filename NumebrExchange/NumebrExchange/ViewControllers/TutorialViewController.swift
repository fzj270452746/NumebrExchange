//
//  TutorialViewController.swift
//  NumebrExchange
//
//  Created by Hades on 11/2/25.
//

import UIKit

class TutorialViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureTutorialViewInterface()
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func configureTutorialViewInterface() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
        
        // Header
        headerView.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        headerView.layer.shadowColor = UIColor.black.cgColor
        headerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        headerView.layer.shadowOpacity = 0.2
        headerView.layer.shadowRadius = 4
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)
        
        titleLabel.text = "How to Play"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)
        
        closeButton.setTitle("✕", for: .normal)
        closeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 24)
        closeButton.setTitleColor(UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0), for: .normal)
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(closeButton)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        setupTutorialContent()
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 80),
            
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            closeButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            closeButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44),
            
            scrollView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func setupTutorialContent() {
        let tutorialSteps = [
            ("Game Objective", "Swap tiles between the upper and lower groups to make their sums equal. Each tile has a numeric value (1-9), and your goal is to balance both groups."),
            ("Game Modes", "Easy Mode: 2x4 grid (8 tiles total) with 20 seconds per level.\n\nHard Mode: 3x5 grid (15 tiles total) with 30 seconds per level."),
            ("How to Play", "1. Tap a tile from the upper group\n2. Tap a tile from the lower group\n3. The tiles will swap automatically\n4. Continue swapping until both sums match\n5. Complete as many levels as possible within the time limit!"),
            ("Scoring", "Each completed level increases your score. Your highest level reached is saved to the leaderboard. Try to beat your own record!"),
            ("Tips", "• Look for tiles that can balance the difference\n• Plan your swaps ahead\n• Watch the timer - speed matters!\n• Practice makes perfect!")
        ]
        
        var previousView: UIView?
        
        for (index, (title, description)) in tutorialSteps.enumerated() {
            let stepView = createStepView(title: title, description: description, stepNumber: index + 1)
            stepView.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview(stepView)
            
            NSLayoutConstraint.activate([
                stepView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
                stepView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
                
                stepView.topAnchor.constraint(equalTo: previousView?.bottomAnchor ?? contentView.topAnchor, constant: previousView == nil ? 20 : 24)
            ])
            
            if index == tutorialSteps.count - 1 {
                stepView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20).isActive = true
            }
            
            previousView = stepView
        }
    }
    
    private func createStepView(title: String, description: String, stepNumber: Int) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowRadius = 4
        
        let stepNumberLabel = UILabel()
        stepNumberLabel.text = "\(stepNumber)"
        stepNumberLabel.font = UIFont.boldSystemFont(ofSize: 24)
        stepNumberLabel.textColor = UIColor(red: 0.7, green: 0.5, blue: 0.3, alpha: 1.0)
        stepNumberLabel.textAlignment = .center
        stepNumberLabel.backgroundColor = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
        stepNumberLabel.layer.cornerRadius = 20
        stepNumberLabel.clipsToBounds = true
        stepNumberLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(stepNumberLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = UIFont.systemFont(ofSize: 16)
        descriptionLabel.textColor = UIColor(red: 0.4, green: 0.3, blue: 0.2, alpha: 1.0)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            stepNumberLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            stepNumberLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            stepNumberLabel.widthAnchor.constraint(equalToConstant: 40),
            stepNumberLabel.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.leadingAnchor.constraint(equalTo: stepNumberLabel.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            descriptionLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
        
        return containerView
    }
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
}


