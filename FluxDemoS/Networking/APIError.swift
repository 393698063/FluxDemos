//
//  APIError.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation
import Alamofire

/// 网络层统一错误：把 Alamofire 的错误收敛成业务可读的错误。
enum APIError: LocalizedError {
    case httpStatus(code: Int)
    case decodingFailed
    case underlying(Error)

    static func from(_ error: AFError) -> APIError {
        if case let .responseValidationFailed(reason) = error,
           case let .unacceptableStatusCode(code) = reason {
            return .httpStatus(code: code)
        }
        if case .responseSerializationFailed = error {
            return .decodingFailed
        }
        return .underlying(error)
    }

    var errorDescription: String? {
        switch self {
        case .httpStatus(let code):
            return "请求失败（HTTP \(code)）"
        case .decodingFailed:
            return "数据解析失败"
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}
