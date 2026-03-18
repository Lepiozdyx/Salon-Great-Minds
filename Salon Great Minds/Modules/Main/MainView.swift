import SwiftUI
import SwiftData

@Observable
class MainViewModel {
    var userChallenge: UserChallendge
    var unlockedQuotes: Int = 0
    var quotesTotal: Int = Quote.allCases.count
    
    init(context: ModelContext) {
        let fetchDescriptor = FetchDescriptor<UserChallendge>()
        if let found = try? context.fetch(fetchDescriptor).first {
            userChallenge = found
        } else {
            let today = Calendar.current.startOfDay(for: Date())
            userChallenge = UserChallendge(
                currentDate: today,
                streak: 0,
                currentChallendge: MainViewModel.generateNewChallenge(for: today),
                completedChallendges: []
            )
            context.insert(userChallenge)
        }
        unlockedQuotes = userChallenge.completedChallendges.count
    }
    
    func updateProgress(_ percent: Int, context: ModelContext) {
        userChallenge.currentChallendge?.percentComplection = percent
        try? context.save()
    }
    
    func markChallengeCompleted(context: ModelContext) {
        guard let challenge = userChallenge.currentChallendge else { return }
        challenge.percentComplection = 100
        if !userChallenge.completedChallendges.contains(where: { $0.date == challenge.date }) {
            userChallenge.completedChallendges.append(challenge)
        }
        unlockedQuotes = userChallenge.completedChallendges.count
        try? context.save()
    }
    
    func checkDayUpdate(context: ModelContext) {
        let today = Calendar.current.startOfDay(for: Date())
        let lastDay = Calendar.current.startOfDay(for: userChallenge.currentDate)
        guard today != lastDay else { return }
        if userChallenge.currentChallendge?.percentComplection == 100 {
            userChallenge.streak += 1
        }
        userChallenge.currentDate = today
        userChallenge.currentChallendge = MainViewModel.generateNewChallenge(for: today)
        try? context.save()
    }
    
    static func generateNewChallenge(for date: Date) -> ChallendgeModel {
        let challenge = Challenge.allCases.randomElement() ?? .philosophyReading
        return ChallendgeModel(chellandge: challenge, percentComplection: 0, date: date)
    }
}

struct MainView: View {
    @Environment(\.modelContext) var context
    @State private var viewModel: MainViewModel?
    weak var tabBarDelegate: TabBarDelegate?
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {
                Text("Main Hall")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40.fitH)
                
                Text("Great thoughts require great effort.")
                    .font(.title3)
                    .foregroundColor(.black.opacity(0.7))
                    .frame(maxWidth: .infinity)
                
                if let vm = viewModel {
                    ChallengeCardView(
                        challengeModel: vm.userChallenge.currentChallendge,
                        isCompleted: vm.userChallenge.currentChallendge?.percentComplection == 100,
                        onProgressChange: { percent in vm.updateProgress(percent, context: context) },
                        onComplete: { vm.markChallengeCompleted(context: context) }
                    )
                    .frame(maxWidth: .infinity)
                    
                    HStack(spacing: 16) {
                        MainStatView(
                            icon: Image(.streak),
                            title: "Current Streak",
                            value: "\(vm.userChallenge.streak) days"
                        )
                        MainStatView(
                            icon: Image(.quote),
                            title: "Quotes Unlocked",
                            value: "\(vm.unlockedQuotes) of \(vm.quotesTotal)"
                        )
                    }
                    .frame(maxWidth: .infinity)
                }
                
                Button(action: { tabBarDelegate?.showJornal() }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Today's Reflection Awaits")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.black)
                            Text("Continue your intellectual journey in the Journal.")
                                .font(.subheadline)
                                .foregroundColor(.black.opacity(0.7))
                        }
                        Spacer(minLength: 0)
                        ZStack {
                            Circle()
                                .fill(Color.purple.opacity(0.8))
                                .frame(width: 42, height: 42)
                            Image(systemName: "arrow.right")
                                .foregroundColor(.white)
                                .font(.system(size: 22, weight: .bold))
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: Color.purple.opacity(0.06), radius: 8)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 24)
            .padding(.horizontal)
        }
        .bg()
        .onAppear {
            if viewModel == nil { viewModel = MainViewModel(context: context) }
            viewModel?.checkDayUpdate(context: context)
        }
    }
}

import SwiftUI

struct ChallengeCardView: View {
    var challengeModel: ChallendgeModel?
    var isCompleted: Bool
    var onProgressChange: (Int) -> Void
    var onComplete: () -> Void

    var body: some View {
        let challenge = challengeModel?.chellandge
        let percent = challengeModel?.percentComplection ?? 0

        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Challenge of the Day")
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                Spacer()
                if let challenge = challenge {
                    Text(challenge.category)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                        )
                }
            }
            if let challenge = challenge {
                Text(challenge.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                Text(challenge.description)
                    .font(.body)
                    .foregroundColor(.black.opacity(0.7))
            }
            VStack(spacing: 18) {
                HStack {
                    Text("Progress")
                        .fontWeight(.medium)
                        .foregroundColor(.black.opacity(0.7))
                    Spacer()
                    Text("\(percent)%")
                        .fontWeight(.bold)
                        .foregroundColor(percent == 100 ? .green : .purple)
                }
                CustomSlider(
                    value: Binding(
                        get: { Double(challengeModel?.percentComplection ?? 0) },
                        set: { newVal in onProgressChange(Int(newVal)) }
                    ),
                    range: 0...100,
                    tint: LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .leading, endPoint: .trailing
                    ),
                    isCompleted: isCompleted
                )
                .frame(height: 16)
            }

            if isCompleted {
                HStack(spacing: 9) {
                    Image(systemName: "sparkles")
                        .foregroundColor(Color.yellow)
                    Text("Completed! Well done.")
                        .foregroundColor(Color.yellow)
                        .fontWeight(.bold)
                        .padding(.vertical, 11)
                }
                .frame(maxWidth: .infinity)
                .background(Color.yellow.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                Button(action: {
                    onComplete()
                }) {
                    Text("Mark as Completed")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(14)
                        .shadow(color: .pink.opacity(0.13), radius: 4, y: 2)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color.purple.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

struct CustomSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let tint: LinearGradient
    var isCompleted: Bool

    var body: some View {
        GeometryReader { geo in
            // Основная дорожка
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.gray.opacity(0.13))
                    .frame(height: 8)
                Capsule()
                    .fill(tint)
                    .frame(width: CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)) * geo.size.width, height: 8)
                // Бегунок
                if !isCompleted {
                    Circle()
                        .fill(tint)
                        .frame(width: 21, height: 21)
                        .offset(x: CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)) * geo.size.width - 10)
                        .gesture(
                            DragGesture()
                                .onChanged { gesture in
                                    let percent = min(max(gesture.location.x / geo.size.width, 0), 1)
                                    value = percent * (range.upperBound - range.lowerBound) + range.lowerBound
                                }
                        )
                        .shadow(radius: 2)
                }
            }
            .frame(height: 21)
            .padding(.horizontal, 2)
        }
        .frame(height: 21)
    }
}

struct MainStatView: View {
    var icon: Image
    var title: String
    var value: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 7) {
            icon
                .resizable()
                .frame(width: 44, height: 44)
             
            VStack {
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.black.opacity(0.7))
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 60.fitH)
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .orange.opacity(0.06), radius: 8)
    }
}
