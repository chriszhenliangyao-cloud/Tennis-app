import SwiftUI
import MapKit

struct MatchPostDetailScreen: View {
    let postId: String
    @ObservedObject var viewModel: HomeViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var showJoinConfirmation = false
    @State private var showLeaveConfirmation = false
    @State private var showCancelConfirmation = false
    @State private var showCancelRequestConfirmation = false
    @State private var showManageRequests = false
    @State private var isProcessing = false

    private var post: MatchPost? {
        viewModel.getPost(by: postId)
    }

    private var currentUserId: String {
        appState.currentUser?.id ?? ""
    }

    private var currentUserLevel: Double {
        appState.currentUser?.ntrpLevel ?? 0
    }

    private var userStatus: MatchPost.UserStatus {
        post?.userStatus(for: currentUserId, userLevel: currentUserLevel) ?? .closed
    }

    var body: some View {
        Group {
            if let post = post {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Creator info
                        CreatorSection(post: post)

                        Divider()

                        // Match details
                        MatchDetailsSection(post: post)

                        Divider()

                        // Location
                        LocationSection(post: post)

                        Divider()

                        // Participants
                        ParticipantsSection(post: post)

                        // Description
                        if let description = post.description, !description.isEmpty {
                            Divider()
                            DescriptionSection(description: description)
                        }
                    }
                    .padding()
                }
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        Text("约球详情")
                            .font(.headline)
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    bottomActionView(for: post)
                }
                .confirmationDialog("确认参加", isPresented: $showJoinConfirmation, titleVisibility: .visible) {
                    Button("确认参加") {
                        joinPost(post)
                    }
                    Button("取消", role: .cancel) {}
                } message: {
                    Text("确定要申请参加这场约球吗？")
                }
                .confirmationDialog("退出约球", isPresented: $showLeaveConfirmation, titleVisibility: .visible) {
                    Button("确认退出", role: .destructive) {
                        leavePost(post)
                    }
                    Button("取消", role: .cancel) {}
                } message: {
                    Text("确定要退出这场约球吗？")
                }
                .confirmationDialog("取消申请", isPresented: $showCancelRequestConfirmation, titleVisibility: .visible) {
                    Button("确认取消", role: .destructive) {
                        cancelRequest(post)
                    }
                    Button("返回", role: .cancel) {}
                } message: {
                    Text("确定要取消申请吗？")
                }
                .confirmationDialog("取消约球", isPresented: $showCancelConfirmation, titleVisibility: .visible) {
                    Button("确认取消", role: .destructive) {
                        cancelPost(post)
                    }
                    Button("返回", role: .cancel) {}
                } message: {
                    Text("确定要取消这场约球吗？已报名的球友将收到通知。")
                }
                .sheet(isPresented: $showManageRequests) {
                    JoinRequestSheet(post: post, viewModel: viewModel)
                }
            } else {
                ContentUnavailableView(
                    "约球不存在",
                    systemImage: "exclamationmark.triangle",
                    description: Text("该约球可能已被删除")
                )
            }
        }
    }

    // MARK: - Bottom Action View

    @ViewBuilder
    private func bottomActionView(for post: MatchPost) -> some View {
        VStack(spacing: 8) {
            switch userStatus {
            case .creator:
                // 发起人：显示管理按钮
                creatorActionView(for: post)

            case .participant:
                // 已参加：显示已参加状态和退出按钮
                participantActionView()

            case .pending:
                // 已申请：显示等待确认状态
                pendingActionView()

            case .canJoin:
                // 可以参加：显示参加按钮
                joinActionView(for: post)

            case .levelNotMatch:
                // 水平不符合：显示提示
                levelNotMatchView(for: post)

            case .closed:
                // 已关闭：显示状态
                closedStatusView(for: post)
            }
        }
        .padding()
        .background(Color.backgroundPrimary)
    }

    // MARK: - Creator Actions

    @ViewBuilder
    private func creatorActionView(for post: MatchPost) -> some View {
        VStack(spacing: 12) {
            // 申请数量提示
            if !post.pendingRequestIds.isEmpty {
                HStack {
                    Image(systemName: "person.badge.plus")
                        .foregroundColor(.orange)
                    Text("有 \(post.pendingRequestIds.count) 个新申请待处理")
                        .font(.subheadline)
                        .foregroundColor(.orange)
                }
            }

            HStack(spacing: 12) {
                // 管理申请按钮
                Button {
                    showManageRequests = true
                } label: {
                    HStack {
                        Image(systemName: "person.2.badge.gearshape")
                        Text("管理")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.backgroundSecondary)
                    .foregroundColor(.accentColor)
                    .cornerRadius(12)
                }

                // 取消约球按钮
                Button {
                    showCancelConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "xmark.circle")
                        Text("取消约球")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.red.opacity(0.1))
                    .foregroundColor(.red)
                    .cornerRadius(12)
                }
            }
        }
    }

    // MARK: - Participant Actions

    @ViewBuilder
    private func participantActionView() -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("你已参加此约球")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

            Button {
                showLeaveConfirmation = true
            } label: {
                Text("退出约球")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.red.opacity(0.1))
                    .foregroundColor(.red)
                    .cornerRadius(12)
            }
            .disabled(isProcessing)
        }
    }

    // MARK: - Pending Actions

    @ViewBuilder
    private func pendingActionView() -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "clock.fill")
                    .foregroundColor(.orange)
                Text("已申请，等待发起人确认")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

            Button {
                showCancelRequestConfirmation = true
            } label: {
                Text("取消申请")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.backgroundSecondary)
                    .foregroundColor(.textPrimary)
                    .cornerRadius(12)
            }
            .disabled(isProcessing)
        }
    }

    // MARK: - Join Actions

    @ViewBuilder
    private func joinActionView(for post: MatchPost) -> some View {
        VStack(spacing: 8) {
            Text("还剩 \(post.spotsRemaining) 个名额")
                .font(.caption)
                .foregroundColor(.textSecondary)

            PrimaryButton(
                "我要参加",
                icon: "hand.raised.fill",
                isLoading: isProcessing
            ) {
                showJoinConfirmation = true
            }
        }
    }

    // MARK: - Level Not Match View

    @ViewBuilder
    private func levelNotMatchView(for post: MatchPost) -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                Text("水平要求：\(post.levelRangeString)，你当前：\(String(format: "%.1f", currentUserLevel))")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

            Button {} label: {
                Text("水平不符合要求")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.gray)
                    .cornerRadius(12)
            }
            .disabled(true)
        }
    }

    // MARK: - Closed Status View

    @ViewBuilder
    private func closedStatusView(for post: MatchPost) -> some View {
        HStack {
            Image(systemName: statusIcon(for: post.status))
                .foregroundColor(statusColor(for: post.status))
            Text(statusMessage(for: post.status))
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    private func statusIcon(for status: PostStatus) -> String {
        switch status {
        case .full: return "person.3.fill"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        default: return "info.circle.fill"
        }
    }

    private func statusColor(for status: PostStatus) -> Color {
        switch status {
        case .full: return .orange
        case .completed: return .green
        case .cancelled: return .red
        default: return .gray
        }
    }

    private func statusMessage(for status: PostStatus) -> String {
        switch status {
        case .full: return "名额已满"
        case .completed: return "约球已完成"
        case .cancelled: return "约球已取消"
        default: return "约球已关闭"
        }
    }

    // MARK: - Actions

    private func joinPost(_ post: MatchPost) {
        isProcessing = true
        Task {
            _ = await viewModel.joinPost(post, userId: currentUserId)
            isProcessing = false
        }
    }

    private func leavePost(_ post: MatchPost) {
        isProcessing = true
        Task {
            let success = await viewModel.leavePost(post, userId: currentUserId)
            isProcessing = false
            if success {
                dismiss()
            }
        }
    }

    private func cancelRequest(_ post: MatchPost) {
        isProcessing = true
        Task {
            _ = await viewModel.cancelRequest(post, userId: currentUserId)
            isProcessing = false
        }
    }

    private func cancelPost(_ post: MatchPost) {
        isProcessing = true
        Task {
            let success = await viewModel.cancelPost(post, userId: currentUserId)
            isProcessing = false
            if success {
                dismiss()
            }
        }
    }
}

// MARK: - Creator Section

struct CreatorSection: View {
    let post: MatchPost

    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(Color.accentColor.opacity(0.2))
                .frame(width: 56, height: 56)
                .overlay(
                    Text(String(post.creatorNickname.prefix(1)))
                        .font(.title2)
                        .foregroundColor(.accentColor)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(post.creatorNickname)
                    .font(.headline)

                HStack(spacing: 8) {
                    NTRPBadge(level: post.creatorNTRP, size: .small)
                    Text("发起人")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }

            Spacer()

            StatusBadge(status: post.status)
        }
    }
}

