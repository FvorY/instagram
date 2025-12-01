//
//  PostCell.swift
//  Instagram
//
//  Ferdy Cahya on 01/12/2025.
//

import UIKit
import SnapKit

final class PostCell: UITableViewCell {
    
    //MARK: Public Configuration
    func configure(with info: HomePostModel) {
        // 1. Set Text Data
        userName.text = info.userName
        subtitle.text = info.postSubtitle
        likesLabel.text = "\(info.numberOfLikes) Likes"
        
        // 2. Reset UI State (Penting untuk sel yang digunakan kembali/dequeue)
        userImage.image = nil
        postImage.image = nil
        userImage.backgroundColor = .secondarySystemBackground
        postImage.backgroundColor = .secondarySystemBackground
        
        // 3. Download User Image
        if let userUrl = URL(string: info.userImage) {
            downloadImage(from: userUrl, into: userImage)
        }
        
        // 4. Download Post Image
        if let postUrl = URL(string: info.postImage) {
            downloadImage(from: postUrl, into: postImage)
        }
        
        // 5. Handle Comment (API belum support, kosongkan dulu)
        commentLabel.text = ""
    }
    
    //MARK: Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initialize()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: Private Constants
    private enum UiConstants {
        static let userImageSize: CGFloat = 30
        static let contentInset: CGFloat = 12
        static let userNameStackOffset: CGFloat = 12
        static let postImageToUserImageOffset: CGFloat = 6
        static let actionStackHeight: CGFloat = 24
        static let actionStackToPostImageOffset: CGFloat = 12
        static let actionStackSpacing: CGFloat = 12
        static let likesLabelToActionStackOffset: CGFloat = 12
        static let userNameFontSize: CGFloat = 14
        static let subtitleFontSize: CGFloat = 10
        static let commentLabelFont: CGFloat = 14
        static let commentToLikeTopOffset: CGFloat = 12
        static let bookMarkButtonToPostImageOffset:CGFloat = 12
    }
    
    //MARK: Private Property
    private lazy var userImage: UIImageView = {
       let view = UIImageView()
        view.layer.cornerRadius = UiConstants.userImageSize / 2
        view.clipsToBounds = true
        view.contentMode = .scaleAspectFill
        view.backgroundColor = .secondarySystemBackground
        return view
    }()
    
    private lazy var userName: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: UiConstants.userNameFontSize, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private lazy var subtitle: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: UiConstants.subtitleFontSize, weight: .light)
        label.textColor = .label
        return label
    }()
    
    private lazy var optionsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        button.tintColor = .label
        button.transform = CGAffineTransform(rotationAngle: CGFloat.pi/2)
        return button
    }()
    
    private lazy var postImage: UIImageView = {
       let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.backgroundColor = .secondarySystemBackground
        return view
    }()
    
    private lazy var likeButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(systemName: "heart"), for: .normal)
        return button
    }()
    
    private lazy var commentButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(systemName: "bubble.right"), for: .normal)
        return button
    }()
    
    private lazy var sharedButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(systemName: "paperplane"), for: .normal)
        return button
    }()
    
    private lazy var likesLabel: UILabel = {
       let label = UILabel()
        label.font = UIFont.systemFont(ofSize: UiConstants.subtitleFontSize, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private lazy var bookMarkButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(systemName: "bookmark"), for: .normal)
        return button
    }()
    
    private lazy var commentLabel: UILabel = {
       let label = UILabel()
        label.font = UIFont.systemFont(ofSize: UiConstants.commentLabelFont)
        label.numberOfLines = 5
        label.textColor = .label
        return label
    }()
    
    // MARK: - Helper: Image Downloader
    private func downloadImage(from url: URL, into imageView: UIImageView) {
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                imageView.image = image
            }
        }.resume()
    }
}

//MARK: - Private Methods Setup UI
private extension PostCell {
    
    func initialize() {
        
        buttonsAction()
        selectionStyle = .none
        backgroundColor = .systemBackground
        
        /// userImage - right
        contentView.addSubview(userImage)
        userImage.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(UiConstants.contentInset)
            make.top.equalToSuperview()
            make.size.equalTo(UiConstants.userImageSize)
        }
        
