import Foundation

struct Lesson: Codable, Identifiable {
    var id: String { "\(weekday)-\(weekType)-\(start)-\(name)" }
    let weekday: Int // Monday = 1
    let weekType: String // "числитель" or "знаменатель"
    let start: String
    let end: String
    let name: String
    let teacher: String
    let room: String
}

enum ScheduleData {
    static let anchor = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 14))!
    // Screenshot dates establish Dec 14–20 as denominator, Dec 21–27 as numerator.
    static func weekType(for date: Date) -> String {
        let days = Calendar.current.dateComponents([.day], from: anchor, to: Calendar.current.startOfDay(for: date)).day ?? 0
        let weeks = Int(floor(Double(days) / 7.0))
        return weeks % 2 == 0 ? "знаменатель" : "числитель"
    }

    static let lessons: [Lesson] = [
        // DENOMINATOR — second subgroup, extracted from supplied screenshots
        .init(weekday:1,weekType:"знаменатель",start:"09:00",end:"10:35",name:"Зоология (лаб.)",teacher:"Чурсина М.А.",room:"329"),
        .init(weekday:1,weekType:"знаменатель",start:"10:45",end:"12:20",name:"Общая и неорганическая химия (л.)",teacher:"Звонарева Е.А.",room:"314"),
        .init(weekday:1,weekType:"знаменатель",start:"12:40",end:"14:15",name:"Зоология (л.)",teacher:"Чурсина М.А.",room:"327"),
        .init(weekday:1,weekType:"знаменатель",start:"14:40",end:"16:15",name:"Введение в профессию (л.)",teacher:"Казарцева С.Н.",room:"324"),

        .init(weekday:2,weekType:"знаменатель",start:"09:00",end:"10:35",name:"Элективные курсы по физической культуре и спорту (пр.)",teacher:"Андронов С.А.",room:"с.3.1 (4)"),
        .init(weekday:2,weekType:"знаменатель",start:"10:45",end:"12:20",name:"Решение химических задач (пр.)",teacher:"Звонарева Е.А.",room:"328"),
        .init(weekday:2,weekType:"знаменатель",start:"12:40",end:"14:15",name:"Общая и неорганическая химия (пр.)",teacher:"Звонарева Е.А.",room:"229"),
        .init(weekday:2,weekType:"знаменатель",start:"14:40",end:"16:15",name:"Общая и неорганическая химия (лаб.)",teacher:"Звонарева Е.А.",room:"229"),
        .init(weekday:2,weekType:"знаменатель",start:"16:25",end:"18:00",name:"Иностранный язык",teacher:"Косаренко С.В.",room:"3-201"),

        .init(weekday:4,weekType:"знаменатель",start:"10:45",end:"12:20",name:"Технологии цифрового образования (пр.)",teacher:"Хахалева Н.Н.",room:"4-203"),
        .init(weekday:4,weekType:"знаменатель",start:"12:40",end:"14:15",name:"Технологии цифрового образования (пр.)",teacher:"Хахалева Н.Н.",room:"4-203"),
        .init(weekday:4,weekType:"знаменатель",start:"14:40",end:"16:15",name:"Иностранный язык (пр.)",teacher:"Мякушкина О.В.",room:"4-521"),

        .init(weekday:5,weekType:"знаменатель",start:"10:45",end:"12:20",name:"Речевые практики (пр.)",teacher:"Рогова Е.Е.",room:"3-413"),
        .init(weekday:5,weekType:"знаменатель",start:"12:40",end:"14:15",name:"Основы российской государственности (пр.)",teacher:"Никишин С.В.",room:"328"),
        .init(weekday:5,weekType:"знаменатель",start:"14:40",end:"16:15",name:"Основы российской государственности (л.)",teacher:"Никишин С.В.",room:"410"),
        .init(weekday:5,weekType:"знаменатель",start:"16:25",end:"18:00",name:"История России (пр.)",teacher:"Талтынова Е.В.",room:"328"),

        .init(weekday:6,weekType:"знаменатель",start:"10:45",end:"12:20",name:"Физическая культура и спорт (л.)",teacher:"Королев А.С.",room:"208"),
        .init(weekday:6,weekType:"знаменатель",start:"12:40",end:"14:15",name:"Технологии цифрового образования (пр.)",teacher:"Хахалева Н.Н.",room:"428"),
        .init(weekday:6,weekType:"знаменатель",start:"14:40",end:"16:15",name:"Технологии цифрового образования (пр.)",teacher:"Хахалева Н.Н.",room:"428"),

        // NUMERATOR — second subgroup, extracted from supplied screenshots
        .init(weekday:1,weekType:"числитель",start:"09:00",end:"10:35",name:"Ботаника (лаб.)",teacher:"Дрожжина В.Н.",room:"309"),
        .init(weekday:1,weekType:"числитель",start:"10:45",end:"12:20",name:"История России (л.)",teacher:"Малютина Т.П.",room:"208"),
        .init(weekday:1,weekType:"числитель",start:"12:40",end:"14:15",name:"Зоология (л.)",teacher:"Чурсина М.А.",room:"327"),
        .init(weekday:1,weekType:"числитель",start:"14:40",end:"16:15",name:"Введение в профессию (пр.)",teacher:"Казарцева С.Н.",room:"324"),

        .init(weekday:2,weekType:"числитель",start:"09:00",end:"10:35",name:"Элективные курсы по физической культуре и спорту (пр.)",teacher:"Андронов С.А.",room:"с.3.1 (4)"),
        .init(weekday:2,weekType:"числитель",start:"10:45",end:"12:20",name:"Решение химических задач (пр.)",teacher:"Звонарева Е.А.",room:"328"),
        .init(weekday:2,weekType:"числитель",start:"12:40",end:"14:15",name:"Основы медицинских знаний (пр.)",teacher:"Пешкова И.А.",room:"131"),
        .init(weekday:2,weekType:"числитель",start:"14:40",end:"16:15",name:"Основы медицинских знаний (л.)",teacher:"Корденко А.Н.",room:"410"),

        .init(weekday:3,weekType:"числитель",start:"12:40",end:"14:15",name:"Общая и неорганическая химия (л.)",teacher:"Звонарева Е.А.",room:"328"),
        .init(weekday:3,weekType:"числитель",start:"14:40",end:"16:15",name:"Ботаника (л.)",teacher:"Дрожжина В.Н.",room:"309"),

        .init(weekday:4,weekType:"числитель",start:"10:45",end:"12:20",name:"Технологии цифрового образования (пр.)",teacher:"Хахалева Н.Н.",room:"4-203"),
        .init(weekday:4,weekType:"числитель",start:"12:40",end:"14:15",name:"Речевые практики (пр.)",teacher:"Рогова Е.Е.",room:"3-413"),
        .init(weekday:4,weekType:"числитель",start:"14:40",end:"16:15",name:"Иностранный язык (пр.)",teacher:"Мякушкина О.В.",room:"4-519"),

        .init(weekday:5,weekType:"числитель",start:"14:40",end:"16:15",name:"Основы российской государственности (пр.)",teacher:"Никишин С.В.",room:"128"),
        .init(weekday:5,weekType:"числитель",start:"16:25",end:"18:00",name:"Возрастная анатомия, физиология и культура здоровья (л.)",teacher:"Соколова Н.В.",room:"208"),

        .init(weekday:6,weekType:"числитель",start:"09:00",end:"10:35",name:"Иностранный язык",teacher:"Косаренко С.В.",room:"3-201"),
        .init(weekday:6,weekType:"числитель",start:"10:45",end:"12:20",name:"Физическая культура и спорт (л.)",teacher:"Королев А.С.",room:"4-518"),
        .init(weekday:6,weekType:"числитель",start:"14:40",end:"16:15",name:"Возрастная анатомия, физиология и культура здоровья (пр.)",teacher:"Юдина В.С.",room:"132")
    ]

    static func todayLessons(at date: Date = .now) -> [Lesson] {
        let weekday = Calendar.current.component(.weekday, from: date)
        let mondayIndex = weekday == 1 ? 7 : weekday - 1
        let type = weekType(for: date)
        return lessons.filter { $0.weekday == mondayIndex && $0.weekType == type }.sorted { $0.start < $1.start }
    }
}