// MARK: - Match Details Section

struct MatchDetailsSection: View {
    let post: MatchPost

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("比赛信息")
                .font(.headline)

            // Match type
            DetailRow(
                icon: "sportscourt.fill",
                title: "类型",
                value: post.matchType.displayName
            )

            // Date
            DetailRow(
                icon: "calendar",
                title: "日期",
                value: post.dateString
            )

            // Time
            DetailRow(
                icon: "clock",
                title: "时间",
                value: post.timeString
            )

            // Duration
            DetailRow(
                icon: "timer",
                title: "时长",
                value: "\(post.duration)分钟"
            )

            // Level requirement
            DetailRow(
                icon: "chart.bar.fill",
                title: "水平要求",
                value: post.levelRangeString
            )

            // Fee
            if let feeString = post.feeString {
                DetailRow(
                    icon: "yensign.circle",
                    title: "费用",
                    value: feeString
                )
            }
        }
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(.accentColor)
                .frame(width: 24)

            Text(title)
                .font(.subheadline)
                .foregroundColor(.textSecondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

// MARK: - Location Section

struct LocationSection: View {
    let post: MatchPost

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("场地位置")
                .font(.headline)

            // Map preview
            Map(initialPosition: .region(MKCoordinateRegion(
                center: post.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            ))) {
                Marker(post.courtName, coordinate: post.coordinate)
            }
            .frame(height: 150)
            .cornerRadius(12)
            .allowsHitTesting(false)

            // Court info
            VStack(alignment: .leading, spacing: 4) {
                Text(post.courtName)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(post.courtAddress)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            // Action buttons
            HStack(spacing: 12) {
                Button {
                    openInMaps()
                } label: {
                    HStack {
                        Image(systemName: "map")
                        Text("导航")
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.backgroundSecondary)
                    .cornerRadius(8)
                }

                Button {
                    // TODO: Open court detail
                } label: {
                    HStack {
                        Image(systemName: "info.circle")
                        Text("场地详情")
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.backgroundSecondary)
                    .cornerRadius(8)
                }
            }
        }
    }

    private func openInMaps() {
        // 使用高德地图导航
        MapNavigationService.shared.navigateTo(
            coordinate: post.coordinate,
            name: post.courtName
        )
    }
}

