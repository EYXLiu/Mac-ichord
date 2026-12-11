//
//  ContentView.swift
//  Mac-ichord
//
//  Created by Evan Liu on 2026-12-10.
//

import SwiftUI
import AppKit

struct ContentView: View {

    @State private var instrument = InstrumentState()
    @State private var audio = AudioEngine()
    @State private var activeNote: UInt8?
    @State private var lastNoteIndex: Int?
    @FocusState private var keyboardFocused: Bool
    @State private var globalTrackpad = TrackpadHandler()

    private let keys = [
        "C#", "G#", "D#", "A#", "F", "C",
        "G", "D", "A", "E", "B", "F#"
    ]

    private func chord(for key: String, quality: String) -> Chord? {
        ChordLibrary.chords.first {
            $0.symbol == key + quality
        }
    }

    var body: some View {

        VStack(spacing: 25) {
            
            VStack(spacing: 5) {
                
                Text("MAC-ICHORD")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text(instrument.selectedChord.name)
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            
            VStack(spacing: 15) {
                chordRow(title: "MAJOR", quality: "")
                chordRow(title: "MINOR", quality: "m")
                chordRow(title: "7TH", quality: "7")
            }
            .padding(20)
            .background(Color.gray.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            
            Spacer()
            
            
            Color.clear
                .frame(height: 1)
                .onAppear {
                    globalTrackpad.onPositionChanged = { position in
                        guard let position else {
                            activeNote = nil
                            lastNoteIndex = nil
                            return
                        }
                        
                        let notes = instrument.selectedChord.notes
                        guard !notes.isEmpty else { return }
                        
                        let y = min(max(position.y, 0), 0.999)
                        
                        let newIndex = min(
                            Int(y * CGFloat(notes.count)),
                            notes.count - 1
                        )
                        
                        if let previousIndex = lastNoteIndex {
                            if newIndex != previousIndex {
                                let direction = newIndex > previousIndex ? 1 : -1
                                
                                for index in stride(
                                    from: previousIndex + direction,
                                    through: newIndex,
                                    by: direction
                                ) {
                                    audio.strumNote(notes[index])
                                }
                            }
                        } else {
                            audio.strumNote(notes[newIndex])
                        }
                        
                        lastNoteIndex = newIndex
                        activeNote = notes[newIndex]
                    }
                    
                    globalTrackpad.start()
                }
                .onDisappear {
                    globalTrackpad.stop()
                }
        }
        .padding(30)
        .frame(minWidth: 850, minHeight: 550)
        .focusable()
        .focused($keyboardFocused)
        .onKeyPress { press in

            let majorKeys = [
                "1", "2", "3", "4", "5", "6",
                "7", "8", "9", "0", "-", "="
            ]

            let minorKeys = [
                "q", "w", "e", "r", "t", "y",
                "u", "i", "o", "p", "[", "]"
            ]
            
            let seventhKeys = [
                "a", "s", "d", "f", "g", "h",
                "j", "k", "l", ";", "'", "\\"
            ]

            let chordNames = [
                "C#", "G#", "D#", "A#", "F", "C",
                "G", "D", "A", "E", "B", "F#"
            ]

            let key = press.characters.lowercased()

            let index: Int?
            let quality: String

            if let seventhIndex = seventhKeys.firstIndex(of: key) {
                quality = "7"
                index = seventhIndex
            } else if let majorIndex = majorKeys.firstIndex(of: key) {
                quality = ""
                index = majorIndex
            } else {
                quality = "m"
                index = minorKeys.firstIndex(of: key)
            }

            guard let index else {
                return .ignored
            }

            let symbol = chordNames[index] + quality

            if let chord = ChordLibrary.chords.first(
                where: { $0.symbol == symbol }
            ) {
                instrument.selectChord(chord)
                lastNoteIndex = nil
            }

            return .handled
        }
        .task {
            audio.loadBundledSoundBank()
        }
        .onAppear {
            globalTrackpad.start()
            NSCursor.hide()
        }
        .onDisappear {
            globalTrackpad.stop()
            NSCursor.unhide()
        }
    }

    @ViewBuilder
    private func chordRow(title: String, quality: String) -> some View {
        let majorKeys = [
            "1", "2", "3", "4", "5", "6",
            "7", "8", "9", "0", "-", "="
        ]

        let minorKeys = [
            "Q", "W", "E", "R", "T", "Y",
            "U", "I", "O", "P", "[", "]"
        ]

        let seventhKeys = [
            "A", "S", "D", "F", "G", "H",
            "J", "K", "L", ";", "'", "\\"
        ]

        var keyboardKeys: [String] {
            if quality == "" {
                return majorKeys
            } else if quality == "7" {
                return seventhKeys
            } else {
                return minorKeys
            }
        }

        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                ForEach(Array(keys.enumerated()), id: \.element) { index, key in
                    if let chord = chord(for: key, quality: quality) {
                        Text(chord.symbol)
                            .font(.system(size: 14, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(
                                instrument.selectedChord.id == chord.id
                                ? Color.orange
                                : Color.white
                            )
                            .foregroundStyle(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                            .overlay(alignment: .bottomTrailing) {
                                Text(keyboardKeys[index])
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 3)
                                    .background(Color.black.opacity(0.65))
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                                    .padding(4)
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            }
                    }
                }
            }
        }
    }
}

