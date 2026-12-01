import AVFoundation

final class SoundService {
    static let shared = SoundService()

    private var players: [SoundTone: AVAudioPlayer] = [:]
    private var isPrepared = false

    func prepare() {
        guard !isPrepared else { return }
        isPrepared = true
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for tone in SoundTone.allCases {
            guard let url = Bundle.main.url(forResource: tone.fileName, withExtension: "caf"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.prepareToPlay()
            players[tone] = player
        }
    }

    func play(_ tone: SoundTone) {
        guard DataStore.shared.settings.soundsOn else { return }
        preview(tone)
    }

    func play(_ event: SoundEvent) {
        play(DataStore.shared.settings.tone(for: event))
    }

    func preview(_ tone: SoundTone) {
        prepare()
        guard let player = players[tone] else { return }
        player.currentTime = 0
        player.volume = tone == .hangerTick ? 0.5 : 0.85
        player.play()
    }
}
