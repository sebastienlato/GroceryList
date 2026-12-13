import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Using your list") {
                    Text("Tap Speak, say your groceries, then tap Stop & review. Pause between items or say “and”. Tap the mic again to add more before saving.")
                    Text("Tap Type to enter one item or paste a list. Use commas to separate items. Choose Keep together if you want one item.")
                    Text("Tap a row to move it into or out of your cart. Swipe left or use the row menu to edit or delete.")
                    Text("Choose Reuse List from the top menu to put everything back on your shopping list.")
                }
                Section("Voice input") {
                    Text("If the mic is unavailable, check Microphone and Speech Recognition under Privacy & Security in Settings. Voice support varies by language and may require an internet connection. You can always type instead.")
                }
                Section("Support") {
                    Link(destination: URL(string: "https://github.com/sebastienlato/GroceryList/issues")!) {
                        Label("Get help on GitHub", systemImage: "arrow.up.right.square")
                    }
                    Text("Issues may be public. Leave out your grocery list and personal details.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Privacy policy") {
                    Text("Your grocery list stays in this app’s local storage. You can remove items or clear the list at any time. Your device backups may include the list.")
                    Text("Voice input is optional. The microphone is used only when you start dictation. The app uses Apple’s on-device speech recognition when supported. Otherwise, audio may be sent to Apple for transcription. The app doesn’t save recordings.")
                    Text("The developer doesn’t collect your groceries, audio, or analytics. There are no ads or trackers. Sharing sends a copy only to the destination you choose.")
                    Text("GitHub handles support requests under its own privacy policy. You can manage your posts there.")
                    Link("View policy on GitHub", destination: URL(string: "https://github.com/sebastienlato/GroceryList/blob/main/PRIVACY.md")!)
                    Link("Apple privacy policy", destination: URL(string: "https://www.apple.com/legal/privacy/")!)
                    Link("GitHub privacy statement", destination: URL(string: "https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement")!)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationTitle("Help & Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
        }
    }
}
