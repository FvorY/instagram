//
//  GalleryCell.swift
//  Instagram
//
//  Created Ferdy Cahya on 16/06/2023.
//

import SwiftUI

struct ImageCell: View {
    
    // Gunakan UserPost, bukan ProfileGalleryModel lagi
    let post: UserPost
    let size: CGFloat
    
    var body: some View {
        VStack {
            // AsyncImage digunakan untuk memuat gambar dari URL
            AsyncImage(url: URL(string: post.mediaUrl)) { phase in
                switch phase {
                case .empty:
                    // Placeholder saat loading
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            ProgressView()
                        )
                    
                case .success(let image):
                    // Gambar berhasil dimuat
                    image
                        .resizable()
                        .scaledToFill()
                    
                case .failure:
                    // Placeholder jika gagal memuat gambar
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                        )
                    
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 1)) // Instagram biasanya tajam atau radius sangat kecil
            .contentShape(Rectangle())
            .clipped() // Penting agar gambar tidak "bocor" keluar frame
        }
    }
}

struct ImageCell_Previews: PreviewProvider {
    static var previews: some View {
        // Data dummy untuk preview
        let dummyPost = UserPost(
            id: "1",
            userId: "1",
            caption: "Test Caption",
            mediaUrl: "https://picsum.photos/200", // Contoh URL gambar
            createdAt: "2025-12-01"
        )
        
        ImageCell(post: dummyPost, size: 120)
            .previewLayout(.sizeThatFits)
    }
}
