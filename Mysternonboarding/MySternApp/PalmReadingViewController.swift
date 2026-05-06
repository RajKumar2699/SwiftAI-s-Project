// PalmReadingViewController.swift
// Matches screenshots:
// - Dashed purple border upload box with camera/file icons
// - Tips card: numbered list of palm tips
// - Palm hand image preview
// - Privacy note at bottom
// - Cancel + Create Profile buttons

import UIKit
import PhotosUI

final class PalmReadingViewController: UIViewController {

    weak var coordinator: AppCoordinator?
    var userProfile: UserProfile?

    // MARK: - State
    private var selectedImage: UIImage?

    // MARK: - UI
    private let scrollView  = UIScrollView()
    private let contentView = UIView()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Palm Reading"
        l.font = DS.Font.bold(24)
        l.textColor = DS.Color.textPrimary
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Upload a photo of your palm for an AI-powered reading"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 2
        return l
    }()

    // Upload box
    private let uploadBox: DashedBorderView = {
        let v = DashedBorderView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let previewImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = DS.Radius.md
        iv.isHidden = true
        return iv
    }()

    private let uploadPlaceholderStack: UIStackView = {
        let camera = UIImageView(image: UIImage(systemName: "camera.fill"))
        camera.tintColor = DS.Color.purple
        camera.contentMode = .scaleAspectFit
        camera.widthAnchor.constraint(equalToConstant: 32).isActive = true
        camera.heightAnchor.constraint(equalToConstant: 32).isActive = true

        let label = UILabel()
        label.text = "Take Photo or Choose File"
        label.font = DS.Font.semibold(14)
        label.textColor = DS.Color.purpleLight
        label.textAlignment = .center

        let sub = UILabel()
        sub.text = "PNG, JPG up to 10MB"
        sub.font = DS.Font.regular(12)
        sub.textColor = DS.Color.textMuted
        sub.textAlignment = .center

        let stack = UIStackView(axis: .vertical, spacing: 6, alignment: .center)
        stack.addArrangedSubview(camera)
        stack.addArrangedSubview(label)
        stack.addArrangedSubview(sub)
        return stack
    }()

    // Tips card
    private let tipsCard = DarkCard()

    private let tipsHeaderStack: UIStackView = {
        let icon = UIImageView(image: UIImage(systemName: "lightbulb.fill"))
        icon.tintColor = DS.Color.goldStar
        icon.widthAnchor.constraint(equalToConstant: 18).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 18).isActive = true
        let lbl = UILabel()
        lbl.text = "Tips for best results"
        lbl.font = DS.Font.semibold(14)
        lbl.textColor = DS.Color.textPrimary
        let stack = UIStackView(axis: .horizontal, spacing: 6, alignment: .center)
        stack.addArrangedSubview(icon)
        stack.addArrangedSubview(lbl)
        return stack
    }()

    private let tips = [
        "Use your dominant hand (right for most people)",
        "Ensure good lighting — natural light works best",
        "Keep your hand flat and fingers together",
        "Hold camera 20-30cm above your palm",
        "Avoid shadows across your palm lines"
    ]

    // Privacy note
    private let privacyLabel: UILabel = {
        let l = UILabel()
        let icon = "🔒 "
        let text = icon + "Your palm image is processed securely and never shared with third parties."
        l.text = text
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.textMuted
        l.numberOfLines = 0
        l.textAlignment = .center
        return l
    }()

    private let skipButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Skip for now", for: .normal)
        b.setTitleColor(DS.Color.textMuted, for: .normal)
        b.titleLabel?.font = DS.Font.regular(13)
        return b
    }()

    private let cancelButton      = SecondaryButton(title: "Cancel")
    private let createProfileBtn  = PrimaryButton(title: "Create Profile")

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        navigationItem.hidesBackButton = true
        setupLayout()
        setupActions()
        updateUploadBox()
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

        // Build tips card
        buildTipsCard()

        // Upload box internals
        [uploadPlaceholderStack, previewImageView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            uploadBox.addSubview($0)
        }
        NSLayoutConstraint.activate(
            [
                uploadPlaceholderStack.centerXAnchor.constraint(equalTo: uploadBox.centerXAnchor),
                uploadPlaceholderStack.centerYAnchor.constraint(equalTo: uploadBox.centerYAnchor)
            ] + previewImageView.pinAll(to: uploadBox)
        )

        // Bottom button row
        let btnRow = UIStackView(axis: .horizontal, spacing: 12, alignment: .fill, distribution: .fillEqually)
        btnRow.addArrangedSubview(cancelButton)
        btnRow.addArrangedSubview(createProfileBtn)
        btnRow.translatesAutoresizingMaskIntoConstraints = false

        let mainStack = UIStackView(axis: .vertical, spacing: 12)
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        [titleLabel, subtitleLabel].forEach { mainStack.addArrangedSubview($0) }
        mainStack.setCustomSpacing(4, after: titleLabel)
        mainStack.setCustomSpacing(20, after: subtitleLabel)

        mainStack.addArrangedSubview(uploadBox)
        mainStack.setCustomSpacing(20, after: uploadBox)

        mainStack.addArrangedSubview(tipsCard)
        mainStack.setCustomSpacing(16, after: tipsCard)

        mainStack.addArrangedSubview(privacyLabel)
        mainStack.setCustomSpacing(8, after: privacyLabel)

        mainStack.addArrangedSubview(skipButton)
        mainStack.setCustomSpacing(20, after: skipButton)

        mainStack.addArrangedSubview(btnRow)

        contentView.addSubview(mainStack)
        let p: CGFloat = 24
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func buildTipsCard() {
        let tipsStack = UIStackView(axis: .vertical, spacing: 8)
        tipsStack.translatesAutoresizingMaskIntoConstraints = false
        tipsCard.addSubview(tipsHeaderStack)
        tipsCard.addSubview(tipsStack)
        tipsHeaderStack.translatesAutoresizingMaskIntoConstraints = false

        for (idx, tip) in tips.enumerated() {
            let row = UIStackView(axis: .horizontal, spacing: 8, alignment: .top)
            let num = UILabel()
            num.text = "\(idx + 1)."
            num.font = DS.Font.semibold(13)
            num.textColor = DS.Color.purple
            num.widthAnchor.constraint(equalToConstant: 20).isActive = true
            let txt = UILabel()
            txt.text = tip
            txt.font = DS.Font.regular(13)
            txt.textColor = DS.Color.textSecondary
            txt.numberOfLines = 0
            row.addArrangedSubview(num)
            row.addArrangedSubview(txt)
            tipsStack.addArrangedSubview(row)
        }

        NSLayoutConstraint.activate([
            tipsHeaderStack.topAnchor.constraint(equalTo: tipsCard.topAnchor, constant: 14),
            tipsHeaderStack.leadingAnchor.constraint(equalTo: tipsCard.leadingAnchor, constant: 14),
            tipsHeaderStack.trailingAnchor.constraint(equalTo: tipsCard.trailingAnchor, constant: -14),

            tipsStack.topAnchor.constraint(equalTo: tipsHeaderStack.bottomAnchor, constant: 10),
            tipsStack.leadingAnchor.constraint(equalTo: tipsCard.leadingAnchor, constant: 14),
            tipsStack.trailingAnchor.constraint(equalTo: tipsCard.trailingAnchor, constant: -14),
            tipsStack.bottomAnchor.constraint(equalTo: tipsCard.bottomAnchor, constant: -14)
        ])
    }

    // MARK: - Upload
    private func updateUploadBox() {
        uploadPlaceholderStack.isHidden = selectedImage != nil
        previewImageView.isHidden       = selectedImage == nil
        previewImageView.image          = selectedImage
        createProfileBtn.isEnabled      = true // allow without palm
    }

    private func setupActions() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleUploadTap))
        uploadBox.addGestureRecognizer(tap)
        uploadBox.isUserInteractionEnabled = true

        cancelButton.addTarget(self, action: #selector(handleCancel), for: .touchUpInside)
        createProfileBtn.addTarget(self, action: #selector(handleCreateProfile), for: .touchUpInside)
        skipButton.addTarget(self, action: #selector(handleCreateProfile), for: .touchUpInside)
    }

    @objc private func handleUploadTap() {
        let sheet = UIAlertController(title: "Upload Palm Photo", message: nil, preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "Take Photo", style: .default) { [weak self] _ in self?.openCamera() })
        sheet.addAction(UIAlertAction(title: "Choose from Library", style: .default) { [weak self] _ in self?.openPhotoLibrary() })
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let pop = sheet.popoverPresentationController { pop.sourceView = uploadBox }
        present(sheet, animated: true)
    }

    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showAlert(title: "No Camera", message: "Camera is not available on this device.")
            return
        }
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate   = self
        present(picker, animated: true)
    }

    private func openPhotoLibrary() {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func handleCancel() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func handleCreateProfile() {
        view.endEditing(true)
        guard var profile = userProfile else { return }

        createProfileBtn.isEnabled = false
        let loader = showLoader()

        Task {
            do {
                // Upload palm image if selected
                if let img = selectedImage, let data = img.jpegData(compressionQuality: 0.8) {
                    let url = try await SupabaseService.shared.uploadPalmImage(data)
                    profile.palmImageUrl = url
                    try await SupabaseService.shared.upsertProfile(profile)
                }
                await MainActor.run {
                    loader.dismiss(animated: false)
                    guard let nav = self.navigationController else { return }
                    self.coordinator?.showCreditsWelcome(from: nav, userName: profile.fullName)
                }
            } catch {
                await MainActor.run {
                    loader.dismiss(animated: false)
                    self.createProfileBtn.isEnabled = true
                    // Even on error, proceed to welcome
                    guard let nav = self.navigationController else { return }
                    self.coordinator?.showCreditsWelcome(from: nav, userName: profile.fullName)
                }
            }
        }
    }
}

