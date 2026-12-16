//
//  UserDispatcher.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation

extension ModuleDispatcher {
    static let userDispatcher = ModuleDispatcher { action in
        // 用类型安全的方式判断：只有登出事件才转发到全局 Root
        guard let userAction = action as? UserAction else { return false }
        if case .logout = userAction { return true }
        return false
    }
}
