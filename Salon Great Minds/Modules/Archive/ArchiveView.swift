import SwiftUI
import SwiftData

// ---------------------
// MARK: - Achievement Model
// ---------------------
enum Achievement: String, CaseIterable, Identifiable {
    case salonNewcomer
    case regularGuest
    case keeperOfIdeas
    case masterOfThePen
    case continuity

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .salonNewcomer, .continuity: return "trophy.fill"
        default: return "trophy"
        }
    }

    var color: Color {
        switch self {
        case .salonNewcomer, .continuity: return .yellow
        default: return .gray
        }
    }

    var title: String {
        switch self {
        case .salonNewcomer: return "Salon Newcomer"
        case .regularGuest: return "Regular Guest"
        case .keeperOfIdeas: return "Keeper of Ideas"
        case .masterOfThePen: return "Master of the Pen"
        case .continuity: return "Continuity"
        }
    }

    var subtitle: String {
        switch self {
        case .salonNewcomer: return "Welcome to the intellectual journey"
        case .regularGuest: return "Your presence is becoming familiar"
        case .keeperOfIdeas: return "Ideas flow through you naturally"
        case .masterOfThePen: return "Your thoughts are profound"
        case .continuity: return "Consistency breeds excellence"
        }
    }

    var requirement: String {
        switch self {
        case .salonNewcomer: return "Complete 1 challenge"
        case .regularGuest: return "Complete 5 challenges"
        case .keeperOfIdeas: return "Complete 15 challenges"
        case .masterOfThePen: return "Write 10,000 characters in journal"
        case .continuity: return "7-day habit streak"
        }
    }
}

// ---------------------
// MARK: - Achievement Checking Logic
// ---------------------
extension ArchiveViewModel {
    /// Возвращает true, если достижение выполнено пользователем
    func isAchievementUnlocked(_ achievement: Achievement, habitsStreak: Int) -> Bool {
        switch achievement {
        case .salonNewcomer:
            return completedChallenges.count >= 1
        case .regularGuest:
            return completedChallenges.count >= 5
        case .keeperOfIdeas:
            return completedChallenges.count >= 15
        case .masterOfThePen:
            // Суммируем количество символов во всех рефлексиях
            let total = reflections.reduce(0) { $0 + $1.text.count }
            return total >= 10000
        case .continuity:
            return habitsStreak >= 7
        }
    }
}

// ---------------------
// MARK: - Achievements Block in ArchiveView
// ---------------------
struct AchievementsBlock: View {
    let achievements: [Achievement]
    let unlocked: (Achievement) -> Bool

    var body: some View {
        VStack(spacing: 14) {
            ForEach(achievements) { achv in
                AchievementCard(
                    icon: achv.icon,
                    color: unlocked(achv) ? achv.color : .gray.opacity(0.25),
                    title: achv.title,
                    subtitle: achv.subtitle,
                    requirement: achv.requirement,
                    completed: unlocked(achv)
                )
            }
        }
    }
}

struct AchievementCard: View {
    var icon: String
    var color: Color
    var title: String
    var subtitle: String
    var requirement: String
    var completed: Bool

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(color.opacity(completed ? 0.25 : 0.16))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(completed ? .black : .black.opacity(0.46))
                Text(subtitle)
                    .font(.system(size: 15))
                    .foregroundColor(completed ? .black.opacity(0.78) : .black.opacity(0.27))
                Text(requirement)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(completed ? .black.opacity(0.58) : .black.opacity(0.19))
            }
            .padding(.leading, 4)
            Spacer()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            completed
            ? Color.yellow.opacity(0.4)
            : Color.white.opacity(0.34)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: completed ? .yellow.opacity(0.1) : .clear, radius: 6)
    }
}

@Observable
class ArchiveViewModel {
    var selectedTab: ArchiveTab = .challenges

    var completedChallenges: [ChallendgeModel] = []
    var reflections: [ReflectionModel] = []

