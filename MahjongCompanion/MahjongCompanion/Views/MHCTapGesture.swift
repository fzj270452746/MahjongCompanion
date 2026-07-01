//
//  MHCTapGesture.swift
//  MahjongCompanion
//
//  Closure-based tap gesture recognizer to keep call sites compact.
//

import UIKit

final class MHCTapGesture: UITapGestureRecognizer {

    private let handler: () -> Void

    init(handler: @escaping () -> Void) {
        self.handler = handler
        super.init(target: nil, action: nil)
        addTarget(self, action: #selector(fire))
    }

    @objc private func fire() { handler() }
}

/// Closure-based long-press recognizer (fires once on .began).
final class MHCLongPressGesture: UILongPressGestureRecognizer {

    private let handler: () -> Void

    init(handler: @escaping () -> Void) {
        self.handler = handler
        super.init(target: nil, action: nil)
        minimumPressDuration = 0.5
        addTarget(self, action: #selector(fire))
    }

    @objc private func fire() {
        if state == .began { handler() }
    }
}
