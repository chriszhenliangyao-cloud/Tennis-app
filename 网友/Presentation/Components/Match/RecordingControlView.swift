import SwiftUI

/// 录像状态
enum RecordingState {
    case idle           // 未开始
    case recording      // 录制中
    case paused         // 已暂停

    var statusText: String {
        switch self {
        case .idle: return "准备录制"
        case .recording: return "正在录制..."
        case .paused: return "已暂停"
        }
    }
}

/// 录像控制组件
struct RecordingControlView: View {
    @Binding var state: RecordingState
    @Binding var elapsedTime: TimeInterval

    let onStart: () -> Void
    let onPause: () -> Void
    let onResume: () -> Void
    let onStop: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            // 时间显示
            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    if state == .recording {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 12, height: 12)
                    }

                    Text(timeString)
                        .font(.system(size: 48, weight: .light, design: .monospaced))
                        .foregroundColor(.textPrimary)
                }

                Text(state.statusText)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

            // 控制按钮
            HStack(spacing: 40) {
                switch state {
                case .idle:
                    // 开始按钮
                    RecordButton(
                        icon: "record.circle",
                        color: .red,
                        size: .large,
                        action: onStart
                    )

                case .recording:
                    // 暂停按钮
                    RecordButton(
                        icon: "pause.circle.fill",
                        color: .orange,
                        size: .medium,
                        action: onPause
                    )

                    // 停止按钮
                    RecordButton(
                        icon: "stop.circle.fill",
                        color: .red,
                        size: .large,
                        action: onStop
                    )

                case .paused:
                    // 继续按钮
                    RecordButton(
                        icon: "play.circle.fill",
                        color: .green,
                        size: .medium,
                        action: onResume
                    )

                    // 停止按钮
                    RecordButton(
                        icon: "stop.circle.fill",
                        color: .red,
                        size: .large,
                        action: onStop
                    )
                }
            }
        }
    }

    private var timeString: String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

/// 录像控制按钮
struct RecordButton: View {
    let icon: String
    let color: Color
    let size: ButtonSize
    let action: () -> Void

    enum ButtonSize {
        case small
        case medium
        case large

        var dimension: CGFloat {
            switch self {
            case .small: return 50
            case .medium: return 60
            case .large: return 80
            }
        }

        var iconSize: CGFloat {
            switch self {
            case .small: return 40
            case .medium: return 50
            case .large: return 70
            }
        }
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size.iconSize))
                .foregroundColor(color)
                .frame(width: size.dimension, height: size.dimension)
        }
    }
}

/// 录像提示信息
struct RecordingTipsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("录像提示", systemImage: "lightbulb")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.textPrimary)

            VStack(alignment: .leading, spacing: 8) {
                TipRow(text: "将手机固定在球场边，横屏录制效果更佳")
                TipRow(text: "确保光线充足，避免逆光")
                TipRow(text: "录像将保存在本地，可稍后上传")
            }

            Divider()

            Text("录像用途")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.textSecondary)

            VStack(alignment: .leading, spacing: 6) {
                UsageRow(icon: "brain", text: "AI 水平分析（即将上线）")
                UsageRow(icon: "eye", text: "个人技术回顾")
                UsageRow(icon: "square.and.arrow.up", text: "精彩时刻分享")
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

struct TipRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.green)

            Text(text)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
    }
}

struct UsageRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.accentColor)
                .frame(width: 16)

            Text(text)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 32) {
        RecordingControlPreviewWrapper()

        Divider()

        RecordingTipsView()
    }
    .padding()
}

struct RecordingControlPreviewWrapper: View {
    @State private var state: RecordingState = .idle
    @State private var elapsedTime: TimeInterval = 0

    var body: some View {
        VStack(spacing: 24) {
            Text("录像控制")
                .font(.headline)

            RecordingControlView(
                state: $state,
                elapsedTime: $elapsedTime,
                onStart: {
                    state = .recording
                    elapsedTime = 1935 // 32:15
                },
                onPause: { state = .paused },
                onResume: { state = .recording },
                onStop: { state = .idle }
            )

            // 状态切换按钮（测试用）
            HStack {
                Button("Idle") { state = .idle; elapsedTime = 0 }
                Button("Recording") { state = .recording; elapsedTime = 1935 }
                Button("Paused") { state = .paused; elapsedTime = 1935 }
            }
            .font(.caption)
        }
    }
}
