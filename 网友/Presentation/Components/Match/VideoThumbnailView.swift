import SwiftUI

/// 录像缩略图组件
struct VideoThumbnailView: View {
    let video: MatchVideo?
    let onPlay: (() -> Void)?
    let onDelete: (() -> Void)?

    init(
        video: MatchVideo?,
        onPlay: (() -> Void)? = nil,
        onDelete: (() -> Void)? = nil
    ) {
        self.video = video
        self.onPlay = onPlay
        self.onDelete = onDelete
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let video = video {
                // 有录像
                VStack(alignment: .leading, spacing: 8) {
                    // 录像信息
                    HStack {
                        Image(systemName: "video.fill")
                            .foregroundColor(.accentColor)

                        Text("已录制 \(video.durationString)")
                            .font(.subheadline)
                            .foregroundColor(.textPrimary)

                        Spacer()

                        Text(video.fileSizeString)
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                    }

                    // 缩略图预览
                    ZStack {
                        // 背景
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.black.opacity(0.8))
                            .frame(height: 120)

                        // 播放按钮
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .onTapGesture {
                        onPlay?()
                    }

                    // 操作按钮
                    HStack(spacing: 16) {
                        Button {
                            onPlay?()
                        } label: {
                            Label("播放", systemImage: "play.fill")
                                .font(.subheadline)
                        }

                        Spacer()

                        Button(role: .destructive) {
                            onDelete?()
                        } label: {
                            Label("删除", systemImage: "trash")
                                .font(.subheadline)
                        }
                    }
                }
            } else {
                // 无录像 - 显示导入选项
                NoVideoPlaceholder()
            }
        }
    }
}

/// 无录像占位视图
struct NoVideoPlaceholder: View {
    let onSelectFromLibrary: (() -> Void)?

    init(onSelectFromLibrary: (() -> Void)? = nil) {
        self.onSelectFromLibrary = onSelectFromLibrary
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "video.badge.plus")
                .font(.system(size: 32))
                .foregroundColor(.textTertiary)

            Text("暂无录像")
                .font(.subheadline)
                .foregroundColor(.textSecondary)

            if let onSelectFromLibrary = onSelectFromLibrary {
                Button {
                    onSelectFromLibrary()
                } label: {
                    Label("从相册选择", systemImage: "photo.on.rectangle")
                        .font(.subheadline)
                        .foregroundColor(.accentColor)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.accentColor.opacity(0.1))
                        .cornerRadius(8)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

/// 录像卡片（带标题）
struct VideoSection: View {
    let title: String
    let video: MatchVideo?
    let onPlay: (() -> Void)?
    let onDelete: (() -> Void)?
    let onImport: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.textPrimary)

            if let video = video {
                VideoThumbnailView(
                    video: video,
                    onPlay: onPlay,
                    onDelete: onDelete
                )
            } else {
                Button {
                    onImport?()
                } label: {
                    NoVideoPlaceholder()
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 24) {
        // 有录像
        VideoSection(
            title: "比赛录像",
            video: .preview,
            onPlay: { print("Play") },
            onDelete: { print("Delete") },
            onImport: nil
        )

        Divider()

        // 无录像
        VideoSection(
            title: "比赛录像",
            video: nil,
            onPlay: nil,
            onDelete: nil,
            onImport: { print("Import") }
        )
    }
    .padding()
}
