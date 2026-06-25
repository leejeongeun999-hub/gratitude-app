import SwiftUI
import SwiftData
import UIKit

struct PostSaveView: View {
    let entry: Entry
    let onDismiss: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Query private var allEntries: [Entry]

    @State private var didShowAd = false
    @State private var phase: Phase = .saved

    enum Phase { case saved, memory, done }

    private var thirtyDaysAgoEntry: Entry? {
        let key = DayService.thirtyDaysAgoString()
        return allEntries.first { $0.date == key }
    }

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()
                switch phase {
                case .saved:
                    savedView
                case .memory:
                    memoryView
                case .done:
                    EmptyView()
                }
                Spacer()
                continueButton
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 48)
        }
        .onAppear { advanceIfNeeded() }
    }

    private var savedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.green)
            Text("Saved")
                .font(.title2.weight(.semibold))
        }
    }

    private var memoryView: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("A month ago today, you wrote this:")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let mem = thirtyDaysAgoEntry,
               let q = QuestionBank.question(byId: mem.questionId) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(q.text)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                    Text(mem.answer)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
                .padding(16)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var continueButton: some View {
        Button(action: handleContinue) {
            Text("Continue")
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.primary)
                .foregroundStyle(Color(UIColor.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private func advanceIfNeeded() {
        if phase == .saved {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                if thirtyDaysAgoEntry != nil {
                    phase = .memory
                } else {
                    showAdThenDismiss()
                }
            }
        }
    }

    private func handleContinue() {
        if phase == .memory {
            showAdThenDismiss()
        } else {
            onDismiss()
        }
    }

    private func showAdThenDismiss() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first?.rootViewController else {
            onDismiss()
            return
        }
        phase = .done
        AdManager.shared.showAd(from: root) {
            onDismiss()
        }
    }
}
