//
//  Store.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation

/// Store 契约：状态持有者，处理自己关心的 Action
protocol Store: AnyObject {
    func onAction(_ action: Action)
}

/// 泛型状态基类：承载「状态 + 多观察者 + 订阅管理」。
/// 具体 Store 继承它并实现 onAction，让单一数据源支持多个订阅者。
class BaseStore<State> {
    private(set) var state: State
    private var observers: [UUID: (State) -> Void] = [:]
    /// 模块级事件分发器：每个 Store 一份，用于本模块内部事件通知
    let eventBus = EventDispatcher()

    init(initialState: State) {
        self.state = initialState
    }

    /// 订阅状态变更，返回凭证；持有凭证即订阅，释放即取消。
    func subscribe(_ observer: @escaping (State) -> Void) -> Subscription {
        let id = UUID()
        observers[id] = observer
        observer(state) // 订阅时立即推送一次当前快照，避免错过初始值
        return Subscription { [weak self] in
            self?.observers.removeValue(forKey: id)
        }
    }

    /// 唯一的状态更新入口，更新后通知所有订阅者
    func update(_ newState: State) {
        state = newState
        let snapshot = observers.values.map { $0 }
        snapshot.forEach { $0(newState) }
    }

    /// 局部修改状态：基于当前 state 拷贝后修改，再统一通知。
    /// 多字段 / 多请求场景下避免整块重建时漏掉其它字段。
    func modify(_ transform: (inout State) -> Void) {
        var newState = state
        transform(&newState)
        update(newState)
    }
}
