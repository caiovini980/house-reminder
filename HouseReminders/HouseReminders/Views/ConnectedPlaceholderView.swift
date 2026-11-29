//
//  ConnectedPlaceholderView.swift
//  HouseReminders
//

import SwiftUI

/// Temporary screen shown once signed in (S01-R5.6). Stage 04 replaces it with onboarding.
struct ConnectedPlaceholderView: View {
    let uid: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(.green)
                .accessibilityHidden(true)
            Text("Conectado")
                .font(.title2)
            #if DEBUG
            Text(uid)
                .font(.caption.monospaced())
                .textSelection(.enabled)
            #endif
        }
        .padding()
    }
}

#Preview {
    ConnectedPlaceholderView(uid: "preview-uid")
}
