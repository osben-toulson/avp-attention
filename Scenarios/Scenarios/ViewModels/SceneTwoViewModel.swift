/*
 Abstract:
 User can begin game by finding a large Lego shaped object and gesture tapping on objects that appear.
 Tapping all objects completes the level and user can move to the next Lego to start the next round.
 
 Authors:
    Alex Galvez-Vega
    Osben Toulson
*/
import Combine
import RealityKit
import SwiftUI

final class SceneTwoViewModel: SceneViewModel {
    override var sceneName: String { "ImmersiveTwo" }

    private var sceneEntity: Entity? = nil
    private var legoAnchors: [Entity] = []
    private var legoGroups: [Entity] = []
    private var currentGroupIndex = 0

    private var availableTargets: [Entity] = []
    private var blinkingTargets = Set<Entity>()
    private var tappedTargets = Set<Entity>()
    private var timerCancellable: AnyCancellable?
    private var gameFinished = false
    private var tapCount = 0

    private var difficulty: Int = 0
    private let baseVisibleDuration: TimeInterval = 2.0
    private let baseDelayRange: ClosedRange<Double> = 0.25...2.0
    private let maxVisible = 2
    private let tapThreshold = 5
    private let groupTransitionDelay: TimeInterval = 5.0

    private var hasShownIntro = false
    private var startTime: Date?
    private var tapTimes: [TimeInterval] = []

    override func load(for sceneEntity: Entity) {
        if !hasShownIntro {
            hasShownIntro = true
            showIntroText(on: sceneEntity)
        }

        startTime = Date()
        tapTimes.removeAll()

        self.sceneEntity = sceneEntity
        var anchors: [Entity] = []
        var groups: [Entity] = []

        for i in 0...5 {
            let anchorName = "Lego\(i)"
            if let anchor = sceneEntity.findEntity(named: anchorName),
               let group = anchor.findEntity(named: "Group")
            {
                anchors.append(anchor)
                groups.append(group)
            }
        }

        legoAnchors = anchors
        legoGroups = groups

        for anchor in legoAnchors {
            anchor.isEnabled = false
        }

        currentGroupIndex = 0
        startGroup(at: currentGroupIndex)
    }

    private func startGroup(at index: Int) {
        guard index < legoGroups.count else {
            print("All Lego groups completed!")
            return
        }

        startTime = Date()
        tapTimes.removeAll()
        tapCount = 0

        if index > 0 {
            legoAnchors[index - 1].isEnabled = false
        }
        legoAnchors[index].isEnabled = true

        difficulty = index
        timerCancellable?.cancel()
        blinkingTargets.removeAll()
        tappedTargets.removeAll()
        gameFinished = false

        availableTargets = Array(legoGroups[index].children)
        for t in availableTargets {
            let redMat = SimpleMaterial(color: .red, isMetallic: false)
            t.components[ModelComponent.self]?.materials = [redMat]
            t.components.set(InputTargetComponent())
            t.generateCollisionShapes(recursive: true)
            t.isEnabled = false
        }

        scheduleNextAppearance()
    }

    private func scheduleNextAppearance() {
        guard !gameFinished else { return }

        let baseDelay = Double.random(in: baseDelayRange)
        let freqMult = max(0, 1.0 - 0.1 * Double(difficulty))
        let delay = baseDelay * freqMult

        timerCancellable = Timer.publish(every: delay, on: .main, in: .common)
            .autoconnect()
            .prefix(1)
            .sink { [weak self] _ in
                self?.showRandomTargetTemporarily()
            }
    }

    private func showRandomTargetTemporarily() {
        guard !gameFinished,
              blinkingTargets.count < maxVisible,
              let next = availableTargets
                .filter({ !blinkingTargets.contains($0) && !tappedTargets.contains($0) })
                .randomElement()
        else {
            scheduleNextAppearance()
            return
        }

        blinkingTargets.insert(next)
        next.isEnabled = true
        applyHoverEffect(to: next)

        let visMult = max(0, 1.0 - 0.2 * Double(difficulty))
        let stay = baseVisibleDuration * visMult

        DispatchQueue.main.asyncAfter(deadline: .now() + stay) { [weak self] in
            guard let self = self, !self.gameFinished else { return }
            if self.blinkingTargets.remove(next) != nil {
                next.isEnabled = false
                next.components.remove(HoverEffectComponent.self)
            }
            self.scheduleNextAppearance()
        }
    }

    override func handleTapGesture(value: EntityTargetValue<SpatialTapGesture.Value>) {
        guard !gameFinished else { return }
        let tapped = value.entity
        guard blinkingTargets.remove(tapped) != nil else { return }

        if let start = startTime {
            let elapsed = Date().timeIntervalSince(start)
            tapTimes.append(elapsed)
            print("Tap at: \(String(format: "%.3f", elapsed)) seconds")
        }

        tapCount += 1
        tappedTargets.insert(tapped)

        let cyanMat = SimpleMaterial(color: .cyan, isMetallic: false)
        tapped.components[ModelComponent.self]?.materials = [cyanMat]
        tapped.components.remove(HoverEffectComponent.self)
        tapped.components.remove(InputTargetComponent.self)

        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak self] in
            guard let self = self, !self.gameFinished else { return }
            tapped.components.set(InputTargetComponent())
            let redMat = SimpleMaterial(color: .red, isMetallic: false)
            tapped.components[ModelComponent.self]?.materials = [redMat]
            tapped.isEnabled = false
            self.tappedTargets.remove(tapped)
        }

        if tapCount >= tapThreshold {
            print("Group \(currentGroupIndex) completed. Tap times: \(tapTimes)")
            finishGroup()
            closeScene()
        } else {
            scheduleNextAppearance()
        }
    }

    private func finishGroup() {
        gameFinished = true
        timerCancellable?.cancel()

        for t in availableTargets {
            t.isEnabled = true
            let cyanMat = SimpleMaterial(color: .cyan, isMetallic: false)
            t.components[ModelComponent.self]?.materials = [cyanMat]
            t.components.remove(HoverEffectComponent.self)
            t.components.remove(InputTargetComponent.self)
        }

        let next = currentGroupIndex + 1
        if next < legoGroups.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + groupTransitionDelay) {
                self.currentGroupIndex = next
                self.startGroup(at: next)
            }
        } else {
            print("You’ve finished all \(legoGroups.count) groups!")
        }
    }

    deinit {
        timerCancellable?.cancel()
    }
}
