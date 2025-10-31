//
//  OnboardingStep1View.swift
//  BodyX
//
//  Created by sagie reder on 10/29/25.
//

import SwiftUI
import AVKit

struct OnboardingStep2View: View {
    @State private var player: AVPlayer?
    
    var body: some View {
        VideoPlayer(player: player)
            .scaledToFill()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
            .padding(.leading, -100)
            .onAppear {
                if let url = Bundle.main.url(forResource: "transisiton_2", withExtension: "mp4") {
                    player = AVPlayer(url: url)
                    player?.play()
                    player?.isMuted = true
                }
            }
            .disabled(true)
    }
}

#Preview {
    OnboardingStep2View()
}
