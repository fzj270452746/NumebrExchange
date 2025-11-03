//
//  LeaderboardViewController.swift
//  NumebrExchange
//
//  Created by Hades on 11/2/25.
//

import UIKit

class LeaderboardViewController: UIViewController {
    
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    private let modeSegmentedControl = UISegmentedControl(items: ["Easy", "Hard"])
    private let tableView = UITableView()
    private let emptyStateLabel = UILabel()
    
    private var currentMode: GameDifficultyMode = .facile
    private var leaderboardEntries: [LeaderboardEntry] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureLeaderboardViewInterface()
        loadLeaderboardData()
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func configureLeaderboardViewInterface() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
        
        // Header
        headerView.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        headerView.layer.shadowColor = UIColor.black.cgColor
        headerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        headerView.layer.shadowOpacity = 0.2
        headerView.layer.shadowRadius = 4
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)
        
        titleLabel.text = "Leaderboard"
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
        
        modeSegmentedControl.selectedSegmentIndex = 0
        modeSegmentedControl.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        modeSegmentedControl.selectedSegmentTintColor = UIColor(red: 0.7, green: 0.5, blue: 0.3, alpha: 1.0)
        modeSegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)], for: .selected)
        modeSegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 0.6)], for: .normal)
        modeSegmentedControl.addTarget(self, action: #selector(modeChanged), for: .valueChanged)
        modeSegmentedControl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(modeSegmentedControl)
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.register(LeaderboardTableViewCell.self, forCellReuseIdentifier: "LeaderboardCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        emptyStateLabel.text = "No records yet.\nPlay the game to see your scores here!"
        emptyStateLabel.font = UIFont.systemFont(ofSize: 18)
        emptyStateLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 0.6)
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
        emptyStateLabel.isHidden = true
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateLabel)
        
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
            
            modeSegmentedControl.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 16),
            modeSegmentedControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modeSegmentedControl.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.6),
            modeSegmentedControl.widthAnchor.constraint(lessThanOrEqualToConstant: 300),
            
            tableView.topAnchor.constraint(equalTo: modeSegmentedControl.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func modeChanged() {
        currentMode = modeSegmentedControl.selectedSegmentIndex == 0 ? .facile : .arduous
        loadLeaderboardData()
    }
    
    private func loadLeaderboardData() {
        leaderboardEntries = LeaderboardDataManager.shared.fetchLeaderboardEntries(for: currentMode)
        tableView.reloadData()
        emptyStateLabel.isHidden = !leaderboardEntries.isEmpty
    }
}

extension LeaderboardViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return leaderboardEntries.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LeaderboardCell", for: indexPath) as! LeaderboardTableViewCell
        let entry = leaderboardEntries[indexPath.row]
        cell.configureWithEntry(entry, rank: indexPath.row + 1)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
}

class LeaderboardTableViewCell: UITableViewCell {
    private let rankLabel = UILabel()
    private let levelLabel = UILabel()
    private let dateLabel = UILabel()
    private let containerView = UIView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureCell()
    }
    
    private func configureCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        containerView.layer.cornerRadius = 8
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 1)
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowRadius = 2
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        rankLabel.font = UIFont.boldSystemFont(ofSize: 20)
        rankLabel.textColor = UIColor(red: 0.7, green: 0.5, blue: 0.3, alpha: 1.0)
        rankLabel.textAlignment = .center
        rankLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(rankLabel)
        
        levelLabel.font = UIFont.boldSystemFont(ofSize: 18)
        levelLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        levelLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(levelLabel)
        
        dateLabel.font = UIFont.systemFont(ofSize: 14)
        dateLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 0.6)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(dateLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            rankLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            rankLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            rankLabel.widthAnchor.constraint(equalToConstant: 50),
            
            levelLabel.leadingAnchor.constraint(equalTo: rankLabel.trailingAnchor, constant: 16),
            levelLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            dateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            dateLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }
    
    func configureWithEntry(_ entry: LeaderboardEntry, rank: Int) {
        rankLabel.text = "#\(rank)"
        levelLabel.text = "Level \(entry.levelReached)"
        
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        dateLabel.text = formatter.string(from: entry.timestamp)
    }
}


