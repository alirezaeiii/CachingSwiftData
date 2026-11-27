//
//  CachingSwiftDataTests.swift
//  CachingSwiftDataTests
//
//  Created by Ali on 12/2/24.
//

import XCTest
@testable import CachingSwiftData

final class UserRepositoryTests: XCTestCase {

    var mockModelContext: MockModelContext!
    var mockNetworkService: MockNetworkService!
    var repository: UserRepository!

    private let type: UserType = .following

    private let avatarUrl = "https://example.com/avatar.png"

    override func setUp() {
        super.setUp()

        mockModelContext = MockModelContext()
        mockNetworkService = MockNetworkService()

        repository = UserRepositoryImpl(
            networkService: mockNetworkService,
            modelContext: mockModelContext
        )
    }

    override func tearDown() {
        mockModelContext = nil
        mockNetworkService = nil
        repository = nil

        super.tearDown()
    }

    func testFetchUsers() throws {
        mockModelContext.storage = [
            UserEntity(
                id: 1,
                login: "testUser",
                avatarUrl: avatarUrl,
                type: type
            )
        ]

        let users = repository.fetch(type: type)

        XCTAssertEqual(users.count, 1)
        XCTAssertEqual(users.first?.login, "testUser")
        XCTAssertEqual(users.first?.avatarUrl, avatarUrl)
    }

    func testFetchEmptyUsers() throws {
        mockModelContext.storage = []

        let users = repository.fetch(type: type)

        XCTAssertTrue(users.isEmpty)
    }

    func testFetchUsersByType() throws {
        mockModelContext.storage = [
            UserEntity(
                id: 1,
                login: "followingUser",
                avatarUrl: avatarUrl,
                type: .following
            ),
            UserEntity(
                id: 2,
                login: "followerUser",
                avatarUrl: avatarUrl,
                type: .follower
            )
        ]

        let following = repository.fetch(type: .following)
        let followers = repository.fetch(type: .follower)

        XCTAssertEqual(following.count, 1)
        XCTAssertEqual(following.first?.login, "followingUser")

        XCTAssertEqual(followers.count, 1)
        XCTAssertEqual(followers.first?.login, "followerUser")
    }

    func testAppend() throws {
        let user = User(
            id: 1,
            login: "testUser",
            avatarUrl: avatarUrl
        )

        try repository.append(user: user, type: type)

        let users = repository.fetch(type: type)

        XCTAssertEqual(users.count, 1)
        XCTAssertEqual(users.first?.login, "testUser")
        XCTAssertEqual(users.first?.avatarUrl, avatarUrl)
    }

    func testDeleteAll() throws {
        mockModelContext.storage = [
            UserEntity(
                id: 1,
                login: "followingUser",
                avatarUrl: avatarUrl,
                type: .following
            ),
            UserEntity(
                id: 2,
                login: "followerUser",
                avatarUrl: avatarUrl,
                type: .follower
            )
        ]

        try repository.deleteAll(type: .following)

        let following = repository.fetch(type: .following)
        let followers = repository.fetch(type: .follower)

        XCTAssertTrue(following.isEmpty)
        XCTAssertEqual(followers.count, 1)
        XCTAssertEqual(followers.first?.login, "followerUser")
    }

    func testUpdateUsers() async throws {
        let mockUserDTO = UserDTO(
            id: 1,
            login: "testUser",
            avatarUrl: avatarUrl
        )

        let mockData = try JSONEncoder().encode([mockUserDTO])
        mockNetworkService.mockData = mockData

        try await repository.update(type: type)

        let users = repository.fetch(type: type)

        XCTAssertEqual(users.count, 1)
        XCTAssertEqual(users.first?.login, "testUser")
        XCTAssertEqual(users.first?.avatarUrl, avatarUrl)
    }

    func testUpdateNetworkFailure() async {
        mockNetworkService.mockError = NSError(
            domain: "TestError",
            code: 400,
            userInfo: [
                NSLocalizedDescriptionKey: "Bad Request"
            ]
        )

        do {
            try await repository.update(type: type)
            XCTFail("Expected network error")
        } catch {
            XCTAssertEqual(error.localizedDescription, "Bad Request")
        }
    }

    func testUpdateDecodingError() async {
        mockNetworkService.mockData = Data("Invalid JSON".utf8)

        do {
            try await repository.update(type: type)
            XCTFail("Expected decoding error")
        } catch {
            XCTAssertTrue(error is DecodingError)
        }
    }
}

