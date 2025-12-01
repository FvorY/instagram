import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)
        
        let isAuthenticated = checkAuthenticationStatus()
        
        let rootVC: UIViewController
        
        if isAuthenticated {
            rootVC = createMainTabBarController()
        } else {
            rootVC = createLoginNavigationController()
        }
        
        window?.rootViewController = rootVC
        window?.makeKeyAndVisible()
    }
    
    func logoutAndShowLogin() {
        guard let window = self.window else { return }
        
        let vcLogin = LoginViewController()
        let navLogin = UINavigationController(rootViewController: vcLogin)
        
        UIView.transition(with: window, duration: 0.5, options: .transitionFlipFromRight, animations: {
            window.rootViewController = navLogin
        }, completion: nil)
    }
    
    func transitionToMainTabBar() {
        guard let window = self.window else { return }
        
        let newRootVC = createMainTabBarController()
        
        UIView.transition(with: window, duration: 0.5, options: .transitionFlipFromLeft, animations: {
            window.rootViewController = newRootVC
        }, completion: nil)
    }
    
    private func createMainTabBarController() -> UITabBarController {
        let vcHome = HomeViewController()
        let vcSearch = SearchViewController()
        let vcNewPost = NewPostViewController()
        let vcReels = ReelsViewController()
        let vcProfile = ProfileViewControllerHosting()
        
        let navHome = UINavigationController(rootViewController: vcHome)
        let navSearch = UINavigationController(rootViewController: vcSearch)
        let navNewPost = UINavigationController(rootViewController: vcNewPost)
        let navReels = UINavigationController(rootViewController: vcReels)
        let navProfile = UINavigationController(rootViewController: vcProfile)
        
        navHome.tabBarItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house"), tag: 0)
        navSearch.tabBarItem = UITabBarItem(title: "Search", image: UIImage(systemName: "magnifyingglass"), tag: 1)
        navNewPost.tabBarItem = UITabBarItem(title: "New Post", image: UIImage(systemName: "plus.square"), tag: 2)
        navReels.tabBarItem = UITabBarItem(title: "Reels", image: UIImage(systemName: "video"), tag: 3)
        navProfile.tabBarItem = UITabBarItem(title: "Profile", image: UIImage(systemName: "person"), tag: 4)
        
        let tabBar = UITabBarController()
        tabBar.setViewControllers([navHome, navSearch, navNewPost, navReels, navProfile], animated: false)
        
        return tabBar
    }
    
    private func createLoginNavigationController() -> UINavigationController {
        let vcLogin = LoginViewController()
        let navLogin = UINavigationController(rootViewController: vcLogin)
        return navLogin
    }
    
    private func checkAuthenticationStatus() -> Bool {
        return UserDefaults.standard.string(forKey: "authToken") != nil
    }

    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidEnterBackground(_ scene: UIScene) {}
}
