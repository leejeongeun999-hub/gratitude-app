import SwiftUI
import SwiftData
import GoogleMobileAds

@main
struct UnfoldApp: App {
    init() {
        GADMobileAds.sharedInstance().start()
        AdManager.shared.loadAd()
    }

    var body: some Scene {
        WindowGroup {
            TodayView()
        }
        .modelContainer(for: Entry.self)
    }
}
