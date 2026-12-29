import SwiftUI
import WidgetKit
import AppIntents

struct DaysConfig: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Дата окончания"
    @Parameter(title: "Дата (если пусто, из подписи)")
    var date: Date?
}

struct Entry: TimelineEntry {
    let date: Date
    let end: Date?
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), end: Date().addingTimeInterval(7 * 86400))
    }
    func snapshot(for configuration: DaysConfig, in context: Context) async -> Entry {
        Entry(date: Date(), end: configuration.date ?? profileExpiry())
    }
    func timeline(for configuration: DaysConfig, in context: Context) async -> Timeline<Entry> {
        let end = configuration.date ?? profileExpiry()
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var entries = [Entry(date: Date(), end: end)]
        for i in 1...14 {
            if let day = cal.date(byAdding: .day, value: i, to: today) {
                entries.append(Entry(date: day, end: end))
            }
        }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct DaysView: View {
    let entry: Entry
    var body: some View {
        VStack(spacing: 4) {
            if let end = entry.end {
                let left = max(0, daysLeft(to: end, from: entry.date))
                Text("\(left)")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(left <= 2 ? .red : .primary)
                Text("дней до конца").font(.caption)
                Text(end.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2).foregroundStyle(.secondary)
            } else {
                Text("Задайте дату в настройках виджета")
                    .font(.caption).multilineTextAlignment(.center)
            }
        }
        .containerBackground(.background, for: .widget)
    }
}

@main
struct DaysWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "DaysWidget", intent: DaysConfig.self, provider: Provider()) {
            DaysView(entry: $0)
        }
        .configurationDisplayName("Дни до конца")
        .supportedFamilies([.systemSmall])
    }
}
