import SwiftUI

struct DaysView: View {
    @StateObject private var viewModel = DaysViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        calendar
                        legend
                        dayPanel
                        upcoming
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
            }
            .background(ScreenBackground())
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(item: $viewModel.daySheet) { ref in
            DaySheetView(day: ref.day)
        }
        .sheet(item: $viewModel.walkSheet) { ref in
            WalkSlipView(walkID: ref.id)
        }
        .sheet(item: $viewModel.reminderForm) { route in
            ReminderFormView(route: route)
        }
    }

    private var header: some View {
        ScreenHeader(title: viewModel.monthTitle, caption: viewModel.caption) {
            HStack(spacing: 8) {
                BubbleButton(symbol: "chevron.left", size: 40) { viewModel.shiftMonth(-1) }
                if !viewModel.isCurrentMonth {
                    BubbleButton(symbol: "smallcircle.filled.circle", tint: .gold, size: 40, action: viewModel.goToday)
                        .transition(.scale.combined(with: .opacity))
                }
                BubbleButton(symbol: "chevron.right", size: 40) { viewModel.shiftMonth(1) }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: viewModel.isCurrentMonth)
        }
        .contentTransition(.opacity)
    }

    private var calendar: some View {
        MonthGrid(month: viewModel.month, selected: viewModel.selected, marks: viewModel.marks) { day in
            viewModel.select(day)
        }
        .id(viewModel.month)
        .transition(.asymmetric(
            insertion: .move(edge: viewModel.monthShift > 0 ? .trailing : .leading).combined(with: .opacity),
            removal: .opacity
        ))
        .glassCard(radius: 28, padding: 12)
        .overlay(alignment: .topTrailing) {
            Image(.elementSnowflake)
                .resizable()
                .frame(width: 46, height: 46)
                .offset(x: 12, y: -18)
                .allowsHitTesting(false)
        }
    }

    private var legend: some View {
        HStack(spacing: 16) {
            legendItem(color: .gold, text: "Ready", symbol: "hanger")
            legendItem(color: .gold, text: "Storage starts", symbol: "minus")
            legendItem(color: .frost, text: "Walk", symbol: "snowflake")
            legendItem(color: .berry, text: "Note", symbol: "circle.fill")
        }
        .frame(maxWidth: .infinity)
    }

    private func legendItem(color: Color, text: String, symbol: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 9, weight: .heavy))
                .foregroundStyle(color)
            Text(text)
                .font(.nunito(11, .heavy))
                .foregroundStyle(Color.mist)
        }
    }

    private var dayPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.selectedBadge.uppercased())
                        .font(.nunito(11, .heavy))
                        .tracking(1.4)
                        .foregroundStyle(Color.gold)
                    Text(viewModel.selectedTitle)
                        .font(.fredoka(22, .bold))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                InlineAction(title: "Open", symbol: "arrow.up.right", action: viewModel.openDay)
            }
            if viewModel.readyLines.isEmpty && viewModel.storageLines.isEmpty && viewModel.reminders.isEmpty {
                Text("A quiet day. Nothing to pick up and no fees starting.")
                    .font(.nunito(15, .semibold))
                    .foregroundStyle(Color.mist)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(viewModel.readyLines) { item in
                lineRow(item, caption: "Ready")
            }
            ForEach(viewModel.storageLines) { item in
                lineRow(item, caption: "Fees start")
            }
            ForEach(viewModel.reminders) { reminder in
                reminderRow(reminder)
            }
            if let summary = viewModel.walkSummary {
                HStack(spacing: 10) {
                    Image(systemName: "figure.walk")
                        .foregroundStyle(Color.frost)
                    Text(summary)
                        .font(.nunito(14, .heavy))
                        .foregroundStyle(Color.frost)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: 10) {
                Button(action: viewModel.planWalk) {
                    Label(viewModel.walkSummary == nil ? "Plan walk" : "Walk slip", systemImage: "figure.walk")
                }
                .buttonStyle(GlassButtonStyle(accent: .frost))
                .disabled(viewModel.waitingByThen == 0 && viewModel.selectedWalk == nil)
                Button(action: viewModel.addReminder) {
                    Label("Reminder", systemImage: "bell")
                }
                .buttonStyle(GlassButtonStyle())
            }
        }
        .glassCard(radius: 26)
    }

    private func lineRow(_ item: DayLine, caption: String) -> some View {
        HStack(spacing: 12) {
            Capsule()
                .fill(item.thread.color)
                .frame(width: 5, height: 38)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.piece)
                    .font(.fredoka(17, .semibold))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                Text(item.shop)
                    .font(.nunito(13, .bold))
                    .foregroundStyle(Color.mist)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Text(caption)
                .font(.nunito(12, .heavy))
                .foregroundStyle(caption == "Ready" ? Color.gold : Color.cherry)
        }
    }

    private func reminderRow(_ reminder: DayReminder) -> some View {
        HStack(spacing: 12) {
            Button {
                viewModel.toggleReminder(reminder.id)
            } label: {
                Image(systemName: reminder.isDone ? "checkmark.circle.fill" : "bell.circle")
                    .font(.system(size: 24))
                    .foregroundStyle(reminder.isDone ? Color.pine : Color.berry)
            }
            .buttonStyle(PressStyle(scale: 0.85))
            Text(reminder.text)
                .font(.nunito(15, .bold))
                .foregroundStyle(reminder.isDone ? Color.mist : Color.cream)
                .strikethrough(reminder.isDone, color: Color.mist)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.editReminder(reminder.id)
                }
        }
    }

    private var upcoming: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Next pickups")
            if viewModel.upcoming.isEmpty {
                HStack(spacing: 14) {
                    Image(.elementBauble)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48)
                    Text("No pickups ahead. Enjoy the holidays.")
                        .font(.nunito(15, .semibold))
                        .foregroundStyle(Color.mist)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .glassCard()
            } else {
                ForEach(viewModel.upcoming) { group in
                    Button {
                        viewModel.pick(group)
                    } label: {
                        upcomingRow(group)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }

    private func upcomingRow(_ group: PickupGroup) -> some View {
        HStack(spacing: 14) {
            VStack(spacing: 0) {
                Text(group.id.weekdayShort.uppercased())
                    .font(.nunito(11, .heavy))
                    .foregroundStyle(Color.berryDeep)
                Text(group.id.dayNumber)
                    .font(.fredoka(24, .bold))
                    .foregroundStyle(Color.ink)
            }
            .frame(width: 56, height: 60)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.paper))
            VStack(alignment: .leading, spacing: 4) {
                Text(group.lines.map(\.piece).joined(separator: ", "))
                    .font(.fredoka(17, .semibold))
                    .foregroundStyle(Color.cream)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Array(Set(group.lines.map(\.shop))).sorted().joined(separator: " · "))
                    .font(.nunito(13, .bold))
                    .foregroundStyle(Color.mist)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .heavy))
                .foregroundStyle(Color.mist)
        }
        .glassCard(radius: 22, padding: 12)
    }
}
