//
//  AudioEngine.swift
//  Mac-ichord
//
//  Created by Evan Liu on 2026-12-10.
//

import AVFoundation
import AudioToolbox

final class AudioEngine {

    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private let soundfile = "mac-ichord"

    init() {
        engine.attach(sampler)

        engine.connect(
            sampler,
            to: engine.mainMixerNode,
            format: nil
        )

        do {
            try engine.start()
        } catch {
            print("Audio engine failed:", error)
        }
    }

    func loadSoundBank(url: URL) {
        do {
            try sampler.loadSoundBankInstrument(
                at: url,
                program: 0,
                bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                bankLSB: UInt8(kAUSampler_DefaultBankLSB)
            )
            print("Sound bank loaded!")
        } catch {
            print("Sound bank failed:", error)
        }
    }

    func playNote(_ note: UInt8) {
        sampler.startNote(
            note,
            withVelocity: 100,
            onChannel: 0
        )
    }

    func stopNote(_ note: UInt8) {
        sampler.stopNote(
            note,
            onChannel: 0
        )
    }

    func playChord(_ chord: Chord) {
        for note in chord.notes {
            playNote(note)
        }
    }

    func stopChord(_ chord: Chord) {
        for note in chord.notes {
            stopNote(note)
        }
    }

    func stopAll() {
        sampler.sendController(
            123,
            withValue: 0,
            onChannel: 0
        )
    }
    
    func playStrumNote(_ note: UInt8) {
        sampler.startNote(note, withVelocity: 100, onChannel: 0)
    }

    func stopStrumNote(_ note: UInt8) {
        sampler.stopNote(note, onChannel: 0)
    }
    
    func strumNote(_ note: UInt8) {
        sampler.startNote(note, withVelocity: 120, onChannel: 0)
    }
    
    func setLongRelease() {
        sampler.sendController(
            72,
            withValue: 127,
            onChannel: 0
        )
    }
    
    func loadBundledSoundBank() {
        guard let url = Bundle.main.url(
            forResource: soundfile,
            withExtension: "sf2"
        ) else {
            print("Soundfont not found")
            return
        }

        loadSoundBank(url: url)
        setLongRelease()
    }
}
