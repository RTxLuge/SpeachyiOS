import UIKit
import SwiftUI

class KeyboardViewController: UIInputViewController {

    private var hostingController: UIHostingController<KeyboardView>?
    private let keyboardState = KeyboardState()

    override func viewDidLoad() {
        super.viewDidLoad()

        keyboardState.inputViewController = self
        keyboardState.textDocumentProxy = textDocumentProxy

        let keyboardView = KeyboardView(state: keyboardState)
        let hosting = UIHostingController(rootView: keyboardView)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        hosting.view.backgroundColor = .clear

        addChild(hosting)
        view.addSubview(hosting.view)
        hosting.didMove(toParent: self)

        NSLayoutConstraint.activate([
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        self.hostingController = hosting
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        keyboardState.textDocumentProxy = textDocumentProxy
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        keyboardState.textDocumentProxy = textDocumentProxy
    }
}

// MARK: - Keyboard State

@Observable
class KeyboardState {
    weak var textDocumentProxy: UITextDocumentProxy?
    weak var inputViewController: UIInputViewController?

    func insertFromClipboard() {
        if let text = UIPasteboard.general.string, !text.isEmpty {
            textDocumentProxy?.insertText(text)
            UIPasteboard.general.string = ""
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
