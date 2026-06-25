import WidgetKit
import SwiftUI

struct UnfoldWidgetEntry: TimelineEntry {
    let date: Date
    let dayNumber: Int
    let questionText: String
}

struct UnfoldProvider: TimelineProvider {
    func placeholder(in context: Context) -> UnfoldWidgetEntry {
        UnfoldWidgetEntry(date: Date(), dayNumber: 1, questionText: "What's one thing you're grateful for today?")
    }

    func getSnapshot(in context: Context, completion: @escaping (UnfoldWidgetEntry) -> Void) {
        completion(entry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UnfoldWidgetEntry>) -> Void) {
        let current = entry()
        let calendar = Calendar.current
        let midnight = calendar.nextDate(after: Date(), matching: DateComponents(hour: 0, minute: 0), matchingPolicy: .nextTime) ?? Date().addingTimeInterval(86400)
        let timeline = Timeline(entries: [current], policy: .after(midnight))
        completion(timeline)
    }

    private func entry() -> UnfoldWidgetEntry {
        let day = currentDay()
        let question = QuestionBank.question(for: day)
        return UnfoldWidgetEntry(date: Date(), dayNumber: day, questionText: question?.text ?? "")
    }

    private func currentDay() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let stored = UserDefaults.standard.object(forKey: "firstLaunchDate") as? Date else {
            return 1
        }
        let first = calendar.startOfDay(for: stored)
        let elapsed = calendar.dateComponents([.day], from: first, to: today).day ?? 0
        return (elapsed % QuestionBank.all.count) + 1
    }
}

// 잠금화면 위젯 (작은 크기)
struct UnfoldLockScreenView: View {
    var entry: UnfoldWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Day \(entry.dayNumber)")
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
            Text(entry.questionText)
                .font(.caption2)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }
}

// 홈화면 위젯 (중간 크기)
struct UnfoldHomeView: View {
    var entry: UnfoldWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Day \(entry.dayNumber)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Unfold")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.tertiary)
            }
            Text(entry.questionText)
                .font(.body.weight(.medium))
                .lineSpacing(4)
                .lineLimit(4)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }
}

struct UnfoldWidgetView: View {
    @Environment(\.widgetFamily) var family
    var entry: UnfoldWidgetEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            UnfoldLockScreenView(entry: entry)
        default:
            UnfoldHomeView(entry: entry)
        }
    }
}

@main
struct UnfoldWidget: Widget {
    let kind = "UnfoldWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: UnfoldProvider()) { entry in
            UnfoldWidgetView(entry: entry)
        }
        .configurationDisplayName("Unfold")
        .description("Today's reflection question.")
        .supportedFamilies([.accessoryRectangular, .systemSmall, .systemMedium])
    }
}
