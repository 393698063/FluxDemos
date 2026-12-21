//
//  GlobalEventBus.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// 全局事件总线：跨模块事件走这里。
/// 与 RootDispatcher（跨模块状态）是两条并行通道：改状态走 Action，一次性副作用走 Event。
final class GlobalEventBus {
    static let shared = GlobalEventBus()
    private let dispatcher = EventDispatcher()
    private init() {}

    func add(_ subscriber: AnyObject) { dispatcher.add(subscriber) }
    func remove(_ subscriber: AnyObject) { dispatcher.remove(subscriber) }
    func dispatch<E: Event>(_ event: E.Type, payload: E.Payload) {
        dispatcher.dispatch(event, payload: payload)
    }
}
