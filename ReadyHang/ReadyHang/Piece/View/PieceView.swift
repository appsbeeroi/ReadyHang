import SwiftUI

struct PieceView: View {
    @StateObject private var viewModel: PieceViewModel
    @Environment(\.dismiss) private var dismiss

    init(pieceID: UUID) {
        _viewModel = StateObject(wrappedValue: PieceViewModel(pieceID: pieceID))
    }

    var body: some View {
        VStack(spacing: 0) {
            NavHeader(title: "Piece", back: { dismiss() }) {
                BubbleButton(symbol: "pencil", action: viewModel.startRename)
            }
            if let piece = viewModel.piece {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        hero(piece)
                        stats
                        seasonBlock(piece)
                        kindBlock(piece)
                        notes(piece)
                        history
                        actions(piece)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
            } else {
                Spacer()
            }
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $viewModel.form) { route in
            DropFormView(route: route)
        }
    }

    private func hero(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text((viewModel.kind?.name ?? "Piece").uppercased())
                    .font(.nunito(12, .heavy))
                    .tracking(1.6)
                    .foregroundStyle(Color.plumLine)
                Spacer()
                if piece.isRetired {
                    Text("Retired")
                        .font(.nunito(12, .heavy))
                        .foregroundStyle(Color.cream)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.plumLine))
                }
            }
            if viewModel.isRenaming {
                HStack(spacing: 10) {
                    TextField("", text: $viewModel.nameText, prompt: Text("Piece name").foregroundStyle(Color.ink.opacity(0.4)))
                        .font(.fredoka(24, .bold))
                        .foregroundStyle(Color.ink)
                        .tint(Color.berry)
                        .submitLabel(.done)
                        .onSubmit(viewModel.saveName)
                    Button(action: viewModel.saveName) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 15, weight: .heavy))
                            .foregroundStyle(Color.cream)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Palette.candy))
                    }
                    .buttonStyle(PressStyle(scale: 0.85))
                }
            } else {
                Text(piece.name)
                    .font(.fredoka(30, .bold))
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("Sent \(viewModel.drops.count.plural("time")) · mostly to \(viewModel.favoriteShop)")
                .font(.nunito(15, .bold))
                .foregroundStyle(Color.ink.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .padding(.top, 46)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TagShape(radius: 22, cut: 30).fill(Palette.paper))
        .overlay(alignment: .top) {
            Capsule()
                .fill(viewModel.kind?.thread.color ?? .lilac)
                .frame(width: 60, height: 5)
                .padding(.top, 34)
        }
        .shadow(color: .black.opacity(0.25), radius: 14, y: 8)
    }

    private var stats: some View {
        HStack(spacing: 10) {
            stat(value: viewModel.totalSpent, title: "spent")
            stat(value: viewModel.averageWait, title: "avg wait")
            stat(value: "\(viewModel.drops.count)", title: "visits")
        }
    }

    private func stat(value: String, title: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.fredoka(20, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
            Text(title.uppercased())
                .font(.nunito(10, .heavy))
                .tracking(1)
                .foregroundStyle(Color.mist)
        }
        .frame(maxWidth: .infinity)
        .glassCard(radius: 18, padding: 12)
    }

    private func seasonBlock(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Season")
            FlowLayout(spacing: 8) {
                ForEach(Season.allCases) { season in
                    ChipButton(title: season.title, symbol: season.symbol, isOn: piece.season == season) {
                        viewModel.setSeason(season)
                    }
                }
            }
        }
    }

    private func kindBlock(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Type")
            FlowChips(items: viewModel.kinds) { kind in
                ChipButton(title: kind.name, dot: kind.thread.color, isOn: piece.kindID == kind.id) {
                    viewModel.setKind(kind.id)
                }
            }
        }
    }

    private func notes(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Condition notes")
            HStack(alignment: .bottom, spacing: 10) {
                CandyTextField(placeholder: "Stain gone, hem too short…", text: $viewModel.noteText, symbol: "text.badge.plus")
                Button(action: viewModel.addNote) {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(Color.cream)
                        .frame(width: 52, height: 52)
                        .background(Circle().fill(Palette.candy))
                }
                .buttonStyle(PressStyle(scale: 0.88))
                .disabled(viewModel.noteText.trimmed.isEmpty)
                .opacity(viewModel.noteText.trimmed.isEmpty ? 0.5 : 1)
            }
            ForEach(piece.notes) { note in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "quote.opening")
                        .foregroundStyle(Color.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(note.text)
                            .font(.nunito(16, .bold))
                            .foregroundStyle(Color.cream)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(note.date.shortDay)
                            .font(.nunito(12, .heavy))
                            .foregroundStyle(Color.mist)
                    }
                    Spacer(minLength: 6)
                    BubbleButton(symbol: "trash", tint: .cherry, size: 32) {
                        viewModel.deleteNote(note.id)
                    }
                }
                .glassCard(radius: 18, padding: 12)
            }
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Every drop")
            VStack(spacing: 12) {
                ForEach(viewModel.drops) { drop in
                    historyRow(drop)
                }
            }
        }
    }

    private func historyRow(_ drop: Drop) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(viewModel.shopName(drop))
                        .font(.fredoka(17, .semibold))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(drop.droppedOn.shortDay) → \(drop.collectedOn?.shortDay ?? drop.readyOn.shortDay)")
                        .font(.nunito(13, .bold))
                        .foregroundStyle(Color.mist)
                }
                Spacer(minLength: 6)
                StatusPill(status: viewModel.status(drop), compact: true)
            }
            if viewModel.priceEditing == drop.id {
                HStack(spacing: 10) {
                    CandyTextField(placeholder: "Price", text: $viewModel.priceText, keyboard: .decimalPad, symbol: "banknote")
                    Button(action: viewModel.savePrice) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundStyle(Color.cream)
                            .frame(width: 50, height: 50)
                            .background(Circle().fill(Palette.candy))
                    }
                    .buttonStyle(PressStyle(scale: 0.88))
                }
            } else {
                HStack(spacing: 8) {
                    InlineAction(title: drop.price.map { $0.money } ?? "Add price", symbol: "banknote") {
                        viewModel.editPrice(drop)
                    }
                    NavigationLink(value: AppRoute.ticket(drop.id)) {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.text")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                            Text("Ticket")
                                .font(.nunito(14, .heavy))
                        }
                        .foregroundStyle(Color.lilac)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.lilac.opacity(0.14)))
                    }
                    .buttonStyle(PressStyle(scale: 0.92))
                    Spacer(minLength: 0)
                }
            }
        }
        .glassCard(radius: 20, padding: 14)
    }

    private func actions(_ piece: Piece) -> some View {
        VStack(spacing: 10) {
            if !piece.isRetired {
                Button(action: viewModel.sendAgain) {
                    Label("Send again", systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(CandyButtonStyle())
            }
            Button(action: viewModel.toggleRetire) {
                Label(piece.isRetired ? "Back in rotation" : "Retire this piece", systemImage: piece.isRetired ? "arrow.uturn.backward" : "archivebox")
            }
            .buttonStyle(GlassButtonStyle(accent: piece.isRetired ? .pine : .cherry))
        }
    }
}
