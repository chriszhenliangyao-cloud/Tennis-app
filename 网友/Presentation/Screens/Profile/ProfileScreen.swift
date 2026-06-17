import SwiftUI

struct ProfileScreen: View {
    @EnvironmentObject var appState: AppState
    @State private var showEditProfile = false
    @State private var showSettings = false
    @State private var showMyPosts = false
    @State private var showMatchHistory = false
    @State private var showRatings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile header
                    if let user = appState.currentUser {
                        ProfileHeader(user: user)

                        // 四格统计卡片
                        ProfileStatsRow(
                            matches: user.totalMatches,
                            wins: user.wins,
                            winRate: user.winRatePercentage,
                            avgRating: user.avgSkillRating > 0 ? user.avgSkillRating : nil
                        )

                        // 球友评价汇总卡片
                        RatingsSummaryCard(
                            avgRating: user.avgSkillRating,
                            totalRatings: user.totalRatingsReceived,
                            skillAccuracy: user.avgSkillRating,
                            sportsmanship: user.avgSportsmanship,
                            punctuality: user.avgPunctuality,
                            latestComment: nil,  // TODO: 从评价列表获取
                            latestCommenter: nil,
                            latestCommentDate: nil,
                            onTapMore: {
                                showRatings = true
                            }
                        )

                        // Menu sections
                        MenuSection(title: "我的约球") {
                            MenuRow(icon: "tennisball", title: "我的约球", badge: nil) {
                                showMyPosts = true
                            }
                        }

                        MenuSection(title: "水平数据") {
                            MenuRow(icon: "chart.line.uptrend.xyaxis", title: "ELO 趋势", badge: nil) {
                                // TODO: Navigate to ELO trend
                            }
                            MenuRow(icon: "trophy", title: "比赛记录", badge: nil) {
                                showMatchHistory = true
                            }
                        }

                        MenuSection(title: "更多") {
                            MenuRow(icon: "gearshape", title: "设置", badge: nil) {
                                showSettings = true
                            }
                            MenuRow(icon: "questionmark.circle", title: "帮助与反馈", badge: nil) {
                                // TODO: Open help
                            }
                            MenuRow(icon: "info.circle", title: "关于", badge: nil) {
                                // TODO: Open about
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("我的")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEditProfile = true
                    } label: {
                        Image(systemName: "pencil")
                    }
                }
            }
            .sheet(isPresented: $showEditProfile) {
                if let user = appState.currentUser {
                    EditProfileScreen(user: user)
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsScreen()
            }
            .sheet(isPresented: $showMyPosts) {
                if let user = appState.currentUser {
                    MyPostsScreen(currentUserId: user.id)
                }
            }
            .sheet(isPresented: $showMatchHistory) {
                if let user = appState.currentUser {
                    MatchHistoryScreen(currentUserId: user.id)
                }
            }
            .sheet(isPresented: $showRatings) {
                if let user = appState.currentUser {
                    RatingsScreen(userId: user.id)
                }
            }
        }
    }
}

// MARK: - Profile Header

struct ProfileHeader: View {
    let user: User

