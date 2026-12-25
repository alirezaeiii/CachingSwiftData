//
//  UserEntity.swift
//  CachingSwiftData
//
//  Created by Ali on 11/29/24.
//

import Foundation
import SwiftData

@Model
class UserEntity {
    @Attribute(.unique)var relationshipId: String
    var id: Int
    var login: String
    var avatarUrl: String
    var type: UserType
    
    init(id: Int, login: String, avatarUrl: String, type: UserType) {
        self.relationshipId = "\(id)-\(type.rawValue)"
        self.id = id
        self.login = login
        self.avatarUrl = avatarUrl
        self.type = type
    }
}

extension UserEntity {
    convenience init(from user: User, type: UserType) {
        self.init(
            id: user.id,
            login: user.login,
            avatarUrl: user.avatarUrl,
            type: type
        )
    }
}

extension UserEntity {
    convenience init(from userDTO: UserDTO, type: UserType) {
        self.init(
            id: userDTO.id,
            login: userDTO.login,
            avatarUrl: userDTO.avatarUrl,
            type: type
        )
    }
}

enum UserType: String, Codable {
    case following
    case follower
}
