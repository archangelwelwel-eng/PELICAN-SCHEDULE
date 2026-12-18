import WidgetKit
import SwiftUI

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let weekType: String
    let lessons: [Lesson]
}

struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        ScheduleEntry(date: .now, weekType: ScheduleData.weekType(for: .now), lessons: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        Task {
            let now = Date()
            let lessons = (try? await ScheduleData.fetchAll()) ?? ScheduleData.cachedLessons()
            completion(ScheduleEntry(
                date: now,
                weekType: lessons.first(where: { $0.dateKey == ScheduleData.dateKey(for: now) })?.weekType ?? ScheduleData.weekType(for: now),
                lessons: ScheduleData.lessons(for: now, from: lessons)
            ))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        Task {
            let now = Date()
            let all = (try? await ScheduleData.fetchAll()) ?? ScheduleData.cachedLessons()
            let today = ScheduleData.lessons(for: now, from: all)
            let type = today.first?.weekType ?? ScheduleData.weekType(for: now)

            let transitions = today
                .flatMap { [ScheduleData.dateTime(dateKey: $0.dateKey, time: $0.start),
                            ScheduleData.dateTime(dateKey: $0.dateKey, time: $0.end)] }
                .compactMap { $0 }
                .filter { $0 > now }
                .sorted()

            var entryDates = [now]
            for date in transitions where entryDates.last.map({ date.timeIntervalSince($0) > 30 }) ?? true {
                entryDates.append(date)
            }

            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = TimeZone(identifier: "Europe/Moscow")!
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now.addingTimeInterval(86400)
            let nextRefresh = calendar.date(bySettingHour: 0, minute: 5, second: 0, of: tomorrow) ?? tomorrow

            let entries = entryDates.map { ScheduleEntry(date: $0, weekType: type, lessons: today) }
            completion(Timeline(entries: entries, policy: .after(nextRefresh)))
        }
    }
}

struct ScheduleWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ScheduleEntry

    private func minutes(_ time: String) -> Int {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return 0 }
        return parts[0] * 60 + parts[1]
    }

    private var nextLesson: Lesson? {
        let currentMinutes = Calendar.current.component(.hour, from: entry.date) * 60
            + Calendar.current.component(.minute, from: entry.date)
        return entry.lessons.first { minutes($0.end) > currentMinutes }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("PELICAN").font(.caption2.bold()).tracking(2)
                Spacer()
                Text(entry.weekType).font(.caption2).foregroundStyle(.cyan)
            }
            if let nextLesson {
                Text(nextLesson.start).font(.caption.monospacedDigit()).foregroundStyle(.cyan)
                Text(nextLesson.name).font(.headline).lineLimit(2)
                Text(nextLesson.room.isEmpty ? "2-я подгруппа" : "Ауд. \(nextLesson.room)")
                    .font(.caption2).foregroundStyle(.secondary)
            } else {
                Text("Сегодня занятий больше нет").font(.headline).lineLimit(2)
            }

            if family != .systemSmall && !entry.lessons.isEmpty {
                Divider()
                ForEach(entry.lessons.prefix(family == .systemLarge ? 5 : 3)) { lesson in
                    HStack(spacing: 6) {
                        Text(lesson.start).monospacedDigit().foregroundStyle(.cyan)
                        Text(lesson.name).lineLimit(1)
                    }
                    .font(.caption2)
                }
            }
            Spacer(minLength: 0)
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
        .description("Ближайшая пара и расписание на сегодня.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
