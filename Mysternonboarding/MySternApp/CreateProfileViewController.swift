import UIKit
import PhotosUI

final class CreateProfileViewController: UIViewController {

    weak var coordinator: AppCoordinator?

    // MARK: - Data
    private let relationships = ["You", "Single", "In a Relationship", "Married", "Divorced", "Widowed", "Prefer not to say"]
    private let genders = ["Female", "Male", "Non-binary", "Other", "Prefer not to say"]
    private let days = (1...31).map { String($0) }
    private let months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
    private let years = (1924...2010).reversed().map { String($0) }
    private let timezones = TimeZone.knownTimeZoneIdentifiers

    private var selectedRelationship = ""
    private var selectedGender = ""
    private var selectedDay = ""
    private var selectedMonth = ""
    private var selectedYear = ""
    private var selectedTimezone = TimeZone.current.identifier
    private var selectedImage: UIImage?

    // MARK: - UI
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.background
        v.layer.cornerRadius = 18
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor(red: 0.2, green: 0.12, blue: 0.28, alpha: 1).cgColor
        return v
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Welcome to MyStern"
        l.font = DS.Font.bold(26)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Your personal AI guide for life's biggest questions — career, relationships, and big decisions"
        l.font = DS.Font.regular(14)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 0
        l.textAlignment = .center
        return l
    }()

    private let sectionTitle: UILabel = {
        let l = UILabel()
        l.text = "Create Your Profile"
        l.font = DS.Font.bold(20)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        return l
    }()

    private let sectionSubtitle: UILabel = {
        let l = UILabel()
        l.text = "Tell us about yourself to receive personalized cosmic insights"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 0
        l.textAlignment = .center
        return l
    }()

    private let fullNameField = StyledTextField(placeholder: "Enter full name", icon: "person")
    private let relationshipBtn = DropdownButton(placeholder: "You")
    private let genderBtn = DropdownButton(placeholder: "Select gender")

    private let yearBtn = DropdownButton(placeholder: "Year")
    private let monthBtn = DropdownButton(placeholder: "Month")
    private let dayBtn = DropdownButton(placeholder: "Day")

    private let birthTimeField = StyledTextField(placeholder: "12:30 PM", icon: "clock")
    private let birthPlaceField = StyledTextField(placeholder: "Select or type birth place...", icon: "mappin")
    private let timezoneBtn = DropdownButton(placeholder: "India (IST)")

    private let uploadBox = DashedBorderView()
    private let previewImageView = UIImageView()

    private let uploadStack: UIStackView = {
        let camera = UIImageView(image: UIImage(systemName: "camera"))
        camera.tintColor = DS.Color.purple
        camera.contentMode = .scaleAspectFit
        camera.translatesAutoresizingMaskIntoConstraints = false
        camera.widthAnchor.constraint(equalToConstant: 28).isActive = true
        camera.heightAnchor.constraint(equalToConstant: 28).isActive = true

        let title = UILabel()
        title.text = "Take Photo"
        title.font = DS.Font.semibold(14)
        title.textColor = DS.Color.textPrimary

        let file = UIImageView(image: UIImage(systemName: "arrow.up.doc"))
        file.tintColor = DS.Color.purple
        file.contentMode = .scaleAspectFit
        file.translatesAutoresizingMaskIntoConstraints = false
        file.widthAnchor.constraint(equalToConstant: 28).isActive = true
        file.heightAnchor.constraint(equalToConstant: 28).isActive = true

        let fileTitle = UILabel()
        fileTitle.text = "Choose File"
        fileTitle.font = DS.Font.semibold(14)
        fileTitle.textColor = DS.Color.textPrimary

        let left = UIStackView(arrangedSubviews: [camera, title])
        left.axis = .vertical
        left.spacing = 8
        left.alignment = .center

        let right = UIStackView(arrangedSubviews: [file, fileTitle])
        right.axis = .vertical
        right.spacing = 8
        right.alignment = .center

        let outer = UIStackView(arrangedSubviews: [left, right])
        outer.axis = .horizontal
        outer.spacing = 16
        outer.distribution = .fillEqually
        outer.alignment = .center
        return outer
    }()

    private let tipsCard: UIView = {
        let v = UIView()
        v.backgroundColor = DS.Color.inputBackground
        v.layer.cornerRadius = 14
        return v
    }()

    private let tipsHeaderLabel: UILabel = {
        let l = UILabel()
        l.text = "📸 Tips for best results:"
        l.font = DS.Font.semibold(14)
        l.textColor = DS.Color.textPrimary
        return l
    }()

    private let tipsTextLabel: UILabel = {
        let l = UILabel()
        l.numberOfLines = 0
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textSecondary
        l.text =
        """
        • Use your preferred hand
        • Ensure good, even lighting (natural light works best)
        • Keep your hand flat and centered in frame
        • Show all five fingers clearly spread out
        • Avoid shadows on your palm lines
        • Take photo from directly above your palm
        """
        return l
    }()

    private let palmPreviewHint: UILabel = {
        let l = UILabel()
        l.text = "✓ Hand flat, well-lit, fingers spread"
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        return l
    }()

    private let privacyLabel: UILabel = {
        let l = UILabel()
        l.text = "🔒 Your palm is safe with us. Encrypted storage, AI-only analysis. Never sold or shared."
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.textMuted
        l.numberOfLines = 0
        l.textAlignment = .center
        return l
    }()

    private let birthTimeInfoLabel: UILabel = {
        let l = UILabel()
        l.text = "💡 Providing birth time improves accuracy of your readings"
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.purpleLight
        l.numberOfLines = 0
        return l
    }()

    private let birthTimeSubLabel: UILabel = {
        let l = UILabel()
        l.text = "Leave empty if unknown"
        l.font = DS.Font.regular(11)
        l.textColor = DS.Color.textMuted
        return l
    }()

    private let birthPlaceInfoLabel: UILabel = {
        let l = UILabel()
        l.text = "💡 Select from list or type custom location"
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.textMuted
        return l
    }()

    private let cancelButton = SecondaryButton(title: "Cancel")
    private let createProfileBtn = PrimaryButton(title: "Create Profile")

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        navigationItem.hidesBackButton = true

        setupLayout()
        setupActions()
        hideKeyboardOnTap()
        registerKeyboardNotifications()

        selectedTimezone = TimeZone.current.identifier
        timezoneBtn.setTitle("India (IST)", for: .normal)
        updateButtonState()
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

        let topStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        topStack.axis = .vertical
        topStack.spacing = 8

        let formStack = UIStackView()
        formStack.axis = .vertical
        formStack.spacing = 12
        formStack.translatesAutoresizingMaskIntoConstraints = false

        let birthDateRow = UIStackView(arrangedSubviews: [yearBtn, monthBtn, dayBtn])
        birthDateRow.axis = .horizontal
        birthDateRow.spacing = 8
        birthDateRow.distribution = .fillEqually

        let uploadButtonsRow = UIStackView(arrangedSubviews: [makeUploadActionButton(title: "Take Photo", systemImage: "camera"), makeUploadActionButton(title: "Choose File", systemImage: "arrow.up.doc")])
        uploadButtonsRow.axis = .horizontal
        uploadButtonsRow.spacing = 12
        uploadButtonsRow.distribution = .fillEqually

        let buttonsRow = UIStackView(arrangedSubviews: [cancelButton, createProfileBtn])
        buttonsRow.axis = .horizontal
        buttonsRow.spacing = 12
        buttonsRow.distribution = .fillEqually

        let profileStack = UIStackView()
        profileStack.axis = .vertical
        profileStack.spacing = 10

        profileStack.addArrangedSubview(sectionTitle)
        profileStack.addArrangedSubview(sectionSubtitle)
        profileStack.addArrangedSubview(makeFieldLabel("Full Name"))
        profileStack.addArrangedSubview(fullNameField)
        profileStack.addArrangedSubview(makeFieldLabel("Relationship"))
        profileStack.addArrangedSubview(relationshipBtn)
        profileStack.addArrangedSubview(makeFieldLabel("Gender"))
        profileStack.addArrangedSubview(genderBtn)

        let birthInfoHeader = makeSectionHeader("Birth Information")
        let birthDateLabel = makeFieldLabel("Birth Date")

        let birthStack = UIStackView()
        birthStack.axis = .vertical
        birthStack.spacing = 10
        birthStack.addArrangedSubview(birthInfoHeader)
        birthStack.addArrangedSubview(birthDateLabel)
        birthStack.addArrangedSubview(birthDateRow)
        birthStack.addArrangedSubview(birthTimeField)
        birthStack.addArrangedSubview(birthTimeInfoLabel)
        birthStack.addArrangedSubview(birthTimeSubLabel)
        birthStack.addArrangedSubview(birthPlaceField)
        birthStack.addArrangedSubview(birthPlaceInfoLabel)
        birthStack.addArrangedSubview(timezoneBtn)

        let uploadSectionHeader = makeSectionHeader("Palm Reading")
        let uploadHint = makeSubtitle("Upload a clear photo of your palm for personalized insights")
        let uploadNote = makeSubtitle("Uploading a new palm photo updates your AI readings to reflect your current palm lines.")

        uploadBox.translatesAutoresizingMaskIntoConstraints = false
        uploadBox.heightAnchor.constraint(equalToConstant: 145).isActive = true

        previewImageView.translatesAutoresizingMaskIntoConstraints = false
        previewImageView.contentMode = .scaleAspectFill
        previewImageView.layer.cornerRadius = 12
        previewImageView.clipsToBounds = true
        previewImageView.isHidden = true

        [uploadStack, previewImageView].forEach {
            uploadBox.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            uploadStack.centerXAnchor.constraint(equalTo: uploadBox.centerXAnchor),
            uploadStack.centerYAnchor.constraint(equalTo: uploadBox.centerYAnchor),
            previewImageView.topAnchor.constraint(equalTo: uploadBox.topAnchor),
            previewImageView.leadingAnchor.constraint(equalTo: uploadBox.leadingAnchor),
            previewImageView.trailingAnchor.constraint(equalTo: uploadBox.trailingAnchor),
            previewImageView.bottomAnchor.constraint(equalTo: uploadBox.bottomAnchor)
        ])

        let tipsHeader = UIStackView(arrangedSubviews: [tipsHeaderLabel, tipsTextLabel])
        tipsHeader.axis = .vertical
        tipsHeader.spacing = 12

        tipsCard.addSubview(tipsHeader)
        tipsCard.addSubview(palmPreviewHint)
        tipsHeader.translatesAutoresizingMaskIntoConstraints = false
        palmPreviewHint.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            tipsHeader.topAnchor.constraint(equalTo: tipsCard.topAnchor, constant: 14),
            tipsHeader.leadingAnchor.constraint(equalTo: tipsCard.leadingAnchor, constant: 14),
            tipsHeader.trailingAnchor.constraint(equalTo: tipsCard.trailingAnchor, constant: -14),

            palmPreviewHint.topAnchor.constraint(equalTo: tipsHeader.bottomAnchor, constant: 12),
            palmPreviewHint.leadingAnchor.constraint(equalTo: tipsCard.leadingAnchor, constant: 14),
            palmPreviewHint.trailingAnchor.constraint(equalTo: tipsCard.trailingAnchor, constant: -14),
            palmPreviewHint.bottomAnchor.constraint(equalTo: tipsCard.bottomAnchor, constant: -14)
        ])

        let uploadStackContainer = UIStackView()
        uploadStackContainer.axis = .vertical
        uploadStackContainer.spacing = 12
        uploadStackContainer.addArrangedSubview(uploadButtonsRow)
        uploadStackContainer.addArrangedSubview(uploadBox)
        uploadStackContainer.addArrangedSubview(tipsCard)
        uploadStackContainer.addArrangedSubview(privacyLabel)

        let mainStack = UIStackView()
        mainStack.axis = .vertical
        mainStack.spacing = 18
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        mainStack.addArrangedSubview(topStack)
        mainStack.addArrangedSubview(profileStack)
        mainStack.addArrangedSubview(birthStack)
        mainStack.addArrangedSubview(uploadSectionHeader)
        mainStack.addArrangedSubview(uploadHint)
        mainStack.addArrangedSubview(uploadNote)
        mainStack.addArrangedSubview(uploadStackContainer)
        mainStack.addArrangedSubview(buttonsRow)

        contentView.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func makeSectionHeader(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = DS.Font.bold(18)
        l.textColor = DS.Color.textPrimary
        return l
    }

    private func makeFieldLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = DS.Font.semibold(14)
        l.textColor = DS.Color.textPrimary
        return l
    }

    private func makeSubtitle(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = DS.Font.regular(12)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 0
        return l
    }

    private func makeUploadActionButton(title: String, systemImage: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setImage(UIImage(systemName: systemImage), for: .normal)
        b.tintColor = DS.Color.purple
        b.setTitleColor(DS.Color.textPrimary, for: .normal)
        b.titleLabel?.font = DS.Font.semibold(14)
        b.backgroundColor = DS.Color.inputBackground
        b.layer.cornerRadius = 14
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.purple.withAlphaComponent(0.5).cgColor
        b.heightAnchor.constraint(equalToConstant: 58).isActive = true
        b.addTarget(self, action: #selector(handleUploadTap), for: .touchUpInside)
        return b
    }

    // MARK: - Actions
    private func setupActions() {
        relationshipBtn.addTarget(self, action: #selector(showRelationshipPicker), for: .touchUpInside)
        genderBtn.addTarget(self, action: #selector(showGenderPicker), for: .touchUpInside)
        dayBtn.addTarget(self, action: #selector(showDayPicker), for: .touchUpInside)
        monthBtn.addTarget(self, action: #selector(showMonthPicker), for: .touchUpInside)
        yearBtn.addTarget(self, action: #selector(showYearPicker), for: .touchUpInside)
        timezoneBtn.addTarget(self, action: #selector(showTimezonePicker), for: .touchUpInside)

        cancelButton.addTarget(self, action: #selector(handleCancel), for: .touchUpInside)
        createProfileBtn.addTarget(self, action: #selector(handleCreateProfile), for: .touchUpInside)

        fullNameField.onTextChanged = { [weak self] _ in self?.updateButtonState() }
        birthPlaceField.onTextChanged = { [weak self] _ in self?.updateButtonState() }
    }

    private func updateButtonState() {
        let hasName = !(fullNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        let hasRel = !selectedRelationship.isEmpty
        let hasGen = !selectedGender.isEmpty
        let hasDate = !selectedDay.isEmpty && !selectedMonth.isEmpty && !selectedYear.isEmpty
        let hasPlace = !(birthPlaceField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        createProfileBtn.isEnabled = hasName && hasRel && hasGen && hasDate && hasPlace
    }

    @objc private func showRelationshipPicker() {
        showPickerSheet(title: "Relationship", options: relationships) { [weak self] selected in
            self?.selectedRelationship = selected == "You" ? "" : selected
            self?.relationshipBtn.setTitle(selected, for: .normal)
            self?.updateButtonState()
        }
    }

    @objc private func showGenderPicker() {
        showPickerSheet(title: "Gender", options: genders) { [weak self] selected in
            self?.selectedGender = selected
            self?.genderBtn.setTitle(selected, for: .normal)
            self?.updateButtonState()
        }
    }

    @objc private func showDayPicker() {
        showPickerSheet(title: "Day", options: days) { [weak self] selected in
            self?.selectedDay = selected
            self?.dayBtn.setTitle(selected, for: .normal)
            self?.updateButtonState()
        }
    }

    @objc private func showMonthPicker() {
        showPickerSheet(title: "Month", options: months) { [weak self] selected in
            self?.selectedMonth = selected
            self?.monthBtn.setTitle(selected, for: .normal)
            self?.updateButtonState()
        }
    }

    @objc private func showYearPicker() {
        showPickerSheet(title: "Year", options: years) { [weak self] selected in
            self?.selectedYear = selected
            self?.yearBtn.setTitle(selected, for: .normal)
            self?.updateButtonState()
        }
    }

    @objc private func showTimezonePicker() {
        showPickerSheet(title: "Timezone", options: timezones) { [weak self] selected in
            self?.selectedTimezone = selected
            self?.timezoneBtn.setTitle(selected, for: .normal)
        }
    }

    @objc private func handleUploadTap() {
        let sheet = UIAlertController(title: "Upload Palm Photo", message: nil, preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "Take Photo", style: .default) { [weak self] _ in self?.openCamera() })
        sheet.addAction(UIAlertAction(title: "Choose from Library", style: .default) { [weak self] _ in self?.openPhotoLibrary() })
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = view
            pop.sourceRect = uploadBox.frame
        }
        present(sheet, animated: true)
    }

    @objc private func handleCancel() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func handleCreateProfile() {
//        guard let userId = UserDefaults.standard.string(forKey: "sb_user_id"),
//              let name = fullNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
//              !name.isEmpty else { return }
        let userId = UserDefaults.standard.string(forKey: "sb_user_id") ?? ""
        let name = fullNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let birthDate = "\(selectedYear)-\(monthIndex(selectedMonth))-\(selectedDay.count == 1 ? "0" + selectedDay : selectedDay)"

        var profile = UserProfile(
            userId: userId,
            fullName: name,
            relationship: selectedRelationship,
            gender: selectedGender,
            birthDate: birthDate,
            birthTime: birthTimeField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? birthTimeField.text : nil,
            birthPlace: birthPlaceField.text ?? "",
            timezone: selectedTimezone,
            palmImageUrl: nil,
            credits: 4
        )

        view.endEditing(true)
        createProfileBtn.isEnabled = false
        let loader = showLoader()

        Task {
            do {
                if let img = selectedImage, let data = img.jpegData(compressionQuality: 0.8) {
                    let url = try await SupabaseService.shared.uploadPalmImage(data)
                    profile.palmImageUrl = url
                }
                try await SupabaseService.shared.upsertProfile(profile)

                await MainActor.run {
                    loader.dismiss(animated: false)
                    guard let nav = self.navigationController else { return }
                    self.coordinator?.showCreditsWelcome(from: nav, userName: profile.fullName)
                }
            } catch {
                await MainActor.run {
                    loader.dismiss(animated: false)
                    self.createProfileBtn.isEnabled = true
//                    self.showAlert(title: "Error", message: error.localizedDescription)
                    guard let nav = self.navigationController else { return }
                    self.coordinator?.showCreditsWelcome(from: nav, userName: profile.fullName)
                }
            }
        }
    }

    // MARK: - Helpers
    private func monthIndex(_ month: String) -> String {
        let idx = months.firstIndex(of: month).map { $0 + 1 } ?? 1
        return idx < 10 ? "0\(idx)" : "\(idx)"
    }

//    private func showPickerSheet(title: String, options: [String], completion: @escaping (String) -> Void) {
//        let vc = OptionsPickerViewController(title: title, options: options, onSelect: completion)
//        let nav = UINavigationController(rootViewController: vc)
//        nav.modalPresentationStyle = .pageSheet
//        if let sheet = nav.sheetPresentationController {
//            sheet.detents = [.medium(), .large()]
//        }
//        present(nav, animated: true)
//    }

    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showAlert(title: "No Camera", message: "Camera is not available on this device.")
            return
        }
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = self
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

    private func registerKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func keyboardWillShow(_ n: Notification) {
        let h = (n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height ?? 0
        scrollView.contentInset.bottom = h + 20
        scrollView.scrollIndicatorInsets.bottom = h + 20
    }

    @objc private func keyboardWillHide(_ n: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.scrollIndicatorInsets.bottom = 0
    }

//     MARK: - DropdownButton
    final class DropdownButton: UIButton {
        init(placeholder: String) {
            super.init(frame: .zero)
            setTitle(placeholder, for: .normal)
            setTitleColor(DS.Color.textMuted, for: .normal)
            titleLabel?.font = DS.Font.regular(15)
            backgroundColor = DS.Color.inputBackground
            layer.cornerRadius = DS.Radius.md
            layer.borderWidth = 1
            layer.borderColor = DS.Color.inputBorder.cgColor
            contentHorizontalAlignment = .left
            contentEdgeInsets = UIEdgeInsets(top: 0, left: 14, bottom: 0, right: 14)
            heightAnchor.constraint(equalToConstant: 52).isActive = true
            let chevron = UIImageView(image: UIImage(systemName: "chevron.down"))
            chevron.tintColor = DS.Color.textMuted
            chevron.translatesAutoresizingMaskIntoConstraints = false
            addSubview(chevron)
            NSLayoutConstraint.activate([
                chevron.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
                chevron.centerYAnchor.constraint(equalTo: centerYAnchor),
                chevron.widthAnchor.constraint(equalToConstant: 14),
                chevron.heightAnchor.constraint(equalToConstant: 14)
            ])
        }
        
        override func setTitle(_ title: String?, for state: UIControl.State){
            super.setTitle(title, for: state)
            setTitleColor(title?.isEmpty == false ? DS.Color.textPrimary : DS.Color.textMuted, for: state)
        }
        
        required init?(coder: NSCoder) { fatalError() }
    }
    
    private func showPickerSheet(title: String, options: [String], completion: @escaping (String) -> Void) {
        if options.count > 20 {
            let vc = OptionsPickerViewController(title: title, options: options, onSelect: completion)
            let nav = UINavigationController(rootViewController: vc)
            nav.modalPresentationStyle = .pageSheet
            if let sheet = nav.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
            }
            present(nav, animated: true)
            return
        }

        let sheet = UIAlertController(title: title, message: nil, preferredStyle: .actionSheet)
        options.forEach { option in
            sheet.addAction(UIAlertAction(title: option, style: .default) { _ in
                completion(option)
            })
        }
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = view
            pop.sourceRect = view.bounds
        }
        present(sheet, animated: true)
    }
}

// MARK: - Picker Delegates
extension CreateProfileViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        selectedImage = info[.originalImage] as? UIImage
    }
}

extension CreateProfileViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let result = results.first else { return }
        result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] obj, _ in
            DispatchQueue.main.async {
                self?.selectedImage = obj as? UIImage
            }
        }
    }
}

