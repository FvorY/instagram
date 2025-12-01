import UIKit
import SwiftUI
import SnapKit
import Combine

class ProfileViewControllerHosting: UIViewController {

    private let viewModel = ProfileViewModel()
    private var cancellables = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let swiftUIView = ProfileView(viewModel: viewModel)
        
        let hostingController = UIHostingController(rootView: swiftUIView)
        
        view.addSubview(hostingController.view)
        hostingController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        addChild(hostingController)
        hostingController.didMove(toParent: self)
        
        setupBindings()
    }
    
    private func setupBindings() {
        viewModel.$user
            .receive(on: RunLoop.main)
            .sink { [weak self] user in
                if let user = user {
                    self?.updateBarBottomIcon(urlString: user.profilePicture)
                }
            }
            .store(in: &cancellables)
    }
    
    private func updateBarBottomIcon(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    let size = CGSize(width: 30, height: 30)
                    let radius = size.width / 2
                    
                    let resizedImage = self.resizeImage(image: image, targetSize: size)
                    let circularImage = self.roundedImage(image: resizedImage, radius: radius)
                    
                    self.tabBarItem.image = circularImage.withRenderingMode(.alwaysOriginal)
                    self.tabBarItem.selectedImage = circularImage.withRenderingMode(.alwaysOriginal)
                }
            }
        }
    }
    
    private func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
    
    private func roundedImage(image: UIImage, radius: CGFloat) -> UIImage {
        let rect = CGRect(origin: .zero, size: image.size)
        let renderer = UIGraphicsImageRenderer(size: rect.size)
        return renderer.image { _ in
            UIBezierPath(roundedRect: rect, cornerRadius: radius).addClip()
            image.draw(in: rect)
        }
    }
}
