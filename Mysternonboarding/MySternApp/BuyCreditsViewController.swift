import UIKit

// MARK: - Credit Pack Model
struct CreditPack {
    let credits: Int
    let priceINR: Int
    let tag: String?
    var isSelected: Bool = false
}

// MARK: - BuyCreditsViewController
final class BuyCreditsViewController: UIViewController {

    private var packs: [CreditPack] = [
        CreditPack(credits: 1, priceINR: 31, tag: nil),
        CreditPack(credits: 5, priceINR: 149, tag: "Popular"),
        CreditPack(credits: 15, priceINR: 399, tag: "Best Value"),
        CreditPack(credits: 30, priceINR: 749, tag: nil),
        CreditPack(credits: 100, priceINR: 1999, tag: "🔥 Mega Pack")
    ]
    
    

    private var selectedPackIndex = 1
    private var selectedCurrency = "INR (₹)"
    private var selectedCurrencySymbol = "₹"

    // MARK: - UI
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

    private lazy var headerView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.background
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Buy Credits"
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var balanceCard: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.purple.withAlphaComponent(0.10)
        v.layer.cornerRadius = 14
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.30).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var balanceLabel: UILabel = {
        let l = UILabel()
        l.text = "⭐ Current Balance: 4 credits"
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.purpleLight
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var currencyButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("₹ INR ▾", for: .normal)
        b.setTitleColor(DS.Color.textPrimary, for: .normal)
        b.titleLabel?.font = DS.Font.regular(13)
        b.backgroundColor = DS.Color.cardBackground
        b.layer.cornerRadius = 10
        b.layer.borderWidth = 1
        b.layer.borderColor = DS.Color.purple.withAlphaComponent(0.25).cgColor
        b.contentEdgeInsets = UIEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        b.addTarget(self, action: #selector(changeCurrency), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var packsStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 10
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private var packCards: [CreditPackCard] = []

    private lazy var promoLabel: UILabel = {
        let l = UILabel()
        l.text = "Promo Code"
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var promoContainer: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.2).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var promoField: UITextField = {
        let t = UITextField()
        t.placeholder = "Enter promo code"
        t.textColor = DS.Color.textPrimary
        t.font = DS.Font.regular(15)
        t.attributedPlaceholder = NSAttributedString(
            string: "Enter promo code",
            attributes: [.foregroundColor: DS.Color.textSecondary]
        )
        t.autocapitalizationType = .allCharacters
        t.translatesAutoresizingMaskIntoConstraints = false
        return t
    }()

    private lazy var applyPromoButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Apply", for: .normal)
        b.setTitleColor(DS.Color.purpleLight, for: .normal)
        b.titleLabel?.font = DS.Font.semibold(14)
        b.addTarget(self, action: #selector(applyPromo), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var upiWarningCard: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(hex: "#F59E0B").withAlphaComponent(0.10)
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor(hex: "#F59E0B").withAlphaComponent(0.30).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var upiWarningLabel: UILabel = {
        let l = UILabel()
        l.text = "⚠️ UPI & Net Banking users: Please ensure your bank supports international transactions. Some payments may require OTP verification."
        l.font = DS.Font.regular(13)
        l.textColor = UIColor(hex: "#F59E0B")
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var buyButton: UIButton = {
        let b = PrimaryButton(title: "Buy 5 Credits — ₹149 ✨")
        b.addTarget(self, action: #selector(buyCredits), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var secureLabel: UILabel = {
        let l = UILabel()
        l.text = "🔒 Secure payment • Instant delivery"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        selectPack(at: selectedPackIndex)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    private func setupUI() {
        view.backgroundColor = DS.Color.background

        view.addSubview(headerView)
        headerView.addSubview(titleLabel)
        headerView.addSubview(currencyButton)
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 52),

            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            currencyButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            currencyButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            scrollView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -100)
        ])

        buildBalanceCard()
        buildSectionLabel("Choose Your Pack")
        buildPackCards()
        buildPromoSection()
        buildUPIWarning()
        buildBuySection()
    }

    private func buildBalanceCard() {
        balanceCard.addSubview(balanceLabel)

        NSLayoutConstraint.activate([
            balanceLabel.centerXAnchor.constraint(equalTo: balanceCard.centerXAnchor),
            balanceLabel.centerYAnchor.constraint(equalTo: balanceCard.centerYAnchor),
            balanceCard.heightAnchor.constraint(equalToConstant: 48)
        ])

        contentStack.addArrangedSubview(balanceCard)
    }

    private func buildSectionLabel(_ text: String) {
        let l = UILabel()
        l.text = text
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 0
        contentStack.addArrangedSubview(l)
    }

    private func buildPackCards() {
        contentStack.addArrangedSubview(packsStack)

        for (i, pack) in packs.enumerated() {
            let card = CreditPackCard()
            card.configure(with: pack, isSelected: i == selectedPackIndex, currencySymbol: selectedCurrencySymbol)
            card.onTap = { [weak self] in
                self?.selectPack(at: i)
            }
            packsStack.addArrangedSubview(card)
            packCards.append(card)
        }
    }

    private func buildPromoSection() {
        contentStack.addArrangedSubview(promoLabel)
        promoContainer.addSubview(promoField)
        promoContainer.addSubview(applyPromoButton)
        contentStack.addArrangedSubview(promoContainer)

        NSLayoutConstraint.activate([
            promoContainer.heightAnchor.constraint(equalToConstant: 50),

            promoField.leadingAnchor.constraint(equalTo: promoContainer.leadingAnchor, constant: 16),
            promoField.centerYAnchor.constraint(equalTo: promoContainer.centerYAnchor),
            promoField.trailingAnchor.constraint(equalTo: applyPromoButton.leadingAnchor, constant: -8),

            applyPromoButton.trailingAnchor.constraint(equalTo: promoContainer.trailingAnchor, constant: -12),
            applyPromoButton.centerYAnchor.constraint(equalTo: promoContainer.centerYAnchor)
        ])
    }

    private func buildUPIWarning() {
        upiWarningCard.addSubview(upiWarningLabel)

        NSLayoutConstraint.activate([
            upiWarningLabel.topAnchor.constraint(equalTo: upiWarningCard.topAnchor, constant: 12),
            upiWarningLabel.leadingAnchor.constraint(equalTo: upiWarningCard.leadingAnchor, constant: 14),
            upiWarningLabel.trailingAnchor.constraint(equalTo: upiWarningCard.trailingAnchor, constant: -14),
            upiWarningLabel.bottomAnchor.constraint(equalTo: upiWarningCard.bottomAnchor, constant: -12)
        ])

        contentStack.addArrangedSubview(upiWarningCard)
    }

    private func buildBuySection() {
        contentStack.addArrangedSubview(buyButton)
        contentStack.addArrangedSubview(secureLabel)
    }

    private func selectPack(at index: Int) {
        selectedPackIndex = index

        for (i, card) in packCards.enumerated() {
            card.setSelected(i == index)
        }

        let pack = packs[index]
        let creditsText = "Buy \(pack.credits) Credit\(pack.credits > 1 ? "s" : "")"
        buyButton.setTitle("\(creditsText) — \(selectedCurrencySymbol)\(pack.priceINR) ✨", for: .normal)
    }

    @objc private func changeCurrency() {
        let alert = UIAlertController(title: "Select Currency", message: nil, preferredStyle: .actionSheet)

        ["INR (₹)", "USD ($)", "EUR (€)", "GBP (£)"].forEach { currency in
            alert.addAction(UIAlertAction(title: currency, style: .default) { [weak self] _ in
                guard let self = self else { return }

                self.selectedCurrency = currency
                self.selectedCurrencySymbol =
                    currency.contains("₹") ? "₹" :
                    currency.contains("$") ? "$" :
                    currency.contains("€") ? "€" : "£"

                let code = currency.components(separatedBy: " ").first ?? "INR"
                self.currencyButton.setTitle("\(self.selectedCurrencySymbol) \(code) ▾", for: .normal)

                for (index, card) in self.packCards.enumerated() {
                    card.updateCurrency(symbol: self.selectedCurrencySymbol, price: self.packs[index].priceINR, credits: self.packs[index].credits)
                }

                self.selectPack(at: self.selectedPackIndex)
            })
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let pop = alert.popoverPresentationController {
            pop.sourceView = currencyButton
            pop.sourceRect = currencyButton.bounds
        }

        present(alert, animated: true)
    }

    @objc private func applyPromo() {
        guard let code = promoField.text, !code.isEmpty else { return }

        let alert = UIAlertController(
            title: "Invalid Code",
            message: "Promo code '\(code)' is not valid.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func buyCredits() {
        let pack = packs[selectedPackIndex]

        let alert = UIAlertController(
            title: "Purchase \(pack.credits) Credits",
            message: "You'll be charged \(selectedCurrencySymbol)\(pack.priceINR). Proceed?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Confirm", style: .default) { _ in
            // handle purchase
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - Credit Pack Card
final class CreditPackCard: UIView {

    var onTap: (() -> Void)?

    private lazy var creditsLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var creditsSubLabel: UILabel = {
        let l = UILabel()
        l.text = "credits"
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var priceLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.semibold(16)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var perCreditLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.regular(11)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var tagView: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var tagLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 10, weight: .bold)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var checkIcon: UIImageView = {
        let i = UIImageView()
        i.image = UIImage(systemName: "checkmark.circle.fill")
        i.tintColor = DS.Color.purple
        i.contentMode = .scaleAspectFit
        i.isHidden = true
        i.translatesAutoresizingMaskIntoConstraints = false
        return i
    }()

    private var currentCredits: Int = 0
    private var currentPrice: Int = 0
    private var currentCurrencySymbol: String = "₹"

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        backgroundColor = DS.Color.cardBackground
        layer.cornerRadius = 14
        layer.borderWidth = 1.5
        layer.borderColor = DS.Color.purple.withAlphaComponent(0.15).cgColor

        addSubview(creditsLabel)
        addSubview(creditsSubLabel)
        addSubview(priceLabel)
        addSubview(perCreditLabel)
        addSubview(tagView)
        tagView.addSubview(tagLabel)
        addSubview(checkIcon)

        NSLayoutConstraint.activate([
            creditsLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            creditsLabel.topAnchor.constraint(equalTo: topAnchor, constant: 14),

            creditsSubLabel.leadingAnchor.constraint(equalTo: creditsLabel.trailingAnchor, constant: 4),
            creditsSubLabel.bottomAnchor.constraint(equalTo: creditsLabel.bottomAnchor, constant: -2),

            priceLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            priceLabel.topAnchor.constraint(equalTo: topAnchor, constant: 14),

            perCreditLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            perCreditLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 2),
            perCreditLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),

            tagView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            tagView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),

            tagLabel.topAnchor.constraint(equalTo: tagView.topAnchor, constant: 3),
            tagLabel.leadingAnchor.constraint(equalTo: tagView.leadingAnchor, constant: 7),
            tagLabel.trailingAnchor.constraint(equalTo: tagView.trailingAnchor, constant: -7),
            tagLabel.bottomAnchor.constraint(equalTo: tagView.bottomAnchor, constant: -3),

            checkIcon.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            checkIcon.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            checkIcon.widthAnchor.constraint(equalToConstant: 20),
            checkIcon.heightAnchor.constraint(equalToConstant: 20)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(tapped))
        addGestureRecognizer(tap)
        isUserInteractionEnabled = true
    }

    func configure(with pack: CreditPack, isSelected: Bool, currencySymbol: String = "₹") {
        currentCredits = pack.credits
        currentPrice = pack.priceINR
        currentCurrencySymbol = currencySymbol

        creditsLabel.text = "\(pack.credits)"
        updateCurrency(symbol: currencySymbol, price: pack.priceINR, credits: pack.credits)

        if let tag = pack.tag {
            tagView.isHidden = false
            tagLabel.text = tag

            if tag.contains("Best") {
                tagView.backgroundColor = UIColor(hex: "#22C55E").withAlphaComponent(0.15)
                tagLabel.textColor = UIColor(hex: "#22C55E")
            } else if tag.contains("Popular") {
                tagView.backgroundColor = DS.Color.purple.withAlphaComponent(0.15)
                tagLabel.textColor = DS.Color.purpleLight
            } else {
                tagView.backgroundColor = UIColor(hex: "#F59E0B").withAlphaComponent(0.15)
                tagLabel.textColor = UIColor(hex: "#F59E0B")
            }
        } else {
            tagView.isHidden = true
        }

        setSelected(isSelected)
    }

    func updateCurrency(symbol: String, price: Int, credits: Int) {
        currentCurrencySymbol = symbol
        currentPrice = price
        currentCredits = credits

        priceLabel.text = "\(symbol)\(price)"
        let perCredit = Double(price) / Double(max(credits, 1))
        perCreditLabel.text = String(format: "\(symbol)%.0f/credit", perCredit)
    }

    func setSelected(_ selected: Bool) {
        UIView.animate(withDuration: 0.2) {
            self.layer.borderColor = selected
                ? DS.Color.purple.cgColor
                : DS.Color.purple.withAlphaComponent(0.15).cgColor
            self.backgroundColor = selected
                ? DS.Color.purple.withAlphaComponent(0.08)
                : DS.Color.cardBackground
        }
        checkIcon.isHidden = !selected
    }

    @objc private func tapped() {
        onTap?()
    }
}