// MARK: - UIImagePickerControllerDelegate
extension PalmReadingViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        selectedImage = info[.originalImage] as? UIImage
        updateUploadBox()
    }
}

// MARK: - PHPickerViewControllerDelegate
extension PalmReadingViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let result = results.first else { return }
        result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] obj, _ in
            DispatchQueue.main.async {
                self?.selectedImage = obj as? UIImage
                self?.updateUploadBox()
            }
        }
    }
}

// MARK: - NSLayoutConstraint helper
extension UIView {
    func pinAll(to view: UIView) -> [NSLayoutConstraint] {
        [
            topAnchor.constraint(equalTo: view.topAnchor),
            leadingAnchor.constraint(equalTo: view.leadingAnchor),
            trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ]
    }
}

//final class DashedBorderView: UIView {
//
//    private let dashedLayer = CAShapeLayer()
//
//    var dashColor: UIColor = DS.Color.purple {
//        didSet { dashedLayer.strokeColor = dashColor.cgColor }
//    }
//
//    var cornerRadiusValue: CGFloat = DS.Radius.lg {
//        didSet { setNeedsLayout() }
//    }
//
//    override init(frame: CGRect) {
//        super.init(frame: frame)
//        setup()
//    }
//
//    required init?(coder: NSCoder) {
//        super.init(coder: coder)
//        setup()
//    }
//
//    private func setup() {
//        backgroundColor = DS.Color.inputBackground
//
//        dashedLayer.strokeColor = dashColor.cgColor
//        dashedLayer.fillColor = nil
//        dashedLayer.lineDashPattern = [8, 4]
//        dashedLayer.lineWidth = 1.5
//
//        layer.addSublayer(dashedLayer)
//    }
//
//    override func layoutSubviews() {
//        super.layoutSubviews()
//
//        layer.cornerRadius = cornerRadiusValue
//        dashedLayer.frame = bounds
//
//        let path = UIBezierPath(
//            roundedRect: bounds,
//            cornerRadius: cornerRadiusValue
//        )
//
//        dashedLayer.path = path.cgPath
//    }
//}
