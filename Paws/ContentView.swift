//
//  ContentView.swift
//  Paws
//
//  Created by Dharti Savaliya on 11/8/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    
    @Environment(\.modelContext)  var modelContext
    @Query private var petsModel: [PetModel]
    
    @State private var path = [PetModel]()
    @State private var isEditing: Bool = false
    
    let layout = [
        GridItem(.flexible(minimum: 120)),
        GridItem(.flexible(minimum: 120))
    ]
    func addPet() {
        isEditing = false
        let pet = PetModel(name: "Best Friend")
        modelContext.insert(pet)
        path = [pet]
    }
    
    var body: some View {
        NavigationStack(path: $path){
            ScrollView{
                LazyVGrid(columns: layout) {
                    GridRow {
                        ForEach(petsModel) { pet in
                            NavigationLink(value: pet) {
                                VStack{
                                    if let imageData = pet.photo {
                                        if let image = UIImage(data: imageData){
                                            Image(uiImage: image)
                                                .resizable()
                                                .scaledToFit().clipShape(RoundedRectangle(cornerRadius: 8, style: .circular))
                                            }
                                        } else {
                                            Image(systemName: "pawprint.circle")
                                                .resizable()
                                                .scaledToFit()
                                                .padding(40)
                                                .foregroundStyle(.quaternary)
                                        }
                                   Spacer()
                                    Text(pet.name)
                                        .font(.title.weight(.light))
                                        .padding(.vertical)
                                }//: VStack
                                .frame(minWidth: 0, maxWidth: .infinity,minHeight: 0, maxHeight: .infinity)
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .circular))
                                .overlay(alignment: .topTrailing) {
                                    if isEditing {
                                        Menu {
                                            Button(role: .destructive){
                                                withAnimation {
                                                    modelContext.delete(pet)
                                                    try? modelContext.save()
                                                }
                                            }label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }label: {
                                            Image(systemName: "trash.circle.fill")
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: 36, height: 36)
                                                .foregroundStyle(.red)
                                                .symbolRenderingMode(.multicolor)
                                                .padding()
                                        }
                                    }
                                }
                            } //: NAVLINK
                            .foregroundStyle(.primary)
                        } //: LOOP
                    } //: GRID ROW
                }// : GRID LAYOUT
                .padding(.horizontal)
            } // scrollview
            .navigationTitle(petsModel.isEmpty ? "" : "Paws")
            .navigationDestination(for: PetModel.self, destination: EditPetView.init)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation {
                            isEditing.toggle()
                        }
                    }label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add a New Pet", systemImage: "plus.circle", action: addPet)
                }
            }
            .overlay {
                if petsModel.isEmpty {
                    CustomContentUnavailableView(title: "No Pets", icon: "dog.circle", description: "Add a new pet to get started.")
                }
            }
        }
    }
}
#Preview("Sample Data") {
    ContentView()
        .modelContainer(PetModel.preview)
}

#Preview("No Data") {
    ContentView()
        .modelContainer(for: PetModel.self, inMemory: true)
}
