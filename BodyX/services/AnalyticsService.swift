//
//  AnalyticsService.swift
//  BodyX
//
//  Created by Sagie Reder on 11/28/24.
//

import Foundation
import PostHog

struct AnalyticsService {
    static let shared = AnalyticsService()
    
    func logEvent(name: String, parameters: [String: Any]?) {
        PostHogSDK.shared.capture(name, properties: parameters)
    }
    
    func setUserId(userId: String) {
        PostHogSDK.shared.identify(userId)
    }
    
    func isFeatureEnabled(key: String) -> Bool {
        return PostHogSDK.shared.isFeatureEnabled(key)
    }
    
    func getFeatureData(key: String) -> Any?  {
        PostHogSDK.shared.getFeatureFlagPayload(key)
    }
}
