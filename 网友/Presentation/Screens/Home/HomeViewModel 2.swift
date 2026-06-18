import Foundation
import SwiftUI

@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var posts: [MatchPost] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    // Filters
    @Published var selectedMatchType: MatchType?
    @Published var minLevel: Double?
    @Published var maxLevel: Double?
    @Published var maxDistance: Int = 20

    // MARK: - Computed Properties

    var filteredPosts: [MatchPost] {
        var result = posts

        if let matchType = selectedMatchType {
            result = result.filter { $0.matchType == matchType }
        }

        if let minLevel = minLevel {
            result = result.filter { $0.maxLevel >= minLevel }
        }

        if let maxLevel = maxLevel {
            result = result.filter { $0.minLevel <= maxLevel }
        }

        return result
    }

    // MARK: - Load Methods

    func loadPosts() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        do {
            // TODO: Fetch from Firestore
            // For now, use preview data
            try await Task.sleep(nanoseconds: 500_000_000)
            posts = MatchPost.previewList
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "加载失败，请重试"
        }
    }

    func refresh() async {
        await loadPosts()
    }

    // MARK: - Filter Methods

    func resetFilters() {
        selectedMatchType = nil
        minLevel = nil
        maxLevel = nil
        maxDistance = 20
    }

    // MARK: - Join Methods

    /// 申请加入约球
    func joinPost(_ post: MatchPost, userId: String) async -> Bool {
        // TODO: 实际调用 Firestore 添加申请
        do {
            try await Task.sleep(nanoseconds: 1_000_000_000)

            // 更新本地数据
            if let index = posts.firstIndex(where: { $0.id == post.id }) {
                var updatedPost = posts[index]
                updatedPost.pendingRequestIds.append(userId)
                updatedPost.updatedAt = Date()
                posts[index] = updatedPost
            }

            successMessage = "已提交申请，等待发起人确认"
            return true
        } catch {
            errorMessage = "申请失败，请重试"
            return false
        }
    }

    /// 取消申请
    func cancelRequest(_ post: MatchPost, userId: String) async -> Bool {
        do {
            try await Task.sleep(nanoseconds: 500_000_000)

            // 更新本地数据
            if let index = posts.firstIndex(where: { $0.id == post.id }) {
                var updatedPost = posts[index]
                updatedPost.pendingRequestIds.removeAll { $0 == userId }
                updatedPost.updatedAt = Date()
                posts[index] = updatedPost
            }

            successMessage = "已取消申请"
            return true
        } catch {
            errorMessage = "取消失败，请重试"
            return false
        }
    }

    /// 退出已参加的约球
    func leavePost(_ post: MatchPost, userId: String) async -> Bool {
        // 发起人不能退出
        guard post.creatorId != userId else {
            errorMessage = "发起人不能退出，请取消约球"
            return false
        }

        do {
            try await Task.sleep(nanoseconds: 500_000_000)

            // 更新本地数据
            if let index = posts.firstIndex(where: { $0.id == post.id }) {
                var updatedPost = posts[index]
                updatedPost.participantIds.removeAll { $0 == userId }
                updatedPost.spotsFilled = max(1, updatedPost.spotsFilled - 1)
                updatedPost.status = .open
                updatedPost.updatedAt = Date()
                posts[index] = updatedPost
            }

            successMessage = "已退出约球"
            return true
        } catch {
            errorMessage = "退出失败，请重试"
            return false
        }
    }

    // MARK: - Creator Management Methods

    /// 同意申请
    func approveRequest(_ post: MatchPost, requestUserId: String) async -> Bool {
        do {
            try await Task.sleep(nanoseconds: 500_000_000)

            // 更新本地数据
            if let index = posts.firstIndex(where: { $0.id == post.id }) {
                var updatedPost = posts[index]
                updatedPost.pendingRequestIds.removeAll { $0 == requestUserId }
                updatedPost.participantIds.append(requestUserId)
                updatedPost.spotsFilled += 1
                if updatedPost.spotsFilled >= updatedPost.spotsTotal {
                    updatedPost.status = .full
                }
                updatedPost.updatedAt = Date()
                posts[index] = updatedPost
            }

            successMessage = "已同意申请"
            return true
        } catch {
            errorMessage = "操作失败，请重试"
            return false
        }
    }

    /// 拒绝申请
    func rejectRequest(_ post: MatchPost, requestUserId: String) async -> Bool {
        do {
            try await Task.sleep(nanoseconds: 500_000_000)

            // 更新本地数据
            if let index = posts.firstIndex(where: { $0.id == post.id }) {
                var updatedPost = posts[index]
                updatedPost.pendingRequestIds.removeAll { $0 == requestUserId }
                updatedPost.updatedAt = Date()
                posts[index] = updatedPost
            }

            successMessage = "已拒绝申请"
            return true
        } catch {
            errorMessage = "操作失败，请重试"
            return false
        }
    }

    /// 取消约球
    func cancelPost(_ post: MatchPost, userId: String) async -> Bool {
        // 只有发起人能取消
        guard post.creatorId == userId else {
            errorMessage = "只有发起人可以取消约球"
            return false
        }

        do {
            try await Task.sleep(nanoseconds: 500_000_000)

            // 更新本地数据
            if let index = posts.firstIndex(where: { $0.id == post.id }) {
                var updatedPost = posts[index]
                updatedPost.status = .cancelled
                updatedPost.updatedAt = Date()
                posts[index] = updatedPost
            }

            successMessage = "已取消约球"
            return true
        } catch {
            errorMessage = "取消失败，请重试"
            return false
        }
    }

    // MARK: - Helper Methods

    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }

    func getPost(by id: String) -> MatchPost? {
        return posts.first { $0.id == id }
    }
}
