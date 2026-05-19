//
//  HistoryView.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import SwiftUI

struct HistoryView: View {
    @ObservedObject var vm: HistoryViewModel
    @ObservedObject var settings: UserSettings
    @ObservedObject var trackVM: TrackViewModel
    var track: Track?
    @State private var showingNameSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if vm.runs.isEmpty {
                    ContentUnavailableView("No runs yet", systemImage: "timer",
                        description: Text("Complete a run to see it here"))
                    .refreshable {
                        if let track { vm.load() }
                    }
                } else {
                    List(vm.runs) { run in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                VStack {
                                    Text(run.user_name ?? "Unknown runner")
                                        .font(.headline)
                                    if let trackId = run.track_id,
                                       let track = trackVM.tracks.first(where: { $0.id == trackId }) {
                                        Text(track.name)
                                            .font(.caption)
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                Spacer()
                                if let start = run.started_at, let end = run.ended_at {
                                    Text(formattedDuration(from: start, to: end))
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            if let date = run.started_at {
                                Text(date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .refreshable {
                        if let track { vm.load() }
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNameSheet = true
                    } label: {
                        Label(
                            settings.userName.isEmpty ? "Set name" : settings.userName,
                            systemImage: "person.circle"
                        )
                    }
                }
            }
            .sheet(isPresented: $showingNameSheet) {
                nameSheet
            }
            .onAppear {
                if let track { vm.load() }
            }
        }
    }

    private func formattedDuration(from start: Date, to end: Date) -> String {
        let interval = end.timeIntervalSince(start)
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        let milliseconds = Int((interval * 1000).truncatingRemainder(dividingBy: 1000))
        return String(format: "%02d:%02d.%03d", minutes, seconds, milliseconds)
    }
    
    private var nameSheet: some View {
        NavigationStack {
            Form {
                Section("Your name") {
                    TextField("e.g. Riley", text: $settings.userName)
                }
            }
            .navigationTitle("Set name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showingNameSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
