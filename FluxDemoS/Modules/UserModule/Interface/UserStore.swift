//
//  UserStore.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation
final class UserStore: Store {
    var stateDidChange: ((Action) -> Void)?
    var userName: String?
    var isLogin: Bool = false
    
    init() {}
    
    func onAction(_ action: Action) {
        guard action.namespace == UserNamespace.name else { return }
        switch action.type {
        case "login_success":
            isLogin = true
            userName = action.payload?["name"] as? String
            stateDidChange?(action)
        case "logout":
            isLogin = false
            userName = nil
            stateDidChange?(action)
        default:
            break
        }
    }
}
