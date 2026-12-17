import WidgetKit
import SwiftUI

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let weekType: String
    let lessons: [Lesson]
}

struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        ScheduleEntry(date: .now, weekType: "числитель", lessons: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        completion(ScheduleEntry(date: .now, weekType: ScheduleData.weekType(for: .now), lessons: ScheduleData.todayLessons()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let now = Date()
        let entry = ScheduleEntry(date: now, weekType: ScheduleData.weekType(for: now), lessons: ScheduleData.todayLessons())
        let next = Calendar.current.nextDate(after: now, matching: DateComponents(hour: 0, minute: 5), matchingPolicy: .nextTime) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct ScheduleWidgetView: View {
    let entry: ScheduleEntry

    private func minutes(_ time: String) -> Int {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return 0 }
        return parts[0] * 60 + parts[1]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("PELICAN").font(.caption2.bold()).tracking(2)
                Spacer()
                Text(entry.weekType).font(.caption2).foregroundStyle(.cyan)
            }
            let currentMinutes = Calendar.current.component(.hour, from: .now) * 60 + Calendar.current.component(.minute, from: .now)
            if let next = entry.lessons.first(where: { minutes($0.end) > currentMinutes }) ?? entry.lessons.first {
                Text(next.start).font(.caption.monospacedDigit()).foregroundStyle(.cyan)
                Text(next.name).font(.headline).lineLimit(2)
                Text("Ауд. \(next.room)").font(.caption2).foregroundStyle(.secondary)
            } else {
                Text("Сегодня занятий нет").font(.headline)
            }
            Spacer(minLength: 0)
            Text("2-я подгруппа").font(.caption2).foregroundStyle(.secondary)
        }
        .padding()
        .containerBackground(.background, for: .widget)
    }
}

@main
struct PelicanScheduleWidget: Widget {
    let kind = "PelicanScheduleWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ScheduleProvider()) { entry in
            ScheduleWidgetView(entry: entry)
        }
        .configurationDisplayName("PELICAN Schedule")
        .description("Сегодняшние занятия и ближайшая пара.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
