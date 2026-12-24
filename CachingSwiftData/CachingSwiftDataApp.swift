//
//  CachingSwiftDataApp.swift
//  CachingSwiftData
//
//  Created by Ali on 11/29/24.
//

import SwiftUI
import SwiftData

enum NavigationPath: Hashable {
    case list
    case detail(user: User)
}

@main
struct CachingSwiftDataApp: App {

    private let modelContainer: ModelContainer

    @State private var navigationPaths = [NavigationPath]()
    @State private var viewModel: GithubViewModel

    init() {
        do {
            let container = try ModelContainer(
                for: UserEntity.self
            )

            modelContainer = container

            let networkService = NetworkService()

            let repository = UserRepositoryImpl(
                networkService: networkService,
                modelContext: container.mainContext
            )

            _viewModel = State(
                initialValue: GithubViewModel(repository: repository)
            )

        } catch {
            fatalError("Failed to initialize SwiftData: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navigationPaths) {
                ContentView(navigationPath: $navigationPaths)
                    .environment(viewModel)
                    .navigationDestination(for: NavigationPath.self) { path in
                        switch path {
                        case .list:
                            ContentView(navigationPath: $navigationPaths)
                        case .detail(let user):
                            DetailView(user: user)
                        }
                    }
            }
            .modelContainer(modelContainer)
        }
    }
}
