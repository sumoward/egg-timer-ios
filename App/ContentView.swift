import EggTimerCore
import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: TimerViewModel

    private var snapshot: EggTimerSnapshot {
        viewModel.snapshot
    }

    var body: some View {
        ZStack {
            EggTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    presetSection
                    timerCard
                    controlsSection

                    if viewModel.notificationPermissionDenied {
                        notificationNotice
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: 460)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 6) {
            Text("egg, exactly.")
                .font(.system(.largeTitle, design: .serif, weight: .bold))
                .foregroundStyle(EggTheme.primaryText)

            Text("Large, fridge-cold eggs lowered into a gentle boil.")
                .font(.subheadline)
                .foregroundStyle(EggTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
    }

    private var presetSection: some View {
        HStack(spacing: 10) {
            ForEach(EggPreset.allCases) { preset in
                presetButton(for: preset)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Egg doneness presets")
    }

    private func presetButton(for preset: EggPreset) -> some View {
        let isSelected = snapshot.preset == preset
        let isDisabled = snapshot.isActive

        return Button {
            viewModel.selectPreset(preset)
        } label: {
            VStack(spacing: 4) {
                Text(preset.title)
                    .font(.headline)
                    .foregroundStyle(isSelected ? Color.white : EggTheme.primaryText)

                Text("\(preset.durationMinutes) min")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isSelected ? Color.white.opacity(0.95) : EggTheme.yolkAccent)

                Text(preset.subtitle)
                    .font(.caption)
                    .foregroundStyle(isSelected ? Color.white.opacity(0.9) : EggTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity, minHeight: 88)
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? EggTheme.yolkAccent : EggTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? EggTheme.yolkAccent : EggTheme.cardBorder, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled && !isSelected ? 0.55 : 1)
        .accessibilityLabel("\(preset.title), \(preset.durationMinutes) minutes, \(preset.subtitle)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var timerCard: some View {
        VStack(spacing: 16) {
            statusBadge

            EggVisualView(
                preset: snapshot.preset,
                phase: snapshot.phase,
                progress: snapshot.progress
            )

            Text(snapshot.formattedRemaining)
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(EggTheme.primaryText)
                .accessibilityLabel("Time remaining")
                .accessibilityValue(snapshot.spokenRemaining)

            Text(statusSubtitle)
                .font(.subheadline)
                .foregroundStyle(EggTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(EggTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(EggTheme.cardBorder, lineWidth: 1)
        )
    }

    private var statusBadge: some View {
        Text(badgeText)
            .font(.caption.weight(.semibold))
            .textCase(.uppercase)
            .tracking(0.8)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .foregroundStyle(badgeColor)
            .background(
                Capsule()
                    .fill(badgeColor.opacity(0.14))
            )
    }

    private var badgeText: String {
        switch snapshot.status {
        case .idle:
            return "\(snapshot.preset.title) — \(snapshot.preset.subtitle)"
        case .running:
            return snapshot.phase == .cooking ? "Boiling" : "Ice bath"
        case .paused:
            return snapshot.phase == .cooking ? "Cooking paused" : "Ice bath paused"
        case .cookingComplete:
            return "Cooking complete"
        case .allDone:
            return "Ready to peel"
        }
    }

    private var badgeColor: Color {
        switch snapshot.status {
        case .idle, .running, .paused:
            return snapshot.phase == .iceBath ? EggTheme.iceAccent : EggTheme.yolkAccent
        case .cookingComplete:
            return EggTheme.iceAccent
        case .allDone:
            return EggTheme.doneAccent
        }
    }

    private var statusSubtitle: String {
        switch snapshot.status {
        case .idle:
            return "Lower the egg into gently boiling water, then start."
        case .running:
            return snapshot.phase == .cooking
                ? "Keep the water at a gentle boil."
                : "Leave in cold water and ice to stop the cooking."
        case .paused:
            return "Timer paused — resume when ready."
        case .cookingComplete:
            return "Lift the egg out now. Start the 2-minute ice bath when it is in cold water."
        case .allDone:
            return "Your \(snapshot.preset.title.lowercased()) egg is cooled and ready."
        }
    }

    @ViewBuilder
    private var controlsSection: some View {
        switch snapshot.status {
        case .idle:
            primaryButton(
                title: "Start cooking",
                systemImage: "play.fill",
                color: EggTheme.yolkAccent,
                action: viewModel.startCooking
            )

        case .running:
            HStack(spacing: 12) {
                primaryButton(
                    title: "Pause",
                    systemImage: "pause.fill",
                    color: snapshot.phase == .iceBath ? EggTheme.iceAccent : EggTheme.yolkAccent,
                    action: viewModel.pause
                )
                secondaryButton(title: "Reset", action: viewModel.reset)
            }

        case .paused:
            HStack(spacing: 12) {
                primaryButton(
                    title: "Resume",
                    systemImage: "play.fill",
                    color: snapshot.phase == .iceBath ? EggTheme.iceAccent : EggTheme.yolkAccent,
                    action: viewModel.resume
                )
                secondaryButton(title: "Reset", action: viewModel.reset)
            }

        case .cookingComplete:
            VStack(spacing: 12) {
                primaryButton(
                    title: "Start 2-min ice bath",
                    systemImage: "snowflake",
                    color: EggTheme.iceAccent,
                    action: viewModel.startIceBath
                )
                secondaryButton(title: "Skip ice bath & reset", action: viewModel.reset)
            }

        case .allDone:
            primaryButton(
                title: "Cook another egg",
                systemImage: "arrow.counterclockwise",
                color: EggTheme.doneAccent,
                action: viewModel.reset
            )
        }
    }

    private func primaryButton(
        title: String,
        systemImage: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(color)
                )
        }
        .buttonStyle(.plain)
    }

    private func secondaryButton(
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(EggTheme.primaryText)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(EggTheme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(EggTheme.cardBorder, lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }

    private var notificationNotice: some View {
        Text("Notifications are off in iOS Settings. Background alerts will not chime until enabled.")
            .font(.footnote)
            .foregroundStyle(EggTheme.secondaryText)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
    }
}
