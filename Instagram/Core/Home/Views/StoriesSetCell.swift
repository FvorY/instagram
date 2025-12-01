//
//  StoriesSetCell.swift
//  Instagram
//
//  Ferdy Cahya on 01/12/2025.
//

import UIKit
import SnapKit

final class StoriesSetCell: UITableViewCell {
    
    private var dataService: [HomeStoryModel] = []
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        // Memberi jarak antar item dan jarak dari tepi layar
        layout.minimumLineSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.backgroundColor = .systemBackground
        
        collectionView.register(StoriesCell.self, forCellWithReuseIdentifier: String(describing: StoriesCell.self))
    
        return collectionView
    }()
    
    public func configure(with info: [HomeStoryModel]) {
        self.dataService = info
        collectionView.reloadData()
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initialize()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func initialize() {
        contentView.backgroundColor = .systemBackground
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        contentView.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

extension StoriesSetCell: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataService.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier:
                                                        String(describing: StoriesCell.self), for: indexPath) as! StoriesCell
        cell.configure(with: dataService[indexPath.item])
        return cell
    }
}

extension StoriesSetCell: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        // Mengatur ukuran item agar proporsional
        // Lebar dibagi 4.5 atau 5 agar terlihat ada item selanjutnya
        let width = collectionView.bounds.width / 4.8
        let height = collectionView.bounds.height - 10
        
        return CGSize(width: width, height: height)
    }
}

extension StoriesSetCell: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        print("Selected story index: \(indexPath.item)")
    }
}
