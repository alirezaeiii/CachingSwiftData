//
//  GithubViewModel.swift
//  CachingSwiftData
//
//  Created by Ali on 11/29/24.
//

import Foundation

@Observable
class GithubViewModel {

    @ObservationIgnored
    private let repository: UserRepository

    @ObservationIgnored
    private var followingLastRefresh: Date?

    @ObservationIgnored
    private var followersLastRefresh: Date?

    private let cacheDuration: TimeInterval = 60

    private(set) var following: [User] = []
    private(set) var followers: [User] = []

    private(set) var followingViewState: ViewState = .loading
    private(set) var followersViewState: ViewState = .loading
    
    private(set) var isFollowingRefreshing = false
    private(set) var isFollowersRefreshing = false
    
    private(set) var followingWarning: String?
    private(set) var followersWarning: String?

    init(repository: UserRepository) {
        self.repository = repository
    }

    @MainActor
    func load(type: UserType) async {

        // Return if the data was refreshed less than 1 minutes ago.
        if isCacheValid(for: type) {
            return
        }

        setViewState(.loading, for: type)

        let cachedUsers = repository.fetch(type: type)

        if cachedUsers.isEmpty {
            do {
                try await update(type: type)
            } catch {
                setViewState(.failure(error: error), for: type)
            }
        } else {
            setUsers(cachedUsers, for: type)
            setViewState(.completed, for: type)

            await refresh(type: type)
        }
    }
    
    @MainActor
    func refresh(type: UserType, showIndicator: Bool = true) async {
        if showIndicator {
            setRefreshing(true, for: type)
        }

        setWarning(nil, for: type)

        defer {
            if showIndicator {
                setRefreshing(false, for: type)
            }
        }

        do {
            try await update(type: type)
        } catch {
            print(error.localizedDescription)
            setWarning(
                "Unable to refresh users. Showing cached data.",
                for: type
            )
        }
    }
    
    @MainActor
    func clearWarnings() {
        followingWarning = nil
        followersWarning = nil
    }
    
    @MainActor
    func clearWarning(for type: UserType) {
        setWarning(nil, for: type)
    }

    @MainActor
    private func update(type: UserType) async throws {
        try await repository.update(type: type)

        let users = repository.fetch(type: type)

        setUsers(users, for: type)
        setViewState(.completed, for: type)

        // Update the cache timestamp only after a successful refresh.
        setLastRefreshDate(Date(), for: type)
    }

    private func isCacheValid(for type: UserType) -> Bool {
        guard let lastRefresh = lastRefreshDate(for: type) else {
            return false
        }

        return Date().timeIntervalSince(lastRefresh) < cacheDuration
    }

    private func lastRefreshDate(for type: UserType) -> Date? {
        switch type {
        case .following:
            return followingLastRefresh
        case .follower:
            return followersLastRefresh
        }
    }

    private func setLastRefreshDate(_ date: Date, for type: UserType) {
        switch type {
        case .following:
            followingLastRefresh = date
        case .follower:
            followersLastRefresh = date
        }
    }

    private func setUsers(_ users: [User], for type: UserType) {
        switch type {
        case .following:
            following = users
        case .follower:
            followers = users
        }
    }

    private func setViewState(_ state: ViewState, for type: UserType) {
        switch type {
        case .following:
            followingViewState = state
        case .follower:
            followersViewState = state
        }
    }
    
    private func setRefreshing(_ refreshing: Bool, for type: UserType) {
        switch type {
        case .following:
            isFollowingRefreshing = refreshing
        case .follower:
            isFollowersRefreshing = refreshing
        }
    }
    
    private func setWarning(_ message: String?, for type: UserType) {
        switch type {
        case .following:
            followingWarning = message
        case .follower:
            followersWarning = message
        }
    }
}
