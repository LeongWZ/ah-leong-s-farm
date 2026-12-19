import UIKit

class MainMenuViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupUI()
    }

    private func setupBackground() {
        let backgroundImageView = UIImageView(frame: view.bounds)
        backgroundImageView.image = UIImage(imageLiteralResourceName: "background")
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)
        view.sendSubviewToBack(backgroundImageView)

        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setupUI() {
        let titleLabel = UILabel()
        titleLabel.text = "Ah Leong's Farm"
        titleLabel.textAlignment = .center
        titleLabel.font = UIFont(name: "Press Start 2P", size: 24)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let newGameButton = createButton(title: "New Game", color: .systemGreen, action: #selector(startButtonTapped))
        let loadGameButton = createButton(title: "Load Game", color: .systemBlue, action: #selector(loadButtonTapped))
        let privacyButton = createButton(
            title: "Privacy Policy", color: .darkGray, action: #selector(openPrivacyPolicy)
        )

        let menu = UIStackView(arrangedSubviews: [titleLabel, newGameButton, loadGameButton, privacyButton])
        menu.axis = .vertical
        menu.alignment = .center
        menu.spacing = 12
        menu.setCustomSpacing(20, after: titleLabel)
        menu.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(menu)

        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            menu.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            menu.centerYAnchor.constraint(equalTo: safeArea.centerYAnchor),
            newGameButton.widthAnchor.constraint(equalToConstant: 200),
            newGameButton.heightAnchor.constraint(equalToConstant: 50),
            loadGameButton.widthAnchor.constraint(equalTo: newGameButton.widthAnchor),
            loadGameButton.heightAnchor.constraint(equalTo: newGameButton.heightAnchor),
            privacyButton.widthAnchor.constraint(equalTo: newGameButton.widthAnchor),
            privacyButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func createButton(title: String, color: UIColor, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.backgroundColor = color
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        button.titleLabel?.font = UIFont(name: "Press Start 2P", size: 12)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc func startButtonTapped() {
        let gameViewController = ViewController()
        present(gameViewController, animated: true)
    }

    @objc func loadButtonTapped() {
        let sessionVC = SessionListViewController(loadSessionDelegate: self)
        sessionVC.modalPresentationStyle = .overFullScreen
        present(sessionVC, animated: true)
    }

    @objc private func openPrivacyPolicy() {
        guard let url = URL(string: "https://leongwz.github.io/ah-leong-s-farm/privacy.html") else {
            return
        }

        UIApplication.shared.open(url) { [weak self] opened in
            guard !opened else {
                return
            }
            let alert = UIAlertController(
                title: "Unable to Open Privacy Policy",
                message: "Please try again or contact support@askdomi.app.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self?.present(alert, animated: true)
        }
    }

    override var prefersStatusBarHidden: Bool {
        true
    }
}

extension MainMenuViewController: LoadSessionDelegate {
    func loadSession(sessionId: UUID) {
        let gameViewController = ViewController(sessionId: sessionId)
        present(gameViewController, animated: true)
    }
}
