import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var lessons = ScheduleData.lessons(for: .now, from: ScheduleData.cachedLessons())
    @State private var isRefreshing = false
    @State private var refreshError: String?

    private var type: String {
        lessons.first?.weekType ?? ScheduleData.weekType(for: .now)
    }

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
                            Button {
                                Task { await refresh() }
                            } label: {
                                if isRefreshing {
                                    ProgressView().tint(.cyan)
                                } else {
                                    Image(systemName: "arrow.clockwise").font(.title3.bold()).foregroundStyle(.cyan)
                                }
                            }
                            .disabled(isRefreshing)
                            .accessibilityLabel("Обновить расписание")
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                                .font(.title2.bold()).foregroundStyle(.white)
                            Text("2-я подгруппа · \(type) · неделя")
                                .font(.subheadline).foregroundStyle(.white.opacity(0.55))
                        }

                        if lessons.isEmpty {
                            ContentUnavailableView(
                                refreshError == nil ? "Сегодня занятий нет" : "Не удалось загрузить",
                                systemImage: refreshError == nil ? "moon.stars" : "wifi.exclamationmark",
                                description: Text(refreshError ?? "В расписании на сегодня занятий нет.")
                            )
                            .foregroundStyle(.white)
                        } else {
                            ForEach(lessons) { lesson in
                                VStack(alignment: .leading, spacing: 9) {
                                    HStack {
                                        Text("\(lesson.start) — \(lesson.end)")
                                            .font(.subheadline.monospacedDigit().weight(.semibold)).foregroundStyle(.cyan)
                                        Spacer()
                                        Text(lesson.room.isEmpty ? "" : "Ауд. \(lesson.room)")
                                            .font(.caption.bold()).foregroundStyle(.white.opacity(0.75))
                                    }
                                    Text(lesson.name).font(.headline).foregroundStyle(.white)
                                    if !lesson.teacher.isEmpty {
                                        Text(lesson.teacher).font(.subheadline).foregroundStyle(.white.opacity(0.55))
                                    }
                                }
                                .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.white.opacity(0.075)).clipShape(RoundedRectangle(cornerRadius: 18))
                            }
                        }

                        if let updated = ScheduleData.lastUpdated {
                            Text("Обновлено: \(updated.formatted(date: .omitted, time: .shortened))")
                                .font(.caption2).foregroundStyle(.white.opacity(0.4))
                        }
                        if let refreshError {
                            Text("Показаны сохранённые данные. \(refreshError)")
                                .font(.caption2).foregroundStyle(.orange.opacity(0.85))
                        }
                    }
                    .padding(20)
                }
                .refreshable { await refresh() }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .task { await refresh() }
    }

    @MainActor
    private func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            let all = try await ScheduleData.fetchAll()
            lessons = ScheduleData.lessons(for: .now, from: all)
            refreshError = nil
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            lessons = ScheduleData.lessons(for: .now, from: ScheduleData.cachedLessons())
            refreshError = error.localizedDescription
        }
    }
}
