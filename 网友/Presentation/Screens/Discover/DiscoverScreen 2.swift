import SwiftUI
import MapKit

struct DiscoverScreen: View {
    @StateObject private var viewModel = DiscoverViewModel()
    @State private var selectedCourt: Court?
    @State private var showFilters = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 搜索栏
                searchBar

                // 地图视图
                mapSection

                // 拖动指示条
                dragHandle

                // 球场数量
                courtCountHeader

                // 日期选择器
                DateSelector(
                    selectedDate: $viewModel.selectedDate,
                    dateRange: viewModel.dateRange
                )
                .onChange(of: viewModel.selectedDate) { _, _ in
                    viewModel.onDateChange()
                }
                .padding(.vertical, 8)

                // 时长选择器
                DurationSelector(selectedDuration: $viewModel.selectedDuration)
                    .padding(.bottom, 12)

                // 球场列表
                courtList
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("订场")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Court.self) { court in
                CourtDetailScreen(court: court)
            }
            .sheet(isPresented: $showFilters) {
                CourtFilterSheet(viewModel: viewModel)
            }
        }
        .task {
            await viewModel.loadCourts()
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 12) {
            // 搜索框
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.textTertiary)

                TextField("搜索球场...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)

                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.textTertiary)
                    }
                }
            }
            .padding(10)
            .background(Color.backgroundSecondary)
            .cornerRadius(10)

            // 筛选按钮
            Button {
                showFilters = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "slider.horizontal.3")
                    Text("筛选")
                }
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(viewModel.hasActiveFilters ? Color.accentColor : Color.backgroundSecondary)
                .foregroundColor(viewModel.hasActiveFilters ? .white : .textPrimary)
                .cornerRadius(10)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Map Section

    private var mapSection: some View {
        Map(position: $viewModel.cameraPosition, selection: $selectedCourt) {
            ForEach(viewModel.filteredCourts) { court in
                let hasAvailability = viewModel.courtAvailabilities[court.id]?.hasAvailability ?? false
                Marker(court.name, coordinate: court.coordinate)
                    .tint(markerColor(hasAvailability: hasAvailability))
                    .tag(court)
            }

            // 用户位置
            if let location = viewModel.userLocation {
                Annotation("我的位置", coordinate: location.coordinate) {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 2)
                        )
                }
            }
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .frame(height: viewModel.mapHeight)
    }

    private func markerColor(hasAvailability: Bool) -> Color {
        hasAvailability ? .green : .gray
    }

    // MARK: - Drag Handle

    private var dragHandle: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 1)

            Capsule()
                .fill(Color.gray.opacity(0.5))
                .frame(width: 40, height: 4)
                .padding(.vertical, 8)
        }
        .background(Color.backgroundPrimary)
        .gesture(
            DragGesture()
                .onChanged { value in
                    let newHeight = viewModel.mapHeight + value.translation.height
                    viewModel.mapHeight = max(100, min(400, newHeight))
                }
        )
    }

    // MARK: - Court Count Header

    private var courtCountHeader: some View {
        HStack {
            Text("\(viewModel.courtCount) 个球场")
                .font(.headline)
                .foregroundColor(.textPrimary)

            Spacer()

            if viewModel.isLoadingAvailability {
                HStack(spacing: 4) {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("检查中...")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Court List

    private var courtList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.courtsWithAvailability, id: \.court.id) { item in
                    NavigationLink(value: item.court) {
                        CourtListCard(
                            court: item.court,
                            availability: item.availability,
                            selectedDuration: viewModel.selectedDuration,
                            userLocation: viewModel.userLocation
                        ) {
                            viewModel.toggleFavorite(for: item.court)
                        }
                    }
                    .buttonStyle(.plain)
                }

                if viewModel.filteredCourts.isEmpty && !viewModel.isLoading {
                    emptyStateView
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .refreshable {
            await viewModel.loadCourts()
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "sportscourt")
                .font(.system(size: 50))
                .foregroundColor(.textTertiary)

            Text("未找到球场")
                .font(.headline)
                .foregroundColor(.textPrimary)

            Text("试试调整筛选条件或搜索其他关键词")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)

            if viewModel.hasActiveFilters {
                Button {
                    viewModel.resetFilters()
                } label: {
                    Text("重置筛选")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.accentColor)
                }
            }
        }
        .padding(.vertical, 40)
    }
}

// MARK: - Filter Sheet

struct CourtFilterSheet: View {
    @ObservedObject var viewModel: DiscoverViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                // 场地类型
                Section("场地类型") {
                    ForEach(CourtType.allCases, id: \.self) { type in
                        Button {
                            if viewModel.selectedCourtTypes.contains(type) {
                                viewModel.selectedCourtTypes.remove(type)
                            } else {
                                viewModel.selectedCourtTypes.insert(type)
                            }
                        } label: {
                            HStack {
                                Text(type.displayName)
                                    .foregroundColor(.textPrimary)
                                Spacer()
                                if viewModel.selectedCourtTypes.contains(type) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }

                // 设施
                Section("设施") {
                    ForEach(CourtAmenity.allCases, id: \.self) { amenity in
                        Button {
                            if viewModel.selectedAmenities.contains(amenity) {
                                viewModel.selectedAmenities.remove(amenity)
                            } else {
                                viewModel.selectedAmenities.insert(amenity)
                            }
                        } label: {
                            HStack {
                                Image(systemName: amenity.icon)
                                    .frame(width: 24)
                                Text(amenity.displayName)
                                    .foregroundColor(.textPrimary)
                                Spacer()
                                if viewModel.selectedAmenities.contains(amenity) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }

                // 距离
                Section("最大距离") {
                    Picker("最大距离", selection: $viewModel.maxDistance) {
                        Text("1公里").tag(1)
                        Text("5公里").tag(5)
                        Text("10公里").tag(10)
                        Text("20公里").tag(20)
                        Text("不限").tag(100)
                    }
                    .pickerStyle(.segmented)
                }

                // 仅显示有空位
                Section {
                    Toggle("仅显示有空位的球场", isOn: $viewModel.showOnlyAvailable)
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
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Corner Radius Extension

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview

#Preview {
    DiscoverScreen()
}
