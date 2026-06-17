import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeScreen()
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }
                .tag(Tab.home)

            MatchesScreen()
                .tabItem {
                    Label("球局", systemImage: "sportscourt.fill")
                }
                .tag(Tab.matches)

            DiscoverScreen()
                .tabItem {
                    Label("发现", systemImage: "map.fill")
                }
                .tag(Tab.discover)

            MessagesScreen()
                .tabItem {
                    Label("消息", systemImage: "bell.fill")
                }
                .tag(Tab.messages)

            ProfileScreen()
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
                .tag(Tab.profile)
        }
        .tint(.accentColor)
    }
}

// MARK: - Tab Enum

extension MainTabView {
    enum Tab: Int, CaseIterable {
        case home
        case matches
        case discover
        case messages
        case profile

        var title: String {
            switch self {
            case .home: return "首页"
            case .matches: return "球局"
            case .discover: return "发现"
            case .messages: return "消息"
            case .profile: return "我的"
            }
        }

        var systemImage: String {
            switch self {
            case .home: return "house.fill"
            case .matches: return "sportscourt.fill"
            case .discover: return "map.fill"
            case .messages: return "bell.fill"
            case .profile: return "person.fill"
            }
        }
    }
}

// MARK: - Preview

#Preview {
    MainTabView()
        .environmentObject(AppState.preview)
}
