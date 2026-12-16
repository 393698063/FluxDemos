//
//  Action.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation

/// Action 协议：所有事件都遵守。
/// 类型安全落在具体模块的 Action 枚举上（如 UserAction），
/// 这里只要求能标识事件归属哪个模块。
protocol Action {
    /// 命名空间：标识属于哪个模块，例如 "user", "cart"
    var namespace: String { get }
}