// MARK: - Participants Section

struct ParticipantsSection: View {
    let post: MatchPost

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("参与者")
                    .font(.headline)

                Spacer()

                Text("\(post.spotsFilled)/\(post.spotsTotal)")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

            // Participant spots
            HStack(spacing: 12) {
                ForEach(0..<post.spotsTotal, id: \.self) { index in
                    if index < post.spotsFilled {
                        // Filled spot
                        VStack(spacing: 4) {
                            Circle()
                                .fill(Color.accentColor.opacity(0.2))
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.accentColor)
                                )

                            Text(index == 0 ? "发起人" : "球友\(index)")
                                .font(.caption2)
                                .foregroundColor(.textSecondary)
                        }
                    } else {
                        // Empty spot
                        VStack(spacing: 4) {
                            Circle()
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [5]))
                                .foregroundColor(.gray)
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Image(systemName: "plus")
                                        .foregroundColor(.gray)
                                )

                            Text("待加入")
                                .font(.caption2)
                                .foregroundColor(.textTertiary)
                        }
                    }
                }

                Spacer()
            }
        }
    }
}

// MARK: - Description Section

struct DescriptionSection: View {
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("备注")
                .font(.headline)

            Text(description)
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        MatchPostDetailScreen(
            postId: "preview_post_1",
            viewModel: HomeViewModel()
        )
        .environmentObject(AppState.preview)
    }
}
