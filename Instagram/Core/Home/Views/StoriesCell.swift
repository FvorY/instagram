import UIKit
import SnapKit

final class StoriesCell: UICollectionViewCell {
    
    private lazy var imageView: UIImageView = {
        let view = UIImageView()
        view.clipsToBounds = true
        view.contentMode = .scaleAspectFill
        view.backgroundColor = .secondarySystemBackground
        return view
    }()
    
    private lazy var circleImage: UIView = {
        let view = UIView()
        view.layer.borderColor = UIColor.systemRed.cgColor
        view.layer.borderWidth = 2.5
        view.backgroundColor = .clear
        view.clipsToBounds = true // Penting agar radius bekerja
        return view
    }()
    
    private lazy var userLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        label.textAlignment = .center
        label.textColor = .label
        return label
    }()
    
    private lazy var addButton: UIButton = {
        let button = UIButton(type: .system)
        let image = UIImage(systemName: "plus.circle.fill")?
            .withRenderingMode(.alwaysOriginal)
            .withTintColor(.systemBlue)
            
        button.setImage(image, for: .normal)
        button.backgroundColor = .systemBackground
        button.clipsToBounds = true
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 2
        button.layer.borderColor = UIColor.systemBackground.cgColor
        button.addTarget(self, action: #selector(addButtonAction), for: .touchUpInside)
        return button
    }()
    
    override var isHighlighted: Bool {
        didSet {
            let scale: CGFloat = isHighlighted ? 0.9 : 1.0
            UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseOut, animations: {
                self.transform = CGAffineTransform(scaleX: scale, y: scale)
            }, completion: nil)
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initialize()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // Memaksa update layout sebelum menghitung radius
        self.contentView.layoutIfNeeded()
        
        let radius = circleImage.frame.height / 2
        circleImage.layer.cornerRadius = radius
        imageView.layer.cornerRadius = radius - 3
    }
    
    func configure(with info: HomeStoryModel) {
        userLabel.text = info.userName
        addButton.isHidden = !info.isAddButtonVisible
        circleImage.isHidden = !info.isNewStory
        
        imageView.image = nil
        
        if let url = URL(string: info.imageUrl) {
            downloadImage(from: url, into: imageView)
        }
    }
    
    private func initialize() {
        contentView.addSubview(circleImage)
        circleImage.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(4)
            make.centerX.equalToSuperview()
            // Logika baru:
            // 1. Tentukan Tinggi berdasarkan tinggi cell dikurangi ruang untuk teks (misal 20pt)
            make.height.equalToSuperview().offset(-20)
            // 2. KUNCI LEBAR = TINGGI (Aspek Rasio 1:1)
            // Ini menjamin bentuk selalu persegi, tidak akan jadi persegi panjang
            make.width.equalTo(circleImage.snp.height)
        }
        
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.center.equalTo(circleImage)
            make.edges.equalTo(circleImage).inset(3)
        }
        
        contentView.addSubview(userLabel)
        userLabel.snp.makeConstraints { make in
            // Tempelkan label tepat di bawah circleImage
            make.top.equalTo(circleImage.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
            make.bottom.lessThanOrEqualToSuperview()
        }
        
        contentView.addSubview(addButton)
        addButton.snp.makeConstraints { make in
            make.bottom.trailing.equalTo(circleImage)
            make.size.equalTo(24)
        }
    }
    
    private func downloadImage(from url: URL, into imageView: UIImageView) {
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                imageView.image = image
            }
        }.resume()
    }
    
    @objc func addButtonAction(_ sender: UIButton) {
        print("Add new story pressed")
    }
}
