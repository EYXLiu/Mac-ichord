//
//  ChordGenerator.swift
//  Mac-ichord
//
//  Created by Evan Liu on 2026-12-10.
//

import Foundation

struct ChordGenerator {

    static let chordTypes: [(name: String, symbol: String, intervals: [Int])] = [
        ("Major", "", [0, 4, 7]),
        ("Minor", "m", [0, 3, 7]),
        ("Dominant 7", "7", [0, 4, 7, 10]),
        ("Major 7", "maj7", [0, 4, 7, 11]),
        ("Minor 7", "m7", [0, 3, 7, 10]),
        ("Diminished", "dim", [0, 3, 6]),
        ("Augmented", "aug", [0, 4, 8]),
        ("Sus2", "sus2", [0, 2, 7]),
        ("Sus4", "sus4", [0, 5, 7]),
        ("Sixth", "6", [0, 4, 7, 9]),
        ("Minor 6", "m6", [0, 3, 7, 9])
    ]

    static let keys = [
        ("C", 0), ("C#", 1), ("D", 2),
        ("D#", 3), ("E", 4), ("F", 5),
        ("F#", 6), ("G", 7), ("G#", 8),
        ("A", 9), ("A#", 10), ("B", 11)
    ]

    static func generateAll() -> [Chord] {
        var chords: [Chord] = []

        for (key, semitone) in keys {
            for type in chordTypes {

                let root = 48 + semitone

                let notes: [UInt8] = type.intervals.flatMap { interval in
                    (0..<3).map { octave in
                        UInt8(root + interval + (octave * 12))
                    }
                }

                chords.append(
                    Chord(
                        id: "\(key)\(type.symbol)",
                        name: "\(key) \(type.name)",
                        symbol: "\(key)\(type.symbol)",
                        notes: notes
                    )
                )
            }
        }

        return chords
    }
}
