//
//  NetworkClient.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation
import Alamofire

/// 基于 Alamofire 的网络工具类：只负责请求、校验、解码与错误映射，不感知业务/Flux。
final class NetworkClient {
    static let shared = NetworkClient()

    private let session: Session
    private let decoder: JSONDecoder

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = APIConfig.timeoutInterval
        configuration.timeoutIntervalForResource = APIConfig.timeoutInterval

        session = Session(configuration: configuration)

        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    // MARK: - GET

    /// GET 请求：参数会编码到 query string。
    func get<T: Decodable>(_ path: String, parameters: [String: Any]? = nil) async throws -> T {
        try await request(path, method: .get, parameters: parameters)
    }

    // MARK: - POST

    /// POST 请求：参数会编码为 JSON body。
    func post<T: Decodable>(_ path: String, parameters: [String: Any]? = nil) async throws -> T {
        try await request(path, method: .post, parameters: parameters)
    }

    // MARK: - 通用请求

    /// 通用请求：外部只需传 path、请求方式和参数。
    func request<T: Decodable>(
        _ path: String,
        method: HTTPMethod,
        parameters: [String: Any]? = nil
    ) async throws -> T {
        let url = makeURL(path: path)
        var urlRequest = URLRequest(url: url)
        urlRequest.method = method

        if let parameters {
            let encoding: ParameterEncoding = (method == .get)
                ? URLEncoding(destination: .queryString)
                : JSONEncoding.default
            urlRequest = try encoding.encode(urlRequest, with: parameters)
        }

        let response = await session.request(urlRequest)
            .validate()
            .serializingDecodable(T.self, decoder: decoder)
            .response

        switch response.result {
        case .success(let value):
            return value
        case .failure(let error):
            throw APIError.from(error)
        }
    }

    private func makeURL(path: String) -> URL {
        let base = APIConfig.baseURL.absoluteString
        let joined = base + (path.hasPrefix("/") ? path : "/" + path)
        return URL(string: joined)!
    }
}
