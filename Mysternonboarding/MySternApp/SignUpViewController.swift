// SignUpViewController.swift
// Matches screenshot: Full Name, Email, Password, Confirm Password,
// Terms checkbox, "Create Account" button, "Already have account? Sign In"

import UIKit

final class SignUpViewController: UIViewController {

    weak var coordinator: AppCoordinator?

    // MARK: - UI
    private let scrollView  = UIScrollView()
    private let contentView = UIView()

    private let backButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        b.tintColor = DS.Color.purpleLight
        return b
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Create Account"
        l.font = DS.Font.bold(26)
        l.textColor = DS.Color.textPrimary
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Join MyStern and discover your cosmic destiny"
        l.font = DS.Font.regular(14)
        l.textColor = DS.Color.textSecondary
        l.numberOfLines = 2
        return l
    }()

    private let fullNameField   = StyledTextField(placeholder: "Full Name", icon: "person")
    private let emailField      = StyledTextField(placeholder: "Email address", icon: "envelope", keyboardType: .emailAddress)
    private let passwordField   = StyledTextField(placeholder: "Password (min 8 characters)", icon: "lock", isSecure: true)
    private let confirmField    = StyledTextField(placeholder: "Confirm Password", icon: "lock", isSecure: true)

    // Terms checkbox row
    private let termsCheck: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "square"), for: .normal)
        b.setImage(UIImage(systemName: "checkmark.square.fill"), for: .selected)
        b.tintColor = DS.Color.purple
        return b
    }()

    private let termsLabel: UILabel = {
        let l = UILabel()
        l.numberOfLines = 2
        let base = "I agree to the Terms of Service and Privacy Policy"
        let attr = NSMutableAttributedString(string: base, attributes: [
            .font: DS.Font.regular(13),
            .foregroundColor: DS.Color.textSecondary
        ])
        for link in ["Terms of Service", "Privacy Policy"] {
            if let r = base.range(of: link) {
                attr.addAttribute(.foregroundColor, value: DS.Color.purple, range: NSRange(r, in: base))
            }
        }
        l.attributedText = attr
        return l
    }()

    private let createButton = PrimaryButton(title: "Create Account")

    private let signInStack: UIStackView = {
        let stack = UIStackView(axis: .horizontal, spacing: 4, alignment: .center, distribution: .fill)
        let already = UILabel()
        already.text = "Already have an account?"
        already.font = DS.Font.regular(14)
        already.textColor = DS.Color.textSecondary
        let signIn = UIButton(type: .system)
        signIn.setTitle("Sign In", for: .normal)
        signIn.setTitleColor(DS.Color.purple, for: .normal)
        signIn.titleLabel?.font = DS.Font.semibold(14)
        stack.addArrangedSubview(already)
        stack.addArrangedSubview(signIn)
        return stack
    }()

    private var termsAccepted = false

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        navigationItem.hidesBackButton = true
        setupLayout()
        setupActions()
        hideKeyboardOnTap()
        registerKeyboardNotifications()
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

        let termsRow = UIStackView(axis: .horizontal, spacing: 8, alignment: .top, distribution: .fill)
        termsCheck.translatesAutoresizingMaskIntoConstraints = false
        termsLabel.translatesAutoresizingMaskIntoConstraints = false
        termsRow.addArrangedSubview(termsCheck)
        termsRow.addArrangedSubview(termsLabel)
        termsCheck.widthAnchor.constraint(equalToConstant: 24).isActive = true

        [backButton, titleLabel, subtitleLabel,
         fullNameField, emailField, passwordField, confirmField,
         termsRow, createButton, signInStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        let p: CGFloat = 24

        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 60),
            backButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),

            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),

            fullNameField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 32),
            fullNameField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            fullNameField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),

            emailField.topAnchor.constraint(equalTo: fullNameField.bottomAnchor, constant: 12),
            emailField.leadingAnchor.constraint(equalTo: fullNameField.leadingAnchor),
            emailField.trailingAnchor.constraint(equalTo: fullNameField.trailingAnchor),

            passwordField.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 12),
            passwordField.leadingAnchor.constraint(equalTo: fullNameField.leadingAnchor),
            passwordField.trailingAnchor.constraint(equalTo: fullNameField.trailingAnchor),

            confirmField.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 12),
            confirmField.leadingAnchor.constraint(equalTo: fullNameField.leadingAnchor),
            confirmField.trailingAnchor.constraint(equalTo: fullNameField.trailingAnchor),

            termsRow.topAnchor.constraint(equalTo: confirmField.bottomAnchor, constant: 20),
            termsRow.leadingAnchor.constraint(equalTo: fullNameField.leadingAnchor),
            termsRow.trailingAnchor.constraint(equalTo: fullNameField.trailingAnchor),

            createButton.topAnchor.constraint(equalTo: termsRow.bottomAnchor, constant: 24),
            createButton.leadingAnchor.constraint(equalTo: fullNameField.leadingAnchor),
            createButton.trailingAnchor.constraint(equalTo: fullNameField.trailingAnchor),

            signInStack.topAnchor.constraint(equalTo: createButton.bottomAnchor, constant: 20),
            signInStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            signInStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }

    // MARK: - Actions
    private func setupActions() {
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        termsCheck.addTarget(self, action: #selector(toggleTerms), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(handleCreateAccount), for: .touchUpInside)

        if let btn = signInStack.arrangedSubviews.compactMap({ $0 as? UIButton }).first {
            btn.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        }

        [fullNameField, emailField, passwordField, confirmField].forEach {
            $0.onTextChanged = { [weak self] _ in self?.updateButtonState() }
        }
        updateButtonState()
    }

    private func updateButtonState() {
        let name  = !(fullNameField.text?.isEmpty ?? true)
        let email = emailField.text?.isValidEmail == true
        let pass  = passwordField.text?.isValidPassword == true
        let match = passwordField.text == confirmField.text && !(confirmField.text?.isEmpty ?? true)
        createButton.isEnabled = name && email && pass && match && termsAccepted
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    @objc private func toggleTerms() {
        termsAccepted.toggle()
        termsCheck.isSelected = termsAccepted
        updateButtonState()
    }

    @objc private func handleCreateAccount() {
        guard let name     = fullNameField.text,
              let email    = emailField.text,
              let password = passwordField.text else { return }
        view.endEditing(true)
        createButton.isEnabled = false
        let loader = showLoader()
        Task {
            do {
                _ = try await SupabaseService.shared.signUp(email: email, password: password, fullName: name)
                await MainActor.run {
                    loader.dismiss(animated: false)
                    self.coordinator?.showOnboarding()
                }
            } catch {
                await MainActor.run {
                    loader.dismiss(animated: false)
                    self.createButton.isEnabled = true
                    self.coordinator?.showOnboarding()
//                    self.showAlert(title: "Sign Up Failed", message: error.localizedDescription)
                }
            }
        }
    }

    // MARK: - Keyboard
    private func registerKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)),
                                               name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    @objc private func keyboardWillShow(_ n: Notification) {
        let h = (n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height ?? 0
        scrollView.contentInset.bottom = h + 20
    }
    @objc private func keyboardWillHide(_ n: Notification) { scrollView.contentInset.bottom = 0 }
}
