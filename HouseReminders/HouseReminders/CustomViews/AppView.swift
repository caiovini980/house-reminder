//
//  Header.swift
//  HouseReminders
//
//  Created by Caio Aguiar on 26/02/26.
//

import SwiftUI

#Preview {
    AppView();
}

struct AppView: View {
    var body: some View {
        // vertical alignment
        VStack {
            // header
            HStack {
                Text("Header")
                    .font(.title)
            }
            .padding()
            
            Divider()
            
            // content
            HStack {
                Text("Content")
                    .font(.title)
                
            }
            .padding()
            
            Divider()
            
            // footer
            HStack {
                Text("Footer")
                    .font(.title)
            }
            .padding()
        }
        .padding()
    }
}
