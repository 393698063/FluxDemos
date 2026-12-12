//
//  ViewController.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/12.
//

/**
 1. **模块内事件 → ModuleDispatcher 闭环**
 页面内部状态、模块私有交互，不要丢到 Root，避免全局污染
 2. **跨模块全局事件 → 上抛 RootDispatcher**
 登录、登出、全局权限变更、网络掉线这类
 3. **模块之间不要直接拿对方 Store**
 不要 `import UserModule` 然后拿 `UserStore.shared`；只导入 `UserModuleInterface`
 4. 如果需要主动调用另一个模块能力：调用对方对外 Service 协议方法（如 `UserModuleService.login`），而不是直接发 Action 硬编码
 5. Action 类型优先在 Interface 定义；私有 Action 全部放在模块 Internal，不对外暴露
 */

import UIKit

class ViewController: UIViewController {
    
    private let store = UserStore()
    private let dispatcher = ModuleDispatcher.userDispatcher
    
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        
        // Store 订阅本模块的子 Dispatcher
        dispatcher.register { [weak self] action in
            self?.store.onAction(action)
        }
        
        store.stateDidChange = { [weak self] action in
            guard let self else { return }
            // 只关心 login_success，logout 不刷新这个页面
            if action.type == "login_success" {
                DispatchQueue.main.async {
                    // 刷新对应UI
                }
            }
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    
    func login(account: String, pwd: String) {
        // 模拟登录成功，派发模块内 Action，只在 user 模块内部流转
        let action = BaseAction(
            type: "login_success",
            namespace: UserNamespace.name,
            payload: ["name": account]
        )
        dispatcher.dispatch(action)
    }
    
    
}

