//
//  ChordLibrary.swift
//  Mac-ichord
//
//  Created by Evan Liu on 2026-12-10.
//

import Foundation

struct ChordLibrary {
    static let chords: [Chord] = ChordGenerator.generateAll()
}
