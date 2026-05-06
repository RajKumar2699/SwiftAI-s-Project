// OnboardingWelcomeViewController.swift
// Matches screenshot: star logo top-left, "MyStern" + subtitle,
// progress bar, 5 feature cards in a scroll, "Get Started" button

import UIKit

final class OnboardingWelcomeViewController: UIViewController {

    weak var coordinator: AppCoordinator?

    // MARK: - Feature data
    private let features: [(icon: String, title: String, subtitle: String)] = [
        ("⭐", "Birth Chart",        "Discover your Sun, Moon & Rising signs"),
        ("🌙", "Daily Horoscope",    "Personalized cosmic guidance every day"),
        ("✋", "Palm Reading",       "AI-powered palm analysis & life path"),
        ("🔢", "Numerology",         "Your life path number & destiny revealed"),
        ("🗺️", "Astrocartography",   "Find the best places for love & career")
    ]

    // MARK: - UI
    private let scrollView  = UIScrollView()
    private let contentView = UIView()

    private let logoLabel: UILabel = {
        let l = UILabel()
        l.text = "✦ MyStern"
        l.font = DS.Font.bold(20)
        l.textColor = DS.Color.purpleLight
        return l
    }()

    private let progressBar: UIProgressView = {
        let p = UIProgressView(progressViewStyle: .default)
        p.trackTintColor = DS.Color.cardBorder
        p.progressTintColor = DS.Color.purple
        p.setProgress(0.2, animated: false)
        p.layer.cornerRadius = 3
        p.clipsToBounds = true
        return p
    }()

    private let stepLabel: UILabel = {
        let l = UILabel()
        l.text = "Step 1 of 5"
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.textMuted
        l.textAlignment = .right
        return l
    }()

    private let headlineLabel: UILabel = {
        let l = UILabel()
        l.text = "Your Present Explained,\nYour Future Revealed"
        l.font = DS.Font.bold(26)
        l.textColor = DS.Color.textPrimary
        l.numberOfLines = 2
        l.textAlignment = .center
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Unlock the secrets of the cosmos tailored just for you"
        l.font = DS.Font.regular(14)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        l.numberOfLines = 2
        return l
    }()

    private let featuresStack = UIStackView(axis: .vertical, spacing: 12)

    private let getStartedButton = PrimaryButton(title: "Get Started →")

    private let termsLabel: UILabel = {
        let l = UILabel()
        l.text = "By continuing you agree to our Terms & Privacy Policy"
        l.font = DS.Font.regular(11)
        l.textColor = DS.Color.textMuted
        l.textAlignment = .center
        l.numberOfLines = 2
        return l
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        navigationItem.hidesBackButton = true
        setupLayout()
        setupFeatureCards()
        getStartedButton.addTarget(self, action: #selector(handleGetStarted), for: .touchUpInside)
        animateStarfield()
    }

    // MARK: - Layout
    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.pinToEdges(of: view)
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        [logoLabel, progressBar, stepLabel,
         headlineLabel, subtitleLabel,
         featuresStack, getStartedButton, termsLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        let p: CGFloat = 24
        NSLayoutConstraint.activate([
            logoLabel.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 16),
            logoLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),

            progressBar.topAnchor.constraint(equalTo: logoLabel.bottomAnchor, constant: 16),
            progressBar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            progressBar.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -80),
            progressBar.heightAnchor.constraint(equalToConstant: 6),

            stepLabel.centerYAnchor.constraint(equalTo: progressBar.centerYAnchor),
            stepLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),

            headlineLabel.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 32),
            headlineLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            headlineLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),

            subtitleLabel.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            featuresStack.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 24),
            featuresStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            featuresStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),

            getStartedButton.topAnchor.constraint(equalTo: featuresStack.bottomAnchor, constant: 28),
            getStartedButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            getStartedButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),

            termsLabel.topAnchor.constraint(equalTo: getStartedButton.bottomAnchor, constant: 12),
            termsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            termsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            termsLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func setupFeatureCards() {
        for feature in features {
            let card = makeFeatureCard(icon: feature.icon, title: feature.title, subtitle: feature.subtitle)
            featuresStack.addArrangedSubview(card)
        }
    }

    private func makeFeatureCard(icon: String, title: String, subtitle: String) -> UIView {
        let card = DarkCard()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(greaterThanOrEqualToConstant: 68).isActive = true

        let iconLbl = UILabel()
        iconLbl.text = icon
        iconLbl.font = .systemFont(ofSize: 28)

        let titleLbl = UILabel()
        titleLbl.text = title
        titleLbl.font = DS.Font.semibold(15)
        titleLbl.textColor = DS.Color.textPrimary

        let subLbl = UILabel()
        subLbl.text = subtitle
        subLbl.font = DS.Font.regular(12)
        subLbl.textColor = DS.Color.textSecondary
        subLbl.numberOfLines = 2

        let textStack = UIStackView(axis: .vertical, spacing: 2)
        textStack.addArrangedSubview(titleLbl)
        textStack.addArrangedSubview(subLbl)

        let row = UIStackView(axis: .horizontal, spacing: 12, alignment: .center)
        row.addArrangedSubview(iconLbl)
        row.addArrangedSubview(textStack)

        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16)
        ])
        return card
    }

    // MARK: - Actions
    @objc private func handleGetStarted() {
        guard let nav = navigationController else { return }
        coordinator?.showCreateProfile(from: nav)
    }

    // MARK: - Starfield animation
    private func animateStarfield() {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: view.bounds.midX, y: 0)
        emitter.emitterSize = CGSize(width: view.bounds.width, height: 1)
        emitter.emitterShape = .line
        let cell = CAEmitterCell()
        cell.birthRate     = 1.0
        cell.lifetime      = 15
        cell.velocity      = 25
        cell.emissionLongitude = .pi / 2
        cell.scale         = 0.03
        cell.scaleRange    = 0.02
        cell.alphaSpeed    = -0.06
        cell.contents      = UIImage(systemName: "star.fill")?.cgImage
        cell.color         = DS.Color.purple.withAlphaComponent(0.5).cgColor
        emitter.emitterCells = [cell]
        view.layer.insertSublayer(emitter, at: 0)
    }
}
