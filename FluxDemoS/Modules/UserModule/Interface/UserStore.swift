//
//  UserStore.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import Foundation

struct UserState: Equatable {
    var isLogin = false
    var userName: String?
}

final class UserStore: BaseStore<UserState>, Store {
    static let shared = UserStore()

    private var token: Subscription?

    private init() {
        super.init(initialState: UserState())
        // Store 自订阅本模块 Dispatcher，不再依赖 View 手动转发
        token = ModuleDispatcher.userDispatcher.register { [weak self] action in
            self?.onAction(action)
        }
    }

    func onAction(_ action: Action) {
        // 状态统一收敛到主线程，避免与 UI 读状态产生数据竞争
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            guard let userAction = action as? UserAction else { return }
            switch userAction {
            case .loginSuccess(let account):
                self.update(UserState(isLogin: true, userName: account))
                self.eventBus.dispatch(LoginFlowEvent.self, payload: .loggedIn)
            case .logout:
                self.update(UserState(isLogin: false, userName: nil))
                self.eventBus.dispatch(LoginFlowEvent.self, payload: .loggedOut)
                GlobalEventBus.shared.dispatch(UserDidLogoutEvent.self, payload: UserDidLogoutEvent.Payload())
            }
        }
    }
}
