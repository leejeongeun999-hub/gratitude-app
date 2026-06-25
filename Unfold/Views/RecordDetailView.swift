import SwiftUI

struct RecordDetailView: View {
    let entry: Entry

    private var question: Question? {
        QuestionBank.question(byId: entry.questionId)
    }

    private var formattedDate: String {
        guard let date = DayService.date(from: entry.date) else { return entry.date }
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(formattedDate)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let q = question {
                        HStack(spacing: 8) {
                            Text("Day \(q.dayNumber)")
                                .font(.caption.weight(.semibold))
                            Text("·")
                            Text(q.category)
                                .font(.caption)
                        }
                        .foregroundStyle(.secondary)
                    }
                }

                if let q = question {
                    Text(q.text)
                        .font(.title3.weight(.medium))
                        .lineSpacing(4)
                }

                Divider()

                Text(entry.answer)
                    .font(.body)
                    .lineSpacing(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
