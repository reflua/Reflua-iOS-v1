import SwiftUI
import UIKit

extension View {
    /// 입력 칸 바깥을 누르면 키보드를 닫는다. 앱의 가장 바깥 화면에 한 번만 붙이면 시트에도 적용된다.
    func dismissesKeyboardOnTap() -> some View {
        background(KeyboardDismissInstaller().accessibilityHidden(true))
    }

    /// 눌러도 키보드를 닫지 않을 영역. 입력 칸의 여백과 지우기 버튼처럼 입력을 이어 가는 곳에 붙인다.
    func keepsKeyboardOnTap() -> some View {
        background(KeyboardKeepingArea().accessibilityHidden(true))
    }
}

private struct KeyboardDismissInstaller: UIViewRepresentable {
    func makeUIView(context: Context) -> InstallerView { InstallerView() }
    func updateUIView(_ view: InstallerView, context: Context) {}

    final class InstallerView: UIView, UIGestureRecognizerDelegate {
        private lazy var recognizer: UITapGestureRecognizer = {
            let recognizer = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            // 버튼과 목록이 누르기를 그대로 받게 한다.
            recognizer.cancelsTouchesInView = false
            recognizer.delegate = self
            return recognizer
        }()

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:)는 지원하지 않습니다.") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            recognizer.view?.removeGestureRecognizer(recognizer)
            window?.addGestureRecognizer(recognizer)
        }

        @objc private func dismissKeyboard() {
            window?.endEditing(true)
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard let touched = touch.view, let screen = frontScreen else { return false }
            // 복사와 붙여넣기 메뉴는 화면 바깥에 떠 있다.
            guard touched.isDescendant(of: screen) else { return false }

            var view: UIView? = touched
            while let current = view {
                if current is UITextInput { return false }
                view = current.superview
            }
            return !KeyboardKeepingArea.AreaView.all.allObjects.contains { area in
                area.isDescendant(of: screen) && area.bounds.contains(touch.location(in: area))
            }
        }

        func gestureRecognizer(
            _ recognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool { true }

        /// 시트가 열려 있으면 시트, 아니면 바탕 화면.
        private var frontScreen: UIView? {
            var controller = window?.rootViewController
            while let presented = controller?.presentedViewController { controller = presented }
            return controller?.view
        }
    }
}

private struct KeyboardKeepingArea: UIViewRepresentable {
    func makeUIView(context: Context) -> AreaView { AreaView() }
    func updateUIView(_ view: AreaView, context: Context) {}

    final class AreaView: UIView {
        static let all = NSHashTable<AreaView>.weakObjects()

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            Self.all.add(self)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:)는 지원하지 않습니다.") }
    }
}
