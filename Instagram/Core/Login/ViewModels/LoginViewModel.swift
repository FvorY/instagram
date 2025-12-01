import Foundation
import Combine

class LoginViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var password: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isAuthenticated: Bool = false
    
    @Published var isInputValid: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    private let authTokenKey = "authToken"
    
    private let mockApiBaseUrl = "https://692d80b8e5f67cd80a4bc4e1.mockapi.io/"
    
    init() {
        checkStoredAuthStatus()
        
        Publishers.CombineLatest($username, $password)
            .map { username, password in
                return !username.isEmpty && !password.isEmpty
            }
            .assign(to: \.isInputValid, on: self)
            .store(in: &cancellables)
    }
    
    func login() {
        guard isInputValid else {
            errorMessage = "Username dan Password tidak boleh kosong."
            return
        }
        
        guard let urlString = "\(mockApiBaseUrl)/Users?username=\(username)&password=\(password)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: urlString) else {
            errorMessage = "URL tidak valid."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = "Gagal koneksi: \(error.localizedDescription)"
                    return
                }
                
                guard let data = data else {
                    self?.errorMessage = "Data kosong diterima."
                    return
                }
                
                do {
                    let users = try JSONDecoder().decode([AuthResponse].self, from: data)
                    
                    if let user = users.first {
                        let simulatedToken = "TOKEN-\(user.id)-\(UUID().uuidString)"
                        UserDefaults.standard.set(simulatedToken, forKey: self!.authTokenKey)
                        
                        self?.isAuthenticated = true
                        print("Login berhasil untuk user: \(user.username). Token tersimpan.")
                        
                    } else {
                        self?.errorMessage = "Username atau password salah."
                        self?.isAuthenticated = false
                    }
                } catch {
                    self?.errorMessage = "Gagal memproses respons API (Cek struktur JSON)."
                    print("Decoding Error: \(error)")
                }
            }
        }.resume()
    }
    
    func logout() {
        UserDefaults.standard.removeObject(forKey: authTokenKey)
        isAuthenticated = false
        username = ""
        password = ""
        print("Pengguna telah logout dan token dihapus.")
    }
    
    private func checkStoredAuthStatus() {
        if UserDefaults.standard.string(forKey: authTokenKey) != nil {
            self.isAuthenticated = true
        } else {
            self.isAuthenticated = false
        }
    }
}
