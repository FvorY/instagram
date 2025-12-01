//
//  FeedViewController.swift
//  Instagram
//
//  Ferdy Cahya on 01/12/2025.
//

import UIKit
import SnapKit
import Combine

class HomeViewController: UIViewController {
    
    //MARK: Properties
    private let viewModel = HomeViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    //MARK: View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        initialize()
        setupBindings()
    }
          
    //MARK: UiConstants
    private enum UiConstants {
        static let barItemHeight:CGFloat = 30
        static let barItemWidth: CGFloat = 34
        static let storyRowHeight: CGFloat = 120
    }
    
    //MARK: Private properties
    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.separatorColor = .clear
        tableView.showsVerticalScrollIndicator = false
        tableView.backgroundColor = .systemBackground
        
        /// Register  cells
        tableView.register(StoriesSetCell.self, forCellReuseIdentifier: String(describing: StoriesSetCell.self))
        tableView.register(PostCell.self, forCellReuseIdentifier: String(describing: PostCell.self))
        return tableView
    }()
    
    private let refreshControl = UIRefreshControl()
}

//MARK: - Private methods
private extension HomeViewController {
    
    func initialize() {
        /// View
        view.backgroundColor = .systemBackground
        /// Methods
        setUpBarItems()
        
        /// Elements
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        /// Refresh Control
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    func setupBindings() {
        viewModel.$items
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshControl.endRefreshing()
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
    
    @objc func refreshData() {
        viewModel.fetchAllData()
    }
}

//MARK: Bar Items
private extension HomeViewController {
    
    func setUpBarItems() {
        navigationController?.navigationBar.tintColor = .label
        navigationItem.leftBarButtonItems = makeLeftBarButtonItem()
        navigationItem.rightBarButtonItems = makeRightBarButtonItem()
        makeBarBottomIcon()
    }
    
    func makeBarBottomIcon() {
        let size = CGSize(width: UiConstants.barItemWidth, height: UiConstants.barItemHeight)
        let icon = UIImage(systemName: "house") // Ganti "homekit" ke SF Symbol standar
        let image = icon?.imageResized(to: size).withTintColor(.label, renderingMode: .alwaysOriginal)
        let tabItem = UITabBarItem(title: "", image: image , tag: 0)
        self.tabBarItem = tabItem
    }
    
    func makeLeftBarButtonItem() -> [UIBarButtonItem] {
        // Asumsi LogoView ada di project Anda
        // Jika tidak, ganti dengan UIBarButtonItem title biasa
        let logoBarButtonItem = UIBarButtonItem(title: "Instagram", style: .plain, target: nil, action: nil)
        logoBarButtonItem.tintColor = .label
        
        let image = UIImage(systemName: "chevron.down")?.withTintColor(.label, renderingMode: .alwaysOriginal)
        let dropDownButtonItem = UIBarButtonItem(title: nil , image: image, target: self, action: nil, menu: makeDropDownMenu())
        
        return [logoBarButtonItem, dropDownButtonItem]
    }
    
    func makeRightBarButtonItem() -> [UIBarButtonItem] {
        let addImage = UIImage(systemName: "plus.app")?.withTintColor(.label, renderingMode: .alwaysOriginal)
        let addBarButtonItem = UIBarButtonItem(image: addImage, style: .plain, target: self, action: #selector(addBarAction))
        
        let directImage = UIImage(systemName: "paperplane")?.withTintColor(.label, renderingMode: .alwaysOriginal)
        let directButtonItem = UIBarButtonItem(image: directImage, style: .plain, target: self, action: #selector(directButtonAction))
        
        return [directButtonItem, addBarButtonItem]
    }
    
    func makeDropDownMenu() -> UIMenu {
        let subscriberItem = UIAction(title: "Subscribers", image: UIImage(systemName: "person.2")) { _ in }
        let favoriteItem = UIAction(title: "Favorite", image: UIImage(systemName: "star")) { _ in }
        return UIMenu(children: [subscriberItem, favoriteItem])
    }
    
    @objc func addBarAction() { print("[⚠️] Add button pressed") }
    @objc func directButtonAction() { print("[⚠️] Direct button pressed") }
}

//MARK: TableView DataSource
extension HomeViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = viewModel.items[indexPath.row]
        
        switch item {
        case .stories(let stories):
            let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: StoriesSetCell.self), for: indexPath) as! StoriesSetCell
            cell.configure(with: stories)
            return cell
            
        case .post(let post):
            let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: PostCell.self), for: indexPath) as! PostCell
            cell.configure(with: post) // Perlu update PostCell.configure
            return cell
        }
    }
}

extension HomeViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let item = viewModel.items[indexPath.row]
        switch item {
        case .stories:
            return UiConstants.storyRowHeight // Tinggi khusus untuk baris Story
        case .post:
            return UITableView.automaticDimension // Tinggi dinamis untuk Post
        }
    }
}
