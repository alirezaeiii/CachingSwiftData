//
//  User.swift
//  CachingSwiftData
//
//  Created by Ali on 11/27/26.
//

import Foundation

struct User: Identifiable, Hashable {
    let id: Int
    let login: String
    let avatarUrl: String
}

extension User {
    init(from entity: UserEntity) {
        self.init(
            id: entity.id,
            login: entity.login,
            avatarUrl: entity.avatarUrl
        )
    }
}

extension User {
    init(from dto: UserDTO) {
        self.init(
            id: dto.id,
            login: dto.login,
            avatarUrl: dto.avatarUrl
        )
    }
}

extension User {
    static var user: User {
        .init(
            id: 1,
            login: "Ali",
            avatarUrl: "https://avatars.githubusercontent.com/u/2465559?v=4"
        )
    }
}
