//
//  EditPetView.swift
//  Paws
//
//  Created by Dharti Savaliya on 12/9/25.
//

import SwiftUI
import SwiftData
import PhotosUI

struct EditPetView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Bindable var pet: PetModel // binable is like mutating keyword and also it is a property wrapper
    @State private var photoPickerItem: PhotosPickerItem?
    var body: some View {
        Form {
            //MARK: - IMAGE ---CTRL + 6
            
            if let imageData = pet.photo {
                if let image = UIImage(data: imageData) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .circular))
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: 300)
                        .padding(.top)
                }
            }else {
                CustomContentUnavailableView(title: "No Photo",
                                             icon: "pawprint.circle",
                                             description: "Add a photo of your favorite pet to make it easier to find them.")
                    .padding(.top)
            }
            
            //MARK: - PHOTO PICKER
            
            PhotosPicker(selection: $photoPickerItem, matching: .images) {
                Label("Select a Photo", systemImage: "photo.badge.plus")
                    .frame(minWidth: 0, maxWidth: .infinity)
            }.listRowSeparator(.hidden)
            
            //MARK: - TEXTFIELD
            
            TextField("Name", text: $pet.name)
                .textFieldStyle(.roundedBorder)
                .font(.largeTitle.weight(.light))
                .padding(.vertical)
            
            //MARK: - BUTTON
            Button{
                dismiss()
            }label: {
                Text("Save")
                    .font(.title3.weight(.medium))
                    .padding(8)
                    .frame(minWidth: 0, maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .listRowSeparator(.hidden)
            .padding(.bottom)
            
            
        } //: FORM
        .listStyle(.plain)
        .navigationTitle("Edit \(pet.name)")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .onChange(of: photoPickerItem) {
            Task {
                pet.photo = try? await photoPickerItem?.loadTransferable(type: Data.self)
            }
        }
        
    }
}

#Preview {
    NavigationStack {
        do{
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: PetModel.self, configurations: configuration)
            let sampleData = PetModel(name: "Daisy")
            return EditPetView(pet: sampleData)
                .modelContainer(container)
        } catch {
            fatalError("Could Not oad Preview Data \(error.localizedDescription)")
        }
    }
    
}
