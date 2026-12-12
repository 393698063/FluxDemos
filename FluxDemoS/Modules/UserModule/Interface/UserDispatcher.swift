//
//  UserDispatcher.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation
extension ModuleDispatcher {
    static let userDispatcher = ModuleDispatcher { action in
        // 只有登出事件，才转发到全局Root
        return action.type == "logout" && action.namespace == UserNamespace.name
    }
}
