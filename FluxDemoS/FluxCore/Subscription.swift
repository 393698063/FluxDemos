//
//  Subscription.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// 订阅凭证：持有即订阅，释放即取消
final class Subscription {
    private var onCancel: (() -> Void)?

    init(_ onCancel: @escaping () -> Void) {
        self.onCancel = onCancel
    }

    func cancel() {
        onCancel?()
        onCancel = nil
    }

    deinit {
        cancel()
    }
}
