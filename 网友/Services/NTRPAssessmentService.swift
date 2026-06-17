import Foundation

/// Service for NTRP self-assessment questionnaire
struct NTRPAssessmentService {

    // MARK: - Questions

    /// Get all NTRP assessment questions
    static var questions: [NTRPQuestion] {
        return [
            NTRPQuestion(
                id: "serve",
                question: "您的发球水平如何？",
                options: [
                    NTRPOption(text: "刚开始学习发球，经常双误", score: 2.0),
                    NTRPOption(text: "能够发球过网，但缺乏稳定性", score: 2.5),
                    NTRPOption(text: "发球稳定，开始尝试加速度和旋转", score: 3.0),
                    NTRPOption(text: "有稳定的一发和二发，能够有目的地发球", score: 3.5),
                    NTRPOption(text: "发球有力且有旋转变化，能够发出ACE", score: 4.0),
                    NTRPOption(text: "发球是主要得分武器，能够根据对手调整", score: 4.5)
                ]
            ),
            NTRPQuestion(
                id: "groundstroke",
                question: "您的底线正反手水平如何？",
                options: [
                    NTRPOption(text: "能够将球打回对方场地，但方向和深度不稳定", score: 2.0),
                    NTRPOption(text: "能够打出有方向性的球，偶尔失误", score: 2.5),
                    NTRPOption(text: "底线对拉稳定，开始尝试加力和调动对手", score: 3.0),
                    NTRPOption(text: "能够主动打出制胜分，落点控制较好", score: 3.5),
                    NTRPOption(text: "底线进攻和防守转换自如，多种旋转运用自如", score: 4.0),
                    NTRPOption(text: "底线控制力强，能够压制对手并创造机会", score: 4.5)
                ]
            ),
            NTRPQuestion(
                id: "net_play",
                question: "您的网前截击水平如何？",
                options: [
                    NTRPOption(text: "很少上网，网前手感较差", score: 2.0),
                    NTRPOption(text: "偶尔上网，能够完成简单的截击", score: 2.5),
                    NTRPOption(text: "有上网意识，截击稳定性在提高", score: 3.0),
                    NTRPOption(text: "能够主动上网，截击有落点和力度", score: 3.5),
                    NTRPOption(text: "网前技术全面，包括高压、截击、放小球", score: 4.0),
                    NTRPOption(text: "网前是强项，经常通过上网得分", score: 4.5)
                ]
            ),
            NTRPQuestion(
                id: "match_experience",
                question: "您的比赛经验如何？",
                options: [
                    NTRPOption(text: "主要进行练习，很少打比赛", score: 2.0),
                    NTRPOption(text: "偶尔和朋友打比赛，了解基本规则", score: 2.5),
                    NTRPOption(text: "经常打友谊赛，能够完成完整比赛", score: 3.0),
                    NTRPOption(text: "参加过业余联赛或俱乐部比赛", score: 3.5),
                    NTRPOption(text: "经常参加正式比赛，有一定排名", score: 4.0),
                    NTRPOption(text: "参加过省级或更高级别比赛", score: 4.5)
                ]
            ),
            NTRPQuestion(
                id: "strategy",
                question: "您在比赛中的战术意识如何？",
                options: [
                    NTRPOption(text: "专注于把球打过网，没有特定战术", score: 2.0),
                    NTRPOption(text: "开始有意识地打向对方空当", score: 2.5),
                    NTRPOption(text: "能够根据局势调整打法", score: 3.0),
                    NTRPOption(text: "有清晰的比赛风格和战术", score: 3.5),
                    NTRPOption(text: "能够分析对手弱点并针对性打击", score: 4.0),
                    NTRPOption(text: "战术变化丰富，心理素质稳定", score: 4.5)
                ]
            ),
            NTRPQuestion(
                id: "movement",
                question: "您在场上的移动能力如何？",
                options: [
                    NTRPOption(text: "移动较慢，经常来不及到位", score: 2.0),
                    NTRPOption(text: "基本能够覆盖场地，但跑动后击球质量下降", score: 2.5),
                    NTRPOption(text: "移动较好，能够保持击球稳定性", score: 3.0),
                    NTRPOption(text: "步法灵活，能够快速到位并保持平衡", score: 3.5),
                    NTRPOption(text: "场上覆盖范围大，移动中进攻能力强", score: 4.0),
                    NTRPOption(text: "移动是强项，能够将防守转为进攻", score: 4.5)
                ]
            )
        ]
    }

