import UIKit
import SnapKit
import Combine

final class SearchViewController: UIViewController {
    
    //MARK: - Properties
    private let viewModel = SearchViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    //MARK: UiConstants
    fileprivate enum UiConstants {
        static let barItemHeight:CGFloat = 30
        static let barItemWidth: CGFloat = 34
        static let inset: CGFloat = 8
        static let textFieldHeight: CGFloat = 50
        static let insetForRowCollection: CGFloat = 4
    }
    
    //MARK: Private properties
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 3
        layout.minimumInteritemSpacing = 3
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.contentInset = UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3)
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.backgroundColor = .systemBackground
        
        // Register Header
        collectionView.register(HeaderView.self,
                                forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                                withReuseIdentifier: String(describing: HeaderView.self))
        // Register Cell
        collectionView.register(SearchCollectionCell.self,
                                forCellWithReuseIdentifier: String(describing: SearchCollectionCell.self))
        return collectionView
    }()
    
    //MARK: Init
    override func viewDidLoad() {
        super.viewDidLoad()
        initialize()
        setupBindings()
        
        // Tambahkan tap gesture untuk menutup keyboard saat tap di luar
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func setupBindings() {
        // Dengarkan perubahan pada filteredPosts
        viewModel.$filteredPosts
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.collectionView.reloadData()
            }
            .store(in: &cancellables)
    }
}

//MARK: - Private methods
private extension SearchViewController {
    
    func initialize() {
        view.backgroundColor = .systemBackground
        makeBarBottomIcon()
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.bottom.equalToSuperview()
        }
    }
    
    func makeBarBottomIcon() {
        let size = CGSize(width: UiConstants.barItemWidth, height: UiConstants.barItemHeight)
        let icon = UIImage(systemName: "magnifyingglass")
        let image = icon?.imageResized(to: size).withTintColor(.label, renderingMode: .alwaysOriginal)
        let tabItem = UITabBarItem(title: "", image: image , tag: 1)
        self.tabBarItem = tabItem
    }
}

//MARK: CollectionView DataSource
extension SearchViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.filteredPosts.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier:
                                                        String(describing: SearchCollectionCell.self), for: indexPath) as! SearchCollectionCell

        let post = viewModel.filteredPosts[indexPath.item]
        cell.configure(with: post)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath ) -> UICollectionReusableView {
        
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader,
                                                                     withReuseIdentifier: String(describing: HeaderView.self),
                                                                     for: indexPath) as! HeaderView
        header.textField.delegate = self
        
        // Tambahkan target untuk mendeteksi perubahan teks secara real-time
        header.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        
        return header
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        // Menggunakan fixed height karena extension getCustomHeaderHeightSearch mungkin tidak ada di konteks ini
        return CGSize(width: view.bounds.width, height: 60)
    }
}

//MARK: CollectionView Delegate FlowLayout
extension SearchViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        // Hitung lebar agar pas 3 kolom
        let totalSpacing = (UiConstants.insetForRowCollection * 2) // spasi antar item
        let width = (view.bounds.width - 6 - 6) / 3 // 6 adalah inset kiri kanan collectionview
        
        // Rasio aspek kotak (1:1) atau persegi panjang
        return CGSize(width: width, height: width)
    }
}

//MARK: CollectionView Delegate
extension SearchViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let post = viewModel.filteredPosts[indexPath.item]
        print("[⚠️] Selected Post ID: \(post.id), Caption: \(post.caption)")
    }
}

//MARK: TextField Delegate & Actions
extension SearchViewController: UITextFieldDelegate {
    
    // Dipanggil saat tombol "Search" / "Return" ditekan di keyboard
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        if let text = textField.text {
            viewModel.filterPosts(with: text)
        }
        return true
    }
    
    // Dipanggil setiap kali user mengetik karakter (Real-time search)
    @objc func textFieldDidChange(_ textField: UITextField) {
        if let text = textField.text {
            viewModel.filterPosts(with: text)
        }
    }
}

//MARK: Header TextField (Tetap sama, hanya memastikan CustomTextField ada)
final class HeaderView: UICollectionReusableView {
    
    let textField: UITextField = {
        let text = UITextField() // Ganti CustomTextField ke UITextField biasa jika CustomTextField tidak ada
        text.placeholder = "Search"
        text.borderStyle = .roundedRect
        text.backgroundColor = .secondarySystemBackground
        text.returnKeyType = .search
        text.autocapitalizationType = .none
        return text
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        addSubview(textField)
        textField.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(5)
            make.leading.trailing.equalToSuperview().inset(8)
            make.bottom.equalToSuperview().offset(-5)
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
