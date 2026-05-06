// DesignSystem.swift
// MyStern — exact design tokens extracted from screenshots

import UIKit

enum DS {

    // MARK: - Colors
    enum Color {
        static let background       = UIColor(hex: "#0A0614")   // deep space black-purple
        static let cardBackground   = UIColor(hex: "#150D2E")   // dark card
        static let cardBorder       = UIColor(hex: "#2D1F5E")   // subtle border
        static let purple           = UIColor(hex: "#8B5CF6")   // primary CTA purple
        static let purpleLight      = UIColor(hex: "#A78BFA")   // lighter purple text
        static let purpleDim        = UIColor(hex: "#4C1D95")   // dim purple fill
        static let textPrimary      = UIColor.white
        static let textSecondary    = UIColor(hex: "#9CA3AF")   // gray secondary
        static let textMuted        = UIColor(hex: "#6B7280")   // muted labels
        static let inputBackground  = UIColor(hex: "#1E1340")   // input field fill
        static let inputBorder      = UIColor(hex: "#3B2A6E")   // input border
        static let divider          = UIColor(hex: "#2D1F5E")
        static let goldStar         = UIColor(hex: "#F59E0B")   // star icon accent
        static let error            = UIColor(hex: "#EF4444")
        static let success          = UIColor(hex: "#10B981")
    }

    // MARK: - Fonts
    enum Font {
        static func regular(_ size: CGFloat)    -> UIFont { .systemFont(ofSize: size, weight: .regular) }
        static func medium(_ size: CGFloat)     -> UIFont { .systemFont(ofSize: size, weight: .medium) }
        static func semibold(_ size: CGFloat)   -> UIFont { .systemFont(ofSize: size, weight: .semibold) }
        static func bold(_ size: CGFloat)       -> UIFont { .systemFont(ofSize: size, weight: .bold) }
        static func heavy(_ size: CGFloat)      -> UIFont { .systemFont(ofSize: size, weight: .heavy) }
    }

    // MARK: - Spacing
    enum Spacing {
        static let xs:  CGFloat = 4
        static let sm:  CGFloat = 8
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius
    enum Radius {
        static let sm:  CGFloat = 8
        static let md:  CGFloat = 12
        static let lg:  CGFloat = 16
        static let xl:  CGFloat = 20
        static let pill: CGFloat = 100
    }
}

// MARK: - Reusable Components

/// Primary purple CTA button
final class PrimaryButton: UIButton {
    init(title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        titleLabel?.font = DS.Font.semibold(16)
        setTitleColor(.white, for: .normal)
        setTitleColor(UIColor.white.withAlphaComponent(0.6), for: .disabled)
        backgroundColor = DS.Color.purple
        layer.cornerRadius = DS.Radius.lg
        heightAnchor.constraint(equalToConstant: 52).isActive = true
    }

    override var isEnabled: Bool {
        didSet { alpha = isEnabled ? 1.0 : 0.5 }
    }

    required init?(coder: NSCoder) { fatalError() }
}

/// Secondary/outline button
final class SecondaryButton: UIButton {
    init(title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        titleLabel?.font = DS.Font.semibold(16)
        setTitleColor(DS.Color.purpleLight, for: .normal)
        backgroundColor = DS.Color.inputBackground
        layer.cornerRadius = DS.Radius.lg
        layer.borderWidth = 1
        layer.borderColor = DS.Color.cardBorder.cgColor
        heightAnchor.constraint(equalToConstant: 52).isActive = true
    }
    required init?(coder: NSCoder) { fatalError() }
}

/// Dark styled text field matching screenshot inputs
final class StyledTextField: UIView {
    let textField = UITextField()
    private let iconView = UIImageView()
    private let placeholderLabel = UILabel()

    var text: String? { textField.text }
    var onTextChanged: ((String) -> Void)?

    init(placeholder: String, icon: String? = nil, isSecure: Bool = false, keyboardType: UIKeyboardType = .default) {
        super.init(frame: .zero)
        backgroundColor = DS.Color.inputBackground
        layer.cornerRadius = DS.Radius.md
        layer.borderWidth = 1
        layer.borderColor = DS.Color.inputBorder.cgColor
        heightAnchor.constraint(equalToConstant: 52).isActive = true

        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.textColor = DS.Color.textPrimary
        textField.font = DS.Font.regular(15)
        textField.isSecureTextEntry = isSecure
        textField.keyboardType = keyboardType
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: DS.Color.textMuted]
        )
        textField.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        addSubview(textField)

        if let iconName = icon {
            iconView.image = UIImage(systemName: iconName)
            iconView.tintColor = DS.Color.textMuted
            iconView.translatesAutoresizingMaskIntoConstraints = false
            iconView.contentMode = .scaleAspectFit
            addSubview(iconView)
            NSLayoutConstraint.activate([
                iconView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DS.Spacing.md),
                iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
                iconView.widthAnchor.constraint(equalToConstant: 18),
                iconView.heightAnchor.constraint(equalToConstant: 18),
                textField.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: DS.Spacing.sm),
                textField.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DS.Spacing.md),
                textField.topAnchor.constraint(equalTo: topAnchor),
                textField.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        } else {
            NSLayoutConstraint.activate([
                textField.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DS.Spacing.md),
                textField.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DS.Spacing.md),
                textField.topAnchor.constraint(equalTo: topAnchor),
                textField.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        }
    }

    @objc private func textDidChange() {
        onTextChanged?(textField.text ?? "")
        layer.borderColor = textField.text?.isEmpty == false
            ? DS.Color.purple.cgColor
            : DS.Color.inputBorder.cgColor
    }

    func setFocus() { textField.becomeFirstResponder() }

    required init?(coder: NSCoder) { fatalError() }
}

/// Dark card container
final class DarkCard: UIView {
    init() {
        super.init(frame: .zero)
        backgroundColor = DS.Color.cardBackground
        layer.cornerRadius = DS.Radius.lg
        layer.borderWidth = 1
        layer.borderColor = DS.Color.cardBorder.cgColor
    }
    required init?(coder: NSCoder) { fatalError() }
}

/// Section header label — small caps purple label
func sectionLabel(_ text: String) -> UILabel {
    let l = UILabel()
    l.text = text
    l.font = DS.Font.medium(12)
    l.textColor = DS.Color.purpleLight
    l.textAlignment = .left
    return l
}

/// Body label helper
func bodyLabel(_ text: String, size: CGFloat = 14, color: UIColor = DS.Color.textSecondary, alignment: NSTextAlignment = .left) -> UILabel {
    let l = UILabel()
    l.text = text
    l.font = DS.Font.regular(size)
    l.textColor = color
    l.textAlignment = alignment
    l.numberOfLines = 0
    return l
}

/// Divider line
func divider() -> UIView {
    let v = UIView()
    v.backgroundColor = DS.Color.divider
    v.heightAnchor.constraint(equalToConstant: 1).isActive = true
    return v
}
