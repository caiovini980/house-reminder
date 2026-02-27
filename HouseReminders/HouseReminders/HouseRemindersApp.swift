//
//  HouseRemindersApp.swift
//  HouseReminders
//
//  Created by Caio Aguiar on 26/02/26.
//

import SwiftUI
import SwiftData

#Preview {
    AppView()
}

@main
struct HouseRemindersApp: App {
    let dataContainer = DataContainer()
    
    var body: some Scene {
        WindowGroup {
            AppView()
                .environment(dataContainer)
        }
        .modelContainer(dataContainer.modelContainer)
    }
}

