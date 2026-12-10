import SwiftUI
import UIKit

extension View {
    /// 내비게이션 막대를 숨기고, 화면 왼쪽 끝을 밀어 뒤로 가는 동작은 그대로 쓴다.
    ///
    /// 깊은 화면에서 바로 시작하면 첫 화면이 만들어지지 않으므로 `NavigationStack`의 모든 화면에 붙인다.
    func hidesNavigationBar() -> some View {
        toolbar(.hidden, for: .navigationBar)
            .background(SwipeBackInstaller().accessibilityHidden(true))
    }
}

private struct SwipeBackInstaller: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> InstallerController { InstallerController() }
    func updateUIViewController(_ controller: InstallerController, context: Context) {}

    final class InstallerController: UIViewController {
        override func viewDidLoad() {
            super.viewDidLoad()
            view.isUserInteractionEnabled = false
        }

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.delegate = SwipeBackDelegate.shared
        }
    }
}

/// 제스처는 delegate를 붙잡아 두지 않으므로 화면이 사라져도 남는 하나를 함께 쓴다.
private final class SwipeBackDelegate: NSObject, UIGestureRecognizerDelegate {
    static let shared = SwipeBackDelegate()

    /// 첫 화면이나 이동 중에 시작하면 화면이 멈출 수 있다.
    func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
        guard let controller = recognizer.view?.next as? UINavigationController else { return false }
        return controller.viewControllers.count > 1 && controller.transitionCoordinator == nil
    }
}
