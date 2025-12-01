import Foundation

struct UserProfile: Codable {
    let id: String
    let username: String
    let email: String
    let profilePicture: String
}

struct UserPost: Codable, Identifiable {
    let id: String
    let userId: String
    let caption: String
    let mediaUrl: String
    let createdAt: String
}
