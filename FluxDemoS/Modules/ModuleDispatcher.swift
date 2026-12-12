//
//  ModuleDispatcher.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation
final class ModuleDispatcher: Dispatcher {
    private var callbacks: [Int: Callback] = [:]
    private var nextId: Int = 0
    private let queue = DispatchQueue(label: "com.app.flux.moduleDispatcher", qos: .userInitiated)
    
    /// 可选：模块可以配置，是否把某一类 Action 转发到全局 Root
    typealias ForwardFilter = (Action) -> Bool
    private let forwardFilter: ForwardFilter?
    
    init(forwardFilter: ForwardFilter? = nil) {
        self.forwardFilter = forwardFilter
    }
    
    @discardableResult
    func register(_ callback: @escaping Callback) -> Int {
        queue.sync {
            let id = nextId
            nextId += 1
            callbacks[id] = callback
            return id
        }
    }
    
    func unregister(_ id: Int) {
        queue.async { [weak self] in
            guard let self else { return }
            self.callbacks.removeValue(forKey: id)
        }
    }
    
    func dispatch(_ action: Action) {
        queue.async { [weak self] in
            guard let self else { return }
            // 1. 先在模块内部广播
            let callbacks = self.callbacks.values
            for cb in callbacks {
                cb(action)
            }
            
            // 2. 满足过滤条件，才转发给全局 RootDispatcher（跨模块事件）
            if self.forwardFilter?(action) == true {
                RootDispatcher.shared.dispatch(action)
            }
        }
    }
}
