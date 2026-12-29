import SwiftUI

@main
struct DaysApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 12) {
                if let end = profileExpiry() {
                    Text("Осталось дней: \(max(0, daysLeft(to: end, from: Date())))")
                        .font(.title)
                    Text("до \(end.formatted(date: .long, time: .shortened))")
                } else {
                    Text("Дата в подписи не найдена")
                }
                Text("Добавьте виджет на экран «Домой». Дату можно задать вручную в настройках виджета.")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}