    init(context: ModelContext) {
        fetchCompletedChallenges(context: context)
        fetchReflections(context: context)
    }
    
    func fetchCompletedChallenges(context: ModelContext) {
        let fetchDesc = FetchDescriptor<ChallendgeModel>()
        if let list = try? context.fetch(fetchDesc) {
            completedChallenges = list.filter { $0.percentComplection == 100 }
                .sorted { $0.date > $1.date }
        }
    }
    func fetchReflections(context: ModelContext) {
        let fetchDesc = FetchDescriptor<ReflectionModel>()
        if let list = try? context.fetch(fetchDesc) {
            reflections = list.sorted { $0.date > $1.date }
        }
    }

    func challengeTitle(_ model: ChallendgeModel) -> String {
        model.chellandge.title
    }
    func formattedDate(_ date: Date) -> String {
        let monthDay = DateFormatter()
        monthDay.dateFormat = "MMMM dd"
        return "Completed \(monthDay.string(from: date))"
    }
}

enum ArchiveTab: String, CaseIterable {
    case challenges = "Challenges"
    case achievements = "Achievements"
    case quotes = "Quotes"
}

extension ArchiveViewModel {
    /// Возвращает текущий streak по привычкам (дни подряд, когда все привычки закрыты)
    func habitsStreak(userHabit: UserHabitModel) -> Int {
        // Собираем отсортированные даты из архива, начиная с сегодня на��ад
        let sortedDates = userHabit.arvhieve.keys.sorted(by: >)
        let today = Calendar.current.startOfDay(for: Date())
        var streak = 0

        for i in 0..<sortedDates.count {
            let date = Calendar.current.date(byAdding: .day, value: -i, to: today)!
            guard let dailyHabits = userHabit.arvhieve[date] else { break }
            // Только привычки из выбранных пользователем и только если все завершены
            let tracked = userHabit.selectedHabits
            if tracked.isEmpty { break }
            let allDone = tracked.allSatisfy { dailyHabits[$0] == true }
            if allDone {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }
}

struct ArchiveView: View {
    @Environment(\.modelContext) var context
    @State private var vm: ArchiveViewModel?
    @State private var selectedReflection: ReflectionModel?
    @State private var showDetail = false
    @Query var habitsList: [UserHabitModel]
    
    func fetchUserHabit(context: ModelContext) -> UserHabitModel? {
        let fetchDescriptor = FetchDescriptor<UserHabitModel>()
        return try? context.fetch(fetchDescriptor).first
    }
    
    var body: some View {
        VStack {
            Text("Archive")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.black)
                .padding(.top, 60.fitH)

            ArchiveTabsView(selectedTab: vm?.selectedTab ?? .challenges) { tab in
                vm?.selectedTab = tab
            }
            .padding(.top, 6)
            .padding(.horizontal, 6)

            ScrollView {
                VStack(spacing: 14) {
                    if vm?.selectedTab == .challenges {
                        if let items = vm?.completedChallenges, !items.isEmpty {
                            ForEach(items, id: \.id) { chModel in
                                ArchiveChallengeCard(
                                    title: vm?.challengeTitle(chModel) ?? "",
                                    dateText: vm?.formattedDate(chModel.date) ?? ""
                                )
                            }
                        } else {
                            Text("No completed challenges yet")
                                .foregroundColor(.gray)
                                .font(.system(size: 17, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 32)
                        }
                    }else if vm?.selectedTab == .quotes {
                        if let reflections = vm?.reflections, !reflections.isEmpty {
                            ForEach(reflections, id: \.id) { reflection in
                                ArchiveQuoteCard(
                                    quote: reflection.quote,
                                    author: reflection.quote.fullAuthorName,
                                    onViewReflection: {
                                        selectedReflection = reflection
                                        showDetail = true
                                    }
                                )
                            }
                        } else {
                            Text("No reflections yet")
                                .foregroundColor(.gray)
                                .font(.system(size: 17, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 32)
                        }
                    } else if vm?.selectedTab == .achievements, let vm {
                        let userHabit = (try? context.fetch(FetchDescriptor<UserHabitModel>()))?.first
                        AchievementsBlock(
                            achievements: Achievement.allCases,
                            unlocked: { achv in
                                let habitsStreak = userHabit.map { vm.habitsStreak(userHabit: $0) } ?? 0
                                return vm.isAchievementUnlocked(achv, habitsStreak: habitsStreak)
                            }
                        )
                    }
                }
                .padding(.horizontal, 6)
                .padding(.top, 8)
            }
            Spacer()
        }
        .padding(.horizontal)
        .bg()
        .onAppear {
            if vm == nil { vm = ArchiveViewModel(context: context) }
            vm?.fetchCompletedChallenges(context: context)
            vm?.fetchReflections(context: context)
        }
        .fullScreenCover(item: $selectedReflection) { reflection in
            QuoteDetailView(reflection: reflection, onDismiss: { showDetail = false; selectedReflection = nil })
        }
    }
}

struct ArchiveQuoteCard: View {
    var quote: Quote
    var author: String
    var onViewReflection: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 11) {
                ZStack {
                    Image(.quoteCircle)
                        .resizable().scaledToFit().frame(width: 44, height: 44)
                        .foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("“\(quote.shortQuote)”")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.black)
                    Text("— \(author)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black.opacity(0.65))
                }
                Spacer()
            }
            .padding(.top, 7)
            Button(action: onViewReflection) {
                HStack(spacing: 5) {
                    Text("View Reflection")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.pink)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.pink)
                }
            }
            .padding(.top, 2)
            .padding(.bottom, 3)
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
        .shadow(color: Color.purple.opacity(0.08), radius: 5)
    }
}

