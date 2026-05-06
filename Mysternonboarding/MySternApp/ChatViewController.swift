import UIKit

// MARK: - Chat Message Model
struct ChatMessage {
    let id: String
    let content: String
    let isUser: Bool
    let timestamp: Date
    var highlightedPhrases: [String] = []
}

struct SoulProfile {
    let id: String
    let name: String
    let emoji: String
    var isSelected: Bool
}

// MARK: - ChatViewController
final class ChatViewController: UIViewController {

    private var messages: [ChatMessage] = []

    private var soulProfiles: [SoulProfile] = [
        SoulProfile(id: "1", name: "Aarav", emoji: "🌟", isSelected: true),
        SoulProfile(id: "2", name: "Priya", emoji: "🌙", isSelected: false),
        SoulProfile(id: "3", name: "Ravi", emoji: "⭐", isSelected: false)
    ]

    private var isSidebarVisible = false

    private lazy var headerView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.background
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Your Reading"
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var soulsButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Souls in Focus", for: .normal)
        b.setImage(UIImage(systemName: "person.2.fill"), for: .normal)
        b.tintColor = DS.Color.purpleLight
        b.titleLabel?.font = DS.Font.regular(13)
        b.backgroundColor = DS.Color.purple.withAlphaComponent(0.15)
        b.layer.cornerRadius = 16
        b.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        b.imageEdgeInsets = UIEdgeInsets(top: 0, left: -4, bottom: 0, right: 4)
        b.addTarget(self, action: #selector(didTapSoulsButton), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var overlayView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        v.alpha = 0
        v.translatesAutoresizingMaskIntoConstraints = false
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapSoulsButton))
        v.addGestureRecognizer(tap)
        return v
    }()