    // MARK: - Weights

    /// Weight for each question dimension
    private static let weights: [String: Double] = [
        "serve": 1.0,
        "groundstroke": 1.2,      // Groundstrokes are most important
        "net_play": 0.8,
        "match_experience": 1.1,  // Experience matters
        "strategy": 1.0,
        "movement": 0.9
    ]

    // MARK: - Calculation

    /// Calculate NTRP level from questionnaire answers
    /// - Parameter answers: Dictionary of question ID to selected score
    /// - Returns: NTRPResult with level and breakdown
    static func calculateNTRP(answers: [String: Double]) -> NTRPResult {
        guard !answers.isEmpty else {
            return NTRPResult(level: 0, confidence: 0, breakdown: [:])
        }

        // Calculate weighted average
        var weightedSum = 0.0
        var totalWeight = 0.0

        for (key, score) in answers {
            let weight = weights[key] ?? 1.0
            weightedSum += score * weight
            totalWeight += weight
        }

        let weightedAverage = totalWeight > 0 ? weightedSum / totalWeight : 0

        // Round to nearest 0.5
        let finalNTRP = (weightedAverage * 2).rounded() / 2

        // Clamp to valid range
        let clampedNTRP = max(2.0, min(5.5, finalNTRP))

        return NTRPResult(
            level: clampedNTRP,
            confidence: calculateConfidence(answers),
            breakdown: answers
        )
    }

    /// Calculate confidence based on answer consistency
    /// Higher variance = lower confidence
    private static func calculateConfidence(_ answers: [String: Double]) -> Double {
        let scores = Array(answers.values)
        guard scores.count > 1 else { return 1.0 }

        let mean = scores.reduce(0, +) / Double(scores.count)
        let variance = scores.map { pow($0 - mean, 2) }.reduce(0, +) / Double(scores.count)
        let stdDev = sqrt(variance)

        // Lower standard deviation = higher confidence
        // stdDev of 0 = confidence 1.0
        // stdDev of 1.0 = confidence 0.5
        return max(0.5, 1.0 - stdDev / 2.0)
    }

    // MARK: - Level Descriptions

    /// Get description for NTRP level
    static func levelDescription(_ level: Double) -> String {
        switch level {
        case 0..<2.0:
            return "初学者"
        case 2.0..<2.5:
            return "初学者：刚开始学习网球，正在熟悉基本动作"
        case 2.5..<3.0:
            return "入门：能够进行简单的对打，但稳定性不足"
        case 3.0..<3.5:
            return "初级：底线对拉较稳定，开始有比赛意识"
        case 3.5..<4.0:
            return "中级：技术全面，能够打出有质量的球"
        case 4.0..<4.5:
            return "中高级：具备较强的进攻和防守能力"
        case 4.5..<5.0:
            return "高级：技战术全面，比赛经验丰富"
        case 5.0...:
            return "专业：接近或达到专业水平"
        default:
            return "未评估"
        }
    }

    /// Get short badge for NTRP level
    static func levelBadge(_ level: Double) -> String {
        switch level {
        case 0..<2.5: return "初学者"
        case 2.5..<3.0: return "入门"
        case 3.0..<3.5: return "初级"
        case 3.5..<4.0: return "中级"
        case 4.0..<4.5: return "中高级"
        case 4.5..<5.0: return "高级"
        case 5.0...: return "专业"
        default: return "未评估"
        }
    }
}

// MARK: - Supporting Types

struct NTRPQuestion: Identifiable {
    let id: String
    let question: String
    let options: [NTRPOption]
}

struct NTRPOption: Identifiable {
    var id: String { text }
    let text: String
    let score: Double
}

struct NTRPResult {
    let level: Double
    let confidence: Double  // 0.0 - 1.0
    let breakdown: [String: Double]

    var levelString: String {
        return String(format: "%.1f", level)
    }

    var confidencePercentage: String {
        return String(format: "%.0f%%", confidence * 100)
    }

    var initialElo: Int {
        return EloRatingService.ntrpToElo(level)
    }
}
