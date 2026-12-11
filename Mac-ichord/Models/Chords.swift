//
//  Chords.swift
//  Mac-ichord
//
//  Created by Evan Liu on 2026-12-10.
//

import Foundation

struct Chord: Identifiable, Hashable {
    let id: String
    let name: String
    let symbol: String
    let notes: [UInt8]

    init(
        id: String,
        name: String,
        symbol: String,
        notes: [UInt8]
    ) {
        self.id = id
        self.name = name
        self.symbol = symbol
        self.notes = notes
    }
}
