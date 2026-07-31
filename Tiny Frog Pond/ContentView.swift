//
//  ContentView.swift
//  Tiny Frog Pond
//
//  Created by Federico Ellena on 30/07/2026.
//

import SwiftUI

struct ContentView: View {
    private enum Screen {
        case menu
        case game
    }

    @AppStorage("tinyFrogPond.highScore") private var highScore = 0
    @AppStorage("tinyFrogPond.soundEnabled") private var soundEnabled = true
    @State private var screen: Screen = .menu

    var body: some View {
        ZStack {
            switch screen {
            case .menu:
                MainMenuView(
                    highScore: highScore,
                    soundEnabled: $soundEnabled,
                    play: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            screen = .game
                        }
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.98)))

            case .game:
                GameplayView(
                    highScore: $highScore,
                    soundEnabled: soundEnabled,
                    returnToMenu: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            screen = .menu
                        }
                    }
                )
                .transition(.opacity)
            }
        }
        .background(Color(red: 0.67, green: 0.89, blue: 0.88))
    }
}
