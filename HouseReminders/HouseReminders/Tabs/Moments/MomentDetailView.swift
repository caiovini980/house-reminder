//
//  MomentDetailView.swift
//  HouseReminders
//
//  Created by Caio Aguiar on 27/02/26.
//

import SwiftUI
import SwiftData

struct MomentDetailView: View {
    // state variables
    @State private var showConfirmation: Bool = false
    
    // environment variables
    @Environment(\.dismiss) private var dismiss
    @Environment(DataContainer.self) private var dataContainer
    
    // variables
    var moment: Moment
    
    var body: some View {
        ScrollView {
            contentStack
        }
        .navigationTitle(moment.title)
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button {
                    showConfirmation = true
                } label: {
                    Image(systemName: "trash")
                }
                .confirmationDialog("Delete moment", isPresented: $showConfirmation) {
                    Button("Delete moment", role: .destructive) {
                        dataContainer.context.delete(moment)
                        try? dataContainer.context.save()
                        dismiss()
                    }
                } message: {
                    Text("The moment will be permanently deleted. Earned badges won't be removed")
                }
            }
        }
    }
    
    private var contentStack: some View {
        VStack(alignment: .leading) {
            Text(moment.timestamp, style: .date)
                .font(.subheadline)
                .padding(.bottom)
                .foregroundStyle(.gray)
            
            if !moment.note.isEmpty {
                Text(moment.note)
                    .textSelection(.enabled)
                    .padding(.bottom)
            }
            
            if let image = moment.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }
}

#Preview {
    NavigationStack {
        MomentDetailView(moment: .imageSample)
            .sampleDataContainer()
    }
}
