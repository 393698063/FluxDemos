//
//  DetailService.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// Action Creator：负责发起网络副作用，完成后派发「结果 Action」，Store 只响应结果。
final class DetailService: DetailModuleService {
    private let dispatcher: Dispatcher

    init(dispatcher: Dispatcher) {
        self.dispatcher = dispatcher
    }

    func loadDetail() {
        dispatcher.dispatch(DetailAction.spuDetailChanged(.loading))
        Task {
            do {
                let detail: SPUDetailResponse = try await NetworkClient.shared.post("/spudetail/get")
                dispatcher.dispatch(DetailAction.spuDetailChanged(.loaded(detail)))
            } catch {
                dispatcher.dispatch(DetailAction.spuDetailChanged(.failed(error.localizedDescription)))
            }
        }
    }
}
