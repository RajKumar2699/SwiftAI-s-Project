import UIKit

// MARK: - CosmicHubViewController
final class CosmicHubViewController: UIViewController {

    private let tabs = ["Reports", "Insights", "Weekly Forecast"]
    private var selectedTab = 0

    private lazy var headerView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.background
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Cosmic Hub"
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var profileSelector: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("🌟 Aarav ▾", for: .normal)
        b.titleLabel?.font = DS.Font.regular(13)
        b.setTitleColor(DS.Color.textPrimary, for: .normal)
        b.backgroundColor = DS.Color.cardBackground
        b.layer.cornerRadius = 14
        b.layer.borderWidth = 1
        b.layer.borderColor = DS.Color.purple.withAlphaComponent(0.30).cgColor
        b.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        b.addTarget(self, action: #selector(changeProfile), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var segmentContainer: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.cornerRadius = 12
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var segmentStack: UIStackView = {
        let s = UIStackView()
        s.axis = .horizontal
        s.distribution = .fillEqually
        s.spacing = 4
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private var tabButtons: [UIButton] = []

    private lazy var pageScrollView: UIScrollView = {
        let s = UIScrollView()
        s.isPagingEnabled = true
        s.showsHorizontalScrollIndicator = false
        s.showsVerticalScrollIndicator = false
        s.isScrollEnabled = false
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private let reportsVC = ReportsViewController()
    private let insightsVC = InsightsViewController()
    private let weeklyVC = WeeklyForecastViewController()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTabButtons()
        setupChildVCs()
        selectTab(0)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    private func setupUI() {
        view.backgroundColor = DS.Color.background
        view.addSubview(headerView)
        headerView.addSubview(titleLabel)
        headerView.addSubview(profileSelector)
        view.addSubview(segmentContainer)
        segmentContainer.addSubview(segmentStack)
        view.addSubview(pageScrollView)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 52),

            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            profileSelector.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            profileSelector.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            segmentContainer.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8),
            segmentContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            segmentContainer.heightAnchor.constraint(equalToConstant: 44),

            segmentStack.topAnchor.constraint(equalTo: segmentContainer.topAnchor, constant: 4),
            segmentStack.leadingAnchor.constraint(equalTo: segmentContainer.leadingAnchor, constant: 4),
            segmentStack.trailingAnchor.constraint(equalTo: segmentContainer.trailingAnchor, constant: -4),
            segmentStack.bottomAnchor.constraint(equalTo: segmentContainer.bottomAnchor, constant: -4),

            pageScrollView.topAnchor.constraint(equalTo: segmentContainer.bottomAnchor, constant: 8),
            pageScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pageScrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupTabButtons() {
        for (i, tab) in tabs.enumerated() {
            let b = UIButton(type: .system)
            b.setTitle(tab, for: .normal)
            b.titleLabel?.font = DS.Font.regular(13)
            b.layer.cornerRadius = 8
            b.tag = i
            b.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
            segmentStack.addArrangedSubview(b)
            tabButtons.append(b)
        }
    }

    private func setupChildVCs() {
        let vcs: [UIViewController] = [reportsVC, insightsVC, weeklyVC]
        for (i, vc) in vcs.enumerated() {
            addChild(vc)
            pageScrollView.addSubview(vc.view)
            vc.view.translatesAutoresizingMaskIntoConstraints = false

            NSLayoutConstraint.activate([
                vc.view.topAnchor.constraint(equalTo: pageScrollView.contentLayoutGuide.topAnchor),
                vc.view.bottomAnchor.constraint(equalTo: pageScrollView.contentLayoutGuide.bottomAnchor),
                vc.view.widthAnchor.constraint(equalTo: pageScrollView.frameLayoutGuide.widthAnchor),
                vc.view.heightAnchor.constraint(equalTo: pageScrollView.frameLayoutGuide.heightAnchor),
                vc.view.leadingAnchor.constraint(equalTo: pageScrollView.contentLayoutGuide.leadingAnchor,
                                                 constant: CGFloat(i) * UIScreen.main.bounds.width)
            ])

            vc.didMove(toParent: self)
        }

        pageScrollView.contentSize = CGSize(width: UIScreen.main.bounds.width * CGFloat(vcs.count), height: 0)
    }

    @objc private func tabTapped(_ sender: UIButton) {
        selectTab(sender.tag)
    }

    private func selectTab(_ index: Int) {
        selectedTab = index

        for (i, b) in tabButtons.enumerated() {
            if i == index {
                b.backgroundColor = DS.Color.purple
                b.setTitleColor(.white, for: .normal)
            } else {
                b.backgroundColor = .clear
                b.setTitleColor(DS.Color.textSecondary, for: .normal)
            }
        }

        let offset = CGPoint(x: CGFloat(index) * pageScrollView.bounds.width, y: 0)
        pageScrollView.setContentOffset(offset, animated: true)
    }

    @objc private func changeProfile() {
        let alert = UIAlertController(title: "Select Profile", message: nil, preferredStyle: .actionSheet)
        ["🌟 Aarav", "🌙 Priya"].forEach { name in
            alert.addAction(UIAlertAction(title: name, style: .default) { [weak self] _ in
                self?.profileSelector.setTitle("\(name) ▾", for: .normal)
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let pop = alert.popoverPresentationController {
            pop.sourceView = profileSelector
            pop.sourceRect = profileSelector.bounds
        }

        present(alert, animated: true)
    }
}

// MARK: - ReportsViewController
final class ReportsViewController: UIViewController {

    private let reports = [
        ("🌟", "Personality", "Deep traits & character"),
        ("💼", "Career", "Professional destiny"),
        ("💕", "Love & Romance", "Heart connections"),
        ("💍", "Marriage", "Sacred union timing"),
        ("🏥", "Health", "Vitality & wellness"),
        ("🧭", "Life Guidance", "Soul's true path"),
        ("🔮", "Remedies", "Cosmic corrections"),
        ("📅", "Annual Forecast", "Year ahead vision")
    ]

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 100, right: 16)

        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsVerticalScrollIndicator = false
        cv.dataSource = self
        cv.delegate = self
        cv.register(ReportCard.self, forCellWithReuseIdentifier: "ReportCard")
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

extension ReportsViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { reports.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ReportCard", for: indexPath) as! ReportCard
        let r = reports[indexPath.item]
        cell.configure(emoji: r.0, title: r.1, subtitle: r.2)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let w = (collectionView.bounds.width - 44) / 2
        return CGSize(width: w, height: 130)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let modal = UnlockReportModal()
        modal.reportTitle = reports[indexPath.item].1
        modal.modalPresentationStyle = .overFullScreen
        present(modal, animated: true)
    }
}

// MARK: - Report Card Cell
final class ReportCard: UICollectionViewCell {

    private lazy var emojiLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 32)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.textPrimary
        l.numberOfLines = 2
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var subtitleLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.regular(11)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 2
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var creditsLabel: UILabel = {
        let l = UILabel()
        l.text = "⭐ 8 credits"
        l.font = DS.Font.semibold(11)
        l.textColor = DS.Color.purpleLight
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var lockIcon: UIImageView = {
        let i = UIImageView()
        i.image = UIImage(systemName: "lock.fill")
        i.tintColor = DS.Color.textSecondary
        i.contentMode = .scaleAspectFit
        i.translatesAutoresizingMaskIntoConstraints = false
        return i
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        contentView.backgroundColor = DS.Color.cardBackground
        contentView.layer.cornerRadius = 14
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = DS.Color.purple.withAlphaComponent(0.15).cgColor

        contentView.addSubview(emojiLabel)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(creditsLabel)
        contentView.addSubview(lockIcon)

        NSLayoutConstraint.activate([
            emojiLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            emojiLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),

            lockIcon.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            lockIcon.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            lockIcon.widthAnchor.constraint(equalToConstant: 16),
            lockIcon.heightAnchor.constraint(equalToConstant: 16),

            titleLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),

            creditsLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            creditsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14)
        ])
    }

    func configure(emoji: String, title: String, subtitle: String) {
        emojiLabel.text = emoji
        titleLabel.text = title
        subtitleLabel.text = subtitle
    }
}

// MARK: - Unlock Report Modal
final class UnlockReportModal: UIViewController {

