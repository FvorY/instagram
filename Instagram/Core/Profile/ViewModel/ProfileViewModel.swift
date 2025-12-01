import Foundation
import Combine
import UIKit

final class ProfileViewModel: ObservableObject {
    
    @Published var user: UserProfile?
    @Published var posts: [UserPost] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let mockApiBaseUrl = "https://692d80b8e5f67cd80a4bc4e1.mockapi.io"
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        fetchProfileData()
    }
    
    func fetchProfileData() {
        guard let token = UserDefaults.standard.string(forKey: "authToken") else {
            errorMessage = "Token tidak ditemukan."
            return
        }
        
        let components = token.components(separatedBy: "-")
        guard components.count > 1 else {
            errorMessage = "Format token tidak valid."
            return
        }
        let userId = components[1]
        
        isLoading = true
        
        let group = DispatchGroup()
        
        group.enter()
        fetchUser(userId: userId) {
            group.leave()
        }
        
        group.enter()
        fetchPosts(userId: userId) {
            group.leave()
        }
        
        group.notify(queue: .main) { [weak self] in
            self?.isLoading = false
        }
    }
    
    func logout() {
        UserDefaults.standard.removeObject(forKey: "authToken")
        
        user = nil
        posts = []
        
        DispatchQueue.main.async {
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                sceneDelegate.logoutAndShowLogin()
            }
        }
    }
    
    private func fetchUser(userId: String, completion: @escaping () -> Void) {
        guard let url = URL(string: "\(mockApiBaseUrl)/Users/\(userId)") else {
            completion()
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            defer { completion() }
            
            guard let data = data, error == nil else { return }
            
            DispatchQueue.main.async {
                do {
                    self?.user = try JSONDecoder().decode(UserProfile.self, from: data)
                } catch {
                    print("Gagal decode user: \(error)")
                }
            }
        }.resume()
    }
    
    private func fetchPosts(userId: String, completion: @escaping () -> Void) {
        guard let url = URL(string: "\(mockApiBaseUrl)/Posts?userId=\(userId)") else {
            completion()
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            defer { completion() }
            
            guard let data = data, error == nil else { return }
            
            DispatchQueue.main.async {
                do {
                    self?.posts = try JSONDecoder().decode([UserPost].self, from: data)
                } catch {
                    print("Gagal decode posts: \(error)")
                }
            }
        }.resume()
    }
}
