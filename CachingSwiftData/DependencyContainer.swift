//
//  DependencyContainer.swift
//  CachingSwiftData
//
//  Created by Ali on 12/27/26.
//

import Swinject
import SwiftData

@MainActor
final class DependencyContainer {

    static let shared = DependencyContainer()

    let container: Container

    private init() {
        container = Container()

        registerDependencies()
    }

    private func registerDependencies() {

        // MARK: - Infrastructure

        container.register(ModelContainer.self) { _ in
            do {
                return try ModelContainer(
                    for: UserEntity.self
                )
            } catch {
                fatalError(
                    "Failed to initialize SwiftData: \(error)"
                )
            }
        }.inObjectScope(.container)

        container.register(ModelContext.self) { resolver in
            let modelContainer = resolver.resolve(
                ModelContainer.self
            )!

            return modelContainer.mainContext
        }.inObjectScope(.container)

        container.register(
            NetworkServiceProtocol.self
        ) { _ in
            NetworkService()
        }.inObjectScope(.container)

        // MARK: - Repository

        container.register(UserRepository.self) { resolver in
            UserRepositoryImpl(
                networkService: resolver.resolve(
                    NetworkServiceProtocol.self
                )!,
                modelContext: resolver.resolve(
                    ModelContext.self
                )!
            )
        }

        // MARK: - ViewModel

        container.register(GithubViewModel.self) { resolver in
            GithubViewModel(
                repository: resolver.resolve(
                    UserRepository.self
                )!
            )
        }.inObjectScope(.container)
    }
}
