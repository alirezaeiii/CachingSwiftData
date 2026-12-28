//
//  ContentView.swift
//  CachingSwiftData
//
//  Created by Ali on 11/29/24.
//

import SwiftUI
import SwiftData
import PopupView

struct ContentView: View {
    
    @Environment(GithubViewModel.self) private var viewModel
    
    @Binding var navigationPath: [NavigationPath]
    
    @State private var selectedTab: UserType = .following
    
    private var displayedUsers: [User] {
        switch selectedTab {
        case .following:
            viewModel.following
        case .follower:
            viewModel.followers
        }
    }
    
    private var displayedViewState: ViewState {
        switch selectedTab {
        case .following:
            viewModel.followingViewState
        case .follower:
            viewModel.followersViewState
        }
    }
    
    private var isRefreshing: Bool {
        switch selectedTab {
        case .following:
            viewModel.isFollowingRefreshing
        case .follower:
            viewModel.isFollowersRefreshing
        }
    }
    
    private var displayedWarning: String? {
        switch selectedTab {
        case .following:
            viewModel.followingWarning
        case .follower:
            viewModel.followersWarning
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            
            Picker("Users", selection: $selectedTab) {
                Text("Following").tag(UserType.following)
                Text("Followers").tag(UserType.follower)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .onChange(of: selectedTab) { _, _ in
                viewModel.clearWarnings()
            }
            
            AsyncContentView(viewState: displayedViewState) {
                
                RefreshableContentView(isRefreshing: isRefreshing, warning: displayedWarning, clearWarning: { viewModel.clearWarning(for: selectedTab) }) {
                    
                    List {
                        ForEach(displayedUsers) { user in
                            UserRow(user: user)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    navigationPath.append(.detail(user: user))
                                }
                        }
                    }
                    .refreshable {
                        await viewModel.refresh(
                            type: selectedTab,
                            showIndicator: false
                        )
                    }
                }
            } onRetry: {
                Task {
                    await viewModel.load(type: selectedTab)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .navigationTitle(
            selectedTab == .following ? "Following" : "Followers"
        )
        .navigationBarTitleDisplayMode(.inline)
        .task(id: selectedTab) {
            await viewModel.load(type: selectedTab)
        }
    }
}

#Preview {
    @Previewable @State var navigationPath = [NavigationPath]()
    let networkService = NetworkService()
    let modelContainer = try! ModelContainer(for: UserEntity.self)
    let modelContext = modelContainer.mainContext
    let repository = UserRepositoryImpl(networkService: networkService, modelContext: modelContext)
    let viewModel = GithubViewModel(repository: repository)
    return ContentView(navigationPath: $navigationPath).environment(viewModel)
}
