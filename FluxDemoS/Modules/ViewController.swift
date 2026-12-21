//
//  ViewController.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import UIKit

class ViewController: UIViewController, LoginFlowSubscriber, UserDidLogoutSubscriber {

    /// 持有订阅凭证，VC 释放时自动取消订阅
    private var userSubscription: Subscription?
    private let openDetailButton = UIButton(type: .system)
    private let logoutButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupButtons()

        // 状态订阅：Store → View，有当前值、订阅即回放
        userSubscription = UserStore.shared.subscribe { [weak self] state in
            guard let self else { return }
            self.title = state.isLogin ? "已登录：\(state.userName ?? "")" : "未登录"
        }

        // 事件订阅：弱引用，VC 释放自动退订，无需手动 remove
        UserStore.shared.eventBus.add(self)      // 模块级事件
        GlobalEventBus.shared.add(self)          // 全局事件
    }

    private func setupButtons() {
        openDetailButton.setTitle("进入详情页（两个请求）", for: .normal)
        openDetailButton.addTarget(self, action: #selector(openDetail), for: .touchUpInside)

        logoutButton.setTitle("退出登录", for: .normal)
        logoutButton.addTarget(self, action: #selector(logout), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [openDetailButton, logoutButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    @objc private func openDetail() {
        let detail = DetailViewController()
        let nav = UINavigationController(rootViewController: detail)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }

    @objc private func logout() {
        ModuleDispatcher.userDispatcher.dispatch(UserAction.logout)
    }

    func login(account: String, pwd: String) {
        // 派发类型化 Action，不再拼字符串
        ModuleDispatcher.userDispatcher.dispatch(UserAction.loginSuccess(account: account))
    }

    // MARK: - 事件响应

    /// 模块级事件：只有登录模块内部订阅者收到
    func onLoginFlow(_ phase: LoginFlowPhase) {
        print("[LoginFlow] \(phase)")
    }

    /// 全局事件：跨模块，任何 UserDidLogoutSubscriber 都会收到
    func onUserDidLogout() {
        let alert = UIAlertController(title: nil, message: "已退出登录", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "好", style: .default))
        present(alert, animated: true)
    }
}
