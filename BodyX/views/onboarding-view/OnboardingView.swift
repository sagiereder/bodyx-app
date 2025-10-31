//
//  OnboardingView.swift
//  BodyX
//
//  Created by sagie reder on 10/29/25.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            viewModel.steps[viewModel.currentStep].view
                .transition(.opacity)

            VStack {
                if !viewModel.isLastStep {
                    HStack {
                        Button(action: { viewModel.previousStep() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white : .black)
                                .frame(width: 44, height: 44)
                        }
                        .opacity(viewModel.currentStep > 0 ? 1 : 0)
                        Spacer()
                    }
                    .padding(.top, 8)
                    .padding(.horizontal)
                    
                    
                }

                Spacer()
                
                let currentStepData = viewModel.steps[viewModel.currentStep]
                if currentStepData.title != nil || currentStepData.description != nil {
                    VStack(spacing: 12) {
                        if let title = currentStepData.title {
                            Text(title)
                                .font(.system(size: 30, weight: .bold))
                                .foregroundStyle(.black)
                            .multilineTextAlignment(.center)
                            .background(.white.opacity(0.6))
                            .padding(.horizontal)

                        }

                        if let description = currentStepData.description {
                            Text(description)
                                .font(.system(size: 20, weight: .regular))
                                .foregroundStyle(.black)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                    .background(.white)
                    .cornerRadius(15)

                }

                VStack {
                    if !viewModel.isLastStep {
                        Button(action: {
                            viewModel.nextStep()
                        }) {
                            Text("Next")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(colorScheme == .dark ? Color(.systemGray6) : .black)
                                .cornerRadius(28)
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
        }
        .onChange(of: viewModel.isCompleted) { _, isCompleted in
            if isCompleted {
                dismiss()
            }
        }
        .onAppear() {
            AnalyticsService.shared.logEvent(name: "start-step-0", parameters: [:])

        }
        .task {
            await UserViewModel.shared.loadOfferings()
        }
    }
}

#Preview {
    OnboardingView()
}
