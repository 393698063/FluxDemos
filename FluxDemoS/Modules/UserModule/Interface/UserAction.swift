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

/// 用户模块的类型化 Action，payload 用关联值承载，不再用 String/Any
enum UserAction: Action {
    case loginSuccess(account: String)
    case logout

    var namespace: String { UserNamespace.name }
}

/// 模块对外入口协议
protocol UserModuleService {
    func login(account: String, pwd: String)
}
