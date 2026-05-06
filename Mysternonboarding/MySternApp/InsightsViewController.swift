import UIKit

// MARK: - Insight Models
struct InsightCategory {
    let id: String
    let emoji: String
    let title: String
    var isExpanded: Bool
    var subInsights: [SubInsight]
}

struct SubInsight {
    let title: String
    let preview: String
    let creditCost: Int
    var isUnlocked: Bool
}

// MARK: - InsightsViewController
final class InsightsViewController: UIViewController {

    private var categories: [InsightCategory] = [
        InsightCategory(id: "1", emoji: "💫", title: "Core Traits", isExpanded: false, subInsights: [
            SubInsight(title: "Dominant Personality", preview: "Your sun line reveals...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Hidden Strengths", preview: "Deep within your palm...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Shadow Patterns", preview: "The recurring challenges...", creditCost: 1, isUnlocked: false)
        ]),
        InsightCategory(id: "2", emoji: "❤️", title: "Love & Relationships", isExpanded: false, subInsights: [
            SubInsight(title: "Romantic Nature", preview: "Your heart line shows...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Ideal Partner", preview: "The stars align with...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Relationship Karma", preview: "Past life connections...", creditCost: 1, isUnlocked: false)
        ]),
        InsightCategory(id: "3", emoji: "💼", title: "Career & Purpose", isExpanded: false, subInsights: [
            SubInsight(title: "Life Purpose", preview: "Your fate line speaks...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Career Gifts", preview: "The mount of Saturn...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Success Timing", preview: "Key opportunities arrive...", creditCost: 1, isUnlocked: false)
        ]),
        InsightCategory(id: "4", emoji: "💰", title: "Wealth & Abundance", isExpanded: false, subInsights: [
            SubInsight(title: "Money Patterns", preview: "Your mercury line reveals...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Lucky Periods", preview: "The stars indicate...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Financial Karma", preview: "Ancient debts and...", creditCost: 1, isUnlocked: false)
        ]),
        InsightCategory(id: "5", emoji: "🏥", title: "Health & Vitality", isExpanded: false, subInsights: [
            SubInsight(title: "Constitution Type", preview: "Your life line shows...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Vulnerable Areas", preview: "Areas requiring attention...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Healing Path", preview: "Your natural healing...", creditCost: 1, isUnlocked: false)
        ]),
        InsightCategory(id: "6", emoji: "🌙", title: "Spiritual Path", isExpanded: false, subInsights: [
            SubInsight(title: "Soul Gifts", preview: "Your intuition line...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Past Lives", preview: "The marks of previous...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Spiritual Mission", preview: "Your higher calling...", creditCost: 1, isUnlocked: false)
        ]),
        InsightCategory(id: "7", emoji: "🌐", title: "Life Journey", isExpanded: false, subInsights: [
            SubInsight(title: "Key Life Events", preview: "Major turning points...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Travel & Movement", preview: "Your wandering lines...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Legacy", preview: "What you leave behind...", creditCost: 1, isUnlocked: false)
        ]),
        InsightCategory(id: "8", emoji: "⭐", title: "Special Gifts", isExpanded: false, subInsights: [
            SubInsight(title: "Rare Markings", preview: "Unusual formations on...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Psychic Abilities", preview: "Your intuitive powers...", creditCost: 1, isUnlocked: false),
            SubInsight(title: "Destiny Marks", preview: "Special signs that...", creditCost: 1, isUnlocked: false)
        ])
    ]

    private lazy var tableView: UITableView = {
        let t = UITableView(frame: .zero, style: .plain)
        t.backgroundColor = .clear
        t.separatorStyle = .none
        t.dataSource = self
        t.delegate = self
        t.register(InsightCategoryHeader.self, forHeaderFooterViewReuseIdentifier: "InsightCategoryHeader")
        t.register(InsightSubcell.self, forCellReuseIdentifier: "InsightSubcell")
        t.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 100, right: 0)
        t.translatesAutoresizingMaskIntoConstraints = false
        return t
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func toggleSection(_ section: Int) {
        categories[section].isExpanded.toggle()
        tableView.reloadSections(IndexSet(integer: section), with: .automatic)
    }

