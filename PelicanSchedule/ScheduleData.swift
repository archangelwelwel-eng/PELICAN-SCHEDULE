import Foundation

struct Lesson: Codable, Identifiable, Hashable {
    let dateKey: String
    let weekType: String
    let start: String
    let end: String
    let name: String
    let teacher: String
    let room: String

    var id: String { "\(dateKey)|\(start)|\(name)|\(room)" }
}

enum ScheduleData {
    static let group = "ЕГ-ХЭ_Об261"
    private static let pageURL = URL(string: "https://rsp-vspu.online/group/")!
    private static let cacheKey = "pelican.schedule.cache.v1"
    private static let updatedKey = "pelican.schedule.updated.v1"

    enum FetchError: LocalizedError {
        case badResponse
        case emptySchedule

        var errorDescription: String? {
            switch self {
            case .badResponse:
                return "Сайт расписания не ответил. Проверь интернет и попробуй ещё раз."
            case .emptySchedule:
                return "На странице не нашлась таблица расписания. Возможно, сайт изменил формат."
            }
        }
    }

    static func fetchAll() async throws -> [Lesson] {
        var components = URLComponents(url: pageURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "group", value: group)]
        var request = URLRequest(url: components.url!)
        request.timeoutInterval = 20
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200,
              let html = String(data: data, encoding: .utf8) else {
            throw FetchError.badResponse
        }

        let lessons = parse(html)
        guard !lessons.isEmpty else { throw FetchError.emptySchedule }
        save(lessons)
        return lessons
    }

    static func cachedLessons() -> [Lesson] {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let lessons = try? JSONDecoder().decode([Lesson].self, from: data) else { return [] }
        return lessons
    }

    static func save(_ lessons: [Lesson]) {
        guard let data = try? JSONEncoder().encode(lessons) else { return }
        UserDefaults.standard.set(data, forKey: cacheKey)
        UserDefaults.standard.set(Date(), forKey: updatedKey)
    }

    static var lastUpdated: Date? {
        UserDefaults.standard.object(forKey: updatedKey) as? Date
    }

    static func lessons(for date: Date, from lessons: [Lesson]) -> [Lesson] {
        let key = dateKey(for: date)
        return lessons.filter { $0.dateKey == key }.sorted { $0.start < $1.start }
    }

    static func weekType(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "Europe/Moscow")
        formatter.dateFormat = "dd-MM-yyyy"
        let anchor = formatter.date(from: "14-12-2026") ?? date
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Moscow")!
        let days = calendar.dateComponents([.day], from: anchor, to: calendar.startOfDay(for: date)).day ?? 0
        let weeks = Int(floor(Double(days) / 7.0))
        return weeks % 2 == 0 ? "знаменатель" : "числитель"
    }

    static func dateKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "Europe/Moscow")
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter.string(from: date)
    }

    static func dateTime(dateKey: String, time: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "Europe/Moscow")
        formatter.dateFormat = "dd-MM-yyyy HH:mm"
        return formatter.date(from: "\(dateKey) \(time)")
    }

    private static func parse(_ html: String) -> [Lesson] {
        let rows = matches(pattern: #"(?is)<tr\b[^>]*>(.*?)</tr>"#, in: html)
        let cellPattern = #"(?is)<t[dh]\b[^>]*>(.*?)</t[dh]>"#
        let datePattern = #"^\d{2}-\d{2}-\d{4}$"#
        let timePattern = #"^\d{2}:\d{2}\s*[-–—]\s*\d{2}:\d{2}$"#
        var currentDate: String?
        var currentWeekType = ""
        var result: [Lesson] = []

        for row in rows {
            let cells = matches(pattern: cellPattern, in: row).map(cleanHTML)
            guard !cells.isEmpty else { continue }

            if let date = cells.first(where: { $0.range(of: datePattern, options: .regularExpression) != nil }) {
                currentDate = date
            }
            if let week = cells.first(where: {
                let value = $0.lowercased()
                return value.contains("числитель") || value.contains("знаменатель")
            }) {
                currentWeekType = week.lowercased()
            }

            guard let date = currentDate,
                  let timeIndex = cells.firstIndex(where: { $0.range(of: timePattern, options: .regularExpression) != nil }) else {
                continue
            }

            let timeText = cells[timeIndex].replacingOccurrences(of: " ", with: "")
            let normalizedTime = timeText.replacingOccurrences(of: "–", with: "-").replacingOccurrences(of: "—", with: "-")
            let timeParts = normalizedTime.split(separator: "-").map(String.init)
            guard timeParts.count == 2 else { continue }

            // The public page has two lesson columns. This app is for subgroup 2.
            let subgroup2Index = timeIndex + 2
            guard subgroup2Index < cells.count else { continue }
            let lessonText = cells[subgroup2Index]
            guard !lessonText.isEmpty else { continue }

            let parts = lessonText.components(separatedBy: " - ").map {
                $0.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            result.append(Lesson(
                dateKey: date,
                weekType: currentWeekType.isEmpty ? weekType(for: dateTime(dateKey: date, time: "12:00") ?? .now) : currentWeekType,
                start: timeParts[0],
                end: timeParts[1],
                name: parts.first ?? lessonText,
                teacher: parts.count > 1 ? parts[1] : "",
                room: parts.count > 2 ? parts[2] : ""
            ))
        }

        let byID = Dictionary(result.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return byID.values.sorted {
            let first = dateTime(dateKey: $0.dateKey, time: $0.start) ?? .distantFuture
            let second = dateTime(dateKey: $1.dateKey, time: $1.start) ?? .distantFuture
            return first < second
        }
    }

    private static func matches(pattern: String, in text: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let source = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: source.length)).compactMap { match in
            guard match.numberOfRanges > 1 else { return nil }
            return source.substring(with: match.range(at: 1))
        }
    }

    private static func cleanHTML(_ value: String) -> String {
        var text = value.replacingOccurrences(of: #"(?is)<(script|style)\b[^>]*>.*?</\1>"#, with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?is)<br\s*/?>"#, with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?is)<[^>]+>"#, with: " ", options: .regularExpression)
        let entities = [
            "&nbsp;": " ", "&#160;": " ", "&#39;": "'", "&quot;": "\"",
            "&amp;": "&", "&lt;": "<", "&gt;": ">"
        ]
        for (entity, replacement) in entities {
            text = text.replacingOccurrences(of: entity, with: replacement)
        }
        return text.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
