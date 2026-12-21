//
//  Event.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// 事件协议：一个事件 = 一个类型（struct）。
/// 类型安全落在具体事件类型上：canRespond 做廉价能力判断（建缓存用），
/// responder 取出强类型响应闭包（实际分发用）。
protocol Event {
    associatedtype Payload
    static func canRespond(from subscriber: AnyObject) -> Bool
    static func responder(from subscriber: AnyObject) -> ((Payload) -> Void)?
}
