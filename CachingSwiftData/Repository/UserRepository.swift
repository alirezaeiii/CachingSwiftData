//
//  UserDataSource.swift
//  CachingSwiftData
//
//  Created by Ali on 11/29/24.
//

import Foundation
import SwiftData

protocol UserRepository {
    func append(user: User) throws
    func fetch() -> [User]
    func update() async throws
    func deleteAll() throws
}

class UserRepositoryImpl: UserRepository {
    private let modelContext: ModelContextProtocol
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol, modelContext: ModelContextProtocol) {
        self.modelContext = modelContext
        self.networkService = networkService
    }
    
    func fetch() -> [User] {
        do {
            let entities = try modelContext.fetch(FetchDescriptor<UserEntity>())
            return entities.map { User(from: $0) }
        } catch {
            print(error.localizedDescription)
            return []
        }
    }
    
    func append(user: User) throws {
        let entity = UserEntity(from: user)
        modelContext.insert(entity)
        try modelContext.save()
    }
    
    func deleteAll() throws {
        try modelContext.deleteAll(model: UserEntity.self)
    }
    
    func update() async throws {
        let followingRequest = GithubRequest(path: .following)
        let users: [UserDTO] = try await networkService.perform(request: followingRequest)
        try deleteAll()
        for user in users {
            try append(user: User(from: user))
        }
    }
}
