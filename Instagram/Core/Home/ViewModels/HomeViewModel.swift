import Foundation
import Combine

class HomeViewModel: ObservableObject {
    
    @Published var items: [HomeType] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // Pastikan URL ini benar (tanpa /api/v1 jika tidak disetting di dashboard MockAPI)
    private let mockApiBaseUrl = "https://692d80b8e5f67cd80a4bc4e1.mockapi.io"
    
    init() {
        fetchAllData()
    }
    
    func fetchAllData() {
        isLoading = true
        print("🚀 Memulai Fetch Data...")
        
        let group = DispatchGroup()
        var fetchedUsers: [ApiUser] = []
        var fetchedPosts: [ApiPost] = []
        
        // 1. Ambil Data Users
        group.enter()
        guard let userUrl = URL(string: "\(mockApiBaseUrl)/Users") else { return }
        URLSession.shared.dataTask(with: userUrl) { data, response, error in
            defer { group.leave() }
            if let error = error { print("❌ Error Fetch Users: \(error)"); return }
            
            if let data = data {
                do {
                    fetchedUsers = try JSONDecoder().decode([ApiUser].self, from: data)
                    print("✅ Berhasil ambil \(fetchedUsers.count) Users")
                } catch {
                    print("❌ Gagal Decode Users: \(error)")
                    // Debug: print string aslinya untuk cek nama kolom
                    print(String(data: data, encoding: .utf8) ?? "Data User Rusak")
                }
            }
        }.resume()
        
        // 2. Ambil Data Posts
        group.enter()
        guard let postUrl = URL(string: "\(mockApiBaseUrl)/Posts") else { return }
        URLSession.shared.dataTask(with: postUrl) { data, response, error in
            defer { group.leave() }
            if let error = error { print("❌ Error Fetch Posts: \(error)"); return }
            
            if let data = data {
                do {
                    fetchedPosts = try JSONDecoder().decode([ApiPost].self, from: data)
                    print("✅ Berhasil ambil \(fetchedPosts.count) Posts")
                } catch {
                    print("❌ Gagal Decode Posts: \(error)")
                    print(String(data: data, encoding: .utf8) ?? "Data Post Rusak")
                }
            }
        }.resume()
        
        // 3. Gabungkan Data
        group.notify(queue: .main) { [weak self] in
            self?.isLoading = false
            self?.buildFeed(users: fetchedUsers, posts: fetchedPosts)
        }
    }
    
    private func buildFeed(users: [ApiUser], posts: [ApiPost]) {
        var newItems: [HomeType] = []
        
        // --- BAGIAN 1: STORY ---
        var stories: [HomeStoryModel] = []
        stories.append(HomeStoryModel(imageUrl: "https://picsum.photos/200", userName: "You", isAddButtonVisible: true, isNewStory: false))
        
        // Ambil story dari user yang berhasil di-fetch
        for user in users.prefix(10) {
            stories.append(HomeStoryModel(imageUrl: user.profilePicture, userName: user.username, isAddButtonVisible: false, isNewStory: true))
        }
        
        if !stories.isEmpty {
            newItems.append(.stories(stories))
        }
        
        // --- BAGIAN 2: POSTS ---
        let sortedPosts = posts.sorted { $0.id > $1.id }
        
        for post in sortedPosts {
            
            // Coba cari User pemilik post
            let foundUser = users.first(where: { $0.id == post.userId })
            
            // ⚠️ PERBAIKAN PENTING:
            // Jika user tidak ketemu (karena ID di MockAPI acak), pakai data Dummy/Fallback
            // agar postingan TETAP MUNCUL.
            
            let displayUserName = foundUser?.username ?? "Unknown User"
            let displayUserImage = foundUser?.profilePicture ?? "https://ui-avatars.com/api/?name=Unknown"
            
            // Debugging jika user tidak ketemu
            if foundUser == nil {
                print("⚠️ Post ID \(post.id) punya userId \(post.userId), tapi User ID tersebut tidak ada di database Users.")
            }

            let postModel = HomePostModel(
                id: post.id,
                userImage: displayUserImage,
                userName: displayUserName,
                postSubtitle: post.caption,
                postImage: post.mediaUrl,
                numberOfLikes: Int.random(in: 10...999)
            )
            
            newItems.append(.post(postModel))
        }
        
        self.items = newItems
        print("🎉 Feed Selesai Dibuat. Total Items di TableView: \(newItems.count)")
    }
}
