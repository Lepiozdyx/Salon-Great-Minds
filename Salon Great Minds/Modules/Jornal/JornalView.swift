import SwiftUI
import SwiftData

@Observable
class JornalViewModel {
    var reflectionText: String = ""
    var selectedQuote: Quote = .descartes

    var todayReflection: ReflectionModel?
    var reflections: [ReflectionModel] = []
    var isSaved: Bool { todayReflection != nil }
    var charsCount: Int { reflectionText.count }

    let maxChars = 1000
    let minChars = 120

    init(context: ModelContext) {
        fetchTodayReflection(context: context)
        if todayReflection == nil {
            selectQuote(context: context)
        } else {
            selectedQuote = todayReflection!.quote
            reflectionText = todayReflection!.text
        }
    }

    private func fetchTodayReflection(context: ModelContext) {
        let today = Calendar.current.startOfDay(for: Date())
        let fetchDesc = FetchDescriptor<ReflectionModel>()
        if let list = try? context.fetch(fetchDesc) {
            reflections = list
            todayReflection = list.first(where: { Calendar.current.isDate($0.date, inSameDayAs: today) })
        }
    }

    private func selectQuote(context: ModelContext) {
        let usedQuotes = reflections.map { $0.quote }
        let unusedQuotes = Quote.allCases.filter { !usedQuotes.contains($0) }
        if let newQuote = unusedQuotes.randomElement() {
            selectedQuote = newQuote
        } else {
            selectedQuote = Quote.allCases.randomElement() ?? .descartes
        }
    }

    func saveReflection(context: ModelContext) {
        let today = Calendar.current.startOfDay(for: Date())
        let model = ReflectionModel(
            quote: selectedQuote,
            date: today,
            text: reflectionText.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        context.insert(model)
        todayReflection = model
        try? context.save()
    }
}

struct JornalView: View {
    @Environment(\.modelContext) var context
    @State private var vm: JornalViewModel?
    weak var tabBarDelegate: TabBarDelegate?

    var body: some View {
        ScrollView {
            VStack(spacing: 36) {
                if vm?.isSaved == true {
                    ReflectionSavedView(
                        onGoArchive: {
                            tabBarDelegate?.showArchive()
                        },
                        onBackMain: {
                            tabBarDelegate?.showMain()
                        }
                    )
                    .padding(.top, 100.fitH)
                } else {
                    Text("Journal")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.top, 40.fitH)

                    QuoteOfDayCard(quote: vm?.selectedQuote ?? .descartes)

                    ReflectionCardView(
                        text: vm?.reflectionText ?? "",
                        prompt: vm?.selectedQuote.reflection ?? "What did you realize about yourself today?",
                        charsCount: vm?.charsCount ?? 0,
                        maxChars: vm?.maxChars ?? 1000,
                        minChars: vm?.minChars ?? 120,
                        isSaved: vm?.isSaved ?? false,
                        onTextChanged: { newText in vm?.reflectionText = newText },
                        onSave: {
                            if let viewModel = vm {
                                viewModel.saveReflection(context: context)
                            }
                        }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .bg()
        .hideKeyboardOnTap()
        .onAppear {
            if vm == nil { vm = JornalViewModel(context: context) }
        }
    }
}

struct ReflectionSavedView: View {
    var onGoArchive: () -> Void
    var onBackMain: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.21))
                    .frame(width: 73, height: 73)
                Image(systemName: "sparkles")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.yellow)
            }
            Text("Reflection Saved")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
                .padding(.top, 7)
            Text("New quote unlocked for tomorrow.")
                .font(.subheadline)
                .foregroundColor(.black.opacity(0.67))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
            VStack(spacing: 14) {
                Button(action: onGoArchive) {
                    Text("Go to Archive")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(14)
                }
                Button(action: onBackMain) {
                    Text("Back to Main Hall")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(14)
                }
            }
            .padding(.horizontal, 10)
            Spacer()
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 24)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color.purple.opacity(0.11), radius: 20, x: 0, y: 7)
    }
}
struct QuoteOfDayCard: View {
    let quote: Quote

    var body: some View {
        VStack(spacing: 3) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(.quoteCircle)
                        .resizable().scaledToFit().frame(width: 26, height: 26)
                        .foregroundColor(.purple)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text("Quote of the Day")
                        .font(.subheadline).fontWeight(.bold)
                        .foregroundColor(.black)
                    Spacer()
                }
                Spacer()
            }
            .padding(.top, 6)
            .padding(.bottom, 2)
            Text("“\(quote.shortQuote)”")
                .font(.title3).fontWeight(.medium)
                .italic()
                .foregroundColor(.black)
                .padding(.vertical, 6)
            Text("— \(quote.fullAuthorName)")
                .font(.callout)
                .foregroundColor(.black.opacity(0.68))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 3)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 18)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.purple.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

struct ReflectionCardView: View {
    var text: String
    var prompt: String
    var charsCount: Int
    var maxChars: Int
    var minChars: Int
    var isSaved: Bool
    var onTextChanged: (String) -> Void
    var onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(prompt)
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.black)
                .padding(.top, 2)
            ZStack(alignment: .topLeading) {
                TextEditor(text: Binding(get: { text }, set: onTextChanged))
                    .font(.body)
                    .frame(minHeight: 140, maxHeight: 170)
                    .background(Color.clear)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.20), lineWidth: 1)
                    )
                    .padding(.top, 0)
                if text.isEmpty {
                    Text("Write your reflection...")
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 11)
                        .font(.body)
                        .allowsHitTesting(false)
                }
            }
            HStack {
                Text("\(charsCount) / \(maxChars)")
                    .font(.caption).foregroundColor(charsCount > maxChars ? .red : .gray)
                Spacer()
                Text(charsCount >= minChars ? "Deep enough." : "Try to dig deeper.")
                    .font(.caption)
                    .foregroundColor(charsCount >= minChars ? .orange : .gray)
            }
            Button(action: onSave) {
                Text("Save Reflection")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(charsCount > maxChars || charsCount == 0 || isSaved
                        ? Color(.systemGray3) : Color.purple
                    )
                    .cornerRadius(14)
            }
            .disabled(charsCount > maxChars || charsCount == 0 || isSaved)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 18)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.purple.opacity(0.09), radius: 12, x: 0, y: 2)
    }
}

// --- Reflection Saved Sheet ---
struct ReflectionSavedSheet: View {
    var onGoArchive: () -> Void
    var onBackMain: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.21))
                    .frame(width: 73, height: 73)
                Image(systemName: "sparkles")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.yellow)
            }
            Text("Reflection Saved")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
                .padding(.top, 7)
            Text("New quote unlocked for tomorrow.")
                .font(.subheadline)
                .foregroundColor(.black.opacity(0.67))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
            VStack(spacing: 14) {
                Button(action: onGoArchive) {
                    Text("Go to Archive")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(14)
                }
                Button(action: onBackMain) {
                    Text("Back to Main Hall")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(14)
                }
            }
            .padding(.horizontal, 10)
            Spacer()
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 24)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color.purple.opacity(0.11), radius: 20, x: 0, y: 7)
    }
}
