import UIKit
import CoreLocation
import Network
import MultipeerConnectivity

@main
class AppDelegate: UIResponder, UIApplicationDelegate, CLLocationManagerDelegate {

    var window: UIWindow?
    let locationManager = CLLocationManager()
    var orientationLock: UIInterfaceOrientationMask = .all
    let networkMonitor = NetworkMonitor.shared

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Location permission (needed for Wi-Fi SSID)
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()

        // Start monitoring network
        networkMonitor.startMonitoring()

        // Request local network permission
        requestLocalNetworkPermission()

        return true
    }

    // Trigger local network permission prompt using Bonjour
    private func requestLocalNetworkPermission() {
        // Create a minimal Bonjour service browse to trigger the local network permission prompt
        let browser = NWBrowser(for: .bonjour(type: "_http._tcp", domain: nil), using: .tcp)
        browser.stateUpdateHandler = { state in
            switch state {
            case .ready:
                print("✅ Local network permission granted or not needed")
                browser.cancel() // Stop browsing once permission is handled
            case .failed(let error):
//                if error == .notPermitted {
//                    print("❌ Local network permission denied")
//                    DispatchQueue.main.async {
//                        self.showLocalNetworkDeniedAlert()
//                    }
//                } else {
                    print("🔍 Bonjour browsing failed: \(error)")
                // }
            default:
                break
            }
        }
        browser.start(queue: .main)
    }

    // Show alert for denied local network permission
    private func showLocalNetworkDeniedAlert() {
        guard let rootVC = window?.rootViewController else { return }

        let alert = UIAlertController(
            title: "Local Network Access Needed",
            message: "Please allow local network access in Settings to find devices on your network.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString),
               UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        rootVC.present(alert, animated: true)
    }

    // Handle location permission changes
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            print("✅ Location access granted")
        case .denied, .restricted:
            print("❌ Location access denied or restricted")
            DispatchQueue.main.async {
                self.showLocationDeniedAlert()
            }
        default:
            print("🔄 Location status not determined")
        }
    }

    // Show alert to open Settings for location permission
    private func showLocationDeniedAlert() {
        guard let rootVC = window?.rootViewController else { return }

        let alert = UIAlertController(
            title: "Location Permission Needed",
            message: "Please allow location access in Settings to detect Wi-Fi connection.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString),
               UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        rootVC.present(alert, animated: true)
    }

    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return self.orientationLock
    }

    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication,
                     didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
    }
}
