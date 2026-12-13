import Foundation

enum InsightSource: Equatable {
    case local
    case apple
}

struct InsightResult {
    let text: String
    let source: InsightSource
}

enum InsightEngine {
    static func insight(for stats: MoodStats) async -> InsightResult {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            if let text = try? await AppleIntelligence.summary(for: stats), !text.isEmpty {
                return InsightResult(text: text, source: .apple)
            }
        }
        #endif
        return InsightResult(text: stats.weekInsight, source: .local)
    }

    static func availabilityText() -> String {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return AppleIntelligence.availabilityText()
        }
        #endif
        return "当前系统用本机规则生成温柔小结"
    }
}

#if canImport(FoundationModels)
import FoundationModels

@available(iOS 26.0, *)
enum AppleIntelligence {
    enum InsightError: Error {
        case unavailable
    }

    static func availabilityText() -> String {
        switch SystemLanguageModel.default.availability {
        case .available:
            return "Apple 智能可用，小结在这台设备上生成"
        case .unavailable:
            return "这台设备暂时用不了 Apple 智能，会改用本机规则生成"
        @unknown default:
            return "会使用本机规则生成温柔小结"
        }
    }

    static func summary(for stats: MoodStats) async throws -> String {
        guard case .available = SystemLanguageModel.default.availability else {
            throw InsightError.unavailable
        }
        let session = LanguageModelSession {
            "你是心屿 App 里温柔、克制的中文心情观察员。只用 2 到 3 句简体中文说话，不评判、不说教、不提医疗建议，也不需要使用报告口吻。"
        }
        let prompt = stats.aiSummaryText + "\n请根据这些统计，写一段温柔的小结，直接输出正文。"
        let response = try await session.respond(to: prompt)
        return response.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
#endif
