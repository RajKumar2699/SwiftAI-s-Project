import UIKit

// MARK: - Profile Model
struct PalmProfile {
    let id: String
    var name: String
    var emoji: String
    var palmImageData: Data?
    var createdAt: Date
    var location: String
    var isPalmRead: Bool
}

// MARK: - ProfilesViewController
final class ProfilesViewController: UIViewController {

    private var profiles: [PalmProfile] = [
        PalmProfile(id: "1", name: "Aarav", emoji: "🌟", createdAt: Date(), location: "Mumbai, India", isPalmRead: true),
        PalmProfile(id: "2", name: "Priya", emoji: "🌙", createdAt: Date().addingTimeInterval(-86400), location: "Delhi, India", isPalmRead: false)
    ]

    private lazy var headerView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.background
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Sacred Soul Profiles"
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Manage your cosmic connections"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 16, left: 20, bottom: 100, right: 20)

        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsVerticalScrollIndicator = false
        cv.register(ProfileCard.self, forCellWithReuseIdentifier: "ProfileCard")
        cv.register(AddProfileCard.self, forCellWithReuseIdentifier: "AddProfileCard")
        cv.dataSource = self
        cv.delegate = self
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    private func setupUI() {
        view.backgroundColor = DS.Color.background
        view.addSubview(headerView)
        headerView.addSubview(titleLabel)
        headerView.addSubview(subtitleLabel)
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 72),

            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            titleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 12),

            subtitleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),

            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

extension ProfilesViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        profiles.count + 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.item == profiles.count {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AddProfileCard", for: indexPath) as! AddProfileCard
            return cell
        }

        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProfileCard", for: indexPath) as! ProfileCard
        cell.configure(with: profiles[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.bounds.width - 56) / 2
        return CGSize(width: width, height: 200)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.item == profiles.count {
            let vc = CreateProfileViewController()
            navigationController?.pushViewController(vc, animated: true)
        }
    }
}

// MARK: - Profile Card Cell
final class ProfileCard: UICollectionViewCell {

    private lazy var palmImageView: UIImageView = {
        let i = UIImageView()
        i.contentMode = .scaleAspectFill
        i.clipsToBounds = true
        i.backgroundColor = DS.Color.purple.withAlphaComponent(0.15)
        i.layer.cornerRadius = 12
        i.translatesAutoresizingMaskIntoConstraints = false
        return i
    }()

    private lazy var palmIconView: UIImageView = {
        let i = UIImageView()
        i.image = UIImage(systemName: "hand.raised.fill")
        i.tintColor = DS.Color.purple.withAlphaComponent(0.5)
        i.contentMode = .scaleAspectFit
        i.translatesAutoresizingMaskIntoConstraints = false
        return i
    }()

    private lazy var emojiLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 22)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var nameLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.textPrimary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var dateLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.regular(10)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var locationLabel: UILabel = {
        let l = UILabel()
        l.font = DS.Font.regular(10)
        l.textColor = DS.Color.textSecondary
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private lazy var badgeView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.purple.withAlphaComponent(0.2)
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var badgeLabel: UILabel = {
        let l = UILabel()
        l.text = "✋ Palm Reading Available"
        l.font = DS.Font.semibold(9)
        l.textColor = DS.Color.purpleLight
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func prepareForReuse() {
        super.prepareForReuse()
        palmImageView.image = nil
        emojiLabel.text = nil
        nameLabel.text = nil
        dateLabel.text = nil
        locationLabel.text = nil
        badgeView.isHidden = false
    }

    private func setup() {
        contentView.backgroundColor = DS.Color.cardBackground
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = DS.Color.purple.withAlphaComponent(0.2).cgColor

        contentView.addSubview(palmImageView)
        palmImageView.addSubview(palmIconView)
        contentView.addSubview(emojiLabel)
        contentView.addSubview(nameLabel)
        contentView.addSubview(dateLabel)
        contentView.addSubview(locationLabel)
        contentView.addSubview(badgeView)
        badgeView.addSubview(badgeLabel)

        NSLayoutConstraint.activate([
            palmImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            palmImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            palmImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            palmImageView.heightAnchor.constraint(equalToConstant: 80),

            palmIconView.centerXAnchor.constraint(equalTo: palmImageView.centerXAnchor),
            palmIconView.centerYAnchor.constraint(equalTo: palmImageView.centerYAnchor),
            palmIconView.widthAnchor.constraint(equalToConstant: 36),
            palmIconView.heightAnchor.constraint(equalToConstant: 36),

            emojiLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            emojiLabel.topAnchor.constraint(equalTo: palmImageView.bottomAnchor, constant: 8),

            nameLabel.leadingAnchor.constraint(equalTo: emojiLabel.trailingAnchor, constant: 4),
            nameLabel.centerYAnchor.constraint(equalTo: emojiLabel.centerYAnchor),

            dateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            dateLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 4),

            locationLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            locationLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 2),

            badgeView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            badgeView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            badgeView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            badgeView.heightAnchor.constraint(equalToConstant: 22),

            badgeLabel.centerXAnchor.constraint(equalTo: badgeView.centerXAnchor),
            badgeLabel.centerYAnchor.constraint(equalTo: badgeView.centerYAnchor)
        ])
    }

    func configure(with profile: PalmProfile) {
        emojiLabel.text = profile.emoji
        nameLabel.text = profile.name

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        dateLabel.text = formatter.string(from: profile.createdAt)

        locationLabel.text = "📍 \(profile.location)"
        badgeView.isHidden = !profile.isPalmRead
    }
}

// MARK: - Add Profile Card Cell
final class AddProfileCard: UICollectionViewCell {

    private lazy var plusIcon: UIImageView = {
        let i = UIImageView()
        i.image = UIImage(systemName: "plus.circle.fill")
        i.tintColor = DS.Color.purple
        i.contentMode = .scaleAspectFit
        i.translatesAutoresizingMaskIntoConstraints = false
        return i
    }()

    private lazy var label: UILabel = {
        let l = UILabel()
        l.text = "Add new\nprofile"
        l.font = DS.Font.semibold(15)
        l.textColor = DS.Color.purpleLight
        l.textAlignment = .center
        l.numberOfLines = 2
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func prepareForReuse() {
        super.prepareForReuse()
        isSelected = false
    }

    private func setup() {
        contentView.backgroundColor = DS.Color.purple.withAlphaComponent(0.08)
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 1.5
        contentView.layer.borderColor = DS.Color.purple.withAlphaComponent(0.3).cgColor

        contentView.addSubview(plusIcon)
        contentView.addSubview(label)

        NSLayoutConstraint.activate([
            plusIcon.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            plusIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -16),
            plusIcon.widthAnchor.constraint(equalToConstant: 44),
            plusIcon.heightAnchor.constraint(equalToConstant: 44),

            label.topAnchor.constraint(equalTo: plusIcon.bottomAnchor, constant: 8),
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
}
