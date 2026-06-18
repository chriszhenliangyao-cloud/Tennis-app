import SwiftUI

struct OnboardingFlow: View {
    @EnvironmentObject var appState: AppState
    @State private var currentStep: OnboardingStep = .profile
    @State private var profileData = ProfileData()
    @State private var ntrpAnswers: [String: Double] = [:]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress indicator
                ProgressBar(currentStep: currentStep.rawValue, totalSteps: OnboardingStep.allCases.count)
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Content
                TabView(selection: $currentStep) {
                    ProfileSetupView(data: $profileData, onNext: goToNTRP)
                        .tag(OnboardingStep.profile)

                    NTRPAssessmentView(answers: $ntrpAnswers, onComplete: completeOnboarding)
                        .tag(OnboardingStep.ntrp)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(currentStep.title)
                        .font(.headline)
                }
            }
        }
    }

    private func goToNTRP() {
        withAnimation {
            currentStep = .ntrp
        }
    }

    private func completeOnboarding() {
        // Calculate NTRP
        let ntrpResult = NTRPAssessmentService.calculateNTRP(answers: ntrpAnswers)

        // Create user
        let user = User.createNew(
            id: UUID().uuidString,  // Will be replaced by Firebase UID
            wechatOpenId: "temp_openid",
            nickname: profileData.nickname,
            avatarURL: nil,
            gender: profileData.gender,
            city: profileData.city
        )

        var updatedUser = user
        updatedUser.ntrpLevel = ntrpResult.level
        updatedUser.eloRating = ntrpResult.initialElo
        updatedUser.birthYear = profileData.birthYear
        updatedUser.yearsPlaying = profileData.yearsPlaying
        updatedUser.preferredHand = profileData.preferredHand
        updatedUser.playStyle = profileData.playStyle

        appState.completeOnboarding(user: updatedUser)
    }
}

// MARK: - Onboarding Step

enum OnboardingStep: Int, CaseIterable {
    case profile = 0
    case ntrp = 1

    var title: String {
        switch self {
        case .profile: return "完善资料"
        case .ntrp: return "水平评估"
        }
    }
}

// MARK: - Profile Data

struct ProfileData {
    var nickname: String = ""
    var gender: Gender = .male
    var city: String = "北京"
    var birthYear: Int?
    var yearsPlaying: Int?
    var preferredHand: Hand = .right
    var playStyle: PlayStyle?
}

// MARK: - Progress Bar

struct ProgressBar: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { index in
                Capsule()
                    .fill(index <= currentStep ? Color.accentColor : Color.accentColor.opacity(0.2))
                    .frame(height: 4)
            }
        }
    }
}

// MARK: - Profile Setup View

struct ProfileSetupView: View {
    @Binding var data: ProfileData
    let onNext: () -> Void

    private let cities = ["北京", "上海", "广州", "深圳", "杭州", "成都", "南京", "武汉"]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Nickname
                VStack(alignment: .leading, spacing: 8) {
                    Text("昵称")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    TextField("输入您的昵称", text: $data.nickname)
                        .textFieldStyle(.roundedBorder)
                }

                // Gender
                VStack(alignment: .leading, spacing: 8) {
                    Text("性别")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Picker("性别", selection: $data.gender) {
                        ForEach(Gender.allCases, id: \.self) { gender in
                            Text(gender.displayName).tag(gender)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // City
                VStack(alignment: .leading, spacing: 8) {
                    Text("城市")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Picker("城市", selection: $data.city) {
                        ForEach(cities, id: \.self) { city in
                            Text(city).tag(city)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Preferred Hand
                VStack(alignment: .leading, spacing: 8) {
                    Text("惯用手")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Picker("惯用手", selection: $data.preferredHand) {
                        ForEach(Hand.allCases, id: \.self) { hand in
                            Text(hand.displayName).tag(hand)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Years Playing
                VStack(alignment: .leading, spacing: 8) {
                    Text("球龄（年）")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Picker("球龄", selection: Binding(
                        get: { data.yearsPlaying ?? 0 },
                        set: { data.yearsPlaying = $0 == 0 ? nil : $0 }
                    )) {
                        Text("未选择").tag(0)
                        ForEach(1...30, id: \.self) { year in
                            Text("\(year)年").tag(year)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Spacer(minLength: 40)

                PrimaryButton("下一步", icon: "arrow.right") {
                    onNext()
                }
                .disabled(data.nickname.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(24)
        }
    }
}

// MARK: - NTRP Assessment View

struct NTRPAssessmentView: View {
    @Binding var answers: [String: Double]
    let onComplete: () -> Void

    @State private var currentQuestionIndex = 0
    private let questions = NTRPAssessmentService.questions

    var body: some View {
        VStack(spacing: 0) {
            // Question progress
            Text("问题 \(currentQuestionIndex + 1) / \(questions.count)")
                .font(.caption)
                .foregroundColor(.textSecondary)
                .padding(.top, 16)

            ScrollView {
                VStack(spacing: 24) {
                    // Question
                    Text(currentQuestion.question)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                        .padding(.top, 24)

                    // Options
                    VStack(spacing: 12) {
                        ForEach(currentQuestion.options) { option in
                            OptionButton(
                                text: option.text,
                                isSelected: answers[currentQuestion.id] == option.score
                            ) {
                                selectOption(option)
                            }
                        }
                    }

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
            }

            // Navigation buttons
            HStack(spacing: 16) {
                if currentQuestionIndex > 0 {
                    SecondaryButton("上一题", icon: "arrow.left") {
                        previousQuestion()
                    }
                }

                if currentQuestionIndex < questions.count - 1 {
                    PrimaryButton("下一题", icon: "arrow.right") {
                        nextQuestion()
                    }
                    .disabled(answers[currentQuestion.id] == nil)
                } else {
                    PrimaryButton("完成评估", icon: "checkmark.circle.fill") {
                        onComplete()
                    }
                    .disabled(answers[currentQuestion.id] == nil)
                }
            }
            .padding(24)
        }
    }

    private var currentQuestion: NTRPQuestion {
        questions[currentQuestionIndex]
    }

    private func selectOption(_ option: NTRPOption) {
        answers[currentQuestion.id] = option.score
    }

    private func nextQuestion() {
        withAnimation {
            currentQuestionIndex += 1
        }
    }

    private func previousQuestion() {
        withAnimation {
            currentQuestionIndex -= 1
        }
    }
}

struct OptionButton: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.subheadline)
                    .foregroundColor(isSelected ? .white : .textPrimary)
                    .multilineTextAlignment(.leading)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.white)
                }
            }
            .padding(16)
            .background(isSelected ? Color.accentColor : Color.backgroundSecondary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingFlow()
        .environmentObject(AppState.previewOnboarding)
}
