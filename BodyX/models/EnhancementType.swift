//
//  EnhancementType.swift
//  BodyX
//
//  Created by sagie reder on 6/10/25.
//


enum EnhancementType: String, CaseIterable, Identifiable {
    case abs = "Abs"
    case muscle = "Muscle"
    case hair = "Hair"
    case height = "Height"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .abs: return "figure.core.training"
        case .muscle: return "figure.strengthtraining.traditional"
        case .hair: return "comb"
        case .height: return "arrow.up.and.down"
        }
    }
    
    var subtitle: String {
        switch self {
        case .abs: return "Sculpt your core"
        case .muscle: return "Arms & Chest"
        case .hair: return "Transform your style"
        case .height: return "Adjust appearance"
        }
    }
}
