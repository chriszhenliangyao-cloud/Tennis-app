import SwiftUI

struct MatchCompleteScreen: View {
    let session: MatchSession
    @StateObject private var viewModel: MatchCompleteViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showVideoPlayer = false

    init(session: MatchSession) {
        self.session = session
        self._viewModel = StateObject(wrappedValue: MatchCompleteViewModel(session: session))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 比赛基本信息
                matchInfoSection

                Divider()

                // 录像区域
                videoSection

                Divider()

                // 比分记录
                scoreSection

                Divider()

                // 评价对手
                ratingSection

                // 提交按钮
                submitButton
            }
            .padding()
        }
        .background(Color.backgroundPrimary)
        .navigationTitle(viewModel.isNewMatch ? "记录比赛" : "比赛详情")
        .navigationBarTitleDisplayMode(.inline)
        .alert("提交成功", isPresented: $viewModel.showSuccessAlert) {
            Button("确定") {
                dismiss()
            }
        } message: {
            Text("比赛记录和评价已保存")
        }
        .alert("错误", isPresented: .init(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("确定", role: .cancel) { }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
        .sheet(isPresented: $showVideoPlayer) {
            if let video = viewModel.recordedVideo {
                VideoPlayerScreen(video: video, session: session)
            }
        }
    }

    // MARK: - Match Info Section

    private var matchInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 日期时间
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.accentColor)

                Text(session.formattedDate)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)

                Text(session.formattedTime)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

            // 球场
            HStack {
                Image(systemName: "mappin.circle")
                    .foregroundColor(.accentColor)

                Text(session.courtName)
                    .font(.subheadline)
                    .foregroundColor(.textPrimary)
            }

            // 对手信息
            HStack(spacing: 12) {
                // 对手头像
                Circle()
                    .fill(Color.backgroundSecondary)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.textTertiary)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(session.opponentName)
                        .font(.headline)
                        .foregroundColor(.textPrimary)

                    HStack(spacing: 8) {
                        Text("NTRP \(String(format: "%.1f", session.opponentLevel))")
                            .font(.caption)
                            .foregroundColor(.textSecondary)

                        Text(session.matchType.displayName)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.accentColor)
                            .cornerRadius(4)
                    }
                }

                Spacer()
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    // MARK: - Video Section

    private var videoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("比赛录像", systemImage: "video")
                .font(.headline)
                .foregroundColor(.textPrimary)

            if let video = viewModel.recordedVideo {
                // 已有录像
                VideoThumbnailView(
                    video: video,
                    onPlay: {
                        showVideoPlayer = true
                    },
                    onDelete: viewModel.isNewMatch ? {
                        viewModel.deleteVideo()
                    } : nil
                )
            } else {
                // 无录像
                NoVideoPlaceholder(
                    onSelectFromLibrary: viewModel.isNewMatch ? {
                        viewModel.selectVideoFromLibrary()
                    } : nil
                )
            }
        }
    }

    // MARK: - Score Section

    private var scoreSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("比分记录", systemImage: "sportscourt")
                .font(.headline)
                .foregroundColor(.textPrimary)

            if viewModel.isNewMatch {
                // 可编辑的比分输入
                ScoreInputView(
                    sets: $viewModel.sets,
                    isPractice: $viewModel.isPractice
                )
            } else {
                // 只读显示
                if let score = session.score {
                    Text(score)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.backgroundSecondary)
                        .cornerRadius(12)
                } else {
                    Text("无比分记录（练习）")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.backgroundSecondary)
                        .cornerRadius(12)
                }
            }
        }
    }

    // MARK: - Rating Section

    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("评价对手", systemImage: "star")
                .font(.headline)
                .foregroundColor(.textPrimary)

            // 对手信息
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.backgroundSecondary)
                    .frame(width: 36, height: 36)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                    )

                Text(session.opponentName)
                    .font(.subheadline)
                    .foregroundColor(.textPrimary)

                Text("NTRP \(String(format: "%.1f", session.opponentLevel))")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            // 评分项
            VStack(spacing: 16) {
                StarRatingView(
                    title: "水平符合度",
                    subtitle: "实际水平与标注是否相符",
                    rating: $viewModel.skillRating
                )

                StarRatingView(
                    title: "球品态度",
                    subtitle: "比赛中的态度和礼仪",
                    rating: $viewModel.sportsmanshipRating
                )

                StarRatingView(
                    title: "守时准时",
                    subtitle: "是否按时到场",
                    rating: $viewModel.punctualityRating
                )
            }
            .padding()
            .background(Color.backgroundSecondary)
            .cornerRadius(12)

            // 文字评价
            VStack(alignment: .leading, spacing: 8) {
                Text("一句话评价（选填）")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)

                TextField("打得很开心，下次再约！", text: $viewModel.comment, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.backgroundSecondary)
                    .cornerRadius(12)
                    .lineLimit(3...6)
            }
        }
    }

    // MARK: - Submit Button

    private var submitButton: some View {
        Button {
            Task {
                await viewModel.submit()
            }
        } label: {
            if viewModel.isSubmitting {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            } else {
                Text("提交")
                    .font(.headline)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(viewModel.canSubmit ? Color.accentColor : Color.gray)
        .foregroundColor(.white)
        .cornerRadius(12)
        .disabled(!viewModel.canSubmit || viewModel.isSubmitting)
        .padding(.top, 8)
    }
}

// MARK: - Preview

#Preview("新比赛") {
    NavigationStack {
        MatchCompleteScreen(session: .previewInProgress)
    }
}

#Preview("已完成") {
    NavigationStack {
        MatchCompleteScreen(session: .previewCompleted)
    }
}
