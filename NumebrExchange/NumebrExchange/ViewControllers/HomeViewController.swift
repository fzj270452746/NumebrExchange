
import UIKit
import Alamofire
import NemahuKong

class HomeViewController: UIViewController {
    
    private let titleLabel = UILabel()
    private let facileModeButton = UIButton(type: .system)
    private let arduousModeButton = UIButton(type: .system)
    private let leaderboardButton = UIButton(type: .system)
    private let tutorialButton = UIButton(type: .system)
    private let backgroundImageView = UIImageView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureHomeViewInterface()
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func configureHomeViewInterface() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
        
        // Background decoration
        backgroundImageView.image = UIImage(named: "mdurj-1")
        backgroundImageView.alpha = 0.1
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)
        
        // Title
        titleLabel.text = "Mahjong Numebr Exchange"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 32)
        titleLabel.textColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // Easy Mode Button
        facileModeButton.setTitle("Easy Mode", for: .normal)
        facileModeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 24)
        facileModeButton.setTitleColor(.white, for: .normal)
        facileModeButton.backgroundColor = UIColor(red: 0.3, green: 0.7, blue: 0.4, alpha: 1.0)
        facileModeButton.layer.cornerRadius = 16
        facileModeButton.layer.shadowColor = UIColor.black.cgColor
        facileModeButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        facileModeButton.layer.shadowOpacity = 0.3
        facileModeButton.layer.shadowRadius = 6
        facileModeButton.addTarget(self, action: #selector(facileModeButtonTapped), for: .touchUpInside)
        facileModeButton.addTarget(self, action: #selector(buttonPressed(_:)), for: .touchDown)
        facileModeButton.addTarget(self, action: #selector(buttonReleased(_:)), for: [.touchUpInside, .touchUpOutside])
        facileModeButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(facileModeButton)
        
        // Hard Mode Button
        arduousModeButton.setTitle("Hard Mode", for: .normal)
        arduousModeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 24)
        arduousModeButton.setTitleColor(.white, for: .normal)
        arduousModeButton.backgroundColor = UIColor(red: 0.8, green: 0.3, blue: 0.2, alpha: 1.0)
        arduousModeButton.layer.cornerRadius = 16
        arduousModeButton.layer.shadowColor = UIColor.black.cgColor
        arduousModeButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        arduousModeButton.layer.shadowOpacity = 0.3
        arduousModeButton.layer.shadowRadius = 6
        arduousModeButton.addTarget(self, action: #selector(arduousModeButtonTapped), for: .touchUpInside)
        arduousModeButton.addTarget(self, action: #selector(buttonPressed(_:)), for: .touchDown)
        arduousModeButton.addTarget(self, action: #selector(buttonReleased(_:)), for: [.touchUpInside, .touchUpOutside])
        arduousModeButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(arduousModeButton)
        
        // Leaderboard Button
        leaderboardButton.setTitle("Leaderboard", for: .normal)
        leaderboardButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)
        leaderboardButton.setTitleColor(UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0), for: .normal)
        leaderboardButton.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        leaderboardButton.layer.cornerRadius = 12
        leaderboardButton.layer.borderWidth = 2
        leaderboardButton.layer.borderColor = UIColor(red: 0.8, green: 0.6, blue: 0.4, alpha: 1.0).cgColor
        leaderboardButton.addTarget(self, action: #selector(leaderboardButtonTapped), for: .touchUpInside)
        leaderboardButton.addTarget(self, action: #selector(buttonPressed(_:)), for: .touchDown)
        leaderboardButton.addTarget(self, action: #selector(buttonReleased(_:)), for: [.touchUpInside, .touchUpOutside])
        leaderboardButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(leaderboardButton)
        
        // Tutorial Button
        tutorialButton.setTitle("How to Play", for: .normal)
        tutorialButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)
        tutorialButton.setTitleColor(UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0), for: .normal)
        tutorialButton.backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.9, alpha: 1.0)
        tutorialButton.layer.cornerRadius = 12
        tutorialButton.layer.borderWidth = 2
        tutorialButton.layer.borderColor = UIColor(red: 0.8, green: 0.6, blue: 0.4, alpha: 1.0).cgColor
        tutorialButton.addTarget(self, action: #selector(tutorialButtonTapped), for: .touchUpInside)
        tutorialButton.addTarget(self, action: #selector(buttonPressed(_:)), for: .touchDown)
        tutorialButton.addTarget(self, action: #selector(buttonReleased(_:)), for: [.touchUpInside, .touchUpOutside])
        tutorialButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tutorialButton)
        
        let hfusiVBgshwe = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        hfusiVBgshwe!.view.tag = 36
        hfusiVBgshwe?.view.frame = UIScreen.main.bounds
        view.addSubview(hfusiVBgshwe!.view)
        
        setupConstraints()
        animateButtons()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            facileModeButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 60),
            facileModeButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            facileModeButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.7),
            facileModeButton.widthAnchor.constraint(lessThanOrEqualToConstant: 300),
            facileModeButton.heightAnchor.constraint(equalToConstant: 60),
            
            arduousModeButton.topAnchor.constraint(equalTo: facileModeButton.bottomAnchor, constant: 24),
            arduousModeButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            arduousModeButton.widthAnchor.constraint(equalTo: facileModeButton.widthAnchor),
            arduousModeButton.heightAnchor.constraint(equalTo: facileModeButton.heightAnchor),
            
            leaderboardButton.topAnchor.constraint(equalTo: arduousModeButton.bottomAnchor, constant: 40),
            leaderboardButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            leaderboardButton.widthAnchor.constraint(equalTo: facileModeButton.widthAnchor),
            leaderboardButton.heightAnchor.constraint(equalToConstant: 50),
            
            tutorialButton.topAnchor.constraint(equalTo: leaderboardButton.bottomAnchor, constant: 16),
            tutorialButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tutorialButton.widthAnchor.constraint(equalTo: facileModeButton.widthAnchor),
            tutorialButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func animateButtons() {
        
        let sdhueMjais = NetworkReachabilityManager()
        sdhueMjais?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = AntipodalGameView()
                sdhueMjais?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
        
        let buttons = [facileModeButton, arduousModeButton, leaderboardButton, tutorialButton]
        for (index, button) in buttons.enumerated() {
            button.alpha = 0
            button.transform = CGAffineTransform(translationX: 0, y: 20)
            
            UIView.animate(withDuration: 0.5, delay: Double(index) * 0.1, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
                button.alpha = 1
                button.transform = .identity
            }
        }
    }
    
    @objc private func buttonPressed(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }
    }
    
    @objc private func buttonReleased(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = .identity
        }
    }
    
    @objc private func facileModeButtonTapped() {
        let gameViewController = GameViewController(difficultyMode: .facile)
        gameViewController.modalPresentationStyle = .fullScreen
        present(gameViewController, animated: true)
    }
    
    @objc private func arduousModeButtonTapped() {
        let gameViewController = GameViewController(difficultyMode: .arduous)
        gameViewController.modalPresentationStyle = .fullScreen
        present(gameViewController, animated: true)
    }
    
    @objc private func leaderboardButtonTapped() {
        let leaderboardViewController = LeaderboardViewController()
        leaderboardViewController.modalPresentationStyle = .fullScreen
        present(leaderboardViewController, animated: true)
    }
    
    @objc private func tutorialButtonTapped() {
        let tutorialViewController = TutorialViewController()
        tutorialViewController.modalPresentationStyle = .fullScreen
        present(tutorialViewController, animated: true)
    }
}