    var reportTitle: String = "Report"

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

    private lazy var lockIcon: UILabel = {
        let l = UILabel()
        l.text = "🔮"
        l.font = .systemFont(ofSize: 48)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.bold(24)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Get a comprehensive cosmic reading for this aspect of your life"
        l.font = DS.Font.regular(16)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var creditsCard: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.purple.withAlphaComponent(0.12)
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.3).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var creditsLabel: UILabel = {
        let l = UILabel()
        l.text = "⭐ 8 Credits Required"
        l.font = DS.Font.semibold(18)
        l.textColor = DS.Color.purpleLight
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var unlockButton: UIButton = {
        let b = PrimaryButton(title: "Unlock for 8 Credits ✨")
        b.addTarget(self, action: #selector(unlock), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var cancelButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Cancel", for: .normal)
        b.setTitleColor(DS.Color.textSecondary, for: .normal)
        b.titleLabel?.font = DS.Font.regular(16)
        b.addTarget(self, action: #selector(dismissModal), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Unlock \(reportTitle) Report"
        setupUI()

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissModal))
        dimView.addGestureRecognizer(tap)
    }

    private func setupUI() {
        view.addSubview(dimView)
        view.addSubview(cardView)
        cardView.addSubview(handleBar)
        cardView.addSubview(lockIcon)
        cardView.addSubview(titleLabel)
        cardView.addSubview(subtitleLabel)
        cardView.addSubview(creditsCard)
        creditsCard.addSubview(creditsLabel)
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

            lockIcon.topAnchor.constraint(equalTo: handleBar.bottomAnchor, constant: 24),
            lockIcon.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: lockIcon.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),

            creditsCard.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 20),
            creditsCard.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            creditsCard.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            creditsCard.heightAnchor.constraint(equalToConstant: 52),

            creditsLabel.centerXAnchor.constraint(equalTo: creditsCard.centerXAnchor),
            creditsLabel.centerYAnchor.constraint(equalTo: creditsCard.centerYAnchor),

            unlockButton.topAnchor.constraint(equalTo: creditsCard.bottomAnchor, constant: 20),
            unlockButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            unlockButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            unlockButton.heightAnchor.constraint(equalToConstant: 52),

            cancelButton.topAnchor.constraint(equalTo: unlockButton.bottomAnchor, constant: 12),
            cancelButton.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            cancelButton.bottomAnchor.constraint(equalTo: cardView.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    @objc private func unlock() {
        dismiss(animated: true)
    }

    @objc private func dismissModal() {
        dismiss(animated: true)
    }
}
