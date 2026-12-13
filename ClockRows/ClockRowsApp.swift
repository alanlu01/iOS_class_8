import SwiftUI

@main
struct ClockRowsApp: App {
    var body: some Scene {
        WindowGroup {
            WorldClock().preferredColorScheme(.dark).tint(.orange)
        }
    }
}

struct City: Identifiable {
    let name: String
    let id: String

    static let catalog = [
        ("台北", "Asia/Taipei"), ("東京", "Asia/Tokyo"),
        ("倫敦", "Europe/London"), ("紐約", "America/New_York"),
        ("洛杉磯", "America/Los_Angeles"), ("巴黎", "Europe/Paris"),
        ("雪梨", "Australia/Sydney"), ("新德里", "Asia/Kolkata"),
        ("杜拜", "Asia/Dubai"), ("首爾", "Asia/Seoul"),
        ("新加坡", "Asia/Singapore"), ("柏林", "Europe/Berlin"),
        ("曼谷", "Asia/Bangkok"), ("芝加哥", "America/Chicago"),
        ("奧克蘭", "Pacific/Auckland"), ("檀香山", "Pacific/Honolulu")
    ].map { City(name: $0.0, id: $0.1) }

    func relativeTime(at date: Date, zone: TimeZone) -> String {
        let minutes = (zone.secondsFromGMT(for: date) - TimeZone.current.secondsFromGMT(for: date)) / 60
        let calendar = Calendar.current
        let shifted = date.addingTimeInterval(Double(minutes * 60))
        let day = calendar.isDate(date, inSameDayAs: shifted) ? "今天" : minutes < 0 ? "昨天" : "明天"
        let sign = minutes == 0 ? "" : minutes > 0 ? "+" : "-"
        let remainder = abs(minutes) % 60
        return "\(day)，\(sign)\(abs(minutes) / 60) 小時" + (remainder == 0 ? "" : " \(remainder) 分鐘")
    }
}

struct ClockRow: View {
    let city: City
    let date: Date

    var body: some View {
        let zone = TimeZone(identifier: city.id)!
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(city.relativeTime(at: date, zone: zone))
                    .font(.subheadline).foregroundStyle(.secondary)
                Text(city.name).font(.system(size: 32, weight: .light))
            }
            Spacer(minLength: 4)
            Text(date, format: .dateTime.hour().minute())
                .environment(\.timeZone, zone)
                .environment(\.locale, Locale(identifier: "en_GB"))
                .font(.system(size: 78, weight: .thin))
                .monospacedDigit()
        }
        .lineLimit(1).minimumScaleFactor(0.55)
        .frame(minHeight: 105)
        .accessibilityElement(children: .combine)
    }
}

struct WorldClock: View {
    @State private var cities = Array(City.catalog.prefix(12))
    @State private var editing = false
    @State private var adding = false
    @State private var query = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                TimelineView(.everyMinute) { tick in
                    VStack(spacing: 0) {
                        Divider()
                        ForEach(cities) { city in
                            HStack {
                                if editing {
                                    Button {
                                        withAnimation { cities.removeAll { $0.id == city.id } }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2).foregroundStyle(.red)
                                    }.accessibilityLabel("移除" + city.name)
                                }
                                ClockRow(city: city, date: tick.date)
                            }
                            Divider()
                        }
                    }.padding(.horizontal)
                }
            }
            .navigationTitle("世界時鐘")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(editing ? "完成" : "編輯") { withAnimation { editing.toggle() } }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("加入城市", systemImage: "plus") {
                        query = ""
                        adding = true
                    }.disabled(cities.count == City.catalog.count)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack {
                    ForEach(["世界時鐘", "鬧鐘", "碼錶", "計時器"], id: \.self) { name in
                        let symbol = ["世界時鐘":"globe", "鬧鐘":"alarm.fill", "碼錶":"stopwatch.fill"]
                        VStack(spacing: 4) {
                            Image(systemName: symbol[name] ?? "timer").font(.title2)
                            Text(name).font(.caption2)
                        }.foregroundStyle(name == "世界時鐘" ? Color.orange : Color.gray)
                            .frame(maxWidth: .infinity)
                    }
                }.padding(.vertical, 7).background(.bar)
            }
            .sheet(isPresented: $adding) {
                NavigationStack {
                    List(City.catalog.filter { city in
                        !cities.contains { $0.id == city.id } && (query.isEmpty || city.name.contains(query))
                    }) { city in
                        Button(city.name) {
                            cities.append(city)
                            adding = false
                        }.foregroundStyle(.primary)
                    }
                    .searchable(text: $query, prompt: "搜尋城市")
                    .navigationTitle("選擇城市")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { Button("取消") { adding = false } }
                }
            }
        }
    }
}

#Preview { WorldClock().preferredColorScheme(.dark).tint(.orange) }
