//
//  RootDispatcher.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation

final class RootDispatcher: Dispatcher {
    static let shared = RootDispatcher()
    private init() {}

    private var callbacks: [Int: Callback] = [:]
    private var nextId: Int = 0
    /// 串行队列，Flux 核心：Action 排队执行，避免并发状态冲突
    private let queue = DispatchQueue(label: "com.app.flux.rootDispatcher", qos: .userInitiated)

    func register(_ callback: @escaping Callback) -> Subscription {
        let id = queue.sync {
            let id = nextId
            nextId += 1
            callbacks[id] = callback
            return id
        }
        return Subscription { [weak self] in
            guard let self else { return }
            self.queue.async {
                self.callbacks.removeValue(forKey: id)
            }
        }
    }

    func dispatch(_ action: Action) {
        queue.async { [weak self] in
            guard let self else { return }
            let callbacks = self.callbacks.values.map { $0 }
            for cb in callbacks {
                cb(action)
            }
        }
    }
}
