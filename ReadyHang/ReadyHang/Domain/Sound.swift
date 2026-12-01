import Foundation

enum SoundTone: String, Codable, CaseIterable, Identifiable {
    case sleighBell
    case glassBauble
    case ribbonPop
    case frostChime
    case cocoaThud
    case garlandSparkle
    case ticketTear
    case hangerTick
    case dialogBell

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sleighBell: "Sleigh Bell"
        case .glassBauble: "Glass Bauble"
        case .ribbonPop: "Ribbon Pop"
        case .frostChime: "Frost Chime"
        case .cocoaThud: "Cocoa Thud"
        case .garlandSparkle: "Garland Sparkle"
        case .ticketTear: "Ticket Tear"
        case .hangerTick: "Hanger Tick"
        case .dialogBell: "Twin Bell"
        }
    }

    var mood: String {
        switch self {
        case .sleighBell: "Bright jingle"
        case .glassBauble: "Clear single ding"
        case .ribbonPop: "Soft playful pop"
        case .frostChime: "Rising four notes"
        case .cocoaThud: "Warm wooden knock"
        case .garlandSparkle: "Tiny twinkles"
        case .ticketTear: "Paper rip"
        case .hangerTick: "Quiet click"
        case .dialogBell: "Two light bells"
        }
    }

    var fileName: String {
        rawValue.prefix(1).uppercased() + rawValue.dropFirst()
    }

    var notificationFile: String {
        fileName + ".caf"
    }

    static var selectable: [SoundTone] {
        [.sleighBell, .glassBauble, .ribbonPop, .frostChime, .cocoaThud, .garlandSparkle, .dialogBell]
    }
}

enum SoundEvent: String, Codable, CaseIterable, Identifiable {
    case hung
    case ready
    case storage
    case collected
    case walkClosed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hung: "Hung"
        case .ready: "Ready"
        case .storage: "Storage"
        case .collected: "Collected"
        case .walkClosed: "Walk closed"
        }
    }

    var detail: String {
        switch self {
        case .hung: "A new ticket goes on the rail"
        case .ready: "Pickup day reminder"
        case .storage: "Storage fees are about to start"
        case .collected: "A piece comes home"
        case .walkClosed: "Every piece on the slip is picked up"
        }
    }

    var symbol: String {
        switch self {
        case .hung: "hanger"
        case .ready: "bell"
        case .storage: "clock.badge.exclamationmark"
        case .collected: "checkmark.seal"
        case .walkClosed: "figure.walk"
        }
    }

    var defaultTone: SoundTone {
        switch self {
        case .hung: .ribbonPop
        case .ready: .sleighBell
        case .storage: .cocoaThud
        case .collected: .glassBauble
        case .walkClosed: .frostChime
        }
    }
}
