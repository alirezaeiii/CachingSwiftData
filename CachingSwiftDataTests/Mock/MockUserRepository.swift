//
//  MockUserDataSource.swift
//  CachingSwiftDataTests
//
//  Created by Ali on 12/2/24.
//

import Foundation
@testable import CachingSwiftData

class MockUserRepository: UserRepository {

    var mockUsers: [User] = []
    var shouldThrowError = false

    func append(user: User, type: UserType) throws {
        mockUsers.append(user)
    }

    func fetch(type: UserType) -> [User] {
        return mockUsers
    }

    func deleteAll(type: UserType) throws {
        mockUsers.removeAll()
    }

    func update(type: UserType) async throws {
        if shouldThrowError {
            throw NSError(
                domain: "MockError",
                code: 1,
                userInfo: nil
            )
        }

        mockUsers = [
            User(
                id: 1,
                login: "testUser",
                avatarUrl: "https://example.com/avatar.png"
            )
        ]
    }
}
