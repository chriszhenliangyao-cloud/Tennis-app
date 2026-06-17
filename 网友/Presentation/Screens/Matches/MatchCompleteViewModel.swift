import SwiftUI

@MainActor
class MatchCompleteViewModel: ObservableObject {
    // MARK: - Published Properties

    // 比赛信息
    let session: MatchSession

    // 比分输入
    @Published var sets: [SetScoreInput] = [SetScoreInput()]
    @Published var isPractice: Bool = false

    // 评价输入
    @Published var skillRating: Int = 0
    @Published var sportsmanshipRating: Int = 0
    @Published var punctualityRating: Int = 0
    @Published var comment: String = ""

    // 录像
    @Published var recordedVideo: MatchVideo?
    @Published var showVideoPicker: Bool = false
    @Published var showVideoPlayer: Bool = false

    // 状态
    @Published var isSubmitting: Bool = false
    @Published var showSuccessAlert: Bool = false
    @Published var errorMessage: String?

    // MARK: - Computed Properties

    var canSubmit: Bool {
        // 必须有评价（如果不是练习模式）
        if !isPractice {
            guard skillRating > 0 && sportsmanshipRating > 0 && punctualityRating > 0 else {
                return false
            }
        }
        return true
    }

    var scoreDisplayString: String {
        if isPractice {
            return "练习（不记录比分）"
        }
        return sets.map { $0.displayString }.joined(separator: " ")
    }

    var isNewMatch: Bool {
        return session.status == .inProgress
    }

    // MARK: - Initialization

    init(session: MatchSession) {
        self.session = session

        // 如果是已完成的比赛，加载已有数据
        if session.status == .completed || session.status == .needsAction {
            loadExistingData()
        }
    }

    // MARK: - Methods

    func loadExistingData() {
        // TODO: 从服务器加载已有的比分和评价数据
        // 模拟已有比分
        if let score = session.score {
            // 将比分字符串解析为 SetScoreInput
            // 这里简化处理
        }
    }

    func selectVideoFromLibrary() {
        showVideoPicker = true
    }

    func deleteVideo() {
        recordedVideo = nil
    }

    func playVideo() {
        if recordedVideo != nil {
            showVideoPlayer = true
        }
    }

    func submit() async {
        guard canSubmit else { return }

        isSubmitting = true
        errorMessage = nil

        do {
            // 1. 创建比赛记录
            if !isPractice {
                let matchScore = MatchScore(sets: sets.map { $0.toSetScore(isTeam1: true) })
                // TODO: 调用 API 保存比分
            }

            // 2. 提交评价
            let rating = PlayerRating(
                id: UUID().uuidString,
                matchRecordId: session.id,
                raterId: "current_user_id", // TODO: 获取当前用户 ID
                ratedUserId: session.opponentId,
                skillAccuracy: skillRating,
                sportsmanship: sportsmanshipRating,
                punctuality: punctualityRating,
                comment: comment.isEmpty ? nil : comment,
                createdAt: Date()
            )
            // TODO: 调用 API 保存评价

            // 3. 上传录像（如果有）
            if let video = recordedVideo {
                // TODO: 上传录像到服务器
            }

            // 模拟网络延迟
            try await Task.sleep(nanoseconds: 1_000_000_000)

            isSubmitting = false
            showSuccessAlert = true

        } catch {
            isSubmitting = false
            errorMessage = "提交失败，请重试"
        }
    }
}

// MARK: - Preview Helper

extension MatchCompleteViewModel {
    static var preview: MatchCompleteViewModel {
        let viewModel = MatchCompleteViewModel(session: .previewCompleted)
        viewModel.sets = [
            SetScoreInput(myGames: 6, opponentGames: 4),
            SetScoreInput(myGames: 7, opponentGames: 6, myTiebreakPoints: 7, opponentTiebreakPoints: 5)
        ]
        viewModel.skillRating = 4
        viewModel.sportsmanshipRating = 5
        viewModel.punctualityRating = 5
        viewModel.comment = "打得很开心！"
        return viewModel
    }
}
