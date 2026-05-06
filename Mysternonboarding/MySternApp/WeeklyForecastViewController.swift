import UIKit

final class WeeklyForecastViewController: UIViewController {

    private var countdownTimer: Timer?
    private var secondsRemaining = 23 * 3600 + 45 * 60 + 12 // 23h 45m 12s

    private lazy var scrollView: UIScrollView = {
        let s = UIScrollView()
        s.showsVerticalScrollIndicator = false
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private lazy var contentStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 16
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private lazy var headerCard: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.purple.withAlphaComponent(0.10)
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.30).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var weekRangeLabel: UILabel = {
        let l = UILabel()
        l.text = "🌙 May 5 – May 11, 2025"
        l.font = DS.Font.semibold(18)
        l.textColor = DS.Color.purpleLight
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var weekSubtitle: UILabel = {
        let l = UILabel()
        l.text = "Your cosmic forecast for this week"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var freeTagView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(hex: "#22C55E").withAlphaComponent(0.15)
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var freeTagLabel: UILabel = {
        let l = UILabel()
        l.text = "✓ FREE THIS WEEK"
        l.font = .systemFont(ofSize: 10, weight: .bold)
        l.textColor = UIColor(hex: "#22C55E")
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var countdownCard: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.cornerRadius = 14
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor(hex: "#F59E0B").withAlphaComponent(0.4).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var countdownTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "⏰ New forecast unlocks in"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var countdownLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.bold(22)
        l.textColor = UIColor(hex: "#F59E0B")
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        setupUI()
        startCountdown()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        countdownTimer?.invalidate()
    }

    deinit {
        countdownTimer?.invalidate()
    }

    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -100)
        ])

        buildHeaderCard()
        buildFreeTopicCard()
        buildHealthEnergyCard()
        buildCountdownCard()
        buildLockedTopics()
        buildFullPictureCTA()
    }

    private func buildHeaderCard() {
        headerCard.addSubview(weekRangeLabel)
        headerCard.addSubview(weekSubtitle)
        headerCard.addSubview(freeTagView)
        freeTagView.addSubview(freeTagLabel)

        NSLayoutConstraint.activate([
            weekRangeLabel.topAnchor.constraint(equalTo: headerCard.topAnchor, constant: 16),
            weekRangeLabel.leadingAnchor.constraint(equalTo: headerCard.leadingAnchor, constant: 16),

            weekSubtitle.topAnchor.constraint(equalTo: weekRangeLabel.bottomAnchor, constant: 4),
            weekSubtitle.leadingAnchor.constraint(equalTo: headerCard.leadingAnchor, constant: 16),
            weekSubtitle.bottomAnchor.constraint(lessThanOrEqualTo: headerCard.bottomAnchor, constant: -16),

            freeTagView.trailingAnchor.constraint(equalTo: headerCard.trailingAnchor, constant: -16),
            freeTagView.centerYAnchor.constraint(equalTo: headerCard.centerYAnchor),

            freeTagLabel.topAnchor.constraint(equalTo: freeTagView.topAnchor, constant: 5),
            freeTagLabel.leadingAnchor.constraint(equalTo: freeTagView.leadingAnchor, constant: 8),
            freeTagLabel.trailingAnchor.constraint(equalTo: freeTagView.trailingAnchor, constant: -8),
            freeTagLabel.bottomAnchor.constraint(equalTo: freeTagView.bottomAnchor, constant: -5),

            headerCard.heightAnchor.constraint(greaterThanOrEqualToConstant: 72)
        ])

        contentStack.addArrangedSubview(headerCard)
    }

    private func buildFreeTopicCard() {
        let card = makeTopicCard(
            emoji: "🌟",
            title: "General Energy",
            content: "This week carries a powerful transformative energy. The alignment of Saturn and Jupiter creates a rare window for new beginnings. Focus on what truly matters to your soul — distractions will fade and your authentic path will become clearer.",
            isLocked: false
        )
        contentStack.addArrangedSubview(card)
    }

    private func buildHealthEnergyCard() {
        let card = makeTopicCard(
            emoji: "🏥",
            title: "Health & Energy",
            content: "Your vitality is on the rise this week. Pay attention to sleep quality as the moon's position affects your rest cycles. Mid-week brings peak energy — ideal for starting new wellness routines.",
            isLocked: false
        )
        contentStack.addArrangedSubview(card)
    }

    private func buildCountdownCard() {
        countdownCard.addSubview(countdownTitleLabel)
        countdownCard.addSubview(countdownLabel)

        NSLayoutConstraint.activate([
            countdownTitleLabel.topAnchor.constraint(equalTo: countdownCard.topAnchor, constant: 14),
            countdownTitleLabel.leadingAnchor.constraint(equalTo: countdownCard.leadingAnchor, constant: 16),

            countdownLabel.topAnchor.constraint(equalTo: countdownTitleLabel.bottomAnchor, constant: 4),
            countdownLabel.leadingAnchor.constraint(equalTo: countdownCard.leadingAnchor, constant: 16),
            countdownLabel.bottomAnchor.constraint(equalTo: countdownCard.bottomAnchor, constant: -14)
        ])

        contentStack.addArrangedSubview(countdownCard)
    }

    private func buildLockedTopics() {
        let lockedTopics = [
            ("💕", "Love & Relationships"),
            ("💼", "Career & Finances"),
            ("🌙", "Spiritual Guidance"),
            ("🌐", "Travel & Movement")
        ]

        let sectionTitle = UILabel()
        sectionTitle.text = "🔒 Unlock More Topics"
        sectionTitle.font = DS.Font.semibold(15)
        sectionTitle.textColor = DS.Color.textSecondary
        sectionTitle.numberOfLines = 0
        contentStack.addArrangedSubview(sectionTitle)

        lockedTopics.forEach { topic in
            let card = makeTopicCard(emoji: topic.0, title: topic.1, content: "", isLocked: true)
            contentStack.addArrangedSubview(card)
        }
    }

    private func buildFullPictureCTA() {
        let card = UIView()
        card.backgroundColor = DS.Color.purple.withAlphaComponent(0.12)
        card.layer.cornerRadius = 16
        card.layer.borderWidth = 1
        card.layer.borderColor = DS.Color.purple.withAlphaComponent(0.3).cgColor
        card.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = "Want the full picture? 🌌"
        titleLabel.font = DS.Font.semibold(18)
        titleLabel.textColor = DS.Color.textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Unlock all weekly topics with credits or explore your detailed insights."
        subtitleLabel.font = DS.Font.regular(13)
        subtitleLabel.textColor = DS.Color.textSecondary
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        let insightsButton = PrimaryButton(title: "Explore Insights ✨")
        insightsButton.translatesAutoresizingMaskIntoConstraints = false

        let chatButton = UIButton(type: .system)
        chatButton.setTitle("Ask in Chat 💬", for: .normal)
        chatButton.setTitleColor(DS.Color.purpleLight, for: .normal)
        chatButton.titleLabel?.font = DS.Font.semibold(14)
        chatButton.backgroundColor = DS.Color.purple.withAlphaComponent(0.10)
        chatButton.layer.cornerRadius = 12
        chatButton.translatesAutoresizingMaskIntoConstraints = false
        chatButton.heightAnchor.constraint(equalToConstant: 52).isActive = true

        let btnStack = UIStackView(arrangedSubviews: [insightsButton, chatButton])
        btnStack.axis = .horizontal
        btnStack.spacing = 10
        btnStack.distribution = .fillEqually
        btnStack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(titleLabel)
        card.addSubview(subtitleLabel)
        card.addSubview(btnStack)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            btnStack.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 14),
            btnStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            btnStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            btnStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            btnStack.heightAnchor.constraint(equalToConstant: 52)
        ])

        contentStack.addArrangedSubview(card)
    }

    private func makeTopicCard(emoji: String, title: String, content: String, isLocked: Bool) -> UIView {
        let card = UIView()
        card.backgroundColor = DS.Color.cardBackground
        card.layer.cornerRadius = 14
        card.layer.borderWidth = 1
        card.layer.borderColor = DS.Color.purple.withAlphaComponent(0.15).cgColor
        card.translatesAutoresizingMaskIntoConstraints = false

        let headerStack = UIStackView()
        headerStack.axis = .horizontal
        headerStack.spacing = 8
        headerStack.alignment = .center
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        let emojiLabel = UILabel()
        emojiLabel.text = emoji
        emojiLabel.font = .systemFont(ofSize: 22)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DS.Font.semibold(15)
        titleLabel.textColor = DS.Color.textPrimary
        titleLabel.numberOfLines = 0

        let spacer = UIView()
        spacer.translatesAutoresizingMaskIntoConstraints = false

        headerStack.addArrangedSubview(emojiLabel)
        headerStack.addArrangedSubview(titleLabel)

        if isLocked {
            headerStack.addArrangedSubview(spacer)

            let lockIcon = UIImageView(image: UIImage(systemName: "lock.fill"))
            lockIcon.tintColor = DS.Color.textSecondary
            lockIcon.contentMode = .scaleAspectFit
            lockIcon.translatesAutoresizingMaskIntoConstraints = false
            lockIcon.widthAnchor.constraint(equalToConstant: 16).isActive = true
            lockIcon.heightAnchor.constraint(equalToConstant: 16).isActive = true
            headerStack.addArrangedSubview(lockIcon)
        }

        card.addSubview(headerStack)

        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            headerStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            headerStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14)
        ])

        if isLocked {
            let lockedLabel = UILabel()
            lockedLabel.text = "Unlock this topic to see your cosmic guidance"
            lockedLabel.font = DS.Font.regular(13)
            lockedLabel.textColor = DS.Color.textSecondary.withAlphaComponent(0.6)
            lockedLabel.numberOfLines = 0
            lockedLabel.translatesAutoresizingMaskIntoConstraints = false

            card.addSubview(lockedLabel)

            NSLayoutConstraint.activate([
                lockedLabel.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 8),
                lockedLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
                lockedLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
                lockedLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
            ])
        } else {
            let contentLabel = UILabel()
            contentLabel.numberOfLines = 0
            contentLabel.translatesAutoresizingMaskIntoConstraints = false

            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineSpacing = 4

            contentLabel.attributedText = NSAttributedString(string: content, attributes: [
                .paragraphStyle: paragraphStyle,
                .font: DS.Font.regular(14),
                .foregroundColor: DS.Color.textPrimary.withAlphaComponent(0.85)
            ])

            card.addSubview(contentLabel)

            NSLayoutConstraint.activate([
                contentLabel.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 8),
                contentLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
                contentLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
                contentLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
            ])
        }

        return card
    }

    private func startCountdown() {
        updateCountdownLabel()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.secondsRemaining > 0 {
                self.secondsRemaining -= 1
                self.updateCountdownLabel()
            } else {
                self.countdownTimer?.invalidate()
            }
        }
    }

    private func updateCountdownLabel() {
        let h = secondsRemaining / 3600
        let m = (secondsRemaining % 3600) / 60
        let s = secondsRemaining % 60
        countdownLabel.text = String(format: "%02d:%02d:%02d", h, m, s)
    }
}
