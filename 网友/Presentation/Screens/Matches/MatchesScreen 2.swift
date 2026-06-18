import SwiftUI

struct MatchesScreen: View {
    @StateObject private var viewModel = MatchesViewModel()
    @State private var selectedSession: MatchSession?
    @State private var showRecording = false
    @State private var showComplete = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 筛选器
                filterBar

                // 内容
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.filteredSessions.isEmpty {
                    emptyStateView
                } else {
                    sessionList
                }
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("球局")
            .navigationDestination(item: $selectedSession) { session in
                if session.status == .completed || session.status == .needsAction {
                    MatchCompleteScreen(session: session)
                } else {
                    // 详情页（暂时跳转到完成页）
                    MatchCompleteScreen(session: session)
                }
            }
            .sheet(isPresented: $showRecording) {
                if let session = selectedSession {
                    MatchRecordingScreen(session: session)
                }
            }
        }
        .task {
            await viewModel.loadSessions()
        }
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        HStack(spacing: 12) {
            ForEach(MatchesViewModel.SessionFilter.allCases, id: \.self) { filter in
                MatchFilterChip(
                    title: filter == .inProgress
                        ? "\(filter.displayName) \(viewModel.inProgressCount)"
                        : filter.displayName,
                    isSelected: viewModel.selectedFilter == filter
                ) {
                    withAnimation {
                        viewModel.selectedFilter = filter
                    }
                }
            }

            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    // MARK: - Session List

    private var sessionList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                ForEach(viewModel.groupedSessions, id: \.0) { group, sessions in
                    Section {
                        ForEach(sessions) { session in
                            MatchSessionCard(
                                session: session,
                                onRecordVideo: session.status == .inProgress ? {
                                    selectedSession = session
                                    showRecording = true
                                } : nil,
                                onEndMatch: session.status == .inProgress ? {
                                    selectedSession = session
                                } : nil,
                                onTap: {
                                    selectedSession = session
                                }
                            )
                        }
                    } header: {
                        Text(group)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.textSecondary)
                            .padding(.top, group == viewModel.groupedSessions.first?.0 ? 0 : 8)
                    }
                }
            }
            .padding()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "sportscourt")
                .font(.system(size: 60))
                .foregroundColor(.textTertiary)

            Text("暂无球局")
                .font(.headline)
                .foregroundColor(.textPrimary)

            Text("约球成功后，球局会显示在这里")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
    }
}

// MARK: - Match Filter Chip

struct MatchFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color.backgroundSecondary)
                .cornerRadius(20)
        }
    }
}

// MARK: - Preview

#Preview {
    MatchesScreen()
        .environmentObject(AppState.preview)
}
