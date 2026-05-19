//
//  TrackPickerView.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import SwiftUI

struct TrackPickerView: View {
    @ObservedObject var vm: TrackViewModel
    @State private var showingCreate = false

    var onSelect: (Track) -> Void
    var onBack: () -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.tracks) { track in
                    Button {
                        vm.selectTrack(track)
                        onSelect(track)
                    } label: {
                        Text(track.name)
                            .foregroundStyle(.primary)
                    }
                }
                Button {
                    showingCreate = true
                } label: {
                    Label("New track", systemImage: "plus")
                }
            }
            .navigationTitle("Choose a track")
            .sheet(isPresented: $showingCreate) {
                CreateTrackSheet { name, splitNames in
                    vm.createTrack(name: name, splitNames: splitNames)
                    showingCreate = false
                } onCancel: {
                    showingCreate = false
                }
            }
            .onAppear { vm.load() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        onBack()
                    } label: {
                        Text(
                            "Back"
                        )
                    }
                }
            }
        }
    }
}

private struct NamedSplit: Identifiable {
    let id = UUID()
    var name: String
}

private struct CreateTrackSheet: View {
    var onCreate: (_ trackName: String, _ splitNames: [String]) -> Void
    var onCancel: () -> Void

    @State private var trackName = ""
    @State private var splits: [NamedSplit] = [NamedSplit(name: "")]

    var body: some View {
        NavigationStack {
            Form {
                Section("Track name") {
                    TextField("e.g. Morning 5K", text: $trackName)
                }

                Section {
                    ForEach($splits) { $split in
                        HStack {
                            Text("\((splits.firstIndex(where: { $0.id == split.id }) ?? 0) + 1).")
                                .foregroundStyle(.secondary)
                                .frame(width: 24)
                            TextField("Split name", text: $split.name)
                        }
                    }
                    Button {
                        splits.append(NamedSplit(name: ""))
                    } label: {
                        Label("Add split", systemImage: "plus")
                    }
                    if splits.count > 1 {
                        Button(role: .destructive) {
                            splits.removeLast()
                        } label: {
                            Label("Remove last", systemImage: "minus")
                        }
                    }
                } header: {
                    Text("Splits")
                } footer: {
                    Text("You can add more splits later.")
                }
            }
            .navigationTitle("New track")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        guard !trackName.isEmpty else { return }
                        let names = splits.map { $0.name }.filter { !$0.isEmpty }
                        onCreate(trackName, names)
                    }
                }
            }
        }
        .presentationDetents([.large])
    }
}
