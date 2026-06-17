import SwiftUI

struct MatchHistoryScreen: View {
    @StateObject private var viewModel: MatchHistoryViewModel
    @Environment(\.dismiss) private var dismiss

    init(currentUserId: String) {
        self._viewModel = StateObject(wrappedValue: MatchHistoryViewModel(currentUserId: currentUserId))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.records.isEmpty {
                    loadingView
                } else if viewModel.records.isEmpty {
                    emptyView
                } else {
                    recordsList
                }
            }
            .navigationTitle("比赛记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("返回") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadRecords()
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("加载中...")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "sportscourt")
                .font(.system(size: 48))
                .foregroundColor(.textTertiary)

            Text("暂无比赛记录")
                .font(.headline)
                .foregroundColor(.textSecondary)

            Text("完成约球后，比赛记录会显示在这里")
                .font(.subheadline)
                .foregroundColor(.textTertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Records List

    private var recordsList: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                // 统计摘要
                summaryCard
                    .padding()

                // 分组列表
                ForEach(viewModel.groupedRecords, id: \.0) { month, records in
                    Section {
                        VStack(spacing: 12) {
                            ForEach(records) { record in
                                MatchRecordRow(
                                    record: record,
                                    currentUserId: viewModel.currentUserId,
                                    onTap: {
                                        // TODO: 跳转到比赛详情
                                        print("查看比赛详情: \(record.id)")
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 16)
                    } header: {
                        sectionHeader(title: month, count: records.count)
                    }
                }
            }
        }
        .background(Color.backgroundPrimary)
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("\(viewModel.totalMatches)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                Text("总场数")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 30)

            VStack(spacing: 4) {
                Text("\(viewModel.totalWins)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                Text("胜场")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 30)

            VStack(spacing: 4) {
                Text(String(format: "%.0f%%", viewModel.winRate * 100))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.accentColor)
                Text("胜率")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 16)
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    // MARK: - Section Header

    private func sectionHeader(title: String, count: Int) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.textSecondary)

            Text("(\(count)场)")
                .font(.caption)
                .foregroundColor(.textTertiary)

            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.backgroundPrimary)
    }
}

// MARK: - Preview

#Preview {
    MatchHistoryScreen(currentUserId: "current_user")
}
