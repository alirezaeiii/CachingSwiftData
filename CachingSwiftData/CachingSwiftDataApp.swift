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
        let resolver = DependencyContainer.shared.container
        
        modelContainer = resolver.resolve(
            ModelContainer.self
        )!
        
        _viewModel = State(
            initialValue: resolver.resolve(
                GithubViewModel.self
            )!
        )
    }
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navigationPaths) {
                ContentView(
                    navigationPath: $navigationPaths
                )
                .environment(viewModel)
                .navigationDestination(
                    for: NavigationPath.self
                ) { path in
                    switch path {
                    case .list:
                        ContentView(
                            navigationPath: $navigationPaths
                        )
                        
                    case .detail(let user):
                        DetailView(user: user)
                    }
                }
            }
            .modelContainer(modelContainer)
        }
    }
}
