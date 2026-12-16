//
//  Dispatcher.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation

protocol Dispatcher {
    typealias Callback = (Action) -> Void
    /// 注册回调，返回订阅凭证；持有即订阅，释放即取消订阅
    func register(_ callback: @escaping Callback) -> Subscription
    func dispatch(_ action: Action)
}