struct QuoteDetailView: View {
    var reflection: ReflectionModel
    var onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onDismiss) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.black)
                        .padding(10)
                }
                Text("Quote Detail")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                Spacer()
            }
            .padding(.horizontal)
            
            ScrollView {
                VStack(spacing: 18) {
                    Image(.quoteCircle)
                        .resizable().scaledToFit().frame(width: 44, height: 44)
                    
                    Text("“\(reflection.quote.shortQuote)”")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                    Text("— \(reflection.quote.fullAuthorName)")
                        .font(.callout)
                        .foregroundColor(.black.opacity(0.7))
                    Divider()
                    VStack(alignment: .leading, spacing: 9) {
                        Text("Your Reflection")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        Text(reflection.text)
                            .font(.body)
                            .foregroundColor(.black)
                    }
                }
                .padding(.vertical, 24)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: Color.purple.opacity(0.12), radius: 7)
                .padding(.horizontal, 23)
                .padding(.top, 30.fitH)
                
                Spacer()
            }
        }
        .bg()
    }
}

struct ArchiveTabsView: View {
    var selectedTab: ArchiveTab
    var onSelect: (ArchiveTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(ArchiveTab.allCases, id: \.self) { tab in
                Button(action: { onSelect(tab) }) {
                    Text(tab.rawValue)
                        .font(.system(size: 14.fitH, weight: .semibold))
                        .foregroundColor(selectedTab == tab ? .white : .black.opacity(0.6))
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background {
                            if selectedTab == tab {
                                LinearGradient(
                                    colors: [.pink, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            } else {
                                Color.clear
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
        .background(Color(.systemGray5))
        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
    }
}

struct ArchiveChallengeCard: View {
    var title: String
    var dateText: String

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13)
                    .fill(Color.pink.opacity(0.13))
                    .frame(width: 44, height: 44)
                Image(systemName: "calendar")
                    .resizable().scaledToFit()
                    .frame(width: 25, height: 25)
                    .foregroundColor(.pink)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                Text(dateText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black.opacity(0.65))
            }
            Spacer()
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
        .shadow(color: Color.purple.opacity(0.08), radius: 5)
    }
}
