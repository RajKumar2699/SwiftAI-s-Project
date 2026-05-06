// DashboardViewController.swift
// Main app screen shown after onboarding/login
// Shows: greeting, credits badge, daily horoscope card,
//        feature grid (Birth Chart, Palm, Numerology, Map),
//        navigation bar with profile icon

import UIKit

final class DashboardViewController: UIViewController {

    weak var coordinator: AppCoordinator?
    private var profile: UserProfile?

    // MARK: - UI
    private let scrollView  = UIScrollView()
    private let contentView = UIView()

    private let greetingLabel: UILabel = {
        let l = UILabel()
        l.text = "Good morning ✨"
        l.font = DS.Font.regular(14)
        l.textColor = DS.Color.textSecondary
        return l
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.text = "MyStern"
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        return l
    }()

    private let creditsBadge: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.purpleDim
        v.layer.cornerRadius = DS.Radius.pill
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.cgColor
        return v
    }()

    private let creditsLabel: UILabel = {
        let l = UILabel()
        l.text = "⚡ 4 credits"
        l.font = DS.Font.semibold(13)
        l.textColor = DS.Color.purpleLight
        return l
    }()

    // Daily horoscope card
    private let horoscopeCard = DarkCard()

    // Feature grid
    private let features: [(emoji: String, title: String, subtitle: String, color: UIColor)] = [
        ("⭐", "Birth Chart",     "Sun · Moon · Rising",       DS.Color.purple),
        ("✋", "Palm Reading",    "AI palm analysis",          UIColor(hex: "#0EA5E9")),
        ("🔢", "Numerology",      "Life path number",          UIColor(hex: "#10B981")),
        ("🗺️", "Astrocartography","Best places for you",       UIColor(hex: "#F59E0B")),
        ("🌙", "Daily Transit",   "Today's planetary energy",  UIColor(hex: "#EC4899")),
        ("💫", "Compatibility",   "Love & friendship match",   UIColor(hex: "#8B5CF6"))
    ]

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        setupNavBar()
        setupLayout()
        loadProfile()
        updateGreeting()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }

    // MARK: - Nav Bar
    private func setupNavBar() {
        title = ""
        let profileBtn = UIBarButtonItem(image: UIImage(systemName: "person.circle.fill"),
                                         style: .plain, target: self, action: #selector(showProfile))
        profileBtn.tintColor = DS.Color.purpleLight
        navigationItem.rightBarButtonItem = profileBtn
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

        // Credits badge internals
        creditsLabel.translatesAutoresizingMaskIntoConstraints = false
        creditsBadge.addSubview(creditsLabel)
        creditsBadge.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            creditsLabel.topAnchor.constraint(equalTo: creditsBadge.topAnchor, constant: 6),
            creditsLabel.bottomAnchor.constraint(equalTo: creditsBadge.bottomAnchor, constant: -6),
            creditsLabel.leadingAnchor.constraint(equalTo: creditsBadge.leadingAnchor, constant: 12),
            creditsLabel.trailingAnchor.constraint(equalTo: creditsBadge.trailingAnchor, constant: -12)
        ])

        let headerRow = UIStackView(axis: .horizontal, spacing: 8, alignment: .center, distribution: .fill)
        let textStack = UIStackView(axis: .vertical, spacing: 2)
        textStack.addArrangedSubview(greetingLabel)
        textStack.addArrangedSubview(nameLabel)
        headerRow.addArrangedSubview(textStack)
        headerRow.addArrangedSubview(UIView()) // spacer
        headerRow.addArrangedSubview(creditsBadge)

        // Horoscope card
        buildHoroscopeCard()

        // Feature grid
        let featureGrid = buildFeatureGrid()

        let mainStack = UIStackView(axis: .vertical, spacing: 20)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(headerRow)
        mainStack.addArrangedSubview(horoscopeCard)
        mainStack.addArrangedSubview(sectionLabel("Your Readings"))
        mainStack.addArrangedSubview(featureGrid)

        contentView.addSubview(mainStack)
        let p: CGFloat = 24
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func buildHoroscopeCard() {
        let gradLayer = CAGradientLayer()
        gradLayer.colors = [DS.Color.purpleDim.cgColor, UIColor(hex: "#1E1340").cgColor]
        gradLayer.frame  = CGRect(x: 0, y: 0, width: 400, height: 160)

        let starSign = UILabel()
        starSign.text = "♑ Daily Horoscope"
        starSign.font = DS.Font.medium(12)
        starSign.textColor = DS.Color.purpleLight

        let horoTitle = UILabel()
        horoTitle.text = "Cosmic Energy Today"
        horoTitle.font = DS.Font.bold(18)
        horoTitle.textColor = DS.Color.textPrimary

        let horoBody = UILabel()
        horoBody.text = "The stars align in your favor today. Trust your intuition and embrace new opportunities that come your way."
        horoBody.font = DS.Font.regular(13)
        horoBody.textColor = DS.Color.textSecondary
        horoBody.numberOfLines = 3

        let readMore = UIButton(type: .system)
        readMore.setTitle("Read Full Horoscope →", for: .normal)
        readMore.setTitleColor(DS.Color.purpleLight, for: .normal)
        readMore.titleLabel?.font = DS.Font.semibold(13)
        readMore.contentHorizontalAlignment = .left

        let stack = UIStackView(axis: .vertical, spacing: 6)
        stack.addArrangedSubview(starSign)
        stack.addArrangedSubview(horoTitle)
        stack.addArrangedSubview(horoBody)
        stack.addArrangedSubview(readMore)
        stack.translatesAutoresizingMaskIntoConstraints = false

        horoscopeCard.layer.insertSublayer(gradLayer, at: 0)
        horoscopeCard.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: horoscopeCard.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: horoscopeCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: horoscopeCard.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: horoscopeCard.bottomAnchor, constant: -16)
        ])
    }

    private func buildFeatureGrid() -> UIView {
        // 2-column grid
        var rows: [UIStackView] = []
        var i = 0
        while i < features.count {
            let row = UIStackView(axis: .horizontal, spacing: 12, alignment: .fill, distribution: .fillEqually)
            let card1 = makeFeatureCard(features[i])
            row.addArrangedSubview(card1)
            if i + 1 < features.count {
                let card2 = makeFeatureCard(features[i + 1])
                row.addArrangedSubview(card2)
            }
            rows.append(row)
            i += 2
        }
        let grid = UIStackView(axis: .vertical, spacing: 12)
        rows.forEach { grid.addArrangedSubview($0) }
        return grid
    }

    private func makeFeatureCard(_ feature: (emoji: String, title: String, subtitle: String, color: UIColor)) -> UIView {
        let card = DarkCard()
        card.heightAnchor.constraint(equalToConstant: 110).isActive = true

        let iconBg = UIView()
        iconBg.backgroundColor = feature.color.withAlphaComponent(0.15)
        iconBg.layer.cornerRadius = 10
        iconBg.translatesAutoresizingMaskIntoConstraints = false
        iconBg.widthAnchor.constraint(equalToConstant: 40).isActive = true
        iconBg.heightAnchor.constraint(equalToConstant: 40).isActive = true

        let iconLbl = UILabel()
        iconLbl.text = feature.emoji
        iconLbl.font = .systemFont(ofSize: 20)
        iconLbl.textAlignment = .center
        iconLbl.translatesAutoresizingMaskIntoConstraints = false
        iconBg.addSubview(iconLbl)
        NSLayoutConstraint.activate([
            iconLbl.centerXAnchor.constraint(equalTo: iconBg.centerXAnchor),
            iconLbl.centerYAnchor.constraint(equalTo: iconBg.centerYAnchor)
        ])

        let titleLbl = UILabel()
        titleLbl.text = feature.title
        titleLbl.font = DS.Font.semibold(14)
        titleLbl.textColor = DS.Color.textPrimary

        let subLbl = UILabel()
        subLbl.text = feature.subtitle
        subLbl.font = DS.Font.regular(11)
        subLbl.textColor = DS.Color.textSecondary

        let textStack = UIStackView(axis: .vertical, spacing: 2)
        textStack.addArrangedSubview(titleLbl)
        textStack.addArrangedSubview(subLbl)

        let content = UIStackView(axis: .vertical, spacing: 10)
        content.addArrangedSubview(iconBg)
        content.addArrangedSubview(textStack)
        content.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            content.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor, constant: -14)
        ])

        // Tap
        let tap = UITapGestureRecognizer(target: self, action: #selector(featureTapped(_:)))
        card.addGestureRecognizer(tap)
        card.isUserInteractionEnabled = true
        card.tag = features.firstIndex(where: { $0.title == feature.title }) ?? 0
        return card
    }

    // MARK: - Data
    private func loadProfile() {
        Task {
            if let p = try? await SupabaseService.shared.fetchProfile() {
                await MainActor.run {
                    self.profile = p
                    let first = p.fullName.components(separatedBy: " ").first ?? p.fullName
                    self.nameLabel.text = first
                    self.creditsLabel.text = "⚡ \(p.credits) credits"
                }
            }
        }
    }

    private func updateGreeting() {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { greetingLabel.text = "Good morning ☀️" }
        else if hour < 17 { greetingLabel.text = "Good afternoon 🌤" }
        else { greetingLabel.text = "Good evening 🌙" }
    }

    // MARK: - Actions
    @objc private func showProfile() {
        coordinator?.showSignOutConfirmation(from: self)
    }

    @objc private func featureTapped(_ sender: UITapGestureRecognizer) {
        // TODO: navigate to each feature screen
        let names = features.map { $0.title }
        guard let tag = sender.view?.tag, tag < names.count else { return }
        showAlert(title: names[tag], message: "Coming soon in the next sprint!")
    }
}
