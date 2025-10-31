//
//  UserViewModel.swift
//  BodyX
//
//  Created by Sagie Reder on 10/11/24.
//

import Foundation
import RevenueCat
import SwiftUI

extension SubscriptionPeriod {
    var durationTitle: String {
        switch self.unit {
        case .day: return "day"
        case .week: return "week"
        case .month: return "month"
        case .year: return "year"
        @unknown default: return "Unknown"
        }
    }
    
    var periodTitle: String {
        let periodString = "\(self.value) \(self.durationTitle)"
        let pluralized = self.value > 1 ?  periodString + "s" : periodString
        return pluralized
    }
}

extension Offering {
    var monthly: Package? {
        self.availablePackages.first { package in
            package.storeProduct.subscriptionPeriod?.unit == .month
        }
    }
    
    var annual: Package? {
        self.availablePackages.first { package in
            package.storeProduct.subscriptionPeriod?.unit == .year
        }
    }
}

extension Package {
    var terms: String {
        if let intro = self.storeProduct.introductoryDiscount {
            if intro.price == 0 {
                return "\(intro.subscriptionPeriod.periodTitle) free trial"
            } else {
                return "\(self.localizedIntroductoryPriceString!) for \(intro.subscriptionPeriod.periodTitle)"
            }
        } else {
            return "Unlocks Premium"
        }
    }
}

/* Static shared model for UserView */
class UserViewModel: ObservableObject {
    static let shared = UserViewModel()
    
    @AppStorage("referralCode") var referralCode: String = ""
    
    @Published var isLoadingOfferings: Bool = true
    
    /* The latest CustomerInfo from RevenueCat. Updated by PurchasesDelegate whenever the Purchases SDK updates the cache */
    @Published var customerInfo: CustomerInfo? {
        didSet {
            subscriptionActive = customerInfo?.entitlements[Constants.entitlementID]?.isActive == true
        }
    }
    
    /* The latest offerings - fetched from MagicWeatherApp.swift on app launch */
    @Published var offerings: Offerings? = nil
    
    /* Set from the didSet method of customerInfo above, based on the entitlement set in Constants.swift */
    @Published var subscriptionActive: Bool = false
    
    /*
     How to login and identify your users with the Purchases SDK.
     
     These functions mimic displaying a login dialog, identifying the user, then logging out later.
     
     Read more about Identifying Users here: https://docs.revenuecat.com/docs/user-ids
     #warning("Public-facing usernames aren't optimal for user ID's - you should use something non-guessable, like a non-public database ID. For more information, visit https://docs.revenuecat.com/docs/user-ids.")
     func login(userId: String) async {
        _ = try? await Purchases.shared.logIn(userId)
    }
     */
    
    func logout() async {
        /**
         The current user ID is no longer valid for your instance of *Purchases* since the user is logging out, and is no longer authorized to access customerInfo for that user ID.
         
         `logOut` clears the cache and regenerates a new anonymous user ID.
         
         - Note: Each time you call `logOut`, a new installation will be logged in the RevenueCat dashboard as that metric tracks unique user ID's that are in-use. Since this method generates a new anonymous ID, it counts as a new user ID in-use.
         */
        _ = try? await Purchases.shared.logOut()
    }
    
    func loadOfferings() async {
        do {
            // Fetch the available offerings
            let offerings = try await Purchases.shared.offerings()
            DispatchQueue.main.async {
                UserViewModel.shared.offerings = offerings
            }
        } catch {
            print("Error fetching offerings: \(error)")
        }
        
        DispatchQueue.main.async {
            self.isLoadingOfferings = false
        }
    }
}
