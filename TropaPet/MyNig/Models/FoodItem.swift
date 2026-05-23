import AVFoundation
import Foundation
import SwiftUI

struct FoodItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let emojiFallback: String
    let assetName: String
    let price: Int
    let hungerEffect: Int
    let happinessEffect: Int
    let healthEffect: Int
    let energyEffect: Int
    let cleanlinessEffect: Int
    let requiredLevel: Int

    var emoji: String { emojiFallback }

    var effectSummary: String {
        var parts: [String] = []
        if hungerEffect != 0 { parts.append("H \(signed(hungerEffect))") }
        if happinessEffect != 0 { parts.append("Mood \(signed(happinessEffect))") }
        if healthEffect != 0 { parts.append("HP \(signed(healthEffect))") }
        if energyEffect != 0 { parts.append("E \(signed(energyEffect))") }
        if cleanlinessEffect != 0 { parts.append("Clean \(signed(cleanlinessEffect))") }
        return parts.joined(separator: "  ")
    }

    var floatingEffectSummary: String {
        var parts: [String] = []
        if hungerEffect > 0 { parts.append("+\(hungerEffect) Hunger") }
        if happinessEffect > 0 { parts.append("+\(happinessEffect) Happy") }
        if healthEffect > 0 { parts.append("+\(healthEffect) Health") }
        if energyEffect > 0 { parts.append("+\(energyEffect) Energy") }
        parts.append("+3 XP")
        return parts.joined(separator: "  ")
    }

    private func signed(_ value: Int) -> String {
        value > 0 ? "+\(value)" : "\(value)"
    }
}

enum FoodCatalog {
    static let all: [FoodItem] = [
        .init(id: "water", name: "Water", emojiFallback: "💧", assetName: "food_water", price: 5, hungerEffect: 0, happinessEffect: 0, healthEffect: 8, energyEffect: 2, cleanlinessEffect: 0, requiredLevel: 1),
        .init(id: "rice", name: "Rice", emojiFallback: "🍚", assetName: "food_rice", price: 7, hungerEffect: 18, happinessEffect: 0, healthEffect: 2, energyEffect: 0, cleanlinessEffect: 0, requiredLevel: 1),
        .init(id: "burger", name: "Burger", emojiFallback: "🍔", assetName: "food_burger", price: 10, hungerEffect: 25, happinessEffect: 3, healthEffect: -2, energyEffect: 0, cleanlinessEffect: -2, requiredLevel: 1),
        .init(id: "fries", name: "Fries", emojiFallback: "🍟", assetName: "food_fries", price: 8, hungerEffect: 15, happinessEffect: 5, healthEffect: -3, energyEffect: 0, cleanlinessEffect: -2, requiredLevel: 1),
        .init(id: "pizza", name: "Pizza", emojiFallback: "🍕", assetName: "food_pizza", price: 12, hungerEffect: 20, happinessEffect: 5, healthEffect: 0, energyEffect: 0, cleanlinessEffect: -2, requiredLevel: 2),
        .init(id: "donut", name: "Donut", emojiFallback: "🍩", assetName: "food_donut", price: 8, hungerEffect: 10, happinessEffect: 8, healthEffect: -2, energyEffect: 0, cleanlinessEffect: -1, requiredLevel: 2),
        .init(id: "milk_tea", name: "Milk Tea", emojiFallback: "🥤", assetName: "food_drink", price: 15, hungerEffect: 8, happinessEffect: 12, healthEffect: -2, energyEffect: 5, cleanlinessEffect: -1, requiredLevel: 3),
        .init(id: "chicken", name: "Chicken", emojiFallback: "🍗", assetName: "food_chicken", price: 12, hungerEffect: 22, happinessEffect: 3, healthEffect: 0, energyEffect: 0, cleanlinessEffect: -1, requiredLevel: 3),
        .init(id: "ice_cream", name: "Ice Cream", emojiFallback: "🍦", assetName: "food_icecream", price: 10, hungerEffect: 8, happinessEffect: 10, healthEffect: 0, energyEffect: 0, cleanlinessEffect: -1, requiredLevel: 3),
        .init(id: "siomai", name: "Siomai", emojiFallback: "🥟", assetName: "food_siomai", price: 9, hungerEffect: 18, happinessEffect: 6, healthEffect: 0, energyEffect: 0, cleanlinessEffect: -1, requiredLevel: 1),
        .init(id: "apple", name: "Apple", emojiFallback: "🍎", assetName: "food_apple", price: 6, hungerEffect: 8, happinessEffect: 0, healthEffect: 5, energyEffect: 0, cleanlinessEffect: 0, requiredLevel: 2),
        .init(id: "coffee", name: "Coffee", emojiFallback: "☕", assetName: "food_coffee", price: 10, hungerEffect: 0, happinessEffect: 3, healthEffect: -3, energyEffect: 20, cleanlinessEffect: 0, requiredLevel: 4)
    ]

    static func item(for id: String) -> FoodItem? {
        all.first { $0.id == id }
    }
}

struct ShopItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let emoji: String
    let price: Int
    let requiredLevel: Int
    let isAccessory: Bool
}

