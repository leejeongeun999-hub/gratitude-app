import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var entries: [Entry]

    @State private var answerText = ""
    @State private var showPostSave = false
    @State private var savedEntry: Entry?

    private var today: String { DayService.todayString() }
    private var dayNumber: Int { DayService.currentDay() }
    private var question: Question? { QuestionBank.question(for: dayNumber) }
    private var todayEntry: Entry? { entries.first { $0.date == today } }
    private var alreadySaved: Bool { todayEntry != nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerView
                    questionView
                    inputView
                    saveButton
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        RecordListView()
                    } label: {
                        Image(systemName: "list.bullet")
                            .fontWeight(.medium)
                    }
                }
            }
        }
        .onAppear { loadTodayAnswer() }
        .fullScreenCover(isPresented: $showPostSave) {
            if let entry = savedEntry {
                PostSaveView(entry: entry) {
                    showPostSave = false
                }
            }
        }
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Day \(dayNumber)")
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
            Text(formattedDate())
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var questionView: some View {
        Text(question?.text ?? "")
            .font(.title3)
            .fontWeight(.medium)
            .lineSpacing(6)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inputView: some View {
        ZStack(alignment: .topLeading) {
            if answerText.isEmpty && !alreadySaved {
                Text("Write something...")
                    .foregroundStyle(.tertiary)
                    .padding(.top, 12)
                    .padding(.leading, 4)
            }
            TextEditor(text: alreadySaved ? .constant(answerText) : $answerText)
                .frame(minHeight: 160)
                .scrollContentBackground(.hidden)
                .disabled(alreadySaved)
                .opacity(alreadySaved ? 0.7 : 1)
        }
        .padding(12)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var saveButton: some View {
        Button(action: saveEntry) {
            Text(alreadySaved ? "Already written for today" : "Save")
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(alreadySaved ? Color(.systemGray4) : Color.primary)
                .foregroundStyle(alreadySaved ? Color.secondary : Color(UIColor.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(alreadySaved || answerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    private func loadTodayAnswer() {
        answerText = todayEntry?.answer ?? ""
    }

    private func saveEntry() {
        guard let q = question else { return }
        let trimmed = answerText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let entry: Entry
        if let existing = todayEntry {
            existing.answer = trimmed
            existing.savedAt = Date()
            entry = existing
        } else {
            let newEntry = Entry(date: today, questionId: q.id, answer: trimmed)
            modelContext.insert(newEntry)
            entry = newEntry
        }

        try? modelContext.save()
        savedEntry = entry
        showPostSave = true
    }

    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: Date())
    }
}
