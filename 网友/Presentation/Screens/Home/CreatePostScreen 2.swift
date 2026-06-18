import SwiftUI

struct CreatePostScreen: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = CreatePostViewModel()

    var body: some View {
        NavigationStack {
            Form {
                // Match Type
                Section("比赛类型") {
                    Picker("类型", selection: $viewModel.matchType) {
                        ForEach(MatchType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Court Selection
                Section("场地") {
                    Button {
                        viewModel.showCourtSelection = true
                    } label: {
                        HStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundColor(.red)

                            if let court = viewModel.selectedCourt {
                                VStack(alignment: .leading) {
                                    Text(court.name)
                                        .foregroundColor(.textPrimary)
                                    Text(court.address)
                                        .font(.caption)
                                        .foregroundColor(.textSecondary)
                                }
                            } else {
                                Text("选择球场")
                                    .foregroundColor(.textSecondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(.textTertiary)
                        }
                    }
                }

                // Date & Time
                Section("时间") {
                    DatePicker(
                        "日期",
                        selection: $viewModel.playDate,
                        in: Date()...,
                        displayedComponents: .date
                    )

                    DatePicker(
                        "开始时间",
                        selection: $viewModel.startTime,
                        displayedComponents: .hourAndMinute
                    )

                    Picker("时长", selection: $viewModel.duration) {
                        Text("1小时").tag(60)
                        Text("1.5小时").tag(90)
                        Text("2小时").tag(120)
                        Text("2.5小时").tag(150)
                        Text("3小时").tag(180)
                    }
                }

                // Level Requirement
                Section("水平要求") {
                    HStack {
                        Text("最低")
                        Spacer()
                        Picker("", selection: $viewModel.minLevel) {
                            ForEach(stride(from: 2.0, through: 5.5, by: 0.5).map { $0 }, id: \.self) { level in
                                Text(String(format: "%.1f", level)).tag(level)
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    HStack {
                        Text("最高")
                        Spacer()
                        Picker("", selection: $viewModel.maxLevel) {
                            ForEach(stride(from: 2.0, through: 5.5, by: 0.5).map { $0 }, id: \.self) { level in
                                Text(String(format: "%.1f", level)).tag(level)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }

                // Fee
                Section("费用") {
                    Toggle("收取场地费", isOn: $viewModel.hasFee)

                    if viewModel.hasFee {
                        HStack {
                            Text("总费用")
                            Spacer()
                            TextField("0", value: $viewModel.courtFee, format: .number)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                            Text("元")
                        }

                        Toggle("AA平分", isOn: $viewModel.isFeeShared)
                    }
                }

                // Description
                Section("备注（可选）") {
                    TextField("添加备注信息...", text: $viewModel.description, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("发布约球")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("发布") {
                        createPost()
                    }
                    .disabled(!viewModel.isValid)
                }
            }
            .sheet(isPresented: $viewModel.showCourtSelection) {
                CourtSelectionSheet(selectedCourt: $viewModel.selectedCourt)
            }
            .loading(viewModel.isCreating, message: "发布中...")
        }
    }

    private func createPost() {
        guard let user = appState.currentUser else { return }

        viewModel.createPost(creator: user) { success in
            if success {
                dismiss()
            }
        }
    }
}

// MARK: - Court Selection Sheet

struct CourtSelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCourt: Court?
    @StateObject private var viewModel = CourtSelectionViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.courts.isEmpty {
                    ProgressView("搜索中...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.courts.isEmpty {
                    ContentUnavailableView(
                        "未找到球场",
                        systemImage: "mappin.slash",
                        description: Text("请尝试其他搜索词")
                    )
                } else {
                    List {
                        ForEach(viewModel.courts) { court in
                            Button {
                                selectedCourt = court
                                dismiss()
                            } label: {
                                CourtListRow(court: court, distance: nil)
                            }
                        }
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "搜索网球场")
            .onSubmit(of: .search) {
                Task {
                    await viewModel.searchCourts()
                }
            }
            .navigationTitle("选择球场")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .task {
                // 初始加载：搜索默认网球场
                await viewModel.searchCourts()
            }
        }
    }
}

// MARK: - Court Selection ViewModel

@MainActor
class CourtSelectionViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var courts: [Court] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let amapService = AMapService.shared

    func searchCourts() async {
        isLoading = true
        errorMessage = nil

        do {
            let keyword = searchText.isEmpty ? "网球" : searchText
            // TODO: 从用户设置或定位获取城市
            courts = try await amapService.searchTennisCourts(
                keyword: keyword,
                city: "北京"
            )
        } catch {
            errorMessage = error.localizedDescription
            // 搜索失败时使用本地预览数据作为兜底
            if courts.isEmpty {
                courts = Court.previewList
            }
        }

        isLoading = false
    }
}

// MARK: - ViewModel

@MainActor
class CreatePostViewModel: ObservableObject {
    @Published var matchType: MatchType = .singles
    @Published var selectedCourt: Court?
    @Published var playDate = Date()
    @Published var startTime = Date()
    @Published var duration = 120
    @Published var minLevel: Double = 3.0
    @Published var maxLevel: Double = 4.0
    @Published var hasFee = false
    @Published var courtFee: Int = 0
    @Published var isFeeShared = true
    @Published var description = ""

    @Published var showCourtSelection = false
    @Published var isCreating = false
    @Published var errorMessage: String?

    var isValid: Bool {
        selectedCourt != nil && minLevel <= maxLevel
    }

    func createPost(creator: User, completion: @escaping (Bool) -> Void) {
        guard let court = selectedCourt else {
            completion(false)
            return
        }

        isCreating = true

        // TODO: Save to Firestore
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)

            let post = MatchPost.create(
                creator: creator,
                courtId: court.id,
                courtName: court.name,
                courtAddress: court.address,
                latitude: court.latitude,
                longitude: court.longitude,
                matchType: matchType,
                playDate: playDate,
                startTime: startTime,
                duration: duration,
                minLevel: minLevel,
                maxLevel: maxLevel,
                description: description.isEmpty ? nil : description,
                courtFee: hasFee ? courtFee : nil,
                isFeeShared: isFeeShared
            )

            print("Created post: \(post)")

            isCreating = false
            completion(true)
        }
    }
}

// MARK: - Preview

#Preview {
    CreatePostScreen()
        .environmentObject(AppState.preview)
}
