//
//  InstrumentSettings.swift
//  Mac-ichord
//
//  Created by Evan Liu on 2026-12-10.
//

import SwiftUI

@Observable
class InstrumentState {

    var selectedChord: Chord = ChordLibrary.chords[0]

    func selectChord(_ chord: Chord) {
        selectedChord = chord
    }

    func selectChord(for key: String) {
        if let chord = ChordLibrary.chords.first(
            where: { $0.id.lowercased() == key.lowercased() }
        ) {
            selectedChord = chord
        }
    }
}
