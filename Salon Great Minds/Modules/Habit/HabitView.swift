import SwiftUI
import SwiftData

@Observable
class HabitViewModel {
    var userHabit: UserHabitModel
    var todayHabits: [HabitType] { userHabit.selectedHabits }
    var archive: [Date: [HabitType: Bool]] { userHabit.arvhieve }
    
    // Максимум 5 привычек для мониторинга
    let maxHabits = 5
    
    // Статистика
    var completedCount: Int {
        let checked = archive[Calendar.current.startOfDay(for: Date())] ?? [:]
        return checked.values.filter { $0 }.count
    }
    var streak: Int {
        // Mock streak calculation: count days with all habits complete
        let days = archive.keys.sorted()
        var current = 0
        for day in days.reversed() {
            let doneAll = archive[day]?.filter { todayHabits.contains($0.key) }.allSatisfy { $0.value } ?? false
            if doneAll { current += 1 } else { break }
        }
        return current
    }
    
    // UI состояния
    var editing = false

    init(context: ModelContext) {
        // Ищем или создаем единственную модель
        let fetchDescriptor = FetchDescriptor<UserHabitModel>()
        if let found = try? context.fetch(fetchDescriptor).first {
            userHabit = found
        } else {
            userHabit = UserHabitModel(
                currentDate: Calendar.current.startOfDay(for: Date()),
                selectedHabits: Array(HabitType.allCases.prefix(5)),
                arvhieve: [:]
            )
            context.insert(userHabit)
            try? context.save()
        }
        checkDayUpdate(context: context)
    }
    
    // Проверяем дату и сбрасываем привычки, если новый день
    func checkDayUpdate(context: ModelContext) {
        let today = Calendar.current.startOfDay(for: Date())
        let lastDay = Calendar.current.startOfDay(for: userHabit.currentDate)
        if today != lastDay {
            userHabit.currentDate = today
            if archive[today] == nil {
                userHabit.arvhieve[today] = [:]
            }
            try? context.save()
        }
    }
    
    func toggleHabit(_ habit: HabitType, context: ModelContext) {
        let today = Calendar.current.startOfDay(for: Date())
        var todayArchive = archive[today] ?? [:]
        let oldValue = todayArchive[habit] ?? false
        todayArchive[habit] = !oldValue
        userHabit.arvhieve[today] = todayArchive
        try? context.save()
    }
    
    func startEdit() { editing = true }
    func endEdit(context: ModelContext) { editing = false; try? context.save() }
    
    func isHabitChecked(_ habit: HabitType) -> Bool {
        let today = Calendar.current.startOfDay(for: Date())
        return archive[today]?[habit] ?? false
    }
    
    // Для редактора: добавление/удаление привычки
    func selectHabit(_ habit: HabitType) {
        if userHabit.selectedHabits.contains(habit) {
            userHabit.selectedHabits.removeAll { $0 == habit }
        } else if userHabit.selectedHabits.count < maxHabits {
            userHabit.selectedHabits.append(habit)
        }
    }
    
    // Проверяет, может ли привычка быть добавлена (максимум 5)
    func canAdd(_ habit: HabitType) -> Bool {
        !userHabit.selectedHabits.contains(habit) && userHabit.selectedHabits.count < maxHabits
    }
}

struct HabitView: View {
    @Environment(\.modelContext) var context
    @State private var vm: HabitViewModel?

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                Text("Thinker's Habits")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 40.fitH)

                HabitStatsBlock(
                    completedCount: vm?.completedCount ?? 0,
                    totalCount: vm?.todayHabits.count ?? 5,
                    streak: vm?.streak ?? 0
                )

                HabitsCardView(
                    habits: vm?.todayHabits ?? [],
                    checked: { vm?.isHabitChecked($0) ?? false },
                    onToggle: { habit in vm?.toggleHabit(habit, context: context) }
                )

                Button(action: { vm?.startEdit() }) {
                    HStack {
                        Image(systemName: "pencil")
                            .foregroundColor(.purple)
                        Text("Edit Habit List")
                            .font(.headline)
                            .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.purple.opacity(0.08), radius: 8)
                }
                .padding(.top, 10)
            }
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .bg()
        .onAppear {
            if vm == nil { vm = HabitViewModel(context: context) }
            vm?.checkDayUpdate(context: context)
        }
        .fullScreenCover(isPresented: Binding(get: { vm?.editing == true }, set: { show in if !show { vm?.endEdit(context: context) } })) {
            EditHabitSheet(
                selected: vm?.userHabit.selectedHabits ?? [],
                onSelect: { habit in vm?.selectHabit(habit) },
                onClose: { vm?.endEdit(context: context) },
                canAdd: { vm?.canAdd($0) ?? true }
            )
        }
    }
}

