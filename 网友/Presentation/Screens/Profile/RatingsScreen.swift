import SwiftUI

struct RatingsScreen: View {
    @StateObject private var viewModel: RatingsViewModel
    @Environment(\.dismiss) private var dismiss

    init(userId: String) {
        self._viewModel = StateObject(wrappedValue: RatingsViewModel(userId: userId))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.ratings.isEmpty {
                    loadingView
                } else if viewModel.ratings.isEmpty {
                    EmptyRatingsView()
                } else {
                    ratingsContent
                }
            }
            .navigationTitle("球友评价")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("返回") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadRatings()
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

    // MARK: - Ratings Content

    private var ratingsContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 综合评分卡片
                summaryCard
                    .padding(.horizontal)

                // 分项评分
                ratingsBreakdown
                    .padding(.horizontal)

                Divider()
                    .padding(.horizontal)

                // 评价列表
                VStack(alignment: .leading, spacing: 12) {
                    Text("全部评价")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                        .padding(.horizontal)

                    ForEach(viewModel.ratings) { ratingWithRater in
                        RatingItemView(
                            rating: ratingWithRater.rating,
                            raterName: ratingWithRater.raterName,
                            raterLevel: ratingWithRater.raterLevel,
                            raterAvatarURL: ratingWithRater.raterAvatarURL
                        )
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color.backgroundPrimary)
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        VStack(spacing: 16) {
            // 大星级和分数
            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .font(.title)
                    .foregroundColor(.yellow)

                Text(String(format: "%.1f", viewModel.avgRating))
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.textPrimary)
            }

            Text("\(viewModel.totalRatings) 位球友评价")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    // MARK: - Ratings Breakdown

    private var ratingsBreakdown: some View {
        VStack(spacing: 12) {
            RatingBarView(title: "水平符合度", rating: viewModel.avgSkillAccuracy)
            RatingBarView(title: "球品态度", rating: viewModel.avgSportsmanship)
            RatingBarView(title: "守时准时", rating: viewModel.avgPunctuality)
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

// MARK: - Preview

#Preview {
    RatingsScreen(userId: "current_user")
}
