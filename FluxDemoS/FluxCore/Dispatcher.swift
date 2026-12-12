//
//  Dispatcher.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation

protocol Dispatcher {
    typealias Callback = (Action) -> Void
    /// 注册回调，返回注册ID，用于取消订阅
    func register(_ callback: @escaping Callback) -> Int
    func unregister(_ id: Int)
    func dispatch(_ action: Action)
}
