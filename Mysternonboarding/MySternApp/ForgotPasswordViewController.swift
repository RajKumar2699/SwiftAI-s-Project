// ForgotPasswordViewController.swift
// Matches screenshot: modal card over blurred SignIn background
// Title "Reset Password", subtitle, Email field, "Send Reset Email" button, Cancel

import UIKit

final class ForgotPasswordViewController: UIViewController {

    weak var coordinator: AppCoordinator?

    // MARK: - UI
    private let blurView: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .systemUltraThinMaterialDark)
        return UIVisualEffectView(effect: blur)
    }()

    private let cardView: DarkCard = {
        let c = DarkCard()
        c.layer.cornerRadius = DS.Radius.xl
        return c
    }()

    private let iconLabel: UILabel = {
        let l = UILabel()
        l.text = "🔑"
        l.font = DS.Font.bold(36)
        l.textAlignment = .center
        return l
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Reset Password"
        l.font = DS.Font.bold(22)
        l.textColor = DS.Color.textPrimary
        l.textAlignment = .center
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Enter your email and we'll send you a link to reset your password."
        l.font = DS.Font.regular(14)
        l.textColor = DS.Color.textSecondary
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()

    private let emailField = StyledTextField(placeholder: "Email address", icon: "envelope", keyboardType: .emailAddress)

    private let sendButton   = PrimaryButton(title: "Send Reset Email")
    private let cancelButton = SecondaryButton(title: "Cancel")

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupLayout()
        setupActions()
        hideKeyboardOnTap()
        navigationItem.hidesBackButton = true
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        blurView.frame = view.bounds
    }

    // MARK: - Layout
    private func setupLayout() {
        view.addSubview(blurView)

        cardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardView)

        [iconLabel, titleLabel, subtitleLabel, emailField, sendButton, cancelButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            cardView.addSubview($0)
        }

        let p: CGFloat = 20
        NSLayoutConstraint.activate([
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            iconLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: p + 8),
            iconLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: p),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -p),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            emailField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 20),
            emailField.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            emailField.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            sendButton.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 16),
            sendButton.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            sendButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            cancelButton.topAnchor.constraint(equalTo: sendButton.bottomAnchor, constant: 10),
            cancelButton.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            cancelButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            cancelButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -p)
        ])
    }

    // MARK: - Actions
    private func setupActions() {
        sendButton.addTarget(self, action: #selector(handleSend), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(handleCancel), for: .touchUpInside)
        emailField.onTextChanged = { [weak self] text in
            self?.sendButton.isEnabled = text.isValidEmail
        }
        sendButton.isEnabled = false
    }

    @objc private func handleSend() {
        guard let email = emailField.text else { return }
        view.endEditing(true)
        sendButton.isEnabled = false
        let loader = showLoader()
        Task {
            do {
                try await SupabaseService.shared.resetPassword(email: email)
                await MainActor.run {
                    loader.dismiss(animated: false)
                    self.showAlert(title: "Email Sent ✉️",
                                   message: "Check your inbox for the password reset link.") {
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            } catch {
                await MainActor.run {
                    loader.dismiss(animated: false)
                    self.sendButton.isEnabled = true
                    self.showAlert(title: "Error", message: error.localizedDescription)
                }
            }
        }
    }

    @objc private func handleCancel() {
        navigationController?.popViewController(animated: true)
    }
}
