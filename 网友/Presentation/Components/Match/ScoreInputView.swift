import SwiftUI

/// 比分输入组件
struct ScoreInputView: View {
    @Binding var sets: [SetScoreInput]
    @Binding var isPractice: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 各盘比分
            ForEach(Array(sets.enumerated()), id: \.offset) { index, _ in
                SetScoreRow(
                    setNumber: index + 1,
                    score: $sets[index],
                    canDelete: sets.count > 1,
                    onDelete: {
                        withAnimation {
                            _ = sets.remove(at: index)
                        }
                    }
                )
            }

            // 添加/删除按钮
            HStack {
                if sets.count < 3 {
                    Button {
                        withAnimation {
                            sets.append(SetScoreInput())
                        }
                    } label: {
                        Label("添加一盘", systemImage: "plus.circle")
                            .font(.subheadline)
                    }
                }

                Spacer()
            }

            // 练习开关
            Toggle(isOn: $isPractice) {
                Text("只是练习，不记录比分")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }
            .tint(.accentColor)
        }
    }
}

/// 单盘比分输入
struct SetScoreRow: View {
    let setNumber: Int
    @Binding var score: SetScoreInput
    let canDelete: Bool
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 盘数标题
            HStack {
                Text("第\(setNumber)盘")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)

                Spacer()

                if canDelete {
                    Button {
                        onDelete()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }

            // 比分输入
            HStack(spacing: 16) {
                // 我的局数
                VStack(spacing: 4) {
                    GamesPicker(games: $score.myGames)
                    Text("我")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                }

                Text("-")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.textSecondary)

                // 对手局数
                VStack(spacing: 4) {
                    GamesPicker(games: $score.opponentGames)
                    Text("对手")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                }

                Spacer()

                // 抢七输入（当比分为 6-6 或 7-6 时显示）
                if score.needsTiebreak {
                    VStack(spacing: 4) {
                        TiebreakInput(score: $score)
                        Text("抢七")
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                    }
                }
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

/// 局数选择器
struct GamesPicker: View {
    @Binding var games: Int

    var body: some View {
        Menu {
            ForEach(0...7, id: \.self) { num in
                Button {
                    games = num
                } label: {
                    Text("\(num)")
                }
            }
        } label: {
            Text("\(games)")
                .font(.title)
                .fontWeight(.semibold)
                .foregroundColor(.textPrimary)
                .frame(width: 50, height: 50)
                .background(Color.backgroundPrimary)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

/// 抢七比分输入
struct TiebreakInput: View {
    @Binding var score: SetScoreInput

    var body: some View {
        HStack(spacing: 4) {
            TiebreakPicker(points: $score.myTiebreakPoints)
            Text("-")
                .font(.caption)
                .foregroundColor(.textSecondary)
            TiebreakPicker(points: $score.opponentTiebreakPoints)
        }
    }
}

/// 抢七分数选择器
struct TiebreakPicker: View {
    @Binding var points: Int

    var body: some View {
        Menu {
            ForEach(0...15, id: \.self) { num in
                Button {
                    points = num
                } label: {
                    Text("\(num)")
                }
            }
        } label: {
            Text("\(points)")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.textPrimary)
                .frame(width: 30, height: 30)
                .background(Color.backgroundPrimary)
                .cornerRadius(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

/// 单盘比分输入数据
struct SetScoreInput: Equatable {
    var myGames: Int = 0
    var opponentGames: Int = 0
    var myTiebreakPoints: Int = 0
    var opponentTiebreakPoints: Int = 0

    var needsTiebreak: Bool {
        return (myGames == 7 && opponentGames == 6) ||
               (myGames == 6 && opponentGames == 7)
    }

    var displayString: String {
        if needsTiebreak {
            let losingPoints = min(myTiebreakPoints, opponentTiebreakPoints)
            return "\(myGames)-\(opponentGames)(\(losingPoints))"
        }
        return "\(myGames)-\(opponentGames)"
    }

    func toSetScore(isTeam1: Bool) -> SetScore {
        let team1Games = isTeam1 ? myGames : opponentGames
        let team2Games = isTeam1 ? opponentGames : myGames

        var tiebreak: TiebreakScore? = nil
        if needsTiebreak {
            let team1Points = isTeam1 ? myTiebreakPoints : opponentTiebreakPoints
            let team2Points = isTeam1 ? opponentTiebreakPoints : myTiebreakPoints
            tiebreak = TiebreakScore(team1Points: team1Points, team2Points: team2Points)
        }

        return SetScore(team1Games: team1Games, team2Games: team2Games, tiebreak: tiebreak)
    }
}

// MARK: - Preview

#Preview {
    ScoreInputPreviewWrapper()
}

struct ScoreInputPreviewWrapper: View {
    @State private var sets: [SetScoreInput] = [
        SetScoreInput(myGames: 6, opponentGames: 4),
        SetScoreInput(myGames: 7, opponentGames: 6, myTiebreakPoints: 7, opponentTiebreakPoints: 5)
    ]
    @State private var isPractice = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("比分记录")
                .font(.headline)

            ScoreInputView(sets: $sets, isPractice: $isPractice)

            Divider()

            // 显示结果
            Text("比分：\(sets.map { $0.displayString }.joined(separator: " "))")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .padding()
    }
}
