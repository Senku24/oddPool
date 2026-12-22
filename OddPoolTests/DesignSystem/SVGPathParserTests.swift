import CoreGraphics
import Testing

@testable import OddPool

@Suite("SVG path parser (Flip art)")
struct SVGPathParserTests {
    @Test("Parses the commands Flip uses: M L H V C Q Z")
    func parsesCommands() throws {
        let commands = try SVGPathParser.commands(in: "M28,62 C16,50 8,49 5,55 L24,66 H98 V10 Q61,-8 92,10 Z")
        #expect(
            commands == [
                .move(CGPoint(x: 28, y: 62)),
                .curve(to: CGPoint(x: 5, y: 55), control1: CGPoint(x: 16, y: 50), control2: CGPoint(x: 8, y: 49)),
                .line(CGPoint(x: 24, y: 66)),
                .line(CGPoint(x: 98, y: 66)),
                .line(CGPoint(x: 98, y: 10)),
                .quadCurve(to: CGPoint(x: 92, y: 10), control: CGPoint(x: 61, y: -8)),
                .close,
            ])
    }

    @Test("A repeated command letter can be omitted, as in SVG")
    func implicitRepeat() throws {
        let commands = try SVGPathParser.commands(in: "M0,0 L1,1 2,2")
        #expect(commands.count == 3)
    }

    @Test("Unsupported commands and malformed numbers are errors, never skipped")
    func rejectsUnknown() {
        #expect(throws: SVGPathParser.ParseError.self) { try SVGPathParser.commands(in: "M0,0 A1,1 0 0 1 2,2") }
        #expect(throws: SVGPathParser.ParseError.self) { try SVGPathParser.commands(in: "M0") }
    }

    @Test("Every generated Flip pose parses")
    func everyPoseParses() throws {
        for pose in FlipPose.allCases {
            for element in pose.art.elements {
                if case .path(let data) = element.shape { _ = try SVGPathParser.commands(in: data) }
            }
            let outlines = FlipShapeBuilder.paths(for: pose)
            #expect(outlines.count == pose.art.elements.count && outlines.allSatisfy { !$0.isEmpty })
        }
    }
}
