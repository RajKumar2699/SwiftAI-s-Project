import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
    }

    private func setupTabBar() {
        tabBar.backgroundColor = DS.Color.cardBackground
        tabBar.barTintColor = DS.Color.cardBackground
        tabBar.tintColor = DS.Color.textPrimary
        tabBar.unselectedItemTintColor = DS.Color.textSecondary
        tabBar.isTranslucent = false

        // Top border line
        let topBorder = CALayer()
        topBorder.frame = CGRect(x: 0, y: 0, width: tabBar.frame.width, height: 0.5)
        topBorder.backgroundColor = DS.Color.cardBorder.withAlphaComponent(0.3).cgColor
        tabBar.layer.addSublayer(topBorder)
    }

    private func setupViewControllers() {
        let chatVC = UINavigationController(rootViewController: ChatViewController())
        chatVC.tabBarItem = UITabBarItem(title: "Chat", image: UIImage(systemName: "bubble.left.fill"), tag: 0)

        let profilesVC = UINavigationController(rootViewController: ProfilesViewController())
        profilesVC.tabBarItem = UITabBarItem(title: "Profiles", image: UIImage(systemName: "person.2.fill"), tag: 1)

        let cosmicVC = UINavigationController(rootViewController: CosmicHubViewController())
        cosmicVC.tabBarItem = UITabBarItem(title: "Cosmic Hub", image: UIImage(systemName: "sparkles"), tag: 2)

        let creditsVC = UINavigationController(rootViewController: BuyCreditsViewController())
        creditsVC.tabBarItem = UITabBarItem(title: "Credits", image: UIImage(systemName: "star.circle.fill"), tag: 3)

        viewControllers = [chatVC, profilesVC, cosmicVC, creditsVC]

        // Style nav bars
        let navControllers: [UINavigationController] = [
            chatVC,
            profilesVC,
            cosmicVC,
            creditsVC
        ]

        navControllers.forEach { nav in
            nav.navigationBar.barTintColor = DS.Color.background
            nav.navigationBar.backgroundColor = DS.Color.background
            nav.navigationBar.titleTextAttributes = [
                .foregroundColor: DS.Color.textPrimary,
                .font: DS.Font.semibold(14)
            ]
            nav.navigationBar.tintColor = DS.Color.textPrimary
            nav.navigationBar.isTranslucent = false
            nav.navigationBar.shadowImage = UIImage()
        }
    }
}
