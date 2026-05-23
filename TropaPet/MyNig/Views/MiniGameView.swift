import Combine
import SwiftUI

struct MiniGameSelectionView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Label("Mini Games", systemImage: "gamecontroller.fill")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
            }

            VStack(spacing: 12) {
                gameButton("Catch Coins", "🪙", "Tap coins before time runs out.") {
                    viewModel.presentedSheet = .catchCoins
                }

                gameButton("Tap Target", "🎯", "Hit the target as many times as you can.") {
                    viewModel.presentedSheet = .tapTarget
                }

                gameButton("Dodge Objects", "🕹️", "Catch coins, avoid trash.") {
                    viewModel.presentedSheet = .dodgeObjects
                }
            }

            Spacer()
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 430)
    }

    private func gameButton(_ title: String, _ emoji: String, _ subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(emoji)
                    .font(.system(size: 44))
                    .frame(width: 62, height: 62)
                    .background(.yellow.opacity(0.28), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                    Text(subtitle)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right.circle.fill")
                    .font(.system(size: 25, weight: .black))
                    .foregroundStyle(.green)
            }
            .padding(14)
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.black.opacity(0.22), lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }
}

struct CatchCoinsGameView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var score = 0
    @State private var timeLeft = 20
    @State private var running = false
    @State private var finished = false
    @State private var coinX = CGFloat.random(in: 0.15...0.85)
    @State private var coinY = CGFloat.random(in: 0.15...0.78)

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 14) {
            gameHeader("Catch Coins", "🪙")

            HStack {
                statPill("Score", "\(score)")
                statPill("Time", "\(timeLeft)")
            }

            GeometryReader { proxy in
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.green.opacity(0.2))
                        .overlay { RoundedRectangle(cornerRadius: 24).stroke(.black.opacity(0.25), lineWidth: 2) }
                    if running {
                        Button {
                            score += 1
                            moveCoin()
                        } label: {
                            Text("🪙")
                                .font(.system(size: 48))
                        }
                        .buttonStyle(.plain)
                        .position(x: proxy.size.width * coinX, y: proxy.size.height * coinY)
                    } else {
                        Text(finished ? "Reward: \(score * 2) coins" : "Press Start")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 300)

            Button(running ? "Playing..." : finished ? "Play Again" : "Start") {
                start()
            }
            .gamePrimaryButton(disabled: running)
            .disabled(running)

            Button("Done") { dismiss() }
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 520)
        .onReceive(timer) { _ in
            guard running else { return }
            timeLeft -= 1
            if timeLeft <= 0 {
                finish()
            }
        }
        .onDisappear {
            running = false
        }
    }

    private func start() {
        guard viewModel.canPlayMiniGames else {
            viewModel.showPlaceholder("Rest first")
            return
        }
        SoundManager.playGameStart()
        score = 0
        timeLeft = 20
        finished = false
        running = true
        moveCoin()
    }

    private func finish() {
        running = false
        finished = true
        viewModel.applyMiniGameReward(coins: score * 2, happiness: 10, energyCost: 10, cleanlinessCost: 5, xp: 10)
        SoundManager.playGameOver()
    }

    private func moveCoin() {
        coinX = CGFloat.random(in: 0.12...0.88)
        coinY = CGFloat.random(in: 0.12...0.82)
    }
}

struct TapTargetGameView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var score = 0
    @State private var timeLeft = 15
    @State private var running = false
    @State private var finished = false
    @State private var targetX = CGFloat.random(in: 0.15...0.85)
    @State private var targetY = CGFloat.random(in: 0.15...0.78)

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 14) {
            gameHeader("Tap Target", "🎯")
            HStack {
                statPill("Score", "\(score)")
                statPill("Time", "\(timeLeft)")
            }

            GeometryReader { proxy in
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.orange.opacity(0.18))
                        .overlay { RoundedRectangle(cornerRadius: 24).stroke(.black.opacity(0.25), lineWidth: 2) }
                    if running {
                        Button {
                            score += 1
                            moveTarget()
                        } label: {
                            ZStack {
                                Circle().fill(.red)
                                Circle().fill(.white).frame(width: 44, height: 44)
                                Circle().fill(.red).frame(width: 22, height: 22)
                            }
                            .frame(width: 70, height: 70)
                        }
                        .buttonStyle(.plain)
                        .position(x: proxy.size.width * targetX, y: proxy.size.height * targetY)
                    } else {
                        Text(finished ? "Reward: \(score) coins" : "Press Start")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 300)

            Button(running ? "Playing..." : finished ? "Play Again" : "Start") {
                start()
            }
            .gamePrimaryButton(disabled: running)
            .disabled(running)

            Button("Done") { dismiss() }
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 520)
        .onReceive(timer) { _ in
            guard running else { return }
            timeLeft -= 1
            if timeLeft <= 0 {
                finish()
            }
        }
        .onDisappear {
            running = false
        }
    }

    private func start() {
        guard viewModel.canPlayMiniGames else {
            viewModel.showPlaceholder("Rest first")
            return
        }
        SoundManager.playGameStart()
        score = 0
        timeLeft = 15
        finished = false
        running = true
        moveTarget()
    }

    private func finish() {
        running = false
        finished = true
        viewModel.applyMiniGameReward(coins: score, happiness: 8, energyCost: 8, cleanlinessCost: 3, xp: 8)
        SoundManager.playGameOver()
    }

    private func moveTarget() {
        targetX = CGFloat.random(in: 0.13...0.87)
        targetY = CGFloat.random(in: 0.13...0.82)
    }
}

