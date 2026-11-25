//
//  RootView.swift
//  HouseReminders
//

import SwiftUI

/// The app's only scene content. For now it shows a static connecting state;
/// T13 makes it switch on the session phase.
struct RootView: View {
    var body: some View {
        ProgressView("Conectando…")
    }
}

#Preview {
    RootView()
}
