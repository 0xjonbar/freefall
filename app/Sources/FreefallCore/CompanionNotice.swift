import Foundation

/// What the companion says when something goes wrong, in two sizes: a plain
/// line that fits the 40-character overlay label, and the full reason for the
/// answer card. Pure, so every message is testable without a window.
public struct CompanionNotice: Equatable, Sendable {
    /// The overlay label's limit, in characters.
    public static let limit = 40

    /// At most `limit` characters, plain words, never cut mid-word.
    public let short: String
    /// Everything we know, for the answer card.
    public let full: String

    public init(short: String, full: String) {
        self.short = Self.fit(short)
        self.full = full
    }

    /// `text` on one line within `limit` characters: whole words, then "…".
    public static func fit(_ text: String, limit: Int = limit) -> String {
        let one = text.split(whereSeparator: \.isNewline).joined(separator: " ")
            .split(separator: " ", omittingEmptySubsequences: true).joined(separator: " ")
        guard one.count > limit else { return one }
        var out = ""
        for word in one.split(separator: " ") {
            let next = out.isEmpty ? String(word) : out + " " + word
            if next.count > limit - 1 { break }
            out = next
        }
        if out.isEmpty { out = String(one.prefix(limit - 1)) }  // one long word
        while let last = out.last, ",;:-".contains(last) { out.removeLast() }
        return out + "…"
    }

    // MARK: - Errors from the brain (`error` events)

    /// A plain line for an `error` event. Short messages pass as they are;
    /// long ones get a plain summary by code, and the card keeps the message.
    public static func error(code: String, message: String) -> CompanionNotice {
        let msg = message.trimmingCharacters(in: .whitespacesAndNewlines)
        if msg.count <= limit, !msg.isEmpty { return CompanionNotice(short: msg, full: msg) }
        let lower = msg.lowercased()
        let short: String
        switch code {
        case "timeout":
            short = "耗时太久，我已停止"
        case "stuck":
            short = "卡在同一步上，我已停止"
        case "max_turns":
            short = "步数用完了，还没完成"
        case "unverified":
            short = "完成了，但我无法确认结果"
        case "instant":
            short = "那条命令没有执行"
        case "insert":
            short = "插入未执行"
        case "agent_acting":
            short = "另一个智能体正在操作"
        case "acting_lock":
            short = "无法创建操作锁"
        case "audio", "audio_busy", "audio_empty":
            short = "我没有听清"
        case "capture_start":
            short = "屏幕捕获已停止"
        default:
            if lower.contains("401") || lower.contains("403") || lower.contains("api key") || lower.contains("unauthorized") {
                short = "模型拒绝了这个密钥"
            } else if lower.contains("429") || lower.contains("quota") || lower.contains("rate limit") {
                short = "模型繁忙或额度已用完"
            } else if lower.contains("timed out") || lower.contains("took longer") || lower.contains("timeout") {
                short = "模型响应太慢"
            } else if lower.contains("connect") || lower.contains("network") || lower.contains("offline") {
                short = "无法连接到模型"
            } else {
                short = "没有成功"
            }
        }
        return CompanionNotice(short: short, full: msg.isEmpty ? short : msg)
    }

    // MARK: - The connection to the brain

    /// Lost the connection; Freefall is trying again by itself.
    public static func reconnecting(reason: String, attempt: Int, of total: Int) -> CompanionNotice {
        let why = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        return CompanionNotice(
            short: "与大脑断开连接，正在重连",
            full: "Freefall 与大脑的连接断开了" + (why.isEmpty ? "" : "（\(why)）")
                + "。正在自动重连（第 \(attempt)/\(total) 次），恢复之前不会执行任何操作。")
    }

    /// Back after a lost connection.
    public static let reconnected = CompanionNotice(
        short: "已恢复连接",
        full: "Freefall 已重新连接到大脑。连接中断时正在运行的任务已被停止；请重新提出请求来运行它。")

    /// Every try failed: the user decides what next.
    public static func gaveUp(reason: String, tries: Int) -> CompanionNotice {
        let why = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        return CompanionNotice(
            short: "无法连接到大脑",
            full: "Freefall 尝试 \(tries) 次后仍无法连接到大脑" + (why.isEmpty ? "" : "（\(why)）")
                + "。请检查「设置 > 大脑」，或重新提出请求再试一次。")
    }
}

/// When to try the brain again after the connection drops: a few quick tries
/// that back off, then stop and say so. Pure, so the schedule is testable.
public struct ReconnectPolicy: Equatable, Sendable {
    public let delays: [Double]

    public init(delays: [Double] = [0.5, 1, 2, 4, 8]) { self.delays = delays }

    public var tries: Int { delays.count }

    /// Seconds before try `attempt` (1-based), or nil when every try is used.
    public func delay(before attempt: Int) -> Double? {
        attempt >= 1 && attempt <= delays.count ? delays[attempt - 1] : nil
    }
}
