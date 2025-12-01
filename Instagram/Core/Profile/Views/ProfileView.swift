import SwiftUI

struct ProfileView: View {
    
    @ObservedObject var viewModel: ProfileViewModel
    
    private let columns = [
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1)
    ]
    
    private let imageSize = (UIScreen.main.bounds.width / 3) - 1
    
    var body: some View {
        NavigationView {
            ScrollView {
                if viewModel.isLoading {
                    loadingView
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        
                        headerSection
                            .padding(.horizontal)
                            .padding(.top, 10)
                        
                        bioSection
                            .padding(.horizontal)
                            .padding(.bottom, 10)
                        
                        Divider()
                        
                        LazyVGrid(columns: columns, spacing: 1) {
                            ForEach(viewModel.posts) { post in
                                ImageCell(post: post, size: imageSize)
                            }
                        }
                    }
                }
            }
            .navigationTitle(viewModel.user?.username ?? "Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Image(systemName: "line.3.horizontal")
                        .foregroundColor(.primary)
                }
            }
        }
    }
    
    var loadingView: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
                .padding(.top, 50)
        }
        .frame(maxWidth: .infinity)
    }
    
    var headerSection: some View {
        HStack(spacing: 20) {
            AsyncImage(url: URL(string: viewModel.user?.profilePicture ?? "")) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Color.gray.opacity(0.3)
                case .empty:
                    ProgressView()
                @unknown default:
                    Color.gray.opacity(0.3)
                }
            }
            .frame(width: 80, height: 80)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.gray.opacity(0.2), lineWidth: 1))
            
            HStack(alignment: .center, spacing: 20) {
                statView(value: "\(viewModel.posts.count)", label: "Posts")
                statView(value: "1.2M", label: "Followers")
                statView(value: "150", label: "Following")
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    var bioSection: some View {
        VStack(alignment: .leading, spacing: 5) {
            if let user = viewModel.user {
                Text(user.username)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Button(action: {
                print("Edit Profile Tapped")
            }) {
                Text("Edit Profile")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
            }
            .padding(.top, 10)
            
            Button(action: {
                viewModel.logout()
            }) {
                Text("Logout")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.red.opacity(0.5), lineWidth: 1)
                    )
            }
            .padding(.top, 5)
        }
    }
    
    func statView(value: String, label: String) -> some View {
        VStack {
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundColor(.primary)
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView(viewModel: ProfileViewModel())
    }
}
