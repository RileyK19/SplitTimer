//
//  ContentView.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var trackVM = TrackViewModel()
    @StateObject private var historyVM = HistoryViewModel()
    @StateObject private var settings = UserSettings()

    @State private var phase: AppPhase = .history
    @State private var showingNoSplitsAlert = false

    enum AppPhase {
        case history
        case pickingTrack
        case running(TimerViewModel)
    }

    var body: some View {
        switch phase {

        case .history:
            NavigationStack {
                HistoryView(vm: historyVM, settings: settings, trackVM: trackVM, track: trackVM.selectedTrack)
                    .toolbar {
                        ToolbarItem(placement: .bottomBar) {
                            Button {
                                phase = .pickingTrack
                            } label: {
                                Label("Start run", systemImage: "play.fill")
                                    .font(.title3.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.accentColor)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                        }
                    }
            }

        case .pickingTrack:
            TrackPickerView(vm: trackVM) { track in
                let timerVM = TimerViewModel(track)
                timerVM.splitDefs = track.splits
                if timerVM.splitDefs.isEmpty {
                    showingNoSplitsAlert = true
                } else {
                    phase = .running(timerVM)
                }
            } onBack: {
                phase = .history
            }
            .alert("No splits defined", isPresented: $showingNoSplitsAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("This track has no splits. Add at least one split when creating a track.")
            }

        case .running(let timerVM):
            RunView(timer: timerVM, historyVM: historyVM, settings: settings, onFinish: {
                historyVM.runs.append(timerVM.run)
                if let track = trackVM.selectedTrack {
                    historyVM.load()
                }
                phase = .history
            },
            onCancel: {
                phase = .history
            })
        }
    }
}
