import Foundation

/// 球场可用时间段
struct CourtTimeSlot: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let startTime: Date
    let endTime: Date
    let price: Int?  // 价格（元）
    let isAvailable: Bool
    let courtNumber: Int?  // 场地编号

    var durationMinutes: Int {
        return Int(endTime.timeIntervalSince(startTime) / 60)
    }

    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: startTime)
    }

    var fullTimeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let start = formatter.string(from: startTime)
        let end = formatter.string(from: endTime)
        return "\(start)-\(end)"
    }

    var priceString: String? {
        guard let price = price else { return nil }
        return "¥\(price)"
    }
}

/// 球场某日的可用情况
struct CourtAvailability: Identifiable, Codable, Equatable {
    let id: String
    let courtId: String
    let date: Date
    var availableSlots: [CourtTimeSlot]
    let lastChecked: Date

    var hasAvailability: Bool {
        return !availableSlots.isEmpty && availableSlots.contains { $0.isAvailable }
    }

    var availableCount: Int {
        return availableSlots.filter { $0.isAvailable }.count
    }

    /// 获取指定时长的可用时段
    func slots(forDuration minutes: Int) -> [CourtTimeSlot] {
        return availableSlots.filter { $0.isAvailable && $0.durationMinutes >= minutes }
    }

    var lastCheckedString: String {
        let interval = Date().timeIntervalSince(lastChecked)
        if interval < 60 {
            return "刚刚"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)分钟前"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)小时前"
        } else {
            let days = Int(interval / 86400)
            return "\(days)天前"
        }
    }
}

// MARK: - Preview Data

extension CourtTimeSlot {
    static func preview(hour: Int, available: Bool = true, price: Int = 150) -> CourtTimeSlot {
        let calendar = Calendar.current
        let today = Date()
        let startTime = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: today)!
        let endTime = calendar.date(byAdding: .hour, value: 1, to: startTime)!

        return CourtTimeSlot(
            id: UUID().uuidString,
            startTime: startTime,
            endTime: endTime,
            price: price,
            isAvailable: available,
            courtNumber: 1
        )
    }
}

extension CourtAvailability {
    static func preview(courtId: String, hasSlots: Bool = true) -> CourtAvailability {
        let slots: [CourtTimeSlot] = hasSlots ? [
            .preview(hour: 9, available: true, price: 150),
            .preview(hour: 10, available: false, price: 150),
            .preview(hour: 11, available: true, price: 150),
            .preview(hour: 14, available: true, price: 180),
            .preview(hour: 15, available: true, price: 180),
            .preview(hour: 16, available: false, price: 200),
            .preview(hour: 17, available: true, price: 200),
            .preview(hour: 18, available: true, price: 200),
        ] : []

        return CourtAvailability(
            id: UUID().uuidString,
            courtId: courtId,
            date: Date(),
            availableSlots: slots,
            lastChecked: Date().addingTimeInterval(-120) // 2分钟前
        )
    }

    static let previewEmpty = CourtAvailability(
        id: UUID().uuidString,
        courtId: "court_1",
        date: Date(),
        availableSlots: [],
        lastChecked: Date().addingTimeInterval(-240) // 4分钟前
    )
}
