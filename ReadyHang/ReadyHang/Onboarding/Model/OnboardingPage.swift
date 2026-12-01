import SwiftUI

struct OnboardingPage: Identifiable {
    let id: Int
    let art: ImageResource
    let eyebrow: String
    let title: String
    let message: String
    let glow: Color

    static let all: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            art: .elementTicket,
            eyebrow: "Paper slips get lost",
            title: "Keep every ticket",
            message: "Snap the slip from the cleaner or the tailor. The photo stays here even when the paper is gone.",
            glow: .berry
        ),
        OnboardingPage(
            id: 1,
            art: .elementHanger,
            eyebrow: "Your own rail",
            title: "Know the pickup day",
            message: "Each piece hangs with the day you dropped it, the day it is ready and the last free day.",
            glow: .gold
        ),
        OnboardingPage(
            id: 2,
            art: .elementBauble,
            eyebrow: "No surprise fees",
            title: "Beat storage charges",
            message: "A soft jingle reminds you before the shop starts charging to keep your coat on their hook.",
            glow: .grape
        ),
        OnboardingPage(
            id: 3,
            art: .elementEmptyRail,
            eyebrow: "One trip, all pieces",
            title: "Walk once, collect all",
            message: "Plan a single walk, tick pieces off at the counter and close it with a festive chime.",
            glow: .frost
        )
    ]
}