enum ItemCatalog {
    static let all: [ShopItem] = [
        .init(id: "cap", name: "Cap", emoji: "🧢", price: 50, requiredLevel: 4, isAccessory: true),
        .init(id: "shades", name: "Shades", emoji: "😎", price: 80, requiredLevel: 4, isAccessory: true),
        .init(id: "soap_pack", name: "Soap Pack", emoji: "🧼", price: 25, requiredLevel: 2, isAccessory: false),
        .init(id: "pillow", name: "Pillow", emoji: "🛏️", price: 40, requiredLevel: 3, isAccessory: false),
        .init(id: "bow", name: "Bow", emoji: "🎀", price: 60, requiredLevel: 4, isAccessory: true),
        .init(id: "star_pin", name: "Star Pin", emoji: "⭐", price: 70, requiredLevel: 5, isAccessory: true)
    ]

    static func item(for id: String) -> ShopItem? {
        all.first { $0.id == id }
    }
}

struct PotionItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let emoji: String
    let price: Int
    let effect: String
    let requiredLevel: Int
}

enum PotionCatalog {
    static let all: [PotionItem] = [
        .init(id: "health", name: "Health Potion", emoji: "❤️", price: 30, effect: "Health +30", requiredLevel: 5),
        .init(id: "energy", name: "Energy Drink", emoji: "⚡", price: 25, effect: "Energy +30", requiredLevel: 5),
        .init(id: "happy", name: "Happy Potion", emoji: "😊", price: 25, effect: "Happiness +30", requiredLevel: 5),
        .init(id: "clean", name: "Clean Potion", emoji: "✨", price: 20, effect: "Cleanliness +30", requiredLevel: 5),
        .init(id: "hunger", name: "Hunger Potion", emoji: "🍽️", price: 20, effect: "Hunger +30", requiredLevel: 5),
        .init(id: "max", name: "Max Potion", emoji: "🌈", price: 100, effect: "All stats +30", requiredLevel: 6)
    ]
}

struct ThemeItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let price: Int
    let requiredLevel: Int
    let colors: [ThemeColor]

    var swiftUIColors: [Color] {
        colors.map(\.color)
    }
}

struct ThemeColor: Codable, Hashable {
    let red: Double
    let green: Double
    let blue: Double

    var color: Color {
        Color(red: red, green: green, blue: blue)
    }
}

enum ThemeCatalog {
    static let all: [ThemeItem] = [
        .init(id: "classic_orange", name: "Sunset", price: 0, requiredLevel: 1, colors: [.init(red: 1.0, green: 0.76, blue: 0.54), .init(red: 1.0, green: 0.43, blue: 0.31)]),
        .init(id: "green_room", name: "Mint Play", price: 50, requiredLevel: 2, colors: [.init(red: 0.63, green: 0.93, blue: 0.78), .init(red: 0.32, green: 0.69, blue: 0.94)]),
        .init(id: "blue_room", name: "Sky Bath", price: 50, requiredLevel: 2, colors: [.init(red: 0.74, green: 0.95, blue: 1.0), .init(red: 0.40, green: 0.72, blue: 0.96)]),
        .init(id: "pink_room", name: "Soft Pop", price: 75, requiredLevel: 3, colors: [.init(red: 1.0, green: 0.78, blue: 0.92), .init(red: 0.66, green: 0.57, blue: 0.95)]),
        .init(id: "night_room", name: "Night Light", price: 75, requiredLevel: 4, colors: [.init(red: 0.38, green: 0.42, blue: 0.82), .init(red: 0.10, green: 0.13, blue: 0.32)]),
        .init(id: "rainbow_room", name: "Candy Sky", price: 150, requiredLevel: 6, colors: [.init(red: 1.0, green: 0.60, blue: 0.50), .init(red: 0.50, green: 0.84, blue: 1.0)])
    ]

    static func item(for id: String) -> ThemeItem {
        all.first { $0.id == id } ?? all[0]
    }
}

struct Achievement: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let rewardCoins: Int
}

enum AchievementCatalog {
    static let all: [Achievement] = [
        .init(id: "first_meal", title: "First Meal", description: "Feed your pet once.", rewardCoins: 10),
        .init(id: "clean_freak", title: "Clean Freak", description: "Clean your pet 10 times.", rewardCoins: 25),
        .init(id: "gamer", title: "Gamer", description: "Play 5 mini-games.", rewardCoins: 30),
        .init(id: "rich_pet", title: "Rich Pet", description: "Reach 500 coins.", rewardCoins: 50),
        .init(id: "level_5", title: "Level 5", description: "Reach level 5.", rewardCoins: 50),
        .init(id: "healthy_buddy", title: "Healthy Buddy", description: "Reach full health while hunger is above 80.", rewardCoins: 20),
        .init(id: "full_energy", title: "Full Energy", description: "Reach 100 energy.", rewardCoins: 20),
        .init(id: "collector", title: "Collector", description: "Buy 5 shop items.", rewardCoins: 40)
    ]
}

final class SoundManager {
    static let shared = SoundManager()