struct HabitStatsBlock: View {
    var completedCount: Int
    var totalCount: Int
    var streak: Int
    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.purple.opacity(0.11))
                        .frame(width: 38, height: 38)
                    Image(systemName: "checkmark.seal.fill")
                        .resizable()
                        .frame(width: 22, height: 22)
                        .foregroundColor(.purple)
                }
                Text("Completed Today")
                    .foregroundColor(.black.opacity(0.55))
                    .font(.caption)
                Text("\(completedCount) / \(totalCount)")
                    .foregroundColor(.black)
                    .font(.title2).fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            VStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 38, height: 38)
                    Image(systemName: "flame.fill")
                        .resizable()
                        .frame(width: 22, height: 22)
                        .foregroundColor(.orange)
                }
                Text("Current Streak")
                    .foregroundColor(.black.opacity(0.55))
                    .font(.caption)
                Text("\(streak) days")
                    .foregroundColor(.black)
                    .font(.title2).fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 17)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.purple.opacity(0.07), radius: 7)
    }
}

struct HabitsCardView: View {
    var habits: [HabitType]
    var checked: (HabitType) -> Bool
    var onToggle: (HabitType) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Today's Habits")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
                .padding(.bottom, 7)
            ForEach(habits, id: \.self) { habit in
                HabitRowView(
                    habit: habit,
                    checked: checked(habit),
                    onToggle: { onToggle(habit) }
                )
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 16)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.purple.opacity(0.08), radius: 7)
    }
}

struct HabitRowView: View {
    var habit: HabitType
    var checked: Bool
    var onToggle: () -> Void
    var body: some View {
        Button(action: onToggle) {
            HStack {
                ZStack {
                    Circle()
                        .stroke(checked ? Color.purple : Color.gray.opacity(0.28), lineWidth: 2.8)
                        .background(Circle().fill(checked ? Color.purple : .clear))
                        .frame(width: 28, height: 28)
                    if checked {
                        Image(systemName: "checkmark")
                            .foregroundColor(.white)
                            .font(.system(size: 15, weight: .bold))
                    }
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(habit.title)
                        .fontWeight(.medium)
                        .foregroundColor(checked ? .gray : .black)
                        .strikethrough(checked)
                        .font(.body)
                    Text(habit.category)
                        .foregroundColor(.black.opacity(0.47))
                        .font(.caption2)
                }
                Spacer()
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
    }
}

struct EditHabitSheet: View {
    var selected: [HabitType]
    var onSelect: (HabitType) -> Void
    var onClose: () -> Void
    var canAdd: (HabitType) -> Bool
    
    var body: some View {
        VStack(spacing: 22) {
            HStack {
                Text("Edit Habits")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundColor(.black)
                Spacer()
                Button(action: onClose) {
                    ZStack {
                        Circle()
                            .fill(Color(.systemGray6))
                            .frame(width: 33, height: 33)
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                    }
                }
            }
            .padding(.top, 14)
            Text("Select up to 5 habits to track daily")
                .font(.subheadline)
                .foregroundColor(.black.opacity(0.48))
                .padding(.bottom, 8)
            ScrollView {
                VStack(spacing: 7) {
                    ForEach(HabitType.allCases, id: \.self) { habit in
                        EditHabitRow(
                            habit: habit,
                            selected: selected.contains(habit),
                            canAdd: canAdd(habit),
                            onSelect: { onSelect(habit) }
                        )
                    }
                }
                .padding(.horizontal, 4)
            }
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .bg()

    }
}

struct EditHabitRow: View {
    var habit: HabitType
    var selected: Bool
    var canAdd: Bool
    var onSelect: () -> Void
    var body: some View {
        Button(action: {
            if selected || canAdd { onSelect() }
        }) {
            HStack {
                ZStack {
                    Circle()
                        .stroke(selected ? Color.purple : Color.gray.opacity(0.22), lineWidth: 2.1)
                        .background(Circle().fill(selected ? Color.purple : .clear))
                        .frame(width: 28, height: 28)
                    if selected {
                        Image(systemName: "checkmark")
                            .foregroundColor(.white)
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(habit.title)
                        .fontWeight(.medium)
                        .foregroundColor(selected ? .purple : .black)
                        .font(.body)
                    Text(habit.category)
                        .foregroundColor(.black.opacity(0.44))
                        .font(.caption2)
                }
                Spacer()
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .disabled(!selected && !canAdd)
    }
}
