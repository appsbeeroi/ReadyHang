import SwiftUI
import UIKit
import AppsFlyerLib
import UserNotifications

enum CollarPlate {
    static var number: String? {
        StarchLoom.read("tryhcbutumkfxhckhxcn")
    }
}

final class CollarWarden: NSObject, UIApplicationDelegate, AppsFlyerLibDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        SteamBell.open(launchOptions)
        UNUserNotificationCenter.current().delegate = self
        let flyer = AppsFlyerLib.shared()
        flyer.appsFlyerDevKey = PressSeal.mark ?? ""
        flyer.appleAppID = CollarPlate.number ?? ""
        flyer.waitForATTUserAuthorization(timeoutInterval: 60)
        flyer.delegate = self
        flyer.isDebug = false
        if application.applicationState == .active {
            flyer.start()
        }
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        AppsFlyerLib.shared().start()
    }

    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        .portrait
    }

    func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {}

    func onConversionDataFail(_ error: any Error) {}

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound, .badge])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}

@main
struct ReadyHangApp: App {
    @UIApplicationDelegateAdaptor(CollarWarden.self) private var warden

    var body: some Scene {
        WindowGroup {
            LaunchView()
                .modifier(RailMeasure())
        }
    }
}
