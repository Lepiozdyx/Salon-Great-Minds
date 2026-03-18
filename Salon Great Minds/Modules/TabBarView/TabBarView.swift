import SwiftUI
import Observation

protocol TabBarDelegate: AnyObject {
    func showJornal()
    func showMain()
    func showArchive()
}

@Observable
@MainActor
class TabBarViewModel {
    var selected: TabBarType = .mainHall
}

extension TabBarViewModel: TabBarDelegate {
    func showMain() {
        self.selected = .mainHall
    }
    
    func showArchive() {
        self.selected = .archive
    }
    
    func showJornal() {
        self.selected = .journal
    }
}

struct TabBarView: View {
    @Bindable private var viewModel = TabBarViewModel()

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Group {
                switch viewModel.selected {
                case .mainHall: MainView(tabBarDelegate: viewModel)
                case .journal: JornalView(tabBarDelegate: viewModel)
                case .habits: HabitView()
                case .archive: ArchiveView()
                }
            }
            CustomTabBar(selected: $viewModel.selected)
        }
        .background(Color(.systemGroupedBackground))
        .edgesIgnoringSafeArea(.bottom)
    }
}

enum TabBarType: Int, CaseIterable {
    case mainHall
    case journal
    case habits
    case archive

    var title: String {
        switch self {
        case .mainHall: return "Main Hall"
        case .journal: return "Journal"
        case .habits: return "Habits"
        case .archive: return "Archive"
        }
    }

    var iconName: String {
        switch self {
        case .mainHall: return "tab1"
        case .journal: return "tab2"
        case .habits: return "tab3"
        case .archive: return "tab4"
        }
    }
}

struct CustomTabBar: View {
    @Binding var selected: TabBarType

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabBarType.allCases, id: \.self) { tab in
                Button {
                    selected = tab
                } label: {
                    VStack(spacing: 4) {
                        Image("\(tab.iconName)-\(selected == tab ? "s" : "d")")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 28, height: 28)
                        Text(tab.title)
                            .font(.footnote)
                            .foregroundColor(tab == .archive && selected == tab
                                ? Color(.systemPink)
                                : Color(.gray)
                            )
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, 6)
        .padding(.bottom, UIScreen.isIphoneSEClassic ? 16.fitH : 36.fitH)
        .padding(.horizontal, 17.fitW)
        .background(Color(.systemGroupedBackground))
        .shadow(color: Color(.systemGray4), radius: 0.5, x: 0, y: -1)
    }
}
