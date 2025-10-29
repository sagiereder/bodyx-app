//
//  EnhancementLevel.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//


enum EnhancementLevel: String, CaseIterable, Identifiable {
    case medium
    case strong
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
            case .medium: return "Regular"
            case .strong: return "Strong"
        }
    }
    
    var description: String {
        switch self {
            case .medium:
                return "Balanced enhancement for noticeable results"
            case .strong:
                return "Maximum enhancement for dramatic results"
        }
    }
}

