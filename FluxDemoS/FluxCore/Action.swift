//
//  Action.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation
/// Action 协议：所有事件都遵守
protocol Action {
    var type: String { get }
    /// 命名空间：标识属于哪个模块，例如 "user", "cart"
    var namespace: String { get }
    var payload: [String: Any]? { get }
}

/// 基础通用 Action 实现，业务模块可以继承/自定义
struct BaseAction: Action {
    let type: String
    let namespace: String
    let payload: [String: Any]?
}
