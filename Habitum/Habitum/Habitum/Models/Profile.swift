//
//  Profile.swift
//  Habitum
//
//  User profile model
//

import Foundation

struct Profile: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var avatarUrl: String?
    let createdAt: Date?
    var updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    // MARK: - Convenience Initializer
    init(
        id: UUID,
        name: String,
        avatarUrl: String? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.avatarUrl = avatarUrl
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - DTO for Updates
struct ProfileUpdateDTO: Codable {
    var name: String?
    var avatarUrl: String?

    enum CodingKeys: String, CodingKey {
        case name
        case avatarUrl = "avatar_url"
    }
}

// MARK: - Preview Data
extension Profile {
    static let preview = Profile(
        id: UUID(),
        name: "Marcin",
        avatarUrl: nil,
        createdAt: Date(),
        updatedAt: Date()
    )
}
