//
//  DiscoverCell.swift
//  Instagram
//
//  Created Ferdy Cahya on 16/06/2023.
//

import SwiftUI

// MARK: - 1. Model Data Baru
// Definisikan struct ini agar error hilang
struct DiscoverUserModel: Identifiable {
    let id = UUID()
    let imageUrl: String // URL gambar, bukan nama aset
    let name: String
    let followedUsers: [String] // Daftar user yang follow (misal: "Budi", "Siti")
}

struct DiscoverCell: View {
    
    let discoverModel: DiscoverUserModel
    
    var body: some View {
        VStack {
            
            Group {
                // MARK: - 2. Ganti Image Biasa dengan AsyncImage
                AsyncImage(url: URL(string: discoverModel.imageUrl)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Image(systemName: "person.circle.fill") // Fallback
                            .resizable()
                            .foregroundColor(.gray)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 80, height: 80)
                .clipShape(Circle())
                .padding(.top, 5)
                
                Text(discoverModel.name)
                // Hapus Color.theme.icons jika error (ganti .primary)
                    .foregroundColor(.primary)
                    .font(.caption.bold())
                
                Text("Followed by")
                    .foregroundColor(.secondary)
                    .font(.caption2)
                
                // Menghindari crash jika array kosong
                if let firstFollower = discoverModel.followedUsers.first {
                    let count = discoverModel.followedUsers.count - 1
                    let suffix = count > 0 ? " + \(count) more" : ""
                    Text("\(firstFollower)\(suffix)")
                        .foregroundColor(.primary)
                        .font(.caption2)
                        .padding(.horizontal)
                        .lineLimit(1)
                } else {
                    Text("New to Instagram")
                        .foregroundColor(.secondary)
                        .font(.caption2)
                }
            }
            
            Group {
                Button {
                    print("[🔥] Follow Button Pressed")
                } label: {
                    Text("Follow")
                        .foregroundColor(Color.white)
                        .font(.headline.bold())
                        .padding(.vertical, 5)
                        .frame(maxWidth: .infinity)
                        .background(Color.blue) // Gunakan Color.blue standar jika tema error
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .padding(.horizontal)
                }
                .padding(.bottom, 5)
            }
            
        }
        .frame(width: 140, height: 180)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1) // Gunakan warna standar
        }
        .overlay(alignment: .topTrailing) {
            Button {
                print("[🔥] Close Button Pressed")
            } label: {
                Image(systemName: "xmark")
                    .padding(.all, 10)
                    .foregroundColor(.primary)
                    .font(.callout.bold())
            }
        }
    }
}

// MARK: - Preview
struct DiscoverCell_Previews: PreviewProvider {
    static var previews: some View {
        // Data Dummy
        let dummyUser = DiscoverUserModel(
            imageUrl: "https://picsum.photos/200",
            name: "Cat_Red",
            followedUsers: ["Cat_Slim", "Cat_Milc"]
        )
        
        DiscoverCell(discoverModel: dummyUser)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
