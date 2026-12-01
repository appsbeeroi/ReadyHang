import SwiftUI

struct TicketCardContent: Identifiable, Hashable {
    var id: UUID
    var piece: String
    var kind: String?
    var thread: ThreadColor
    var shop: String
    var stamp: String?
    var status: DropStatus
    var droppedOn: Date
    var readyOn: Date
    var holdUntil: Date
    var collectedOn: Date?
    var hasPhoto: Bool
    var fee: Double?

    var progress: Double {
        let total = max(1, droppedOn.days(until: holdUntil))
        let passed = droppedOn.days(until: Date())
        return min(1, max(0, Double(passed) / Double(total)))
    }

    var readyMark: Double {
        let total = max(1, droppedOn.days(until: holdUntil))
        return min(1, max(0, Double(droppedOn.days(until: readyOn)) / Double(total)))
    }

    var stubValue: String {
        let today = Date()
        switch status {
        case .inWork:
            let left = today.days(until: readyOn)
            return left <= 0 ? "0" : "\(left)"
        case .ready:
            return "\(max(0, today.days(until: holdUntil)))"
        case .storage:
            return "+\(max(1, holdUntil.days(until: today)))"
        case .collected:
            return collectedOn?.dayNumber ?? "✓"
        }
    }

    var stubCaption: String {
        switch status {
        case .inWork: stubValue == "1" ? "day to ready" : "days to ready"
        case .ready: stubValue == "1" ? "free day left" : "free days left"
        case .storage: "storage days"
        case .collected: collectedOn?.formatted(.dateTime.locale(Locale(identifier: "en_US")).month(.abbreviated)) ?? "home"
        }
    }
}

struct HangerTicketCard: View {
    let content: TicketCardContent
    var onCollect: (() -> Void)?

    private let stubWidth: CGFloat = 96

    var body: some View {
        VStack(spacing: 0) {
            string
            ticket
        }
    }

    private var string: some View {
        Rectangle()
            .fill(Palette.gold)
            .frame(width: 2, height: 16)
    }

    private var ticket: some View {
        HStack(spacing: 0) {
            main
            Perforation(axis: .vertical, color: .plumLine)
                .padding(.vertical, 14)
            stub
                .frame(width: stubWidth)
        }
        .background(Palette.paper)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(content.thread.color)
                .frame(width: 6)
        }
        .clipShape(TicketShape(radius: 22, notch: 10, stubFromTrailing: stubWidth))
        .overlay(alignment: .top) {
            Circle()
                .fill(Color.plumNight)
                .frame(width: 10, height: 10)
                .overlay(Circle().strokeBorder(Color.goldDeep, lineWidth: 1.5))
                .padding(.top, 8)
        }
        .shadow(color: Color.black.opacity(0.28), radius: 14, y: 8)
    }

    private var main: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                if let kind = content.kind {
                    Text(kind.uppercased())
                        .font(.nunito(11, .heavy))
                        .tracking(1.4)
                        .foregroundStyle(Color.plumLine)
                }
                if content.hasPhoto {
                    Image(systemName: "doc.text.image")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.plumLine)
                }
                Spacer(minLength: 4)
                StatusPill(status: content.status, compact: true)
            }
            Text(content.piece)
                .font(.fredoka(22, .bold))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 6) {
                Image(.tabShops)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 14, height: 14)
                    .padding(.top, 2)
                Text(content.shop)
                    .font(.nunito(15, .bold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Color.ink.opacity(0.65))
            if let stamp = content.stamp, !stamp.isEmpty {
                Text("“\(stamp)”")
                    .font(.nunito(13, .heavy))
                    .foregroundStyle(Color.berryDeep)
                    .fixedSize(horizontal: false, vertical: true)
            }
            thread
            dates
        }
        .padding(.leading, 20)
        .padding(.trailing, 14)
        .padding(.top, 24)
        .padding(.bottom, 16)
    }

    private var thread: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.ink.opacity(0.08))
                Capsule()
                    .fill(content.status.color)
                    .frame(width: max(8, proxy.size.width * content.progress))
                Circle()
                    .fill(Color.gold)
                    .frame(width: 9, height: 9)
                    .overlay(Circle().strokeBorder(Color.cream, lineWidth: 1.5))
                    .offset(x: proxy.size.width * content.readyMark - 4.5)
            }
        }
        .frame(height: 6)
        .padding(.top, 4)
    }

    private var dates: some View {
        HStack(spacing: 0) {
            dateBlock("Dropped", content.droppedOn, alignment: .leading)
            dateBlock("Ready", content.readyOn, alignment: .center)
            dateBlock("Free until", content.holdUntil, alignment: .trailing)
        }
    }

    private func dateBlock(_ title: String, _ date: Date, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            Text(title.uppercased())
                .font(.nunito(9, .heavy))
                .tracking(0.8)
                .foregroundStyle(Color.ink.opacity(0.45))
            Text(date.shortDay)
                .font(.nunito(13, .heavy))
                .foregroundStyle(Color.ink.opacity(0.8))
        }
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
    }

    private var stub: some View {
        VStack(spacing: 4) {
            Text(content.stubValue)
                .font(.fredoka(32, .bold))
                .foregroundStyle(content.status == .storage ? Color.cherry : Color.ink)
                .minimumScaleFactor(0.6)
            Text(content.stubCaption.uppercased())
                .font(.nunito(10, .heavy))
                .tracking(0.6)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.ink.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
            if let fee = content.fee {
                Text(fee.money)
                    .font(.nunito(12, .heavy))
                    .foregroundStyle(Color.cherry)
            }
            if let onCollect, content.status != .collected {
                Button {
                    HapticService.tap()
                    onCollect()
                } label: {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.cream)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(LinearGradient(colors: [Color.pine, Color.pine.opacity(0.75)], startPoint: .top, endPoint: .bottom)))
                        .shadow(color: Color.pine.opacity(0.45), radius: 8, y: 4)
                }
                .buttonStyle(PressStyle(scale: 0.85))
                .padding(.top, 6)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 16)
    }
}
