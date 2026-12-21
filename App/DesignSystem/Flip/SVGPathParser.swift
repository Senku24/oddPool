import CoreGraphics

/// Parses the small, absolute subset of SVG path data the Flip art uses (M L H V C Q Z), so the
/// SwiftUI paths are the same numbers as `design/flip/*.svg`. Anything else is an error.
enum SVGPathParser {
    /// One drawing command in absolute coordinates.
    enum Command: Equatable {
        case move(CGPoint)
        case line(CGPoint)
        case curve(to: CGPoint, control1: CGPoint, control2: CGPoint)
        case quadCurve(to: CGPoint, control: CGPoint)
        case close
    }

    /// Why path data could not be read.
    enum ParseError: Error, Equatable {
        case unsupportedCommand(Character)
        case missingNumber
        case dataBeforeCommand
    }

    /// The commands in `data`, in order. H and V become lines.
    static func commands(in data: String) throws(ParseError) -> [Command] {
        var tokens = Tokens(data)
        var commands: [Command] = []
        var current = CGPoint.zero
        var command: Character?
        while let token = tokens.peek() {
            if case .letter(let letter) = token {
                tokens.advance()
                command = letter
            }
            guard let active = command else { throw .dataBeforeCommand }
            switch active {
            case "M":
                current = try tokens.point()
                commands.append(.move(current))
                command = "L"  // extra pairs after M are lines, as in SVG
            case "L":
                current = try tokens.point()
                commands.append(.line(current))
            case "H":
                current = CGPoint(x: try tokens.number(), y: current.y)
                commands.append(.line(current))
            case "V":
                current = CGPoint(x: current.x, y: try tokens.number())
                commands.append(.line(current))
            case "C":
                let control1 = try tokens.point()
                let control2 = try tokens.point()
                current = try tokens.point()
                commands.append(.curve(to: current, control1: control1, control2: control2))
            case "Q":
                let control = try tokens.point()
                current = try tokens.point()
                commands.append(.quadCurve(to: current, control: control))
            case "Z":
                commands.append(.close)
                command = nil
            default:
                throw .unsupportedCommand(active)
            }
        }
        return commands
    }
}

/// Splits path data into command letters and numbers.
private struct Tokens {
    enum Token {
        case letter(Character)
        case number(CGFloat)
    }

    private var items: [Token]
    private var index = 0

    init(_ data: String) {
        var items: [Token] = []
        var number = ""
        func flush() {
            if let value = Double(number) { items.append(.number(CGFloat(value))) }
            number = ""
        }
        for character in data {
            if character.isLetter {
                flush()
                items.append(.letter(character))
            } else if character == "-", !number.isEmpty, number.last != "e" {
                flush()
                number.append(character)
            } else if character.isNumber || character == "." || character == "-" {
                number.append(character)
            } else {
                flush()
            }
        }
        flush()
        self.items = items
    }

    func peek() -> Token? { index < items.count ? items[index] : nil }

    mutating func advance() { index += 1 }

    mutating func number() throws(SVGPathParser.ParseError) -> CGFloat {
        guard case .number(let value) = peek() else { throw .missingNumber }
        advance()
        return value
    }

    mutating func point() throws(SVGPathParser.ParseError) -> CGPoint {
        let x = try number()
        return CGPoint(x: x, y: try number())
    }
}
