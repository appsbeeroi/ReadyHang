import SwiftUI

struct DayMarks: Hashable {
    var ready = 0
    var storageStarts = false
    var walk = false
    var reminders = 0
}

struct MonthGrid: View {
    let month: Date
    let selected: Date?
    var marks: (Date) -> DayMarks = { _ in DayMarks() }
    var minDate: Date?
    let onSelect: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    private var weekdaySymbols: [String] {
        let symbols = Calendar.app.veryShortStandaloneWeekdaySymbols
        let shift = Calendar.app.firstWeekday - 1
        return Array(symbols[shift...] + symbols[..<shift])
    }

    private var cells: [Date?] {
        let calendar = Calendar.app
        let start = month.monthStart
        let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        let weekday = calendar.component(.weekday, from: start)
        let lead = (weekday - calendar.firstWeekday + 7) % 7
        var result: [Date?] = Array(repeating: nil, count: lead)
        for day in 0..<count {
            result.append(start.adding(days: day))
        }
        while result.count % 7 != 0 {
            result.append(nil)
        }
        return result
    }

    var body: some View {
        VStack(spacing: 8) {
            weekdays
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(cells.enumerated()), id: \.offset) { item in
                    if let day = item.element {
                        dayCell(day)
                    } else {
                        Color.clear.frame(height: 54)
                    }
                }
            }
        }
    }

    private var weekdays: some View {
        HStack(spacing: 6) {
            ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { item in
                Text(item.element)
                    .font(.nunito(12, .heavy))
                    .foregroundStyle(Color.mist.opacity(0.8))
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let mark = marks(day)
        let isSelected = selected.map { $0.isSameDay(as: day) } ?? false
        let isToday = day.isSameDay(as: Date())
        let isLocked = minDate.map { day.dayStart < $0.dayStart } ?? false
        return Button {
            guard !isLocked else { return }
            HapticService.select()
            onSelect(day)
        } label: {
            VStack(spacing: 3) {
                Text(day.dayNumber)
                    .font(.fredoka(17, isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? Color.ink : (isLocked ? Color.mist.opacity(0.35) : Color.cream))
                markRow(mark, selected: isSelected)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(isSelected ? AnyShapeStyle(Palette.gold) : AnyShapeStyle(Color.plumNight.opacity(mark.ready > 0 ? 0.65 : 0.35)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(isToday && !isSelected ? Color.berry : Color.clear, lineWidth: 1.6)
            )
            .overlay(alignment: .bottom) {
                if mark.storageStarts {
                    Capsule()
                        .fill(isSelected ? Color.cherry : Color.gold)
                        .frame(height: 3)
                        .padding(.horizontal, 10)
                        .padding(.bottom, 4)
                }
            }
        }
        .buttonStyle(PressStyle(scale: 0.9))
    }

    private func markRow(_ mark: DayMarks, selected: Bool) -> some View {
        HStack(spacing: 3) {
            if mark.ready > 0 {
                HStack(spacing: 1) {
                    Image(.tabRail)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 10, height: 10)
                    Text("\(mark.ready)")
                        .font(.nunito(10, .heavy))
                }
                .foregroundStyle(selected ? Color.berryDeep : Color.gold)
            }
            if mark.walk {
                Image(systemName: "snowflake")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(selected ? Color.grape : Color.frost)
            }
            if mark.reminders > 0 {
                Circle()
                    .fill(Color.berry)
                    .frame(width: 5, height: 5)
            }
        }
        .frame(height: 12)
    }
}

struct DatePickSheet: View {
    let title: String
    let initial: Date
    var minDate: Date?
    var base: Date?
    var quickDays: [Int] = [0, 1, 3, 7, 14]
    let onPick: (Date) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var month: Date
    @State private var selected: Date

    init(title: String, initial: Date, minDate: Date? = nil, base: Date? = nil, quickDays: [Int] = [0, 1, 3, 7, 14], onPick: @escaping (Date) -> Void) {
        self.title = title
        self.initial = initial
        self.minDate = minDate
        self.base = base
        self.quickDays = quickDays
        self.onPick = onPick
        _month = State(initialValue: initial.monthStart)
        _selected = State(initialValue: initial.dayStart)
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: title, art: .elementSnowflake) { dismiss() }
            ScrollView {
                VStack(spacing: 18) {
                    quickRow
                    monthBar
                    MonthGrid(month: month, selected: selected, minDate: minDate) { day in
                        withAnimation(.snappy) { selected = day }
                    }
                    .glassCard(padding: 12)
                    Button {
                        onPick(selected)
                        dismiss()
                    } label: {
                        Text("Set \(selected.weekdayDay)")
                    }
                    .buttonStyle(CandyButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .presentationDetents([.large])
        .sheetChrome()
    }

    private var quickRow: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(quickDays, id: \.self) { offset in
                    let day = (base ?? Date()).dayStart.adding(days: offset)
                    ChipButton(title: quickTitle(offset), isOn: selected.isSameDay(as: day)) {
                        withAnimation(.snappy) {
                            selected = day
                            month = day.monthStart
                        }
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func quickTitle(_ offset: Int) -> String {
        if base == nil {
            switch offset {
            case 0: return "Today"
            case 1: return "Tomorrow"
            default: return "In \(offset) days"
            }
        }
        return offset == 0 ? "Same day" : "+\(offset.plural("day"))"
    }

    private var monthBar: some View {
        HStack {
            BubbleButton(symbol: "chevron.left", size: 38) {
                withAnimation(.snappy) { month = month.adding(months: -1) }
            }
            Spacer()
            Text("\(month.monthTitle) \(month.yearTitle)")
                .font(.fredoka(20, .semibold))
                .foregroundStyle(Color.cream)
            Spacer()
            BubbleButton(symbol: "chevron.right", size: 38) {
                withAnimation(.snappy) { month = month.adding(months: 1) }
            }
        }
    }
}

struct DateField: View {
    let label: String
    @Binding var date: Date
    var minDate: Date?
    var base: Date?
    var hint: String?
    @State private var picking = false

    var body: some View {
        FieldBox(label: label, hint: hint) {
            Button {
                HapticService.tap()
                picking = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.gold)
                    Text(date.longDay)
                        .font(.nunito(17, .bold))
                        .foregroundStyle(Color.cream)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(Color.mist)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 15)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.plumNight.opacity(0.55)))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.plumLine, lineWidth: 1))
            }
            .buttonStyle(PressStyle())
        }
        .sheet(isPresented: $picking) {
            DatePickSheet(title: label.capitalized, initial: date, minDate: minDate, base: base) { picked in
                date = picked
            }
        }
    }
}
