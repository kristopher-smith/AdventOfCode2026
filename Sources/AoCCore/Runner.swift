import Darwin
import Foundation

public enum Runner {
    public static func main() {
        exit(run(arguments: Array(CommandLine.arguments.dropFirst())))
    }

    @discardableResult
    public static func run(arguments: [String]) -> Int32 {
        let options: Options
        do {
            options = try Options.parse(arguments)
        } catch let error as UsageError {
            warn("error: \(error.message)")
            warn(usage)
            return 2
        } catch {
            warn("error: \(error)")
            return 2
        }

        if options.help {
            print(usage)
            return 0
        }

        let selected: [any Day]
        if let requested = options.day {
            guard let day = allDays.first(where: { type(of: $0).number == requested }) else {
                let available = allDays.map { String(type(of: $0).number) }.joined(separator: ", ")
                warn("error: day \(requested) is not registered (available: \(available))")
                return 1
            }
            selected = [day]
        } else {
            selected = allDays
        }

        guard !selected.isEmpty else {
            warn("error: no days are registered")
            return 1
        }

        var hadError = false
        var timings: [(day: Int, part: Int, milliseconds: Double)] = []

        for day in selected {
            let number = type(of: day).number
            let input: LoadedInput

            do {
                input = try Inputs.load(day: number, sample: options.sample)
            } catch {
                warn("error: day \(number): \(error)")
                hadError = true
                continue
            }

            if input.isSample && !options.sample {
                warn(
                    "note: Inputs/\(fileName(day: number, sample: false)) is missing or empty; "
                        + "using \(fileName(day: number, sample: true))"
                )
            }

            if !options.quiet {
                print("Day \(number)\(input.isSample ? " (sample)" : "")")
            }

            let parts = options.part.map { [$0] } ?? [1, 2]
            for part in parts {
                let clock = ContinuousClock()
                let started = clock.now

                do {
                    let answer: String
                    switch part {
                    case 1:
                        answer = try day.part1(input.text)
                    case 2:
                        answer = try day.part2(input.text)
                    default:
                        continue
                    }

                    let elapsed = clock.now - started
                    let milliseconds = elapsed.milliseconds
                    timings.append((number, part, milliseconds))

                    if options.quiet {
                        print(answer)
                    } else if options.timing {
                        print("  Part \(part): \(answer)  (\(formatMilliseconds(milliseconds)))")
                    } else {
                        print("  Part \(part): \(answer)")
                    }
                } catch AoCError.notImplemented {
                    if !options.quiet {
                        print("  Part \(part): not implemented")
                    }
                } catch {
                    warn("error: day \(number) part \(part): \(error)")
                    hadError = true
                }
            }
        }

        if options.timing && !options.quiet && !timings.isEmpty {
            printTimingTable(timings)
        }

        return hadError ? 1 : 0
    }

    private static let usage = """
        OVERVIEW: Advent of Code 2026 runner

        USAGE: aoc [day] [options]

        ARGUMENTS:
          <day>                Day number (1-25). Defaults to every registered day.

        OPTIONS:
          -s, --sample         Use Inputs/dayNN.sample.txt
          -q, --quiet          Print only answers, one per line
          -p, --part <1|2>     Run only one part
          -t, --timing         Print per-part timings and a summary table
          -h, --help           Show this help
        """

    private static func fileName(day: Int, sample: Bool) -> String {
        String(format: "day%02d%@", day, sample ? ".sample.txt" : ".txt")
    }

    private static func warn(_ message: String) {
        FileHandle.standardError.write(Data("\(message)\n".utf8))
    }

    private static func formatMilliseconds(_ milliseconds: Double) -> String {
        if milliseconds >= 1000 {
            return String(format: "%.3f s", milliseconds / 1000)
        }
        if milliseconds >= 10 {
            return String(format: "%.1f ms", milliseconds)
        }
        return String(format: "%.3f ms", milliseconds)
    }

    private static func printTimingTable(
        _ timings: [(day: Int, part: Int, milliseconds: Double)]
    ) {
        print("")
        print("\(pad("Day", 3, right: true))  \(pad("Part", 4, right: true))  \(pad("Time", 9, right: true))")
        print("\(String(repeating: "-", count: 3))  \(String(repeating: "-", count: 4))  \(String(repeating: "-", count: 9))")

        for timing in timings {
            let time = formatMilliseconds(timing.milliseconds)
            print("\(pad(String(timing.day), 3, right: true))  \(pad(String(timing.part), 4, right: true))  \(pad(time, 9, right: true))")
        }

        let total = timings.reduce(0.0) { $0 + $1.milliseconds }
        print("\(pad("", 3, right: true))  \(pad("", 4, right: true))  \(pad(String(repeating: "-", count: 9), 9, right: true))")
        print("\(pad("", 3, right: true))  \(pad("total", 4, right: true))  \(pad(formatMilliseconds(total), 9, right: true))")
    }

    private static func pad(_ string: String, _ width: Int, right: Bool) -> String {
        guard string.count < width else { return string }
        let padding = String(repeating: " ", count: width - string.count)
        return right ? padding + string : string + padding
    }
}

private struct UsageError: Error {
    let message: String
}

private struct Options {
    var day: Int?
    var sample = false
    var quiet = false
    var timing = false
    var part: Int?
    var help = false

    static func parse(_ arguments: [String]) throws -> Options {
        var options = Options()
        var positionals: [String] = []
        var index = 0

        while index < arguments.count {
            let argument = arguments[index]

            switch argument {
            case "-s", "--sample":
                options.sample = true
            case "-q", "--quiet":
                options.quiet = true
            case "-t", "--timing":
                options.timing = true
            case "-h", "--help":
                options.help = true
            case "-p", "--part":
                index += 1
                guard index < arguments.count else {
                    throw UsageError(message: "option \(argument) requires a value")
                }
                options.part = try parsePart(arguments[index])
            default:
                if argument.hasPrefix("--part=") {
                    options.part = try parsePart(String(argument.dropFirst("--part=".count)))
                } else if argument.hasPrefix("-p"), argument.count > 2 {
                    options.part = try parsePart(String(argument.dropFirst(2)))
                } else if argument.hasPrefix("-") {
                    throw UsageError(message: "unknown option \(argument)")
                } else {
                    positionals.append(argument)
                }
            }

            index += 1
        }

        if options.help {
            return options
        }

        guard positionals.count <= 1 else {
            throw UsageError(message: "expected at most one day, got \(positionals.count)")
        }

        if let positional = positionals.first {
            guard let day = Int(positional), (1...25).contains(day) else {
                throw UsageError(message: "day must be an integer from 1 to 25, got \(positional)")
            }
            options.day = day
        }

        return options
    }

    private static func parsePart(_ value: String) throws -> Int {
        guard let part = Int(value), part == 1 || part == 2 else {
            throw UsageError(message: "part must be 1 or 2, got \(value)")
        }
        return part
    }
}

private extension Duration {
    var milliseconds: Double {
        let parts = components
        return Double(parts.seconds) * 1000
            + Double(parts.attoseconds) / 1_000_000_000_000_000
    }
}