    private func unlockInsight(section: Int, row: Int) {
        let insight = categories[section].subInsights[row]

        let modal = UnlockInsightModal()
        modal.insightTitle = insight.title
        modal.onUnlock = { [weak self] in
            guard let self = self else { return }
            self.categories[section].subInsights[row].isUnlocked = true
            self.tableView.reloadRows(at: [IndexPath(row: row, section: section)], with: .automatic)
        }
        modal.modalPresentationStyle = .overFullScreen
        present(modal, animated: true)
    }
}

// MARK: - TableView DataSource & Delegate
extension InsightsViewController: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        categories.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        categories[section].isExpanded ? categories[section].subInsights.count : 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "InsightSubcell", for: indexPath) as! InsightSubcell
        let insight = categories[indexPath.section].subInsights[indexPath.row]

        cell.configure(with: insight)

        cell.onViewSample = { [weak self] in
            let previewAlert = UIAlertController(
                title: insight.title,
                message: insight.preview,
                preferredStyle: .alert
            )
            previewAlert.addAction(UIAlertAction(title: "OK", style: .default))
            self?.present(previewAlert, animated: true)
        }

        cell.onUnlock = { [weak self] in
            self?.unlockInsight(section: indexPath.section, row: indexPath.row)
        }

        return cell
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "InsightCategoryHeader") as! InsightCategoryHeader
        let cat = categories[section]
        header.configure(with: cat)
        header.onTap = { [weak self] in
            self?.toggleSection(section)
        }
        return header
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        64
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        120
    }
}

// MARK: - Category Header
final class InsightCategoryHeader: UITableViewHeaderFooterView {

    var onTap: (() -> Void)?

    private lazy var emojiLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 24)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var countLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var chevron: UIImageView = {
        let i = UIImageView()
        i.image = UIImage(systemName: "chevron.down")
        i.tintColor = DS.Color.textSecondary
        i.contentMode = .scaleAspectFit
        i.translatesAutoresizingMaskIntoConstraints = false
        return i
    }()

    private lazy var card: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.15).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func prepareForReuse() {
        super.prepareForReuse()
        onTap = nil
    }

    private func setup() {
        backgroundView = UIView()
        backgroundView?.backgroundColor = .clear
        contentView.backgroundColor = DS.Color.background

        contentView.addSubview(card)
        card.addSubview(emojiLabel)
        card.addSubview(titleLabel)
        card.addSubview(countLabel)
        card.addSubview(chevron)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            emojiLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            emojiLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),

            titleLabel.leadingAnchor.constraint(equalTo: emojiLabel.trailingAnchor, constant: 10),
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),

            countLabel.leadingAnchor.constraint(equalTo: emojiLabel.trailingAnchor, constant: 10),
            countLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),

            chevron.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            chevron.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            chevron.widthAnchor.constraint(equalToConstant: 16),
            chevron.heightAnchor.constraint(equalToConstant: 16)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(tapped))
        card.addGestureRecognizer(tap)
    }

    func configure(with category: InsightCategory) {
        emojiLabel.text = category.emoji
        titleLabel.text = category.title
        countLabel.text = "\(category.subInsights.count) insights • 1 credit each"
        chevron.image = UIImage(systemName: category.isExpanded ? "chevron.up" : "chevron.down")
        card.backgroundColor = category.isExpanded
            ? DS.Color.purple.withAlphaComponent(0.12)
            : DS.Color.cardBackground
        card.layer.borderColor = category.isExpanded
            ? DS.Color.purple.withAlphaComponent(0.4).cgColor
            : DS.Color.purple.withAlphaComponent(0.15).cgColor
    }

    @objc private func tapped() {
        onTap?()
    }
}

// MARK: - Insight Subcell
final class InsightSubcell: UITableViewCell {

    var onViewSample: (() -> Void)?
    var onUnlock: (() -> Void)?

