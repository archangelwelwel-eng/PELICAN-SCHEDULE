import SwiftUI
import WidgetKit

struct ContentView: View {
    private var type: String { ScheduleData.weekType(for: .now) }
    private var lessons: [Lesson] { ScheduleData.todayLessons() }
    private let days = ["", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.055, blue: 0.09).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("PELICAN").font(.caption.weight(.bold)).tracking(3).foregroundStyle(.cyan)
                                Text("Расписание").font(.largeTitle.bold()).foregroundStyle(.white)
                            }
                            Spacer()
                            Text(type.capitalized).font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 8)
                                .background(Color.cyan.opacity(0.16)).foregroundStyle(.cyan).clipShape(Capsule())
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide))).font(.title2.bold()).foregroundStyle(.white)
                            Text("2-я подгруппа · \(type) · неделя").font(.subheadline).foregroundStyle(.white.opacity(0.55))
                        }
                        if lessons.isEmpty {
                            ContentUnavailableView("Сегодня занятий нет", systemImage: "moon.stars", description: Text("Отдыхай. Завтра расписание обновится автоматически."))
                                .foregroundStyle(.white)
                        } else {
                            ForEach(lessons) { lesson in
                                VStack(alignment: .leading, spacing: 9) {
                                    HStack {
                                        Text("\(lesson.start) — \(lesson.end)").font(.subheadline.monospacedDigit().weight(.semibold)).foregroundStyle(.cyan)
                                        Spacer()
                                        Text(lesson.room).font(.caption.bold()).foregroundStyle(.white.opacity(0.75))
                                    }
                                    Text(lesson.name).font(.headline).foregroundStyle(.white)
                                    Text(lesson.teacher).font(.subheadline).foregroundStyle(.white.opacity(0.55))
                                }
                                .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.white.opacity(0.075)).clipShape(RoundedRectangle(cornerRadius: 18))
                            }
                        }
                        Text("Расписание перенесено со скриншотов сайта. Пустые ячейки не отображаются.").font(.caption2).foregroundStyle(.white.opacity(0.35))
                    }.padding(20)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}
