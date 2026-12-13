import SwiftData
import SwiftUI

enum EntryMode: String, Identifiable {
    case type, speak
    var id: Self { self }
}

struct AddItemsSheet: View {
    let mode: EntryMode
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    @StateObject private var speech = SpeechRecognizerService()
    @State private var draft = GroceryDraft()
    @State private var detent = PresentationDetent.fraction(0.62)
    @State private var saveFailed = false
    @FocusState private var typing: Bool

    private var capturing: Bool {
        speech.isListening || speech.state == .requestingPermission || speech.state == .processing
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if capturing {
                        recording
                    } else {
                        input
                        if let message = speech.state.message {
                            recovery(message)
                        }
                        if draft.suggestions.count > 1 {
                            review
                        } else if speech.state.message == nil {
                            Text("Separate items with commas or say “and” between them.")
                                .font(.subheadline)
                                .foregroundStyle(Color.mutedInk)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                primaryButton
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.paper)
            }
            .background(Color.paper.ignoresSafeArea())
            .navigationTitle("Add groceries")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if typing {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Hide keyboard", systemImage: "keyboard.chevron.compact.down") { typing = false }
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark", role: .cancel) { dismiss() }
                }
            }
        }
        .presentationDetents([.fraction(0.62), .large], selection: $detent)
        .onChange(of: draft.suggestions.count) { _, count in
            if count > 3 { detent = .large }
        }
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(!draft.text.isEmpty || capturing)
        .saveErrorAlert(isPresented: $saveFailed)
        .task {
            if mode == .speak {
                await speech.toggleListening()
            } else {
                typing = true
            }
        }
        .onChange(of: speech.state) { old, new in
            guard old == .listening || old == .processing, new != .processing else { return }
            draft.appendVoice(speech.recognizedText, chunks: speech.recognizedVoiceChunks)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, capturing { speech.cancel() }
        }
        .onDisappear { speech.cancel() }
    }

    private var input: some View {
        HStack(alignment: .center, spacing: 8) {
            TextField("Add an item", text: $draft.text, axis: .vertical)
                .lineLimit(1...5)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .onTapGesture { typing = true }
                .textInputAutocapitalization(.sentences)
                .focused($typing)
                .accessibilityLabel("Grocery items")
                .onChange(of: draft.text) { _, _ in
                    if typing { speech.resetStatusIfNeeded() }
                }
            Button {
                typing = false
                Task { await speech.toggleListening() }
            } label: {
                Image(systemName: "mic.fill")
                    .font(.system(size: 21))
                    .frame(width: 46, height: 46)
                    .background(Color.sage, in: Circle())
            }
            .accessibilityLabel("Speak more items")
        }
        .padding(.leading, 18)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .background(Color.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Color.accentColor.opacity(typing ? 0.55 : 0.12)))
    }

    private var recording: some View {
        VStack(spacing: 18) {
            if speech.isListening {
                Image(systemName: "waveform")
                    .font(.system(size: 38, weight: .medium))
                    .foregroundStyle(.accent)
                    .symbolEffect(.variableColor.iterative, options: .repeating, isActive: !reduceMotion)
                    .frame(width: 88, height: 88)
                    .background(Color.sage, in: Circle())
                    .accessibilityHidden(true)
            } else {
                ProgressView().controlSize(.large)
            }
            Text(speech.state.statusText)
                .font(.system(.title2, design: .serif, weight: .bold))
                .foregroundStyle(Color.ink)
            if speech.recognizedText.isEmpty {
                Text(speech.state.message ?? "Say your items, pausing between each one.")
                    .foregroundStyle(Color.mutedInk)
            } else {
                Text(speech.recognizedText)
                    .font(.title3)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 18)
    }

    private func recovery(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(speech.state.statusText, systemImage: "mic.slash")
                .font(.headline)
            Text(message).foregroundStyle(Color.mutedInk)
            if speech.canOpenSettings, let url = URL(string: UIApplication.openSettingsURLString) {
                Button("Open Settings") { openURL(url) }
                    .frame(minHeight: 44)
            }
        }
        .font(.subheadline)
    }

    private var review: some View {
        VStack(spacing: 10) {
            HStack {
                Text(draft.keepTogether ? "One item" : "\(draft.names.count) items")
                    .font(.headline)
                    .foregroundStyle(Color.ink)
                Spacer()
                Button(draft.keepTogether ? "Split items" : "Keep together") {
                    draft.keepTogether.toggle()
                }
                .font(.subheadline.weight(.semibold))
                .frame(minHeight: 44)
            }
            VStack(spacing: 0) {
                ForEach(Array(draft.names.enumerated()), id: \.offset) { index, name in
                    if index > 0 { Divider().padding(.leading, 18) }
                    HStack {
                        Text(name).padding(.vertical, 12)
                        Spacer()
                        if !draft.keepTogether {
                            Button {
                                draft.remove(at: index)
                            } label: {
                                Image(systemName: "minus.circle")
                                    .font(.system(size: 19))
                                    .frame(width: 44, height: 48)
                                    .foregroundStyle(Color.mutedInk)
                            }
                            .accessibilityLabel("Remove \(name)")
                        }
                    }
                    .padding(.leading, 18)
                    .padding(.trailing, 6)
                }
            }
            .background(Color.surface, in: RoundedRectangle(cornerRadius: 22))
        }
    }

    @ViewBuilder private var primaryButton: some View {
        if capturing {
            Button {
                speech.stopListening()
                HapticFeedback.selectionChanged()
            } label: {
                Label(speech.isListening ? "Stop & review" : speech.state.statusText, systemImage: "stop.fill")
            }
            .buttonStyle(MarketButton())
            .disabled(!speech.isListening)
        } else {
            Button {
                do {
                    try GroceryListActions.add(draft.names, to: context)
                    HapticFeedback.success()
                    dismiss()
                } catch {
                    saveFailed = true
                }
            } label: {
                Text(draft.names.count > 1 ? "Add \(draft.names.count) items" : "Add item")
            }
            .buttonStyle(MarketButton())
            .disabled(draft.names.isEmpty)
        }
    }
}
