//
//  Store.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//
// Store 是状态持有者，订阅 Dispatcher，处理自己关心的 Action
import Foundation
protocol Store: AnyObject {
    /// 收到 Action 回调
    func onAction(_ action: Action)
    
    /// 状态变更通知，视图订阅
//    var stateDidChange: (() -> Void)? { get set }
    
    var stateDidChange: ((Action) -> Void)? { get set }
}