// MARK: - Options Picker
final class OptionsPickerViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {

    private let options: [String]
    private let onSelect: (String) -> Void
    private var filtered: [String]

    private let searchBar = UISearchBar()
    private let tableView = UITableView()

    init(title: String, options: [String], onSelect: @escaping (String) -> Void) {
        self.options = options
        self.filtered = options
        self.onSelect = onSelect
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background

        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = "Search..."
        searchBar.delegate = self
        view.addSubview(searchBar)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.backgroundColor = DS.Color.background
        view.addSubview(tableView)

        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(dismissSelf))

        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filtered.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = filtered[indexPath.row]
        cell.backgroundColor = DS.Color.background
        cell.textLabel?.textColor = DS.Color.textPrimary
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onSelect(filtered[indexPath.row])
        dismiss(animated: true)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filtered = searchText.isEmpty ? options : options.filter { $0.localizedCaseInsensitiveContains(searchText) }
        tableView.reloadData()
    }
}

// MARK: - Dashed Border
final class DashedBorderView: UIView {
    private let dashedLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = DS.Color.inputBackground
        dashedLayer.strokeColor = DS.Color.purple.cgColor
        dashedLayer.fillColor = UIColor.clear.cgColor
        dashedLayer.lineDashPattern = [8, 4]
        dashedLayer.lineWidth = 1.5
        layer.addSublayer(dashedLayer)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = 16
        dashedLayer.frame = bounds
        dashedLayer.path = UIBezierPath(roundedRect: bounds, cornerRadius: 16).cgPath
    }
}
