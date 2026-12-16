//
//  ViewController.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

import UIKit

class ViewController: UIViewController {

    /// 持有订阅凭证，VC 释放时自动取消订阅
    private var userSubscription: Subscription?
    private let openDetailButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupButton()
        // View 只订阅 Store 的状态快照，不再自己 new Store 或手动转发 Action
        userSubscription = UserStore.shared.subscribe { [weak self] state in
            guard let self else { return }
            self.title = state.isLogin ? "已登录：\(state.userName ?? "")" : "未登录"
        }
    }

    private func setupButton() {
        openDetailButton.setTitle("进入详情页（两个请求）", for: .normal)
        openDetailButton.addTarget(self, action: #selector(openDetail), for: .touchUpInside)
        openDetailButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(openDetailButton)
        NSLayoutConstraint.activate([
            openDetailButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            openDetailButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    @objc private func openDetail() {
        let detail = DetailViewController()
        let nav = UINavigationController(rootViewController: detail)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }

    func login(account: String, pwd: String) {
        // 派发类型化 Action，不再拼字符串
        ModuleDispatcher.userDispatcher.dispatch(UserAction.loginSuccess(account: account))
    }
}
