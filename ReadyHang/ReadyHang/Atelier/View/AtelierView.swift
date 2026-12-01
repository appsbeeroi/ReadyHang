import SwiftUI

struct AtelierView: View {
    @StateObject private var viewModel = AtelierViewModel()

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        kindsBlock
                        soundsBlock
                        remindersBlock
                        aboutBlock
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.immediately)
            }
            .background(ScreenBackground())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppRoute.self) { route in
                RouteDestination(route: route)
            }
        }
        .sheet(item: $viewModel.kindForm) { route in
            KindFormView(route: route)
        }
        .sheet(item: $viewModel.toneEvent) { event in
            TonePickerView(event: event)
        }
    }

    private var header: some View {
        ScreenHeader(title: "Atelier", caption: "Make it yours") {
            Image(.elementSpool)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
        }
    }

    private var kindsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Garment types") {
                InlineAction(title: "Add", symbol: "plus", action: viewModel.newKind)
            }
            VStack(spacing: 0) {
                ForEach(Array(viewModel.kinds.enumerated()), id: \.element.id) { index, kind in
                    kindRow(kind)
                    if index < viewModel.kinds.count - 1 {
                        Perforation(color: .plumLine)
                            .padding(.vertical, 4)
                    }
                }
            }
            .glassCard(padding: 12)
        }
    }

    private func kindRow(_ kind: GarmentKind) -> some View {
        HStack(spacing: 10) {
            Button {
                viewModel.editKind(kind)
            } label: {
                HStack(spacing: 12) {
                    Circle()
                        .fill(kind.thread.color)
                        .frame(width: 22, height: 22)
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.5), lineWidth: 1.5))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(kind.name)
                            .font(.fredoka(18, .semibold))
                            .foregroundStyle(kind.isHidden ? Color.mist : Color.cream)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(kind.thread.title) thread\(kind.isHidden ? " · hidden" : "")")
                            .font(.nunito(12, .heavy))
                            .foregroundStyle(Color.mist)
                    }
                    Spacer(minLength: 4)
                }
            }
            .buttonStyle(PressStyle())
            BubbleButton(symbol: kind.isHidden ? "eye.slash" : "eye", tint: kind.isHidden ? .mist : .frost, size: 34) {
                viewModel.toggleHidden(kind)
            }
            BubbleButton(symbol: "chevron.up", size: 34) { viewModel.move(kind, by: -1) }
                .opacity(viewModel.canMove(kind, by: -1) ? 1 : 0.3)
                .disabled(!viewModel.canMove(kind, by: -1))
            BubbleButton(symbol: "chevron.down", size: 34) { viewModel.move(kind, by: 1) }
                .opacity(viewModel.canMove(kind, by: 1) ? 1 : 0.3)
                .disabled(!viewModel.canMove(kind, by: 1))
        }
        .padding(.vertical, 6)
    }

    private var soundsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Sounds")
            VStack(spacing: 14) {
                Toggle(isOn: $viewModel.soundsOn) {
                    rowLabel(title: "Festive sounds", detail: "Jingles for hanging, pickups and walks", symbol: "speaker.wave.2.fill")
                }
                .toggleStyle(BaubleToggleStyle())
                ForEach(SoundEvent.allCases) { event in
                    toneRow(event)
                }
                .opacity(viewModel.soundsOn ? 1 : 0.45)
            }
            .glassCard()
        }
    }

    private func toneRow(_ event: SoundEvent) -> some View {
        HStack(spacing: 12) {
            Button {
                viewModel.chooseTone(event)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: event.symbol)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.gold)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.gold.opacity(0.14)))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(event.title)
                            .font(.fredoka(17, .semibold))
                            .foregroundStyle(Color.cream)
                        Text(viewModel.tone(for: event).title)
                            .font(.nunito(13, .heavy))
                            .foregroundStyle(Color.berry)
                    }
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(Color.mist)
                }
            }
            .buttonStyle(PressStyle())
            BubbleButton(symbol: "play.fill", tint: .gold, size: 36) {
                viewModel.preview(event)
            }
        }
    }

    private var remindersBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Reminders")
            VStack(alignment: .leading, spacing: 14) {
                CountStepper(value: $viewModel.remindHour, range: 6...22, unit: "o’clock")
                Text(viewModel.hourLine)
                    .font(.nunito(14, .bold))
                    .foregroundStyle(Color.mist)
                    .fixedSize(horizontal: false, vertical: true)
                Toggle(isOn: $viewModel.hapticsOn) {
                    rowLabel(title: "Haptics", detail: "Soft taps when you tick and collect", symbol: "hand.tap.fill")
                }
                .toggleStyle(BaubleToggleStyle())
            }
            .glassCard()
        }
    }

    private var aboutBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("About")
            VStack(spacing: 12) {
                Button(action: viewModel.openPrivacy) {
                    HStack(spacing: 12) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color.ink)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Palette.gold))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Privacy Policy")
                                .font(.fredoka(18, .semibold))
                                .foregroundStyle(Color.cream)
                            Text("How ReadyHang treats your data")
                                .font(.nunito(13, .bold))
                                .foregroundStyle(Color.mist)
                        }
                        Spacer(minLength: 4)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundStyle(Color.mist)
                    }
                    .glassCard(radius: 20, padding: 14)
                }
                .buttonStyle(PressStyle())
                Button(action: viewModel.askErase) {
                    Label("Erase all data", systemImage: "trash")
                }
                .buttonStyle(GlassButtonStyle(accent: .cherry))
                VStack(spacing: 2) {
                    Text(viewModel.stats)
                        .font(.nunito(13, .heavy))
                        .foregroundStyle(Color.mist)
                    Text(viewModel.version)
                        .font(.nunito(12, .bold))
                        .foregroundStyle(Color.mist.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 6)
            }
        }
    }

    private func rowLabel(title: String, detail: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Color.frost)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color.frost.opacity(0.14)))
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.fredoka(17, .semibold))
                    .foregroundStyle(Color.cream)
                Text(detail)
                    .font(.nunito(13, .semibold))
                    .foregroundStyle(Color.mist)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
