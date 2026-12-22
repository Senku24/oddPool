import Foundation
import OddPoolCore

/// A pace as text: "2:00" on screen, "2 minutes" for VoiceOver.
struct PaceText {
    let locale: Locale

    func short(_ pace: PaceResult) -> String {
        Duration.seconds(pace.totalSeconds)
            .formatted(.time(pattern: .minuteSecond(padMinuteToLength: 1)).locale(locale))
    }

    func spoken(_ pace: PaceResult) -> String {
        Duration.seconds(pace.totalSeconds)
            .formatted(.units(allowed: [.minutes, .seconds], width: .wide).locale(locale))
    }
}