    var body: some View {
        VStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(Color.accentColor.opacity(0.2))
                .frame(width: 80, height: 80)
                .overlay(
                    Text(String(user.nickname.prefix(1)))
                        .font(.largeTitle)
                        .foregroundColor(.accentColor)
                )

            // Name and verified badge
            HStack(spacing: 4) {
                Text(user.nickname)
                    .font(.title2)
                    .fontWeight(.bold)

                if user.isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.blue)
                }
            }

            // Level and info badges
            HStack(spacing: 8) {
                NTRPBadge(level: user.ntrpLevel, size: .medium)

                // 惯用手
                Text(user.preferredHand.displayName)
                    .font(.caption)
                    .foregroundColor(.textSecondary)

                // 打法风格
                if let style = user.playStyle {
                    Text("·")
                        .foregroundColor(.textTertiary)
                    Text(style.displayName)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                // 球龄
                if let years = user.yearsPlaying, years > 0 {
                    Text("·")
                        .foregroundColor(.textTertiary)
                    Text("\(years)年球龄")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }

            // Bio
            if let bio = user.bio, !bio.isEmpty {
                HStack {
                    Image(systemName: "quote.opening")
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                    Text(bio)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                    Image(systemName: "quote.closing")
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Stats Card

struct StatsCard: View {
    let user: User

    var body: some View {
        HStack(spacing: 0) {
            StatBox(value: "\(user.totalMatches)", label: "比赛")
            Divider().frame(height: 40)
            StatBox(value: "\(user.wins)", label: "胜场")
            Divider().frame(height: 40)
            StatBox(value: user.winRatePercentage, label: "胜率")
            Divider().frame(height: 40)
            StatBox(value: "\(user.eloRating)", label: "ELO")
        }
        .padding(.vertical, 16)
        .background(Color.backgroundSecondary)
        .cornerRadius(16)
    }
}

struct StatBox: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Menu Section

struct MenuSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .background(Color.backgroundSecondary)
            .cornerRadius(12)
        }
    }
}

struct MenuRow: View {
    let icon: String
    let title: String
    let badge: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundColor(.accentColor)
                    .frame(width: 24)

                Text(title)
                    .font(.body)
                    .foregroundColor(.textPrimary)

                Spacer()

                if let badge = badge {
                    Text(badge)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .cornerRadius(10)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .padding()
        }
    }
}

// MARK: - Edit Profile Screen

struct EditProfileScreen: View {
    let user: User
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppState

    @State private var nickname: String
    @State private var bio: String
    @State private var playStyle: PlayStyle?
    @State private var preferredHand: Hand
    @State private var yearsPlaying: Int?

    init(user: User) {
        self.user = user
        _nickname = State(initialValue: user.nickname)
        _bio = State(initialValue: user.bio ?? "")
        _playStyle = State(initialValue: user.playStyle)
        _preferredHand = State(initialValue: user.preferredHand)
        _yearsPlaying = State(initialValue: user.yearsPlaying)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("昵称", text: $nickname)

                    TextField("个人简介", text: $bio, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section("打球信息") {
                    Picker("惯用手", selection: $preferredHand) {
                        ForEach(Hand.allCases, id: \.self) { hand in
                            Text(hand.displayName).tag(hand)
                        }
                    }

                    Picker("打法风格", selection: $playStyle) {
                        Text("未选择").tag(PlayStyle?.none)
                        ForEach(PlayStyle.allCases, id: \.self) { style in
                            Text(style.displayName).tag(PlayStyle?(style))
                        }
                    }

                    Picker("球龄", selection: Binding(
                        get: { yearsPlaying ?? 0 },
                        set: { yearsPlaying = $0 == 0 ? nil : $0 }
                    )) {
                        Text("未选择").tag(0)
                        ForEach(1...30, id: \.self) { year in
                            Text("\(year)年").tag(year)
                        }
                    }
                }
            }
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveProfile()
                    }
                    .disabled(nickname.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func saveProfile() {
        var updatedUser = user
        updatedUser.nickname = nickname
        updatedUser.bio = bio.isEmpty ? nil : bio
        updatedUser.playStyle = playStyle
        updatedUser.preferredHand = preferredHand
        updatedUser.yearsPlaying = yearsPlaying
        updatedUser.updatedAt = Date()

        appState.updateUser(updatedUser)
        dismiss()
    }
}

// MARK: - Settings Screen

struct SettingsScreen: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppState
    @State private var showLogoutAlert = false

    var body: some View {
        NavigationStack {
            List {
                Section("通知") {
                    Toggle("约球提醒", isOn: .constant(true))
                    Toggle("消息通知", isOn: .constant(true))
                }

                Section("隐私") {
                    Toggle("显示水平等级", isOn: .constant(true))
                    Toggle("显示比赛记录", isOn: .constant(true))
                }

                Section("账号") {
                    Button(role: .destructive) {
                        showLogoutAlert = true
                    } label: {
                        Text("退出登录")
                    }
                }

                Section {
                    HStack {
                        Spacer()
                        Text("版本 1.0.0")
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
            .alert("退出登录", isPresented: $showLogoutAlert) {
                Button("取消", role: .cancel) {}
                Button("退出", role: .destructive) {
                    appState.signOut()
                    dismiss()
                }
            } message: {
                Text("确定要退出登录吗？")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ProfileScreen()
        .environmentObject(AppState.preview)
}
