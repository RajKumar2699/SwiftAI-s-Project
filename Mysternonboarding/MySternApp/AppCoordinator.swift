// AppCoordinator.swift
// Manages the entire navigation flow:
// Launch → (logged in?) → Dashboard
//                     → SignIn → SignUp / ForgotPassword
//                            → Onboarding → CreateProfile → Palm → Credits → Dashboard

import UIKit

final class AppCoordinator {

    private let window: UIWindow

    init(window: UIWindow) {
        self.window = window
    }

    func start() {
        if SupabaseService.shared.isLoggedIn {
            navigateToHomeTabController()
        } else {
            showSignIn()
        }
    }

    // MARK: - Auth Flow

    func showSignIn() {
        let vc = SignInViewController()
        vc.coordinator = self
        let nav = makeNav(root: vc)
        setRoot(nav)
    }

    func showSignUp(from nav: UINavigationController) {
        let vc = SignUpViewController()
        vc.coordinator = self
        nav.pushViewController(vc, animated: true)
    }

    func showForgotPassword(from nav: UINavigationController) {
        let vc = ForgotPasswordViewController()
        vc.coordinator = self
        nav.pushViewController(vc, animated: true)
    }

    // MARK: - Onboarding Flow (after sign up or first login)

    func showOnboarding() {
        let vc = OnboardingWelcomeViewController()
        vc.coordinator = self
        let nav = makeNav(root: vc)
        setRoot(nav)
    }

    func showCreateProfile(from nav: UINavigationController) {
        let vc = CreateProfileViewController()
        vc.coordinator = self
        nav.pushViewController(vc, animated: true)
    }

    func showPalmReading(from nav: UINavigationController, profile: UserProfile) {
        let vc = PalmReadingViewController()
        vc.coordinator = self
        vc.userProfile = profile
        nav.pushViewController(vc, animated: true)
    }

    func showCreditsWelcome(from nav: UINavigationController, userName: String) {
        let vc = CreditsWelcomeViewController()
        vc.coordinator = self
        vc.userName = userName
        nav.pushViewController(vc, animated: true)
    }

    // MARK: - Main App

    func showDashboard() {
        let vc = DashboardViewController()
        vc.coordinator = self
        let nav = makeNav(root: vc)
        setRoot(nav, animated: true)
    }
    
    func navigateToHomeTabController() {
        let homeTab = MainTabBarController()

        guard let sceneDelegate = UIApplication.shared.connectedScenes
            .first?.delegate as? SceneDelegate,
              let window = sceneDelegate.window else { return }

        window.rootViewController = homeTab
        window.makeKeyAndVisible()

        UIView.transition(
            with: window,
            duration: 0.3,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

    func showSignOutConfirmation(from vc: UIViewController) {
        let alert = UIAlertController(title: "Sign Out", message: "Are you sure you want to sign out?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Sign Out", style: .destructive) { [weak self] _ in
            Task {
                try? await SupabaseService.shared.signOut()
                await MainActor.run { self?.showSignIn() }
            }
        })
        vc.present(alert, animated: true)
    }

    // MARK: - Helpers

    private func makeNav(root: UIViewController) -> UINavigationController {
        let nav = UINavigationController(rootViewController: root)
        nav.navigationBar.isTranslucent = true
        nav.navigationBar.setBackgroundImage(UIImage(), for: .default)
        nav.navigationBar.shadowImage = UIImage()
        nav.navigationBar.tintColor = DS.Color.purpleLight
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: DS.Font.semibold(17)
        ]
        appearance.backButtonAppearance.normal.titleTextAttributes = [.foregroundColor: DS.Color.purpleLight]
        nav.navigationBar.standardAppearance   = appearance
        nav.navigationBar.scrollEdgeAppearance = appearance
        return nav
    }

    private func setRoot(_ vc: UIViewController, animated: Bool = false) {
        window.rootViewController = vc
        if animated {
            UIView.transition(with: window, duration: 0.35,
                              options: .transitionCrossDissolve, animations: nil)
        }
        window.makeKeyAndVisible()
    }
}