    private var musicPlayer: AVAudioPlayer?
    private var effectPlayers: [AVAudioPlayer] = []
    private var missingFilesLogged: Set<String> = []
    private let musicKey = "tropa_pet_music_enabled"
    private let sfxKey = "tropa_pet_sfx_enabled"

    private init() {
        UserDefaults.standard.register(defaults: [
            musicKey: true,
            sfxKey: true
        ])

        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
    }

    var musicEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: musicKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: musicKey)
            if !newValue { stopMusic() }
        }
    }

    var sfxEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: sfxKey) }
        set { UserDefaults.standard.set(newValue, forKey: sfxKey) }
    }

    func playMusic(named fileName: String) {
        guard musicEnabled else { return }
        guard musicPlayer?.url?.lastPathComponent != fileName else {
            if musicPlayer?.isPlaying == false {
                musicPlayer?.play()
            }
            return
        }
        guard let url = bundleURL(for: fileName) else {
            debugMissing(fileName)
            return
        }

        do {
            musicPlayer = try AVAudioPlayer(contentsOf: url)
            musicPlayer?.numberOfLoops = -1
            musicPlayer?.volume = 0.28
            musicPlayer?.prepareToPlay()
            musicPlayer?.play()
        } catch {
            print("SoundManager: could not play music \(fileName): \(error.localizedDescription)")
        }
    }

    func stopMusic() {
        musicPlayer?.stop()
        musicPlayer = nil
    }

    func playSFX(named fileName: String, volume: Float = 0.8) {
        playSFX(candidates: [fileName], volume: volume, debugName: fileName)
    }

    func playSFX(candidates fileNames: [String], volume: Float = 0.8, debugName: String? = nil) {
        guard sfxEnabled else { return }
        guard let match = fileNames.compactMap({ fileName -> (String, URL)? in
            guard let url = bundleURL(for: fileName) else { return nil }
            return (fileName, url)
        }).first else {
            debugMissing(debugName ?? fileNames.joined(separator: " / "))
            return
        }

        do {
            let player = try AVAudioPlayer(contentsOf: match.1)
            player.volume = volume
            player.prepareToPlay()
            player.play()
            effectPlayers.append(player)
            effectPlayers.removeAll { !$0.isPlaying }
        } catch {
            print("SoundManager: could not play SFX \(match.0): \(error.localizedDescription)")
        }
    }

    func setMusicEnabled(_ enabled: Bool) {
        musicEnabled = enabled
    }

    func setSFXEnabled(_ enabled: Bool) {
        sfxEnabled = enabled
    }

    static func playTap() { shared.playSFX(named: "tap.wav", volume: 0.35) }
    static func playBuy() { shared.playSFX(candidates: ["buy.wav", "coin.wav"], volume: 0.82, debugName: "buy.wav or coin.wav") }
    static func playEquip() { shared.playSFX(candidates: ["equip.wav", "tap.wav"], volume: 0.62, debugName: "equip.wav or tap.wav") }
    static func playTransition() { shared.playSFX(candidates: ["transition.wav", "tap.wav"], volume: 0.36, debugName: "transition.wav or tap.wav") }
    static func playCoin() { shared.playSFX(named: "coin.wav") }
    static func playEat() { shared.playSFX(named: "eat.wav", volume: 0.72) }
    static func playChew() { shared.playSFX(named: "chew.wav", volume: 0.48) }
    static func playHappy() { shared.playSFX(named: "happy.wav", volume: 0.7) }
    static func playBubble() { shared.playSFX(named: "bubble.wav", volume: 0.45) }
    static func playShower() { shared.playSFX(named: "shower.wav", volume: 0.5) }
    static func playSleep() { shared.playSFX(named: "sleep.wav", volume: 0.45) }
    static func playLevelUp() { shared.playSFX(named: "level_up.wav") }
    static func playAchievement() { shared.playSFX(named: "achievement.wav") }
    static func playGameStart() { shared.playSFX(named: "game_start.wav") }
    static func playGameOver() { shared.playSFX(named: "game_over.wav") }

    private func bundleURL(for fileName: String) -> URL? {
        let nsName = fileName as NSString
        let name = nsName.deletingPathExtension
        let ext = nsName.pathExtension

        if let url = Bundle.main.url(forResource: name, withExtension: ext.isEmpty ? nil : ext) {
            return url
        }

        if let url = Bundle.main.url(forResource: name, withExtension: ext, subdirectory: "Audio") {
            return url
        }

        for candidateExt in ["wav", "mp3", "m4a", "caf", "aiff"] {
            if let url = Bundle.main.url(forResource: name, withExtension: candidateExt) {
                return url
            }
            if let url = Bundle.main.url(forResource: name, withExtension: candidateExt, subdirectory: "Audio") {
                return url
            }
        }

        return nil
    }

    private func debugMissing(_ fileName: String) {
        guard !missingFilesLogged.contains(fileName) else { return }
        missingFilesLogged.insert(fileName)
        print("SoundManager: missing audio file \(fileName). Add it to the app bundle to enable this sound.")
    }
}
