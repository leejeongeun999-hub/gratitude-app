import Foundation
import GoogleMobileAds

@MainActor
class AdManager: NSObject, ObservableObject {
    static let shared = AdManager()

    private var interstitial: GADInterstitialAd?
    private let adUnitID = "ca-app-pub-5754584472729127/8846318250"
    private var completion: (() -> Void)?

    override private init() {
        super.init()
    }

    func loadAd() {
        Task {
            do {
                interstitial = try await GADInterstitialAd.load(
                    withAdUnitID: adUnitID,
                    request: GADRequest()
                )
                interstitial?.fullScreenContentDelegate = self
            } catch {
                interstitial = nil
            }
        }
    }

    func showAd(from viewController: UIViewController, completion: @escaping () -> Void) {
        self.completion = completion
        if let ad = interstitial {
            ad.present(fromRootViewController: viewController)
        } else {
            completion()
            loadAd()
        }
    }
}

extension AdManager: GADFullScreenContentDelegate {
    nonisolated func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        Task { @MainActor in
            completion?()
            completion = nil
            loadAd()
        }
    }

    nonisolated func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        Task { @MainActor in
            completion?()
            completion = nil
            loadAd()
        }
    }
}
