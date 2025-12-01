import UIKit
import SnapKit

class SearchCollectionCell: UICollectionViewCell {
    
    //MARK: Public
    // Ubah parameter dari image name (String) ke model UserPost atau URL String
    func configure(with post: UserPost) {
        // Reset image untuk menghindari glitch saat cell di-reuse
        self.imageView.image = nil
        
        // Load image dari URL
        if let url = URL(string: post.mediaUrl) {
            downloadImage(from: url)
        }
    }
    
    //MARK: Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        initialize()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: Constants
    private enum UIConstants {
        static let iconTop: CGFloat = 10
        static let iconTrailing: CGFloat = -10
        static let iconSize: CGFloat = 20
        static let iconCornerRadius: CGFloat = 3
        static let shadowRadiusCell: CGFloat = 1
        static let shadowOpacityCell: Float = 0.2
    }
    
    //MARK: Private property
    private let imageView: UIImageView = {
        let view = UIImageView()
        view.clipsToBounds = true
        view.backgroundColor = UIColor.secondarySystemBackground // Placeholder color
        view.layer.cornerRadius = UIConstants.iconCornerRadius
        view.contentMode = .scaleAspectFill
        return view
    }()
    
    private let icon: UIImageView = {
        let icon = UIImage(systemName: "square.fill.on.square.fill")? // Ganti icon agar lebih mirip "Multiple photos" atau biarkan
            .withRenderingMode(.alwaysTemplate)
        let view = UIImageView(image: icon)
        view.tintColor = .white
        return view
    }()
    
    // Helper sederhana untuk download image
    private func downloadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self?.imageView.image = image
            }
        }.resume()
    }
}

//MARK: - Private methods
private extension SearchCollectionCell {
    
    func initialize() {
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowRadius = UIConstants.shadowRadiusCell
        contentView.layer.shadowOpacity = UIConstants.shadowOpacityCell
        contentView.layer.shadowOffset = .zero
    
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        contentView.addSubview(icon)
        icon.snp.makeConstraints { make in
            make.top.equalTo(UIConstants.iconTop)
            make.trailing.equalTo(UIConstants.iconTrailing)
            make.size.equalTo(UIConstants.iconSize)
        }
    }
}
