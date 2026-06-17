import SwiftUI

struct DurationSelector: View {
    @Binding var selectedDuration: Int  // 分钟
    let options: [Int]

    init(selectedDuration: Binding<Int>, options: [Int] = [60, 120]) {
        self._selectedDuration = selectedDuration
        self.options = options
    }

    var body: some View {
        HStack(spacing: 12) {
            ForEach(options, id: \.self) { duration in
                DurationOption(
                    duration: duration,
                    isSelected: selectedDuration == duration
                ) {
                    selectedDuration = duration
                }
            }
        }
        .padding(.horizontal)
    }
}

struct DurationOption: View {
    let duration: Int
    let isSelected: Bool
    let action: () -> Void

    private var displayText: String {
        if duration >= 60 {
            let hours = duration / 60
            return "\(hours)小时"
        } else {
            return "\(duration)分钟"
        }
    }

    var body: some View {
        Button(action: action) {
            Text(displayText)
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundColor(isSelected ? .white : .textPrimary)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color.accentColor : Color.backgroundSecondary)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        DurationSelector(selectedDuration: .constant(60))
        DurationSelector(selectedDuration: .constant(120))
        DurationSelector(selectedDuration: .constant(90), options: [60, 90, 120])
    }
    .padding()
    .background(Color.backgroundPrimary)
}
