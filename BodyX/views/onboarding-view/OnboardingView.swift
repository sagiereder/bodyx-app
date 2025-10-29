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
            viewModel.steps[viewModel.currentStep]
                .transition(.opacity)
                .padding()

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

                VStack(spacing: 20) {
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
                        .padding(.bottom, 16)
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
    }
}

#Preview {
    OnboardingView()
}
