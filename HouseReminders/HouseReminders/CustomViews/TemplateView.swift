//
//  ContentView.swift
//  HouseReminders
//
//  Created by Caio Aguiar on 26/02/26.
//

import SwiftUI

#Preview {
    TemplateView()
}

struct TemplateView: View {
    // variables
    private var activities: [String] = ["Archery", "Baseball", "Basketball", "Bowling", "Boxing", "Cricket", "Curling"]
    private var colors: [Color] = [.blue, .orange, .red, .green, .purple, .cyan, .yellow]
    
    // state variables
    @State private var selectedIndex: Int = 0
    @State private var id: Int = 1
    
    // body
    var body: some View {
        VStack {
            Text("Why not try...")
                .font(.largeTitle.bold())
            
            VStack {
                Circle()
                .fill(colors[selectedIndex])
                .padding()
                .overlay(
                    Image(systemName:
                            "figure.\(activities[selectedIndex].lowercased())")
                    .font(.system(size: 144))
                    .foregroundColor(.white)
                )
                
                Text("\(activities[selectedIndex])!")
                .font(.title)
            }
            .transition(.slide)
            .id(id)
            
            Button("Try again") {
                let _newIndex = Int.random(in: 0 ..< activities.count)
                if (_newIndex != selectedIndex) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedIndex = _newIndex
                        id += 1
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(colors[selectedIndex])
        }
    }
}
