import SwiftUI

/// First-launch onboarding wizard.
///
/// Steps (matching PRD §8):
///   1. Enable the Finder Quick Action extension in System Settings.
///   2. Enable the Share extension in System Settings.
///   3. Run a sample conversion to confirm everything works.
///   4. Done.
///
/// The wizard is purely instructional for steps 1-2 (macOS restricts
/// programmatic extension enablement). Step 3 runs a real conversion
/// against a bundled sample file so the user sees a concrete result.
struct OnboardingView: View {

    // MARK: - State

    @State private var currentStep: Step = .finderExtension
    @State private var sampleConversionState: SampleState = .idle

    /// Called when the user taps "Done" on the final step.
    let onComplete: () -> Void

    // MARK: - Steps

    enum Step: Int, CaseIterable {
        case finderExtension = 0
        case shareExtension  = 1
        case sampleConversion = 2
        case done            = 3
    }

    enum SampleState {
        case idle, running, succeeded(URL), failed(String)
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // Progress indicator
            StepIndicator(current: currentStep.rawValue, total: Step.allCases.count - 1)
                .padding(.top, 28)

            Spacer()

            // Step content
            switch currentStep {
            case .finderExtension:
                StepView(
                    icon: "folder.badge.plus",
                    title: "Enable the Finder Extension",
                    body: "Open System Settings → Privacy & Security → Extensions → Finder Extensions, then turn on **Markdown Drop**.",
                    primaryLabel: "Open Extensions Settings",
                    primaryAction: openExtensionSettings,
                    secondaryLabel: "Skip",
                    secondaryAction: advance
                )

            case .shareExtension:
                StepView(
                    icon: "square.and.arrow.up",
                    title: "Enable the Share Extension",
                    body: "In Safari, click Share → More…, then turn on **Markdown Drop** to convert web pages.",
                    primaryLabel: "Continue",
                    primaryAction: advance,
                    secondaryLabel: "Skip",
                    secondaryAction: advance
                )

            case .sampleConversion:
                SampleConversionStep(
                    state: sampleConversionState,
                    onRun: runSampleConversion,
                    onContinue: advance
                )

            case .done:
                DoneStep(onComplete: onComplete)
            }

            Spacer()
        }
        .frame(width: 540, height: 420)
        .background(Color(NSColor.windowBackgroundColor))
    }

    // MARK: - Actions

    private func advance() {
        guard let next = Step(rawValue: currentStep.rawValue + 1) else { return }
        withAnimation { currentStep = next }
    }

    private func openExtensionSettings() {
        // Deep-link into System Settings (macOS 13+)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.extensions") {
            NSWorkspace.shared.open(url)
        }
        advance()
    }

    private func runSampleConversion() {
        sampleConversionState = .running

        // Use the bundled sample PDF as the test input
        guard let sample = Bundle.main.url(forResource: "sample", withExtension: "pdf") else {
            sampleConversionState = .failed("Sample file not found in bundle.")
            return
        }

        let job = ConversionJob(source: .file(sample))
        ConversionQueue.shared.enqueue(job) { result in
            if let outputURL = result.successes.first {
                self.sampleConversionState = .succeeded(outputURL)
            } else if let (_, error) = result.failures.first {
                self.sampleConversionState = .failed(error.localizedDescription)
            }
        }
    }
}

// MARK: - Sub-views

private struct StepIndicator: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { i in
                Circle()
                    .fill(i == current ? Color.accentColor : Color.secondary.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
    }
}

private struct StepView: View {
    let icon: String
    let title: String
    let body: String
    let primaryLabel: String
    let primaryAction: () -> Void
    let secondaryLabel: String
    let secondaryAction: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(.accent)

            Text(title)
                .font(.title2.bold())

            Text(LocalizedStringKey(body))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 380)

            HStack(spacing: 12) {
                Button(secondaryLabel, action: secondaryAction)
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)

                Button(primaryLabel, action: primaryAction)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            }
        }
        .padding(.horizontal, 40)
    }
}

private struct SampleConversionStep: View {
    let state: OnboardingView.SampleState
    let onRun: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: stateIcon)
                .font(.system(size: 48))
                .foregroundStyle(stateColor)

            Text("Try a Sample Conversion")
                .font(.title2.bold())

            Text(stateMessage)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 380)

            switch state {
            case .idle:
                Button("Convert Sample File", action: onRun)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            case .running:
                ProgressView().progressViewStyle(.circular)
            case .succeeded:
                Button("Continue", action: onContinue)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            case .failed:
                HStack(spacing: 12) {
                    Button("Try Again", action: onRun)
                        .buttonStyle(.bordered)
                    Button("Skip", action: onContinue)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                }
            }
        }
        .padding(.horizontal, 40)
    }

    private var stateIcon: String {
        switch state {
        case .idle:     return "doc.badge.arrow.up"
        case .running:  return "arrow.triangle.2.circlepath"
        case .succeeded: return "checkmark.circle.fill"
        case .failed:   return "exclamationmark.triangle.fill"
        }
    }

    private var stateColor: Color {
        switch state {
        case .succeeded: return .green
        case .failed:    return .orange
        default:         return .accentColor
        }
    }

    private var stateMessage: String {
        switch state {
        case .idle:
            return "Convert a bundled sample PDF to confirm the engine is working."
        case .running:
            return "Converting…"
        case .succeeded(let url):
            return "✓ Created \(url.lastPathComponent)"
        case .failed(let msg):
            return "Conversion failed: \(msg)"
        }
    }
}

private struct DoneStep: View {
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 52))
                .foregroundStyle(.green)

            Text("You're all set!")
                .font(.title2.bold())

            Text("Right-click any supported file in Finder and choose **Convert to Markdown**.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 380)

            Button("Done", action: onComplete)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .padding(.horizontal, 40)
    }
}