//    private lazy var sidebarView: SoulsInFocusSidebar = {
//        let s = SoulsInFocusSidebar()
//        s.profiles = soulProfiles
//        s.onProfileToggled = { [weak self] profileId in
//            self?.toggleProfile(id: profileId)
//        }
//        s.onDone = { [weak self] in
//            self?.toggleSidebar()
//        }
//        s.translatesAutoresizingMaskIntoConstraints = false
//        return s
//    }()
    
    @objc private func didTapSoulsButton() {
        isSidebarVisible.toggle()
        sidebarLeadingConstraint.constant = isSidebarVisible ? 0 : -300

        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
            self.overlayView.alpha = self.isSidebarVisible ? 1 : 0
            self.view.layoutIfNeeded()
        }
    }

    private var sidebarLeadingConstraint: NSLayoutConstraint!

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

    private lazy var readingCard: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.2).cgColor
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var readingLabel: UILabel = {
        let l = UILabel()
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var suggestionsLabel: UILabel = {
        let l = UILabel()
        l.text = "Suggested Questions"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var chipsScrollView: UIScrollView = {
        let s = UIScrollView()
        s.showsHorizontalScrollIndicator = false
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private lazy var chipsStack: UIStackView = {
        let s = UIStackView()
        s.axis = .horizontal
        s.spacing = 8
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private lazy var continueButton: UIButton = {
        let b = PrimaryButton(title: "Continue My Journey ✨")
        b.addTarget(self, action: #selector(continueJourney), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private lazy var inputContainer: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.cardBackground
        v.layer.borderWidth = 1
        v.layer.borderColor = DS.Color.purple.withAlphaComponent(0.3).cgColor
        v.layer.cornerRadius = 24
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var inputField: UITextField = {
        let t = UITextField()
        t.placeholder = "Ask about your destiny..."
        t.textColor = DS.Color.textPrimary
        t.font = DS.Font.regular(15)
        t.attributedPlaceholder = NSAttributedString(
            string: "Ask about your destiny...",
            attributes: [.foregroundColor: DS.Color.textSecondary]
        )
        t.translatesAutoresizingMaskIntoConstraints = false
        return t
    }()

    private lazy var sendButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "arrow.up.circle.fill"), for: .normal)
        b.tintColor = DS.Color.purpleLight
        b.addTarget(self, action: #selector(sendMessage), for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadSampleReading()
        loadSuggestedChips()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    private func setupUI() {
        view.backgroundColor = DS.Color.background

        view.addSubview(headerView)
        headerView.addSubview(titleLabel)
        headerView.addSubview(soulsButton)
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        view.addSubview(inputContainer)
        inputContainer.addSubview(inputField)
        inputContainer.addSubview(sendButton)
        view.addSubview(overlayView)
//        view.addSubview(sidebarView)

//        sidebarLeadingConstraint = sidebarView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: -300)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 56),

            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            soulsButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            soulsButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            scrollView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: inputContainer.topAnchor, constant: -12),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -12),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40),

            inputContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            inputContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            inputContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            inputContainer.heightAnchor.constraint(equalToConstant: 52),

            inputField.leadingAnchor.constraint(equalTo: inputContainer.leadingAnchor, constant: 20),
            inputField.centerYAnchor.constraint(equalTo: inputContainer.centerYAnchor),
            inputField.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -8),

            sendButton.trailingAnchor.constraint(equalTo: inputContainer.trailingAnchor, constant: -12),
            sendButton.centerYAnchor.constraint(equalTo: inputContainer.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 32),
            sendButton.heightAnchor.constraint(equalToConstant: 32),

            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor)

//            sidebarLeadingConstraint,
//            sidebarView.topAnchor.constraint(equalTo: view.topAnchor),
//            sidebarView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
//            sidebarView.widthAnchor.constraint(equalToConstant: 280)
        ])

        buildReadingCard()
        buildChipsSection()
        contentStack.addArrangedSubview(continueButton)
    }

    private func buildReadingCard() {
        contentStack.addArrangedSubview(readingCard)
        readingCard.addSubview(readingLabel)

        NSLayoutConstraint.activate([
            readingLabel.topAnchor.constraint(equalTo: readingCard.topAnchor, constant: 16),
            readingLabel.leadingAnchor.constraint(equalTo: readingCard.leadingAnchor, constant: 16),
            readingLabel.trailingAnchor.constraint(equalTo: readingCard.trailingAnchor, constant: -16),
            readingLabel.bottomAnchor.constraint(equalTo: readingCard.bottomAnchor, constant: -16)
        ])
    }

    private func buildChipsSection() {
        contentStack.addArrangedSubview(suggestionsLabel)
        contentStack.addArrangedSubview(chipsScrollView)
        chipsScrollView.addSubview(chipsStack)

        NSLayoutConstraint.activate([
            chipsScrollView.heightAnchor.constraint(equalToConstant: 40),
            chipsStack.topAnchor.constraint(equalTo: chipsScrollView.contentLayoutGuide.topAnchor),
            chipsStack.leadingAnchor.constraint(equalTo: chipsScrollView.contentLayoutGuide.leadingAnchor),
            chipsStack.trailingAnchor.constraint(equalTo: chipsScrollView.contentLayoutGuide.trailingAnchor),
            chipsStack.bottomAnchor.constraint(equalTo: chipsScrollView.contentLayoutGuide.bottomAnchor),
            chipsStack.heightAnchor.constraint(equalTo: chipsScrollView.frameLayoutGuide.heightAnchor)
        ])
    }

    private func loadSampleReading() {
        let readingText = "Your palm lines reveal a deeply intuitive soul on the cusp of a profound transformation. The heart line curves beautifully toward Jupiter, indicating that love and wisdom will guide your next chapter. There is a rare secondary line emerging near your fate line — this speaks to an unexpected opportunity arriving before the next moon cycle.\n\nYour mount of Venus is well-developed, suggesting creative gifts waiting to be expressed. Trust the inner voice that has been whispering to you lately — it carries ancestral wisdom."

        let attributed = NSMutableAttributedString(string: readingText)
        let fullRange = NSRange(location: 0, length: attributed.length)
        attributed.addAttribute(.foregroundColor, value: DS.Color.textPrimary, range: fullRange)
        attributed.addAttribute(.font, value: DS.Font.regular(15), range: fullRange)

        let highlights = ["profound transformation", "love and wisdom", "unexpected opportunity", "ancestral wisdom"]
        for phrase in highlights {
            if let range = readingText.range(of: phrase) {
                let nsRange = NSRange(range, in: readingText)
                attributed.addAttribute(.foregroundColor, value: DS.Color.purpleLight, range: nsRange)
                attributed.addAttribute(.font, value: DS.Font.semibold(15), range: nsRange)
            }
        }

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 6
        attributed.addAttribute(.paragraphStyle, value: paragraphStyle, range: fullRange)

        readingLabel.attributedText = attributed
    }

    private func loadSuggestedChips() {
        let questions = [
            "💕 Love life?",
            "💼 Career path?",
            "🌙 This month?",
            "💰 Finances?",
            "🏥 Health?"
        ]

        for q in questions {
            chipsStack.addArrangedSubview(makeChip(title: q))
        }
    }

    private func makeChip(title: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = DS.Font.regular(13)
        b.setTitleColor(DS.Color.purpleLight, for: .normal)
        b.backgroundColor = DS.Color.purple.withAlphaComponent(0.12)
        b.layer.cornerRadius = 16
        b.layer.borderWidth = 1
        b.layer.borderColor = DS.Color.purple.withAlphaComponent(0.25).cgColor
        b.contentEdgeInsets = UIEdgeInsets(top: 6, left: 14, bottom: 6, right: 14)
        b.addTarget(self, action: #selector(chipTapped(_:)), for: .touchUpInside)
        return b
    }

    @objc private func toggleSidebar() {
        isSidebarVisible.toggle()
        sidebarLeadingConstraint.constant = isSidebarVisible ? 0 : -300

        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
            self.overlayView.alpha = self.isSidebarVisible ? 1 : 0
            self.view.layoutIfNeeded()
        }
    }

    @objc private func chipTapped(_ sender: UIButton) {
        if let title = sender.title(for: .normal) {
            inputField.text = title
        }
    }

    @objc private func sendMessage() {
        guard let text = inputField.text, !text.isEmpty else { return }
        inputField.text = ""
    }

    @objc private func continueJourney() {
        let paywall = PaywallViewController()
        paywall.modalPresentationStyle = .overFullScreen
        present(paywall, animated: true)
    }

    private func toggleProfile(id: String) {
        for i in soulProfiles.indices where soulProfiles[i].id == id {
            soulProfiles[i].isSelected.toggle()
        }
//        sidebarView.profiles = soulProfiles
    }
}
