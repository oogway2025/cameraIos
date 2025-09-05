import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let rootVC = storyboard.instantiateInitialViewController() {
            window?.rootViewController = rootVC
            window?.makeKeyAndVisible()
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Release resources if needed.
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Restart tasks if needed.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Handle temporary interruptions.
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Do not reset the root view controller; preserve the current view hierarchy.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Save data or release resources if needed.
    }
}
