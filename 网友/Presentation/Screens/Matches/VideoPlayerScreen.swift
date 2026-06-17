import SwiftUI
import AVKit

struct VideoPlayerScreen: View {
    let video: MatchVideo
    let session: MatchSession

    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?
    @State private var showShareSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 视频播放区域
                videoPlayerSection

                // 比赛信息
                matchInfoSection

                // AI 分析（即将上线）
                aiAnalysisSection

                Spacer()
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("比赛录像")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .onAppear {
                setupPlayer()
            }
            .onDisappear {
                player?.pause()
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [video.localURL as Any])
            }
        }
    }

    // MARK: - Video Player Section

    private var videoPlayerSection: some View {
        ZStack {
            Color.black

            if let player = player {
                VideoPlayer(player: player)
            } else {
                // 占位视图
                VStack(spacing: 16) {
                    Image(systemName: "play.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.5))

                    Text("加载中...")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .aspectRatio(16/9, contentMode: .fit)
    }

    // MARK: - Match Info Section

    private var matchInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 日期和对手
            HStack {
                Text(session.formattedDate)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)

                Text("vs \(session.opponentName)")
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                Spacer()
            }

            // 球场和类型
            HStack {
                Image(systemName: "mappin.circle")
                    .font(.caption)
                    .foregroundColor(.textTertiary)

                Text(session.courtName)
                    .font(.caption)
                    .foregroundColor(.textSecondary)

                Text("·")
                    .foregroundColor(.textTertiary)

                Text(session.matchType.displayName)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            // 比分
            if let score = session.score {
                HStack {
                    Text("比分：")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)

                    Text(score)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                }
            }

            // 录像信息
            HStack {
                Label(formatDuration(video.duration), systemImage: "clock")
                    .font(.caption)
                    .foregroundColor(.textTertiary)

                Text("·")
                    .foregroundColor(.textTertiary)

                Label(formatFileSize(video.fileSize), systemImage: "doc")
                    .font(.caption)
                    .foregroundColor(.textTertiary)

                Spacer()

                // 上传状态
                if video.isUploaded {
                    Label("已上传", systemImage: "checkmark.icloud")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    Label("本地存储", systemImage: "iphone")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                }
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
    }

    // MARK: - AI Analysis Section

    private var aiAnalysisSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("AI 分析", systemImage: "brain")
                .font(.headline)
                .foregroundColor(.textPrimary)

            VStack(alignment: .leading, spacing: 16) {
                // AI 分析状态
                aiStatusView

                Divider()

                // 功能介绍
                VStack(alignment: .leading, spacing: 12) {
                    Text("即将上线功能")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)

                    AIFeatureRow(icon: "figure.tennis", text: "击球技术评估")
                    AIFeatureRow(icon: "arrow.up.and.down.and.arrow.left.and.right", text: "移动能力分析")
                    AIFeatureRow(icon: "lightbulb", text: "战术建议")
                    AIFeatureRow(icon: "chart.line.uptrend.xyaxis", text: "水平评估与验证")
                }
            }
            .padding()
            .background(Color.backgroundSecondary)
            .cornerRadius(12)
        }
        .padding()
    }

    @ViewBuilder
    private var aiStatusView: some View {
        switch video.aiAnalysisStatus {
        case .notStarted:
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.orange)
                Text("敬请期待！")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

        case .pending:
            HStack {
                ProgressView()
                    .scaleEffect(0.8)
                Text("等待分析...")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

        case .processing:
            HStack {
                ProgressView()
                    .scaleEffect(0.8)
                Text("正在分析中...")
                    .font(.subheadline)
                    .foregroundColor(.accentColor)
            }

        case .completed:
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("分析完成")
                    .font(.subheadline)
                    .foregroundColor(.green)
            }

        case .failed:
            HStack {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(.red)
                Text("分析失败，请重试")
                    .font(.subheadline)
                    .foregroundColor(.red)
            }
        }
    }

    // MARK: - Helper Methods

    private func setupPlayer() {
        if let url = video.localURL {
            player = AVPlayer(url: url)
        } else if let urlString = video.remoteURL, let url = URL(string: urlString) {
            player = AVPlayer(url: url)
        }
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%02d:%02d", minutes, secs)
        }
    }

    private func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}

// MARK: - AI Feature Row

struct AIFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(.accentColor)
                .frame(width: 24)

            Text(text)
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    VideoPlayerScreen(
        video: MatchVideo.preview,
        session: .previewCompleted
    )
}
