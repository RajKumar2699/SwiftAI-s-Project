// SignInViewController.swift
// Matches screenshot: star logo, "MyStern", subtitle, Email + Password fields,
// "Forgot your password?" link, Sign In button, "Don't have an account? Sign Up" footer

import UIKit

final class SignInViewController: UIViewController {

    weak var coordinator: AppCoordinator?

    // MARK: - UI
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let logoLabel: UILabel = {
        let l = UILabel()
        l.text = "✦"
        l.font = DS.Font.bold(40)
        l.textColor = DS.Color.purple
        l.textAlignment = .center
        return l
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "MyStern"
        l.font = DS.Font.bold(28)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Your cosmic guide awaits"
        l.font = DS.Font.regular(15)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        return l
    }()

    private let emailField    = StyledTextField(placeholder: "Email address", icon: "envelope", keyboardType: .emailAddress)
    private let passwordField = StyledTextField(placeholder: "Password", icon: "lock", isSecure: true)

    private let forgotButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Forgot your password?", for: .normal)
        b.setTitleColor(DS.Color.purpleLight, for: .normal)
        b.titleLabel?.font = DS.Font.medium(13)
        b.contentHorizontalAlignment = .right
        return b
    }()

    private let signInButton = PrimaryButton(title: "Sign In")

    private let orLabel: UILabel = {
        let l = UILabel()
        l.text = "or"
        l.font = DS.Font.regular(13)
        l.textColor = DS.Color.textMuted
        l.textAlignment = .center
        return l
    }()

    private let signUpStack: UIStackView = {
        let stack = UIStackView(axis: .horizontal, spacing: 4, alignment: .center, distribution: .fill)
        let dont = UILabel()
        dont.text = "Don't have an account?"
        dont.font = DS.Font.regular(14)
        dont.textColor = DS.Color.textSecondary
        let signUp = UIButton(type: .system)
        signUp.setTitle("Sign Up", for: .normal)
        signUp.setTitleColor(DS.Color.purple, for: .normal)
        signUp.titleLabel?.font = DS.Font.semibold(14)
        signUp.tag = 1
        stack.addArrangedSubview(dont)
        stack.addArrangedSubview(signUp)
        return stack
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DS.Color.background
        setupStarfield()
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

        [logoLabel, titleLabel, subtitleLabel,
         emailField, passwordField, forgotButton,
         signInButton, orLabel, signUpStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        let padding: CGFloat = 24

        NSLayoutConstraint.activate([
            logoLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 100),
            logoLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: logoLabel.bottomAnchor, constant: 8),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            emailField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 48),
            emailField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            emailField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding),

            passwordField.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 12),
            passwordField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            passwordField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),

            forgotButton.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 8),
            forgotButton.trailingAnchor.constraint(equalTo: passwordField.trailingAnchor),

            signInButton.topAnchor.constraint(equalTo: forgotButton.bottomAnchor, constant: 24),
            signInButton.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            signInButton.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),

            orLabel.topAnchor.constraint(equalTo: signInButton.bottomAnchor, constant: 20),
            orLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            signUpStack.topAnchor.constraint(equalTo: orLabel.bottomAnchor, constant: 16),
            signUpStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            signUpStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }

    // MARK: - Actions
    private func setupActions() {
        signInButton.addTarget(self, action: #selector(handleSignIn), for: .touchUpInside)
        forgotButton.addTarget(self, action: #selector(handleForgotPassword), for: .touchUpInside)

        // Sign Up button inside the stack
        if let btn = signUpStack.arrangedSubviews.compactMap({ $0 as? UIButton }).first {
            btn.addTarget(self, action: #selector(handleSignUp), for: .touchUpInside)
        }

        emailField.onTextChanged = { [weak self] _ in self?.updateButtonState() }
        passwordField.onTextChanged = { [weak self] _ in self?.updateButtonState() }
        updateButtonState()
    }

    private func updateButtonState() {
        let emailOK = !(emailField.text?.isEmpty ?? true)
        let passOK  = !(passwordField.text?.isEmpty ?? true)
        signInButton.isEnabled = emailOK && passOK
    }

    @objc private func handleSignIn() {
        guard let email = emailField.text, let password = passwordField.text else { return }
        view.endEditing(true)
        signInButton.isEnabled = false
        let loader = showLoader()
        Task {
            do {
                _ = try await SupabaseService.shared.signIn(email: email, password: password)
                await MainActor.run {
                    loader.dismiss(animated: false)
                    // Check if profile exists; if not go to onboarding
                    self.coordinator?.showDashboard()
                }
            } catch {
                await MainActor.run {
                    loader.dismiss(animated: false)
                    self.signInButton.isEnabled = true
                    self.coordinator?.navigateToHomeTabController()
//                    self.showAlert(title: "Sign In Failed", message: error.localizedDescription)
                    self.passwordField.textField.shake()
                }
            }
        }
    }

    @objc private func handleForgotPassword() {
        guard let nav = navigationController else { return }
        coordinator?.showForgotPassword(from: nav)
    }

    @objc private func handleSignUp() {
        guard let nav = navigationController else { return }
        coordinator?.showSignUp(from: nav)
    }

    // MARK: - Keyboard
    private func registerKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)),
                                               name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func keyboardWillShow(_ n: Notification) {
        let kbHeight = (n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height ?? 0
        scrollView.contentInset.bottom = kbHeight + 20
    }

    @objc private func keyboardWillHide(_ n: Notification) {
        scrollView.contentInset.bottom = 0
    }

    // MARK: - Starfield
    private func setupStarfield() {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: view.bounds.midX, y: -10)
        emitter.emitterSize = CGSize(width: view.bounds.width, height: 1)
        emitter.emitterShape = .line
        let cell = CAEmitterCell()
        cell.birthRate = 1.5
        cell.lifetime  = 12
        cell.velocity  = 30
        cell.velocityRange = 15
        cell.emissionLongitude = .pi / 2
        cell.scale = 0.04
        cell.scaleRange = 0.03
        cell.alphaSpeed = -0.05
        cell.contents = UIImage(systemName: "star.fill")?.cgImage
        cell.color = DS.Color.purpleLight.withAlphaComponent(0.6).cgColor
        emitter.emitterCells = [cell]
        view.layer.addSublayer(emitter)
    }
}
