import SwiftUI
import SwiftData

struct RecordListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Entry.date, order: .reverse) private var entries: [Entry]

    private var streak: Int { StreakService.consecutiveDays(entries: entries) }

    var body: some View {
        List {
            if entries.isEmpty {
                ContentUnavailableView(
                    "No entries yet",
                    systemImage: "square.and.pencil",
                    description: Text("Start writing today.")
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(entries) { entry in
                    NavigationLink {
                        RecordDetailView(entry: entry)
                    } label: {
                        EntryRowView(entry: entry)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Journal")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                        .fontWeight(.medium)
                }
            }
        }
        .safeAreaInset(edge: .top) {
            streakBanner
        }
    }

    private var streakBanner: some View {
        HStack(spacing: 16) {
            Label("\(entries.count) entries total", systemImage: "note.text")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Label("\(streak) day\(streak == 1 ? "" : "s") in a row", systemImage: "flame")
                .font(.subheadline)
                .foregroundStyle(streak > 0 ? .orange : .secondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }
}

struct EntryRowView: View {
    let entry: Entry

    private var question: Question? {
        QuestionBank.question(byId: entry.questionId)
    }

    private var dayNumber: Int? {
        question?.dayNumber
    }

    private var formattedDate: String {
        guard let date = DayService.date(from: entry.date) else { return entry.date }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(formattedDate)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if let day = dayNumber {
                    Text("Day \(day)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            if let q = question {
                Text(q.text)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(2)
            }
            Text(entry.answer)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}
