//
//  UserAction.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation


enum UserNamespace {
    static let name = "user"
}

/// 对外全局事件：登出，别的模块可以订阅这个 Action
struct UserLogoutAction: Action {
    let type = "logout"
    let namespace = UserNamespace.name
    let payload: [String: Any]? = nil
}

/// 模块对外入口协议
protocol UserModuleService {
    func login(account: String, pwd: String)
}
