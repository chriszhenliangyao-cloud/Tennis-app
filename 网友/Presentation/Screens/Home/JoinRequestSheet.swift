import SwiftUI

struct JoinRequestSheet: View {
    let post: MatchPost
    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    // 模拟的用户数据（实际应从 Firestore 获取）
    private var pendingUsers: [RequestUserInfo] {
        post.pendingRequestIds.map { userId in
            RequestUserInfo(
                id: userId,
                nickname: "球友\(userId.suffix(4))",
                ntrpLevel: Double.random(in: post.minLevel...post.maxLevel),
                avatarURL: nil
            )
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if pendingUsers.isEmpty {
                    emptyStateView
                } else {
                    requestListView
                }
            }
            .navigationTitle("待处理申请")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle.badge.questionmark")
                .font(.system(size: 60))
                .foregroundColor(.textTertiary)

            Text("暂无申请")
                .font(.headline)
                .foregroundColor(.textPrimary)

            Text("目前还没有人申请加入这场约球")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    // MARK: - Request List

    private var requestListView: some View {
        List {
            Section {
                ForEach(pendingUsers) { user in
                    RequestRow(
                        user: user,
                        spotsRemaining: post.spotsRemaining,
                        onApprove: {
                            Task {
                                let success = await viewModel.approveRequest(post, requestUserId: user.id)
                                if success && post.spotsRemaining <= 1 {
                                    // 如果这是最后一个名额，自动关闭sheet
                                    dismiss()
                                }
                            }
                        },
                        onReject: {
                            Task {
                                await viewModel.rejectRequest(post, requestUserId: user.id)
                            }
                        }
                    )
                }
            } header: {
                HStack {
                    Text("共 \(pendingUsers.count) 人申请")
                    Spacer()
                    Text("剩余 \(post.spotsRemaining) 个名额")
                        .foregroundColor(post.spotsRemaining > 0 ? .green : .orange)
                }
            }
        }
    }
}

// MARK: - Request User Info

struct RequestUserInfo: Identifiable {
    let id: String
    let nickname: String
    let ntrpLevel: Double
    let avatarURL: String?
}

// MARK: - Request Row

struct RequestRow: View {
    let user: RequestUserInfo
    let spotsRemaining: Int
    let onApprove: () -> Void
    let onReject: () -> Void

    @State private var isProcessing = false

    var body: some View {
        HStack(spacing: 12) {
            // 头像
            Circle()
                .fill(Color.accentColor.opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay(
                    Text(String(user.nickname.prefix(1)))
                        .font(.headline)
                        .foregroundColor(.accentColor)
                )

            // 用户信息
            VStack(alignment: .leading, spacing: 4) {
                Text(user.nickname)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)

                HStack(spacing: 4) {
                    NTRPBadge(level: user.ntrpLevel, size: .small)
                    Text(String(format: "NTRP %.1f", user.ntrpLevel))
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }

            Spacer()

            // 操作按钮
            if isProcessing {
                ProgressView()
                    .frame(width: 80)
            } else {
                HStack(spacing: 8) {
                    // 拒绝按钮
                    Button {
                        processAction(onReject)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.red)
                            .frame(width: 36, height: 36)
                            .background(Color.red.opacity(0.1))
                            .clipShape(Circle())
                    }

                    // 同意按钮
                    Button {
                        processAction(onApprove)
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(spotsRemaining > 0 ? Color.green : Color.gray)
                            .clipShape(Circle())
                    }
                    .disabled(spotsRemaining <= 0)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func processAction(_ action: @escaping () -> Void) {
        isProcessing = true
        action()
        // 延迟一下让动画效果更好
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isProcessing = false
        }
    }
}

// MARK: - Preview

#Preview {
    JoinRequestSheet(
        post: MatchPost(
            id: "preview",
            creatorId: "creator",
            creatorNickname: "网球达人",
            creatorAvatarURL: nil,
            creatorNTRP: 3.5,
            courtId: "court_1",
            courtName: "朝阳公园网球中心",
            courtAddress: "北京市朝阳区",
            latitude: 39.9,
            longitude: 116.4,
            matchType: .singles,
            playDate: Date(),
            startTime: Date(),
            duration: 120,
            minLevel: 3.0,
            maxLevel: 4.0,
            spotsTotal: 2,
            spotsFilled: 1,
            description: nil,
            courtFee: 200,
            isFeeShared: true,
            status: .open,
            participantIds: ["creator"],
            pendingRequestIds: ["user_1", "user_2", "user_3"],
            createdAt: Date(),
            updatedAt: Date()
        ),
        viewModel: HomeViewModel()
    )
}