    private lazy var card: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.background
        v.layer.cornerRadius = 10
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.1).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var previewLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 2
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var viewSampleButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("View Sample", for: .normal)
        b.titleLabel?.font = DS.Font.regular(13)
        b.setTitleColor(DS.Color.purpleLight, for: .normal)
        b.backgroundColor = DS.Color.purple.withAlphaComponent(0.1)
        b.layer.cornerRadius = 8
        b.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        b.addTarget(self, action: #selector(viewSample), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var unlockButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Unlock Full — 1 credit", for: .normal)
        b.titleLabel?.font = DS.Font.regular(13)
        b.setTitleColor(.white, for: .normal)
        b.backgroundColor = DS.Color.purple
        b.layer.cornerRadius = 8
        b.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        b.addTarget(self, action: #selector(unlock), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func prepareForReuse() {
        super.prepareForReuse()
        onViewSample = nil
        onUnlock = nil
        titleLabel.text = nil
        previewLabel.text = nil
        unlockButton.isHidden = false
        viewSampleButton.setTitle("View Sample", for: .normal)
    }

    private func setup() {
        backgroundColor = .clear
        selectionStyle = .none
        contentView.addSubview(card)
        card.addSubview(titleLabel)
        card.addSubview(previewLabel)
        card.addSubview(viewSampleButton)
        card.addSubview(unlockButton)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),

            previewLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            previewLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            previewLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),

            viewSampleButton.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
            viewSampleButton.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),

            unlockButton.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
            unlockButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14)
        ])
    }

    func configure(with insight: SubInsight) {
        titleLabel.text = insight.title
        previewLabel.text = insight.preview
        unlockButton.setTitle("Unlock Full — \(insight.creditCost) credit\(insight.creditCost > 1 ? "s" : "")", for: .normal)
        unlockButton.isHidden = insight.isUnlocked

        if insight.isUnlocked {
            viewSampleButton.setTitle("✓ Unlocked", for: .normal)
            viewSampleButton.setTitleColor(DS.Color.success, for: .normal)
        } else {
            viewSampleButton.setTitle("View Sample", for: .normal)
            viewSampleButton.setTitleColor(DS.Color.purpleLight, for: .normal)
        }
    }

    @objc private func viewSample() {
        onViewSample?()
    }

    @objc private func unlock() {
        onUnlock?()
    }
}

// MARK: - Unlock Insight Modal
final class UnlockInsightModal: UIViewController {

    var insightTitle: String = "Insight"
    var onUnlock: (() -> Void)?

    private lazy var dimView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var cardView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.cornerRadius = 24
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

    private lazy var emojiLabel: UILabel = {
        let l = UILabel()
        l.text = "💫"
        l.font = .systemFont(ofSize: 44)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var descLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.regular(15)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 0
        l.textAlignment = .center
        l.text = "Unlock this insight for 1 credit and reveal the cosmic wisdom hidden in your palm."
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var unlockButton: UIButton = {
        let b = PrimaryButton(title: "Unlock for 1 Credit ⭐")
        b.addTarget(self, action: #selector(unlockTapped), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var cancelButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Maybe Later", for: .normal)
        b.setTitleColor(DS.Color.textSecondary, for: .normal)
        b.titleLabel?.font = DS.Font.regular(15)
        b.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = insightTitle
        setupUI()

        let tap = UITapGestureRecognizer(target: self, action: #selector(cancelTapped))
        dimView.addGestureRecognizer(tap)
    }

    private func setupUI() {
        view.addSubview(dimView)
        view.addSubview(cardView)
        cardView.addSubview(handleBar)
        cardView.addSubview(emojiLabel)
        cardView.addSubview(titleLabel)
        cardView.addSubview(descLabel)
        cardView.addSubview(unlockButton)
        cardView.addSubview(cancelButton)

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

            emojiLabel.topAnchor.constraint(equalTo: handleBar.bottomAnchor, constant: 24),
            emojiLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),

            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            descLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            descLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),

            unlockButton.topAnchor.constraint(equalTo: descLabel.bottomAnchor, constant: 24),
            unlockButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            unlockButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            unlockButton.heightAnchor.constraint(equalToConstant: 52),

            cancelButton.topAnchor.constraint(equalTo: unlockButton.bottomAnchor, constant: 12),
            cancelButton.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            cancelButton.bottomAnchor.constraint(equalTo: cardView.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    @objc private func unlockTapped() {
        onUnlock?()
        dismiss(animated: true)
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
}
