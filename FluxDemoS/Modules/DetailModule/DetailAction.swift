//
//  DetailAction.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

enum DetailNamespace {
    static let name = "detail"
}

/// 详情模块的类型化 Action：只表达「结果事实」，不承载网络过程。
enum DetailAction: Action {
    case spuDetailChanged(Loadable<SPUDetailResponse>)

    var namespace: String { DetailNamespace.name }
}

/// 详情模块对外入口（Action Creator 接口）
protocol DetailModuleService {
    func loadDetail()
}