struct DodgeFallingObjectsGameView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var playerLane = 1
    @State private var objects: [FallingObject] = []
    @State private var score = 0
    @State private var hearts = 3
    @State private var ticks = 0
    @State private var running = false
    @State private var finished = false

    private let timer = Timer.publish(every: 0.35, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 14) {
            gameHeader("Dodge Objects", "🕹️")
            HStack {
                statPill("Score", "\(score)")
                statPill("Hearts", String(repeating: "❤️", count: hearts))
                statPill("Time", "\(max(0, 30 - ticks / 3))")
            }

            GeometryReader { proxy in
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.blue.opacity(0.15))
                        .overlay { RoundedRectangle(cornerRadius: 24).stroke(.black.opacity(0.25), lineWidth: 2) }

                    ForEach(objects) { object in
                        Text(object.kind.emoji)
                            .font(.system(size: 34))
                            .position(
                                x: laneX(object.lane, width: proxy.size.width),
                                y: proxy.size.height * object.y
                            )
                    }

                    Text("🙂")
                        .font(.system(size: 42))
                        .position(x: laneX(playerLane, width: proxy.size.width), y: proxy.size.height - 34)

                    if !running {
                        Text(finished ? "Reward: \(score * 2) coins" : "Press Start")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(.secondary)
                            .padding(12)
                            .background(.white.opacity(0.82), in: Capsule())
                    }
                }
            }
            .frame(height: 300)

            HStack {
                Button {
                    playerLane = max(0, playerLane - 1)
                } label: {
                    Image(systemName: "chevron.left")
                        .frame(maxWidth: .infinity)
                }
                .gameControlButton()

                Button(running ? "Playing..." : finished ? "Play Again" : "Start") {
                    start()
                }
                .gamePrimaryButton(disabled: running)
                .disabled(running)

                Button {
                    playerLane = min(2, playerLane + 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .frame(maxWidth: .infinity)
                }
                .gameControlButton()
            }

            Button("Done") { dismiss() }
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 560)
        .onReceive(timer) { _ in
            guard running else { return }
            tick()
        }
        .onDisappear {
            running = false
        }
    }

    private func start() {
        guard viewModel.canPlayMiniGames else {
            viewModel.showPlaceholder("Rest first")
            return
        }
        SoundManager.playGameStart()
        playerLane = 1
        objects = []
        score = 0
        hearts = 3
        ticks = 0
        finished = false
        running = true
    }

    private func tick() {
        ticks += 1

        if ticks % 2 == 0 {
            objects.append(FallingObject(lane: Int.random(in: 0...2), y: 0.05, kind: Bool.random() ? .coin : .trash))
        }

        objects = objects.compactMap { object in
            var next = object
            next.y += 0.12

            if next.y >= 0.88 {
                if next.lane == playerLane {
                    switch next.kind {
                    case .coin:
                        score += 1
                    case .trash:
                        hearts -= 1
                    }
                }
                return nil
            }

            return next
        }

        if hearts <= 0 || ticks >= 90 {
            finish()
        }
    }

    private func finish() {
        running = false
        finished = true
        viewModel.applyMiniGameReward(coins: score * 2, happiness: 9, energyCost: 10, cleanlinessCost: 5, xp: 10)
        SoundManager.playGameOver()
    }

    private func laneX(_ lane: Int, width: CGFloat) -> CGFloat {
        let points = [width * 0.2, width * 0.5, width * 0.8]
        return points[lane.clamped(to: 0...2)]
    }
}

struct FallingObject: Identifiable {
    let id = UUID()
    var lane: Int
    var y: CGFloat
    var kind: FallingObjectKind
}

enum FallingObjectKind {
    case coin
    case trash

    var emoji: String {
        switch self {
        case .coin: "🪙"
        case .trash: "🗑️"
        }
    }
}

private func gameHeader(_ title: String, _ emoji: String) -> some View {
    HStack {
        Text(emoji)
            .font(.system(size: 36))
        Text(title)
            .font(.system(size: 26, weight: .black, design: .rounded))
        Spacer()
    }
}

private func statPill(_ label: String, _ value: String) -> some View {
    HStack(spacing: 5) {
        Text(label)
        Text(value)
            .monospacedDigit()
    }
    .font(.system(size: 13, weight: .black, design: .rounded))
    .padding(.horizontal, 12)
    .padding(.vertical, 8)
    .background(.white, in: Capsule())
    .overlay { Capsule().stroke(.black.opacity(0.24), lineWidth: 2) }
}

extension View {
    func gamePrimaryButton(disabled: Bool) -> some View {
        buttonStyle(.plain)
            .font(.system(size: 16, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity)
            .background((disabled ? Color.gray : Color.green).gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    func gameControlButton() -> some View {
        buttonStyle(.plain)
            .font(.system(size: 18, weight: .black))
            .foregroundStyle(.white)
            .padding(.vertical, 13)
            .background(.orange.gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
