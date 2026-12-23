//
//  UserDataSource.swift
//  CachingSwiftData
//
//  Created by Ali on 11/29/24.
//

import Foundation
import SwiftData

protocol UserRepository {
    func fetch(type: UserType) -> [User]
    func update(type: UserType) async throws
}


class UserRepositoryImpl: UserRepository {

    private let modelContext: ModelContextProtocol
    private let networkService: NetworkServiceProtocol

    init(
        networkService: NetworkServiceProtocol,
        modelContext: ModelContextProtocol
    ) {
        self.modelContext = modelContext
        self.networkService = networkService
    }

    func fetch(type: UserType) -> [User] {
        do {
            let descriptor = FetchDescriptor<UserEntity>(
                predicate: #Predicate {
                    $0.type == type
                }
            )
            let entities = try modelContext.fetch(descriptor)
            return entities.map { User(from: $0) }
        } catch {
            print("Fetch failed: \(error)")
            return []
        }
    }

    func update(type: UserType) async throws {
        let request: GithubRequest

        switch type {
        case .following:
            request = GithubRequest(path: .following)
        case .follower:
            request = GithubRequest(path: .followers)
        }

        let users: [UserDTO] = try await networkService.perform(
            request: request
        )

        try await persist(users, type: type)
    }
    
    @MainActor
    private func persist(_ users: [UserDTO], type: UserType) throws {
        try deleteAll(type: type)

        for userDTO in users {
            let user = User(from: userDTO)
            try append(user: user, type: type)
        }

        try modelContext.save()
    }
    
    @MainActor
    private func append(user: User, type: UserType) throws {
        let entity = UserEntity(from: user, type: type)
        modelContext.insert(entity)
    }

    @MainActor
    private func deleteAll(type: UserType) throws {
        let descriptor = FetchDescriptor<UserEntity>()
        let entities = try modelContext.fetch(descriptor)
        for entity in entities where entity.type == type {
            modelContext.delete(entity)
        }
    }
}

