//
//  UserEvents.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

// MARK: - 模块级事件（登录模块内部页面关心）

/// 登录状态流转阶段
enum LoginFlowPhase {
    case loggedIn
    case loggedOut
}

protocol LoginFlowSubscriber: AnyObject {
    func onLoginFlow(_ phase: LoginFlowPhase)
}

/// 模块级事件：走 UserStore.shared.eventBus，只有登录模块内部订阅者收到
struct LoginFlowEvent: Event {
    typealias Payload = LoginFlowPhase

    static func canRespond(from subscriber: AnyObject) -> Bool {
        subscriber is LoginFlowSubscriber
    }

    static func responder(from subscriber: AnyObject) -> ((LoginFlowPhase) -> Void)? {
        guard let subscriber = subscriber as? LoginFlowSubscriber else { return nil }
        return { subscriber.onLoginFlow($0) }
    }
}

// MARK: - 全局事件（跨模块：app 壳 / 购物车等关心）

protocol UserDidLogoutSubscriber: AnyObject {
    func onUserDidLogout()
}

/// 全局事件：走 GlobalEventBus.shared，任何 conform 该协议的订阅者都能收到
struct UserDidLogoutEvent: Event {
    struct Payload {}

    static func canRespond(from subscriber: AnyObject) -> Bool {
        subscriber is UserDidLogoutSubscriber
    }

    static func responder(from subscriber: AnyObject) -> ((Payload) -> Void)? {
        guard let subscriber = subscriber as? UserDidLogoutSubscriber else { return nil }
        return { _ in subscriber.onUserDidLogout() }
    }
}
