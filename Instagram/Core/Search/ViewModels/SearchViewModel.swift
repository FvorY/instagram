import Foundation
import Combine

class SearchViewModel: ObservableObject {
    
    // Data Source
    @Published var filteredPosts: [UserPost] = []
    private var allPosts: [UserPost] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let mockApiBaseUrl = "https://692d80b8e5f67cd80a4bc4e1.mockapi.io"
    
    init() {
        fetchAllPosts()
    }
    
    func fetchAllPosts() {
        guard let url = URL(string: "\(mockApiBaseUrl)/Posts") else { return }
        
        isLoading = true
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                guard let data = data, error == nil else {
                    self?.errorMessage = error?.localizedDescription
                    return
                }
                
                do {
                    let posts = try JSONDecoder().decode([UserPost].self, from: data)
                    // Simpan ke allPosts (sumber utama) dan filteredPosts (tampilan)
                    self?.allPosts = posts
                    self?.filteredPosts = posts
                } catch {
                    print("Error decoding: \(error)")
                }
            }
        }.resume()
    }
    
    func filterPosts(with query: String) {
        if query.isEmpty {
            // Jika kosong, tampilkan semua
            filteredPosts = allPosts
        } else {
            // Filter berdasarkan caption yang mengandung query (case insensitive)
            filteredPosts = allPosts.filter { post in
                return post.caption.lowercased().contains(query.lowercased())
            }
        }
    }
}
