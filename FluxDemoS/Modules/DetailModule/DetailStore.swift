//
//  DetailStore.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// 页面级 Store：每个详情页实例持有自己的 Store，不共享单例，页面销毁自动释放订阅。
final class DetailStore: BaseStore<DetailState>, Store {
    private var token: Subscription?

    init(dispatcher: Dispatcher) {
        super.init(initialState: DetailState())
        token = dispatcher.register { [weak self] action in
            self?.onAction(action)
        }
    }

    func onAction(_ action: Action) {
        DispatchQueue.main.async { [weak self] in
            guard let self, let detailAction = action as? DetailAction else { return }
            switch detailAction {
            case .spuDetailChanged(let value):
                self.modify { $0.spuDetail = value }
            }
        }
    }
}
