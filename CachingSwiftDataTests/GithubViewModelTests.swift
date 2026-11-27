//
//  GithubViewModelTests.swift
//  CachingSwiftDataTests
//
//  Created by Ali on 12/2/24.
//

import XCTest
@testable import CachingSwiftData

final class GithubViewModelTests: XCTestCase {

    var viewModel: GithubViewModel!
    var mockUserRepository: MockUserRepository!

    private let type: UserType = .following

    override func setUp() {
        super.setUp()
        mockUserRepository = MockUserRepository()
        viewModel = GithubViewModel(repository: mockUserRepository)
    }

    override func tearDown() {
        mockUserRepository = nil
        viewModel = nil
        super.tearDown()
    }

    func testLoadWithExistingData() async {
        // Arrange
        let user = User(
            id: 1,
            login: "testUser",
            avatarUrl: "https://example.com/avatar.png"
        )
        mockUserRepository.mockUsers = [user]

        XCTAssertEqual(viewModel.followingViewState, .loading)

        // Act
        await viewModel.load(type: type)

        // Assert
        XCTAssertEqual(viewModel.followingViewState, .completed)
        XCTAssertEqual(viewModel.following.count, 1)
        XCTAssertEqual(viewModel.following.first?.login, "testUser")
    }

    func testLoadWithNetworkFailure() async {
        // Arrange
        mockUserRepository.shouldThrowError = true

        XCTAssertEqual(viewModel.followingViewState, .loading)

        // Act
        await viewModel.load(type: type)

        // Assert
        if case .failure = viewModel.followingViewState {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected failure state")
        }
    }

    // MARK: - Refresh

    func testRefresh() async {
        // Arrange
        let user = User(
            id: 1,
            login: "testUser",
            avatarUrl: "https://example.com/avatar.png"
        )
        mockUserRepository.mockUsers = [user]

        XCTAssertEqual(viewModel.followingViewState, .loading)

        // Act
        await viewModel.refresh(type: type)

        // Assert
        XCTAssertEqual(viewModel.followingViewState, .completed)
        XCTAssertEqual(viewModel.following.count, 1)
        XCTAssertEqual(viewModel.following.first?.login, "testUser")
    }
}
