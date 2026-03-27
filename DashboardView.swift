import SwiftUI
import Observation

@Observable
final class PetActivityLogger {
    var tasks: [PetTask] = [
        PetTask(title: "Walk", icon: "figure.walk", isDone: false),
        PetTask(title: "Feed", icon: "fork.knife", isDone: false),
        PetTask(title: "Meds", icon: "pills", isDone: false)
    ]

    var progress: Double {
        guard !tasks.isEmpty else { return 0 }
        let completed = tasks.filter(\ .isDone).count
        return Double(completed) / Double(tasks.count)
    }

    var allTasksComplete: Bool {
        !tasks.isEmpty && tasks.allSatisfy(\ .isDone)
    }

    func toggle(_ task: PetTask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isDone.toggle()
    }

    func resetDay() {
        for index in tasks.indices {
            tasks[index].isDone = false
        }
    }
}

struct PetTask: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let icon: String
    var isDone: Bool
}

struct DashboardView: View {
    @State var logger: PetActivityLogger
    @State private var confettiBurstCount = 0

    private let yellow = Color(red: 1.0, green: 0.95, blue: 0.55)
    private let purple = Color(red: 0.56, green: 0.44, blue: 0.95)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [yellow.opacity(0.85), purple.opacity(0.65)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("🐾 Pet Activity Logger")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                ProgressCard(progress: logger.progress, purple: purple)

                VStack(spacing: 12) {
                    ForEach(logger.tasks) { task in
                        TaskRow(task: task, purple: purple) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                logger.toggle(task)
                            }
                            if logger.allTasksComplete {
                                triggerConfetti()
                            }
                        }
                    }
                }
                .padding(16)
                .background(.white.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

                Button {
                    withAnimation(.spring) {
                        logger.resetDay()
                    }
                } label: {
                    Label("Reset Day", systemImage: "arrow.counterclockwise.circle.fill")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .padding(.horizontal, 28)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(purple)
                        .background(yellow)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                Text("Educational use only. Follow Apple guidelines and local laws.")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.95))
                    .multilineTextAlignment(.center)
            }
            .padding(20)

            ConfettiView(burstCount: confettiBurstCount)
                .allowsHitTesting(false)
        }
    }

    private func triggerConfetti() {
        confettiBurstCount += 1
    }
}

struct ProgressCard: View {
    let progress: Double
    let purple: Color

    var body: some View {
        VStack(spacing: 14) {
            Text("Daily Pet Goals")
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(purple)

            ZStack {
                Circle()
                    .stroke(.white.opacity(0.5), lineWidth: 24)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(
                            colors: [.pink, .purple, .orange, .pink],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 24, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.35), value: progress)

                VStack {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 40, weight: .black))
                        .foregroundStyle(purple)
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                        .foregroundStyle(purple)
                }
            }
            .frame(width: 230, height: 230)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
    }
}

struct TaskRow: View {
    let task: PetTask
    let purple: Color
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: task.icon)
                .font(.system(size: 26, weight: .black))
                .foregroundStyle(purple)
                .frame(width: 50, height: 50)
                .background(Color.white.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            Text(task.title)
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(.white)

            Spacer()

            Toggle("", isOn: Binding(
                get: { task.isDone },
                set: { _ in onToggle() }
            ))
            .labelsHidden()
            .tint(.green)
            .scaleEffect(1.3)
        }
        .padding(16)
        .background(purple.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let size: CGFloat
    let color: Color
    let duration: Double
    let delay: Double
}

struct ConfettiView: View {
    let burstCount: Int
    @State private var animate = false

    private var particles: [ConfettiParticle] {
        (0..<45).map { _ in
            ConfettiParticle(
                x: .random(in: 0.05...0.95),
                size: .random(in: 8...16),
                color: [.yellow, .purple, .pink, .orange, .blue].randomElement() ?? .yellow,
                duration: .random(in: 1.2...2.0),
                delay: .random(in: 0...0.35)
            )
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .position(
                            x: geo.size.width * particle.x,
                            y: animate ? geo.size.height + 40 : -30
                        )
                        .opacity(animate ? 0 : 1)
                        .animation(
                            .easeIn(duration: particle.duration)
                                .delay(particle.delay),
                            value: animate
                        )
                }
            }
            .onChange(of: burstCount) {
                animate = false
                DispatchQueue.main.async {
                    animate = true
                }
            }
        }
    }
}
