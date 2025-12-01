struct LoginRequest: Codable {
    let username: String
    let password: String
}

struct AuthResponse: Codable {
    let id: String
    let username: String
    let authToken: String?
}
