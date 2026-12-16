//
//  APIConfig.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

enum APIConfig {
    /// 本地 FastAPI 服务地址。
    static let baseURL = URL(string: "http://127.0.0.1:8000")!
    static let timeoutInterval: TimeInterval = 30
}
