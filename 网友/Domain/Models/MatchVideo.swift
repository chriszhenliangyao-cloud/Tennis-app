import Foundation

/// AI 分析状态
enum AIAnalysisStatus: String, Codable {
    case notStarted     // 未开始
    case pending        // 等待分析
    case processing     // 分析中
    case completed      // 已完成
    case failed         // 分析失败

    var displayName: String {
        switch self {
        case .notStarted: return "未分析"
        case .pending: return "等待分析"
        case .processing: return "分析中"
        case .completed: return "已完成"
        case .failed: return "分析失败"
        }
    }
}

/// 比赛录像
struct MatchVideo: Identifiable, Codable, Equatable {
    let id: String
    let matchRecordId: String       // 关联比赛记录
    let userId: String              // 上传者 ID

    var localURL: URL?              // 本地文件路径
    var remoteURL: String?          // 云端存储 URL（上传后）
    var thumbnailURL: String?       // 缩略图 URL

    var duration: TimeInterval      // 视频时长（秒）
    var fileSize: Int64             // 文件大小（字节）

    var isUploaded: Bool            // 是否已上传云端
    var aiAnalysisStatus: AIAnalysisStatus  // AI 分析状态

    let createdAt: Date

    // MARK: - Computed Properties

    /// 视频时长格式化字符串
    var durationString: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    /// 文件大小格式化字符串
    var fileSizeString: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: fileSize)
    }

    /// 是否有可用视频
    var hasVideo: Bool {
        return localURL != nil || remoteURL != nil
    }
}

// MARK: - Factory Method

extension MatchVideo {
    static func create(
        matchRecordId: String,
        userId: String,
        localURL: URL? = nil,
        duration: TimeInterval = 0,
        fileSize: Int64 = 0
    ) -> MatchVideo {
        return MatchVideo(
            id: UUID().uuidString,
            matchRecordId: matchRecordId,
            userId: userId,
            localURL: localURL,
            remoteURL: nil,
            thumbnailURL: nil,
            duration: duration,
            fileSize: fileSize,
            isUploaded: false,
            aiAnalysisStatus: .notStarted,
            createdAt: Date()
        )
    }
}

// MARK: - Preview Data

extension MatchVideo {
    static let preview = MatchVideo(
        id: "video_1",
        matchRecordId: "record_1",
        userId: "user_1",
        localURL: nil,
        remoteURL: "https://example.com/video.mp4",
        thumbnailURL: "https://example.com/thumbnail.jpg",
        duration: 5025, // 1:23:45
        fileSize: 1024 * 1024 * 500, // 500 MB
        isUploaded: true,
        aiAnalysisStatus: .notStarted,
        createdAt: Date()
    )
}
