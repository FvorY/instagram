//
//  StoriesCellInfo.swift
//  Instagram
//
//  Ferdy Cahya on 01/12/2025.
//

import UIKit

// MARK: - Story Model (Kita biarkan dummy untuk UI)
struct HomeStoryModel {
    let imageUrl: String // Ubah ke URL String
    let userName: String
    let isAddButtonVisible: Bool
    let isNewStory: Bool
}

// MARK: - Post Model (Data Gabungan Post + User)
struct HomePostModel {
    let id: String
    let userImage: String // URL String
    let userName: String
    let postSubtitle: String // Caption
    let postImage: String // URL String
    let numberOfLikes: Int
    // Kita abaikan comment complex untuk saat ini
}

enum HomeType {
    case stories([HomeStoryModel])
    case post(HomePostModel)
}

// Model API Raw (Untuk Decoding)
struct ApiPost: Codable {
    let id: String
    let userId: String
    let caption: String
    let mediaUrl: String
    let type: String
    let createdAt: String
    // let likeCount: Int? // Jika ada di API
}

struct ApiUser: Codable {
    let id: String
    let username: String
    let profilePicture: String
}
