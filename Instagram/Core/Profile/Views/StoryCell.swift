//
//  StoryCell.swift
//  Instagram
//
//  Created Ferdy Cahya on 16/06/2023.
//

import SwiftUI

// MARK: - 1. Definisikan Model Story (Sementara/Baru)
// Tambahkan struct ini agar error "Cannot find type" hilang.
// Kita menggunakan 'imageUrl' karena data nanti akan berupa link, bukan nama aset.
struct StoryModel: Identifiable {
    let id = UUID()
    let imageUrl: String
    let title: String // Biasanya highlight story punya judul
}

struct StoryCell: View {
    
    // MARK: - Properties
    let story: StoryModel
    let size: CGFloat
    
    var body: some View {
        VStack(spacing: 5) {
            // MARK: - 2. Ganti Image biasa dengan AsyncImage
            // Agar bisa memuat gambar dari URL MockAPI/Internet
            AsyncImage(url: URL(string: story.imageUrl)) { phase in
                switch phase {
                case .empty:
                    // Loading State
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(ProgressView())
                    
                case .success(let image):
                    // Gambar Berhasil
                    image
                        .resizable()
                        .scaledToFill()
                    
                case .failure:
                    // Gagal/Error (Fallback image)
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(Image(systemName: "person.fill").foregroundColor(.gray))
                    
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            // Ring Border khas Instagram Story/Highlight
            .overlay(
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: Color.gray.opacity(0.3), radius: 3, x: 2, y: 2)
            
            // Judul Story/Highlight
            Text(story.title)
                .font(.caption)
                .lineLimit(1)
                .frame(width: size + 10)
        }
    }
}

// MARK: - Preview
struct StoryCell_Previews: PreviewProvider {
    static var previews: some View {
        // Gunakan URL dummy untuk preview
        let dummyStory = StoryModel(
            imageUrl: "https://picsum.photos/200",
            title: "Travel"
        )
        
        StoryCell(story: dummyStory, size: 70)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
