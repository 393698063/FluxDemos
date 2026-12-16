//
//  DetailState.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// 通用「请求状态」：一个请求对应一个字段，而不是拆成 loading/data/error 三个字段。
enum Loadable<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}

extension Loadable: Equatable where Value: Equatable {}

extension Loadable {
    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}

/// 详情页状态：SPU 详情请求占一个字段。
struct DetailState: Equatable {
    var spuDetail = Loadable<SPUDetailResponse>.idle
}
