//
//  RunView.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import SwiftUI

struct RunView: View {
    @ObservedObject var timer: TimerViewModel
    @ObservedObject var historyVM: HistoryViewModel
    @ObservedObject var settings: UserSettings
    @State private var showingFinishSheet = false
    @State private var runnerName = ""
    var onFinish: () -> Void
    var onCancel: () -> Void

    private var currentSplitName: String {
        guard timer.splits.count < timer.splitDefs.count else { return "Finish" }
        return timer.splitDefs[timer.splits.count].name
    }

    private var isFinished: Bool {
        timer.splits.count >= timer.splitDefs.count
    }

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 0) {

                Text(formattedTime(timer.displayTime))
                    .font(.system(size: 72, weight: .thin, design: .monospaced))
                    .padding(.top, 80)

                Spacer()

                if !timer.splits.isEmpty {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(Array(timer.splits.enumerated()), id: \.offset) { index, split in
                                HStack {
                                    Text(index < timer.splitDefs.count ? timer.splitDefs[index].name : "Split \(index + 1)")
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    if let t = split.split_at, let start = timer.startTime {
                                        
                                        if let defId = split.splitDef_id,
                                           let personal = historyVM.bestTimes(overall: false, name: timer.run.user_name)[defId] {
                                            let delta = t.timeIntervalSince(start) - personal
                                            let deltaStr = delta < 0 ? String(format: "-%.2f", abs(delta)) : String(format: "+%.2f", delta)
                                            Text(deltaStr)
                                        }
                                        let color = SplitColor.compute(
                                            splitAt: t,
                                            runStart: start,
                                            splitDefId: split.splitDef_id,
                                            overallBest: historyVM.bestTimes(overall: true),
                                            personalBest: historyVM.bestTimes(overall: false, name: timer.run.user_name)
                                        )
                                        Text(formattedTime(t.timeIntervalSince(start)))
                                            .font(.system(.body, design: .monospaced))
                                            .foregroundStyle(color.color)
                                    }
                                }
                                .padding(.horizontal, 32)
                            }
                        }
                    }
                    .frame(maxHeight: 240)
                }

                Spacer()

                if timer.isStarted && !timer.isFinished {
                    Text("Next: \(currentSplitName)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 12)
                }

                Button {
                    if !timer.isStarted {
                        timer.start()
                    } else {
                        timer.press()
                        if timer.isFinished {
                            showingFinishSheet = true
                        }
                    }
                } label: {
                    Text(!timer.isStarted ? "Start" : timer.isFinished ? "Done" : "Split")
                        .font(.title2.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .background(!timer.isStarted ? Color.accentColor : timer.isFinished ? Color.green : Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 32)
                }
                .padding(.bottom, 48)
            }
        }
        .sheet(isPresented: $showingFinishSheet) {
            finishSheet
        }
    }

    private var finishSheet: some View {
        NavigationStack {
            Form {
                Section("Your name") {
                    TextField("e.g. Riley", text: $runnerName)
                }
                Section {
                    ForEach(Array(timer.splits.enumerated()), id: \.offset) { index, split in
                        HStack {
                            Text(index < timer.splitDefs.count ? timer.splitDefs[index].name : "Split \(index + 1)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            if let t = split.split_at, let start = timer.startTime {
                                Text(formattedTime(t.timeIntervalSince(start)))
                                    .font(.system(.body, design: .monospaced))
                            }
                        }
                    }
                } header: {
                    Text("Splits")
                }
            }
            .navigationTitle("Run complete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingFinishSheet = false
                        onCancel()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        settings.userName = runnerName
                        timer.run.user_name = runnerName.isEmpty ? nil : runnerName
                        timer.save()
                        showingFinishSheet = false
                        onFinish()
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .interactiveDismissDisabled() // prevent accidental swipe-away
    }

    private func formattedTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        let milliseconds = Int((interval * 1000).truncatingRemainder(dividingBy: 1000))
        return String(format: "%02d:%02d.%03d", minutes, seconds, milliseconds)
    }
}
