import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = HomeViewModel()
    @State private var showCreatePost = false
    @State private var showFilters = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Content
                ScrollView {
                    VStack(spacing: 16) {
                        // Quick stats card
                        if let user = appState.currentUser {
                            QuickStatsCard(user: user)
                                .padding(.horizontal)
                        }

                        // Filter chips
                        FilterChipsView(
                            selectedMatchType: $viewModel.selectedMatchType,
                            showFilters: $showFilters
                        )
                        .padding(.horizontal)

                        // Match posts
                        if viewModel.isLoading {
                            LoadingView(message: "加载中...")
                                .frame(height: 200)
                        } else if viewModel.filteredPosts.isEmpty {
                            if viewModel.posts.isEmpty {
                                EmptyStateView(
                                    icon: "tennisball",
                                    title: "暂无约球",
                                    message: "附近还没有人发布约球信息，要不你来发起第一个？",
                                    actionTitle: "发布约球"
                                ) {
                                    showCreatePost = true
                                }
                                .frame(height: 300)
                            } else {
                                // 有帖子但筛选后为空
                                EmptyStateView(
                                    icon: "line.3.horizontal.decrease.circle",
                                    title: "没有匹配结果",
                                    message: "当前筛选条件下没有约球信息，试试调整筛选条件？",
                                    actionTitle: "重置筛选"
                                ) {
                                    viewModel.resetFilters()
                                }
                                .frame(height: 300)
                            }
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.filteredPosts) { post in
                                    NavigationLink(value: post) {
                                        MatchPostCard(
                                            post: post,
                                            currentUserId: appState.currentUser?.id
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
                .refreshable {
                    await viewModel.refresh()
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FloatingActionButton {
                            showCreatePost = true
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("约球")
            .navigationDestination(for: MatchPost.self) { post in
                MatchPostDetailScreen(
                    postId: post.id,
                    viewModel: viewModel
                )
            }
            .sheet(isPresented: $showCreatePost) {
                CreatePostScreen()
            }
            .sheet(isPresented: $showFilters) {
                FilterSheet(viewModel: viewModel)
                    .presentationDetents([.medium])
            }
            .alert("提示", isPresented: .init(
                get: { viewModel.successMessage != nil },
                set: { if !$0 { viewModel.clearMessages() } }
            )) {
                Button("确定") {
                    viewModel.clearMessages()
                }
            } message: {
                Text(viewModel.successMessage ?? "")
            }
            .alert("错误", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.clearMessages() } }
            )) {
                Button("确定") {
                    viewModel.clearMessages()
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
        .task {
            await viewModel.loadPosts()
        }
    }
}

// MARK: - Quick Stats Card

struct QuickStatsCard: View {
    let user: User

    var body: some View {
        HStack(spacing: 0) {
            // Level
            StatItem(
                icon: "chart.bar.fill",
                value: user.ntrpDisplayString,
                label: "水平等级"
            )

            Divider()
                .frame(height: 40)

            // ELO
            StatItem(
                icon: "flame.fill",
                value: user.eloDisplayString,
                label: "ELO分数"
            )

            Divider()
                .frame(height: 40)

            // Win Rate
            StatItem(
                icon: "trophy.fill",
                value: user.winRatePercentage,
                label: "胜率"
            )
        }
        .padding(.vertical, 16)
        .background(Color.backgroundSecondary)
        .cornerRadius(16)
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(.accentColor)
                Text(value)
                    .font(.headline)
                    .fontWeight(.bold)
            }
            Text(label)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Filter Chips

struct FilterChipsView: View {
    @Binding var selectedMatchType: MatchType?
    @Binding var showFilters: Bool

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // More filters button
                Button {
                    showFilters = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "slider.horizontal.3")
                        Text("筛选")
                    }
                    .font(.subheadline)
                    .foregroundColor(.textPrimary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.backgroundSecondary)
                    .cornerRadius(20)
                }

                // Match type chips
                ForEach(MatchType.allCases, id: \.self) { type in
                    FilterChip(
                        title: type.displayName,
                        isSelected: selectedMatchType == type
                    ) {
                        if selectedMatchType == type {
                            selectedMatchType = nil
                        } else {
                            selectedMatchType = type
                        }
                    }
                }
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : .textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color.backgroundSecondary)
                .cornerRadius(20)
        }
    }
}

// MARK: - FAB

struct FloatingActionButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(Color.accentColor)
                .clipShape(Circle())
                .shadow(color: Color.accentColor.opacity(0.4), radius: 8, x: 0, y: 4)
        }
    }
}

// MARK: - Filter Sheet

struct FilterSheet: View {
    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("水平范围") {
                    HStack {
                        Text("最低")
                        Spacer()
                        Picker("", selection: $viewModel.minLevel) {
                            Text("不限").tag(Double?.none)
                            ForEach(stride(from: 2.0, through: 5.5, by: 0.5).map { $0 }, id: \.self) { level in
                                Text(String(format: "%.1f", level)).tag(Double?(level))
                            }
                        }
                    }

                    HStack {
                        Text("最高")
                        Spacer()
                        Picker("", selection: $viewModel.maxLevel) {
                            Text("不限").tag(Double?.none)
                            ForEach(stride(from: 2.0, through: 5.5, by: 0.5).map { $0 }, id: \.self) { level in
                                Text(String(format: "%.1f", level)).tag(Double?(level))
                            }
                        }
                    }
                }

                Section("距离") {
                    Picker("最大距离", selection: $viewModel.maxDistance) {
                        Text("5公里").tag(5)
                        Text("10公里").tag(10)
                        Text("20公里").tag(20)
                        Text("不限").tag(100)
                    }
                }
            }
            .navigationTitle("筛选")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("重置") {
                        viewModel.resetFilters()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    HomeScreen()
        .environmentObject(AppState.preview)
}
