import SwiftUI

struct DaySheetView: View {
    @StateObject private var viewModel: DaySheetViewModel
    @Environment(\.dismiss) private var dismiss

    init(day: Date) {
        _viewModel = StateObject(wrappedValue: DaySheetViewModel(day: day))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: viewModel.title, art: .elementSnowflake) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if viewModel.isQuiet {
                        EmptyStateView(art: .elementBauble, title: "A quiet day", message: "Nothing to pick up and no storage fees start on this day.")
                    }
                    readySection
                    storageSection
                    walkSection
                    reminderSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .ticketDialog($viewModel.dialog)
        .sheet(item: $viewModel.readyPick) { ref in
            DatePickSheet(title: "New ready day", initial: viewModel.readyInitial(ref.id), minDate: viewModel.readyMinimum(ref.id)) { date in
                viewModel.setReady(ref.id, date)
            }
        }
        .sheet(item: $viewModel.movePick) { ref in
            DatePickSheet(title: "Move to another walk", initial: viewModel.day.adding(days: 1), minDate: Date(), quickDays: [0, 1, 2, 3, 7]) { date in
                viewModel.move(ref.id, to: date)
            }
        }
        .sheet(item: $viewModel.walkSheet) { ref in
            WalkSlipView(walkID: ref.id)
        }
        .sheet(item: $viewModel.reminderForm) { route in
            ReminderFormView(route: route)
        }
        .presentationDetents([.large])
        .sheetChrome()
    }

    @ViewBuilder
    private var readySection: some View {
        if !viewModel.readyCards.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle("Ready this day")
                ForEach(viewModel.readyCards) { card in
                    VStack(spacing: 10) {
                        HangerTicketCard(content: card) {
                            viewModel.collect(card.id)
                        }
                        HStack(spacing: 8) {
                            InlineAction(title: "Shop moved it", symbol: "calendar", tint: .frost) {
                                viewModel.readyPick = IDRef(id: card.id)
                            }
                            if viewModel.isInWalk(card.id) {
                                InlineAction(title: "In this walk", symbol: "checkmark", tint: .pine) {
                                    viewModel.removeFromWalk(card.id)
                                }
                            } else {
                                InlineAction(title: "Add to walk", symbol: "figure.walk", tint: .gold) {
                                    viewModel.addToWalk(card.id)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var storageSection: some View {
        if !viewModel.storageCards.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle("Storage fees start")
                ForEach(viewModel.storageCards) { card in
                    HangerTicketCard(content: card) {
                        viewModel.collect(card.id)
                    }
                }
            }
        }
    }

    private var walkSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Walk")
            if let walk = viewModel.walk {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(viewModel.walkCards) { card in
                        HStack(spacing: 12) {
                            Image(systemName: walk.checkedIDs.contains(card.id) ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20))
                                .foregroundStyle(walk.checkedIDs.contains(card.id) ? Color.pine : Color.mist)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(card.piece)
                                    .font(.fredoka(17, .semibold))
                                    .foregroundStyle(Color.cream)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(card.shop)
                                    .font(.nunito(13, .bold))
                                    .foregroundStyle(Color.mist)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 6)
                            if !walk.isClosed {
                                BubbleButton(symbol: "arrow.right", tint: .gold, size: 36) {
                                    viewModel.movePick = IDRef(id: card.id)
                                }
                                BubbleButton(symbol: "minus", tint: .cherry, size: 36) {
                                    viewModel.removeFromWalk(card.id)
                                }
                            }
                        }
                    }
                    if !walk.isClosed {
                        Button(action: viewModel.planWalk) {
                            Label("Open walk slip", systemImage: "list.bullet.rectangle")
                        }
                        .buttonStyle(CandyButtonStyle(tint: Palette.grape, glow: .grape))
                    }
                }
                .glassCard()
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(viewModel.candidates > 0 ? "\(viewModel.candidates.plural("piece")) can be picked up by this day." : "Nothing is ready by this day yet.")
                        .font(.nunito(15, .semibold))
                        .foregroundStyle(Color.mist)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: viewModel.planWalk) {
                        Label("Plan a walk", systemImage: "figure.walk")
                    }
                    .buttonStyle(GlassButtonStyle(accent: .frost))
                    .disabled(viewModel.candidates == 0)
                }
                .glassCard()
            }
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Reminders") {
                InlineAction(title: "Add", symbol: "plus") {
                    viewModel.reminderForm = .new(viewModel.day)
                }
            }
            ForEach(viewModel.reminders) { reminder in
                HStack(spacing: 12) {
                    Button {
                        viewModel.toggleReminder(reminder.id)
                    } label: {
                        Image(systemName: reminder.isDone ? "checkmark.circle.fill" : "bell.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(reminder.isDone ? Color.pine : Color.berry)
                    }
                    .buttonStyle(PressStyle(scale: 0.85))
                    Text(reminder.text)
                        .font(.nunito(16, .bold))
                        .foregroundStyle(reminder.isDone ? Color.mist : Color.cream)
                        .strikethrough(reminder.isDone, color: Color.mist)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 6)
                    BubbleButton(symbol: "pencil", size: 34) {
                        viewModel.reminderForm = .edit(reminder.id)
                    }
                }
                .glassCard(radius: 18, padding: 12)
            }
        }
    }
}
