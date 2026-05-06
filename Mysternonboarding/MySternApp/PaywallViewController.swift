import UIKit

class PaywallViewController: UIViewController {

    private var countdownSeconds = 14 * 60 + 59
    private var countdownTimer: Timer?

    // MARK: - UI
    private lazy var dimView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.black.withAlphaComponent(0.75)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var cardView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.cornerRadius = 28
        v.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var handleBar: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.textSecondary.withAlphaComponent(0.3)
        v.layer.cornerRadius = 2
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var starsLabel: UILabel = {
        let l = UILabel()
        l.text = "★★★★★"
        l.font = .systemFont(ofSize: 20)
        l.textColor = DS.Color.goldStar
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Unlock deeper insights"
        l.font = DS.Font.bold(28)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Get unlimited cosmic readings and access your full destiny"
        l.font = DS.Font.regular(16)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var offerBanner: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.goldStar.withAlphaComponent(0.12)
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.goldStar.withAlphaComponent(0.4).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var offerIconLabel: UILabel = {
        let l = UILabel()
        l.text = "⚡"
        l.font = .systemFont(ofSize: 22)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var offerTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Limited Time Offer!"
        l.font = DS.Font.semibold(16)
        l.textColor = DS.Color.goldStar
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var offerCountdown: UILabel = {
        let l = UILabel()
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.goldStar
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var priceLabel: UILabel = {
        let l = UILabel()
        let attributed = NSMutableAttributedString()
        attributed.append(NSAttributedString(string: "₹31", attributes: [
            .font: UIFont.systemFont(ofSize: 36, weight: .bold),
            .foregroundColor: DS.Color.textPrimary
        ]))
        attributed.append(NSAttributedString(string: "/question", attributes: [
            .font: DS.Font.regular(16),
            .foregroundColor: DS.Color.textSecondary
        ]))
        l.attributedText = attributed
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var originalPriceLabel: UILabel = {
        let l = UILabel()
        l.attributedText = NSAttributedString(string: "₹99/question", attributes: [
            .strikethroughStyle: NSUnderlineStyle.single.rawValue,
            .foregroundColor: DS.Color.textSecondary,
            .font: DS.Font.regular(16)
        ])
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var featuresStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 10
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private lazy var ctaButton: UIButton = {
        let b = PrimaryButton(title: "Continue My Journey ✨")
        b.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var dismissButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Maybe Later", for: .normal)
        b.setTitleColor(DS.Color.textSecondary, for: .normal)
        b.titleLabel?.font = DS.Font.regular(16)
        b.addTarget(self, action: #selector(dismissModal), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var termsLabel: UILabel = {
        let l = UILabel()
        l.text = "Prices in INR. Auto-renews monthly. Cancel anytime."
        l.font = DS.Font.regular(10)
        l.textColor = DS.Color.textSecondary.withAlphaComponent(0.6)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        buildFeatures()
        startCountdown()

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissModal))
        dimView.addGestureRecognizer(tap)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        countdownTimer?.invalidate()
    }

    private func setupUI() {
        view.backgroundColor = .clear

        view.addSubview(dimView)
        view.addSubview(cardView)

        [
            handleBar, starsLabel, titleLabel, subtitleLabel, offerBanner,
            priceLabel, originalPriceLabel, featuresStack, ctaButton,
            dismissButton, termsLabel
        ].forEach { cardView.addSubview($0) }

        [offerIconLabel, offerTitleLabel, offerCountdown].forEach { offerBanner.addSubview($0) }

        NSLayoutConstraint.activate([
            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            handleBar.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            handleBar.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            handleBar.widthAnchor.constraint(equalToConstant: 40),
            handleBar.heightAnchor.constraint(equalToConstant: 4),

            starsLabel.topAnchor.constraint(equalTo: handleBar.bottomAnchor, constant: 20),
            starsLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: starsLabel.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),

            offerBanner.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 16),
            offerBanner.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            offerBanner.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            offerBanner.heightAnchor.constraint(equalToConstant: 52),

            offerIconLabel.leadingAnchor.constraint(equalTo: offerBanner.leadingAnchor, constant: 14),
            offerIconLabel.centerYAnchor.constraint(equalTo: offerBanner.centerYAnchor),

            offerTitleLabel.leadingAnchor.constraint(equalTo: offerIconLabel.trailingAnchor, constant: 8),
            offerTitleLabel.topAnchor.constraint(equalTo: offerBanner.topAnchor, constant: 8),

            offerCountdown.leadingAnchor.constraint(equalTo: offerIconLabel.trailingAnchor, constant: 8),
            offerCountdown.topAnchor.constraint(equalTo: offerTitleLabel.bottomAnchor, constant: 0),

            priceLabel.topAnchor.constraint(equalTo: offerBanner.bottomAnchor, constant: 16),
            priceLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),

            originalPriceLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 2),
            originalPriceLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),

            featuresStack.topAnchor.constraint(equalTo: originalPriceLabel.bottomAnchor, constant: 16),
            featuresStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            featuresStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),

            ctaButton.topAnchor.constraint(equalTo: featuresStack.bottomAnchor, constant: 20),
            ctaButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            ctaButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            ctaButton.heightAnchor.constraint(equalToConstant: 54),

            dismissButton.topAnchor.constraint(equalTo: ctaButton.bottomAnchor, constant: 10),
            dismissButton.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),

            termsLabel.topAnchor.constraint(equalTo: dismissButton.bottomAnchor, constant: 8),
            termsLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            termsLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            termsLabel.bottomAnchor.constraint(equalTo: cardView.safeAreaLayoutGuide.bottomAnchor, constant: -12),

            cardView.topAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.topAnchor, constant: 80)
        ])
    }

    private func buildFeatures() {
        let features = [
            ("✨", "Unlimited palm readings"),
            ("🔮", "Full cosmic reports"),
            ("💫", "Weekly forecasts"),
            ("⭐", "Priority AI insights")
        ]

        features.forEach { feature in
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 10
            row.alignment = .center

            let icon = UILabel()
            icon.text = feature.0
            icon.font = .systemFont(ofSize: 16)

            let label = UILabel()
            label.text = feature.1
            label.font = DS.Font.regular(15)
            label.textColor = DS.Color.textPrimary
            label.numberOfLines = 0

            row.addArrangedSubview(icon)
            row.addArrangedSubview(label)
            featuresStack.addArrangedSubview(row)
        }
    }

    private func startCountdown() {
        updateCountdown()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.countdownSeconds > 0 {
                self.countdownSeconds -= 1
                self.updateCountdown()
            } else {
                self.countdownTimer?.invalidate()
            }
        }
    }

    private func updateCountdown() {
        let m = countdownSeconds / 60
        let s = countdownSeconds % 60
        offerCountdown.text = String(format: "%02d:%02d remaining", m, s)
    }

    @objc private func continueTapped() {
        dismiss(animated: true)
    }

    @objc private func dismissModal() {
        dismiss(animated: true)
    }
}