        /// Stack with userName and subtitle - left
        let userNameStack = UIStackView()
        userNameStack.axis = .vertical
        userNameStack.addArrangedSubview(userName)
        userNameStack.addArrangedSubview(subtitle)
        contentView.addSubview(userNameStack)
        userNameStack.snp.makeConstraints { make in
            make.centerY.equalTo(userImage)
            make.leading.equalTo(userImage.snp.trailing).offset(UiConstants.userNameStackOffset)
        }
        
        /// OptionsButton - left
        contentView.addSubview(optionsButton)
        optionsButton.snp.makeConstraints { make in
            make.top.trailing.equalToSuperview().inset(UiConstants.contentInset)
        }
        
        /// Main imagePost
        contentView.addSubview(postImage)
        postImage.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(userImage.snp.bottom).offset(UiConstants.postImageToUserImageOffset)
            make.height.equalTo(contentView.snp.width)
        }
        
        /// Stack with buttons - below post Image
        let actionsStack = UIStackView()
        actionsStack.axis = .horizontal
        actionsStack.spacing = UiConstants.actionStackSpacing
        actionsStack.addArrangedSubview(likeButton)
        actionsStack.addArrangedSubview(commentButton)
        actionsStack.addArrangedSubview(sharedButton)
        contentView.addSubview(actionsStack)
        actionsStack.snp.makeConstraints { make in
            make.height.equalTo(UiConstants.actionStackHeight)
            make.leading.equalToSuperview().inset(UiConstants.contentInset)
            make.top.equalTo(postImage.snp.bottom).offset(UiConstants.actionStackToPostImageOffset)
        }
        
        /// Likes Label - below action Stack
        contentView.addSubview(likesLabel)
        likesLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(UiConstants.contentInset)
            make.top.equalTo(actionsStack.snp.bottom).offset(UiConstants.likesLabelToActionStackOffset)
        }
        
        contentView.addSubview(bookMarkButton)
        bookMarkButton.snp.makeConstraints { make in
            make.top.equalTo(postImage.snp.bottom).offset(UiConstants.bookMarkButtonToPostImageOffset)
            make.height.equalTo(UiConstants.actionStackHeight)
            make.trailing.equalToSuperview().inset(UiConstants.contentInset)
        }
        
        /// Comment label -  below likes label
        contentView.addSubview(commentLabel)
        commentLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(UiConstants.contentInset)
            make.top.equalTo(likesLabel.snp.bottom).offset(UiConstants.commentToLikeTopOffset)
            /// Finish cell -> make activeStack Buttons is active
            make.bottom.equalToSuperview().inset(UiConstants.contentInset)
        }
    }
}

//MARK: Button Actions
private extension PostCell {
    
    /// Button actions
    func buttonsAction() {
        optionsButton.addTarget(self, action: #selector(optionsButtonAction), for: .touchUpInside)
        likeButton.addTarget(self, action: #selector(likeButtonAction), for: .touchUpInside)
        commentButton.addTarget(self, action: #selector(commentButtonAction), for: .touchUpInside)
        sharedButton.addTarget(self, action: #selector(sharedButtonAction), for: .touchUpInside)
        bookMarkButton.addTarget(self, action: #selector(bookMarkButtonAction), for: .touchUpInside)
    }
    
    @objc func optionsButtonAction(_ sender: UIButton) {
        print("[⚠️] Options button pressed")
    }
    
    @objc func likeButtonAction(_ sender: UIButton) {
        print("[⚠️] Like button pressed")
    }
    
    @objc func commentButtonAction(_ sender: UIButton) {
        print("[⚠️] Add comment pressed")
    }
    
    @objc func sharedButtonAction(_ sender: UIButton) {
        print("[⚠️] Shared button pressed")
    }
    
    @objc func bookMarkButtonAction(_ sender: UIButton) {
        print("[⚠️] Add to bookMark pressed")
    }
}
