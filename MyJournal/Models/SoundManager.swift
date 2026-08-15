//
//  SoundManager.swift
//  MyJournal
//

import AVFoundation
import Foundation

enum JournalSound: String, CaseIterable, Identifiable {
    case softChime = "soft-chime"
    case page = "page"
    case minimal = "minimal"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .softChime:
            "Soft Chime"
        case .page:
            "Page"
        case .minimal:
            "Minimal"
        }
    }

    var fileName: String { rawValue }
    var fileExtension: String { "m4a" }
}

final class SoundManager {
    static let shared = SoundManager()

    private var audioPlayer: AVAudioPlayer?

    private init() { }

    @discardableResult
    func play(_ sound: JournalSound, enabled: Bool) -> Bool {
        guard enabled else { return false }
        guard let url = Bundle.main.url(forResource: sound.fileName, withExtension: sound.fileExtension) else {
            return false
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true, options: [])

            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = 0.55
            player.prepareToPlay()
            player.play()
            audioPlayer = player
            return true
        } catch {
            return false
        }
    }
}
