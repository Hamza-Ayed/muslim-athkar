import WidgetKit
import SwiftUI

// MARK: - Period Logic

enum TimePeriod {
    case morning, midday, sunset, night

    static func current(for date: Date) -> TimePeriod {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<11: return .morning
        case 11..<16: return .midday
        case 16..<19: return .sunset
        default: return .night
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .morning:
            return LinearGradient(colors: [Color(hex: "4facfe"), Color(hex: "00f2fe")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .midday:
            return LinearGradient(colors: [Color(hex: "2980B9"), Color(hex: "6DD5FA")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .sunset:
            return LinearGradient(colors: [Color(hex: "f83600"), Color(hex: "fe8c00")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .night:
            return LinearGradient(colors: [Color(hex: "0f0c29"), Color(hex: "302b63"), Color(hex: "24243e")], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    var iconName: String {
        switch self {
        case .morning: return "sun.max.fill"
        case .midday: return "sun.horizon.fill"
        case .sunset: return "sunset.fill"
        case .night: return "moon.stars.fill"
        }
    }

    var textColor: Color {
        return .white
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

// MARK: - Timeline Provider

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), prayerName: "الفجر", prayerTime: Date().addingTimeInterval(3600))
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> ()) {
        let entry = loadEntry()
        // Refresh every hour or on app update
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func loadEntry() -> SimpleEntry {
        let userDefaults = UserDefaults(suiteName: "group.muslim.athkar")
        let name = userDefaults?.string(forKey: "next_prayer_name") ?? "الصلاة القادمة"
        let timestamp = Double(userDefaults?.integer(forKey: "next_prayer_timestamp") ?? 0)

        let time: Date
        if timestamp > 0 {
            time = Date(timeIntervalSince1970: timestamp / 1000.0)
        } else {
            time = Date().addingTimeInterval(1800)
        }

        return SimpleEntry(date: Date(), prayerName: name, prayerTime: time)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let prayerName: String
    let prayerTime: Date
}

// MARK: - Widget View

struct PrayerWidgetEntryView : View {
    var entry: Provider.Entry

    var period: TimePeriod {
        TimePeriod.current(for: entry.date)
    }
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: period.iconName)
                    .font(.system(size: 12, weight: .bold))
                    .symbolRenderingMode(.multicolor)
                Spacer()
                Text(entry.prayerName)
                    .font(.system(size: 12, weight: .black, design: .rounded))
            }
            .foregroundColor(period.textColor)

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(entry.prayerTime, style: .time)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundColor(period.textColor)

                HStack(spacing: 4) {
                    Text("متبقي")
                        .font(.system(size: 10, weight: .bold))
                    Text(entry.prayerTime, style: .timer)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                }
                .foregroundColor(period.textColor.opacity(0.9))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(period.textColor.opacity(0.15))
                .clipShape(Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding()
        .containerBackground(period.gradient, for: .widget)
    }
}

// MARK: - Configuration

struct PrayerWidget: Widget {
    let kind: String = "PrayerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            PrayerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("أوقات الصلاة")
        .description("ثيم ديناميكي يتغير تلقائياً مع الوقت.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
