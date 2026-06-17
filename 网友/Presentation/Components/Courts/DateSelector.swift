import SwiftUI

struct DateSelector: View {
    @Binding var selectedDate: Date
    let dateRange: [Date]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(dateRange, id: \.self) { date in
                    DateCell(
                        date: date,
                        isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate)
                    ) {
                        selectedDate = date
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct DateCell: View {
    let date: Date
    let isSelected: Bool
    let action: () -> Void

    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    private var dayOfWeek: String {
        if isToday {
            return "今天"
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private var monthAbbrev: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月"
        return formatter.string(from: date)
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(dayOfWeek)
                    .font(.caption)
                    .fontWeight(isToday ? .semibold : .regular)

                Text(dayNumber)
                    .font(.title2)
                    .fontWeight(.bold)

                Text(monthAbbrev)
                    .font(.caption2)
            }
            .frame(width: 56, height: 80)
            .foregroundColor(isSelected ? .white : (isToday ? .accentColor : .textPrimary))
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.accentColor : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isToday && !isSelected ? Color.accentColor : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Helper

extension DateSelector {
    /// 生成从今天开始的日期范围
    static func generateDateRange(days: Int = 7) -> [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<days).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }
}

// MARK: - Preview

#Preview {
    VStack {
        DateSelector(
            selectedDate: .constant(Date()),
            dateRange: DateSelector.generateDateRange()
        )
    }
    .padding(.vertical)
    .background(Color.backgroundPrimary)
}
