// CreditsWelcomeViewController.swift
// Matches screenshot exactly:
// "Welcome, Raj! ✨" header (personalized name)
// "4 Free Readings" gift card with purple gradient
// Pro Tips card with bullet points
// "Begin Your Journey" CTA button

import UIKit

final class CreditsWelcomeViewController: UIViewController {

    weak var coordinator: AppCoordinator?
    var userName: String = "there"

    // MARK: - UI
    private let scrollView  = UIScrollView()
    private let contentView = UIView()

    private let sparkleLabel: UILabel = {
        let l = UILabel()
        l.text = "✨"
        l.font = .systemFont(ofSize: 48)
        l.textAlignment = .center
        return l
    }()

    private lazy var welcomeLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.bold(26)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        l.numberOfLines = 2
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Your cosmic profile is ready. Start your journey with complimentary readings."
        l.font = DS.Font.regular(14)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()

    // Free Readings card
    private let creditsCard: UIView = {
        let v = UIView()
        v.layer.cornerRadius = DS.Radius.xl
        v.clipsToBounds = true
        v.heightAnchor.constraint(equalToConstant: 130).isActive = true
        return v
    }()

    private let giftIcon: UILabel = {
        let l = UILabel()
        l.text = "🎁"
        l.font = .systemFont(ofSize: 40)
        return l
    }()

    private let creditsTitle: UILabel = {
        let l = UILabel()
        l.text = "4 Free Readings"
        l.font = DS.Font.bold(22)
        l.textColor = .white
        return l
    }()

    private let creditsSubtitle: UILabel = {
        let l = UILabel()
        l.text = "Complimentary readings to begin your cosmic journey"
        l.font = DS.Font.regular(13)
        l.textColor = UIColor.white.withAlphaComponent(0.8)
        l.numberOfLines = 2
        return l
    }()

    // Credit pills row
    private let creditPillsStack = UIStackView(axis: .horizontal, spacing: 10, alignment: .center, distribution: .equalSpacing)

    // Pro Tips card
    private let tipsCard = DarkCard()

    private let proTips: [(icon: String, text: String)] = [
        ("⭐", "Your birth chart reveals personality traits and life patterns"),
        ("🌙", "Check your daily horoscope each morning for cosmic guidance"),
        ("✋", "Palm reading shows your life path and hidden talents"),
        ("🔢", "Numerology uncovers your destiny through sacred numbers")
    ]

    // CTA
    private let beginButton = PrimaryButton(title: "Begin Your Journey ✨")

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        navigationItem.hidesBackButton = true
        setupWelcomeLabel()
        setupLayout()
        setupCreditsCard()
        setupProTipsCard()
        beginButton.addTarget(self, action: #selector(handleBegin), for: .touchUpInside)
        animatePulse()
    }

    private func setupWelcomeLabel() {
        let firstName = userName.components(separatedBy: " ").first ?? userName
        welcomeLabel.text = "Welcome, \(firstName)! ✨"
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

        let mainStack = UIStackView(axis: .vertical, spacing: 16)
        mainStack.alignment = .fill
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        mainStack.addArrangedSubview(sparkleLabel)
        mainStack.addArrangedSubview(welcomeLabel)
        mainStack.addArrangedSubview(subtitleLabel)
        mainStack.setCustomSpacing(4, after: sparkleLabel)
        mainStack.setCustomSpacing(8, after: welcomeLabel)
        mainStack.setCustomSpacing(24, after: subtitleLabel)

        mainStack.addArrangedSubview(creditsCard)
        mainStack.setCustomSpacing(20, after: creditsCard)

        mainStack.addArrangedSubview(tipsCard)
        mainStack.setCustomSpacing(28, after: tipsCard)

        mainStack.addArrangedSubview(beginButton)

        contentView.addSubview(mainStack)
        let p: CGFloat = 24
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 32),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }

    private func setupCreditsCard() {
        // Gradient background
        let gradient = CAGradientLayer()
        gradient.colors = [DS.Color.purpleDim.cgColor, DS.Color.purple.cgColor]
        gradient.locations = [0, 1]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint   = CGPoint(x: 1, y: 0.5)

        creditsCard.layoutIfNeeded()
        DispatchQueue.main.async {
            gradient.frame = self.creditsCard.bounds
            self.creditsCard.layer.insertSublayer(gradient, at: 0)
        }

        let textStack = UIStackView(axis: .vertical, spacing: 4)
        textStack.addArrangedSubview(creditsTitle)
        textStack.addArrangedSubview(creditsSubtitle)

        let row = UIStackView(axis: .horizontal, spacing: 16, alignment: .center)
        row.addArrangedSubview(giftIcon)
        row.addArrangedSubview(textStack)

        row.translatesAutoresizingMaskIntoConstraints = false
        creditsCard.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: creditsCard.leadingAnchor, constant: 20),
            row.trailingAnchor.constraint(equalTo: creditsCard.trailingAnchor, constant: -20),
            row.centerYAnchor.constraint(equalTo: creditsCard.centerYAnchor)
        ])

        // Credit number badge
        let badge = UILabel()
        badge.text = "4"
        badge.font = DS.Font.bold(28)
        badge.textColor = DS.Color.purple
        badge.backgroundColor = .white
        badge.textAlignment = .center
        badge.layer.cornerRadius = 20
        badge.clipsToBounds = true
        badge.translatesAutoresizingMaskIntoConstraints = false
        badge.widthAnchor.constraint(equalToConstant: 40).isActive = true
        badge.heightAnchor.constraint(equalToConstant: 40).isActive = true
        creditsCard.addSubview(badge)
        NSLayoutConstraint.activate([
            badge.topAnchor.constraint(equalTo: creditsCard.topAnchor, constant: 12),
            badge.trailingAnchor.constraint(equalTo: creditsCard.trailingAnchor, constant: -16)
        ])
    }

    private func setupProTipsCard() {
        let headerLabel = UILabel()
        headerLabel.text = "💡 Pro Tips"
        headerLabel.font = DS.Font.semibold(15)
        headerLabel.textColor = DS.Color.textPrimary

        let tipsStack = UIStackView(axis: .vertical, spacing: 12)
        for tip in proTips {
            let row = UIStackView(axis: .horizontal, spacing: 10, alignment: .top)
            let icon = UILabel()
            icon.text = tip.icon
            icon.font = .systemFont(ofSize: 16)
            icon.widthAnchor.constraint(equalToConstant: 22).isActive = true
            let text = UILabel()
            text.text = tip.text
            text.font = DS.Font.regular(13)
            text.textColor = DS.Color.textSecondary
            text.numberOfLines = 0
            row.addArrangedSubview(icon)
            row.addArrangedSubview(text)
            tipsStack.addArrangedSubview(row)
        }

        let container = UIStackView(axis: .vertical, spacing: 12)
        container.addArrangedSubview(headerLabel)
        container.addArrangedSubview(tipsStack)
        container.translatesAutoresizingMaskIntoConstraints = false
        tipsCard.addSubview(container)
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: tipsCard.topAnchor, constant: 16),
            container.leadingAnchor.constraint(equalTo: tipsCard.leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: tipsCard.trailingAnchor, constant: -16),
            container.bottomAnchor.constraint(equalTo: tipsCard.bottomAnchor, constant: -16)
        ])
    }

    // MARK: - Actions
    @objc private func handleBegin() {
        coordinator?.showDashboard()
    }

    // MARK: - Animate sparkle
    private func animatePulse() {
        UIView.animate(withDuration: 1.2, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction]) {
            self.sparkleLabel.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
        }
    }
}
