//
//  OnboardingViewModel.swift
//  BodyX
//
//  Created by sagie reder on 10/29/25.
//

import SwiftUI

struct OnboardingStep {
    let view: AnyView
    let title: String?
    let description: String?

    init<V: View>(view: V, title: String? = nil, description: String? = nil) {
        self.view = AnyView(view)
        self.title = title
        self.description = description
    }
}

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var isCompleted: Bool = false

    @Published var steps: [OnboardingStep] = [
        OnboardingStep(
            view: OnboardingStep1View(),
            title: "Scuplt your body",
            description: "realistic muscles with AI"

        ),
        OnboardingStep(
            view: OnboardingStep2View(),
            title: "Taller with AI",
            description: "look stronger and more confident"
        ),
        OnboardingStep(
            view: OnboardingStep3View(),
        ),
    ]

    var totalSteps: Int {
        steps.count
    }

    func nextStep() {
        if currentStep < totalSteps - 1 {
            currentStep += 1
            AnalyticsService.shared.logEvent(name: "start-step-\(currentStep)", parameters: [:])
        } else {
            isCompleted = true
            AnalyticsService.shared.logEvent(name: "finish-onboarding", parameters: [:])
        }
    }

    func previousStep() {
        if currentStep > 0 {
            currentStep -= 1
        }
    }

    func skipOnboarding() {
        isCompleted = true
    }

    var canGoBack: Bool {
        currentStep > 0
    }

    var isLastStep: Bool {
        currentStep == totalSteps - 1
    }
}
