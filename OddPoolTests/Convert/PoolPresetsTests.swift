import OddPoolCore
import Testing

@testable import OddPool

@Suite("Pool presets")
struct PoolPresetsTests {
    @Test("Every preset is valid and none is dropped")
    func allPresent() {
        let text = ConvertFixtures.english
        let names = PoolPresets.all.map { text.short($0.length, in: $0.unit) }
        #expect(names == ["20\u{00A0}m", "25\u{00A0}m", "33⅓\u{00A0}m", "50\u{00A0}m", "25\u{00A0}yd"])
    }
}
