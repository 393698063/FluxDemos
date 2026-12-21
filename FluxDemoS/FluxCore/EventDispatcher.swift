//
//  EventDispatcher.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// 事件分发器：按「能力」路由，只把事件送达能响应该事件的订阅者，而不是广播给所有人。
/// 订阅者用 NSHashTable 弱引用持有：对象释放后自动从表中移除，无需 WeakBox 包装、无需手动清理。
/// 响应者列表按事件类型缓存（同样弱引用），订阅者增删时缓存整体失效、下次分发重建。
/// 线程模型：同步 + 可重入锁，事件在调用方线程同步送达。
final class EventDispatcher {
    private let lock = NSRecursiveLock()
    private let subscribers = NSHashTable<AnyObject>.weakObjects()
    /// 缓存：事件类型 -> 能响应该事件的订阅者（弱引用，对象释放自动从该集合移除）
    private var cache: [ObjectIdentifier: NSHashTable<AnyObject>] = [:]

    func add(_ subscriber: AnyObject) {
        lock.lock(); defer { lock.unlock() }
        subscribers.add(subscriber)
        cache.removeAll()
    }

    func remove(_ subscriber: AnyObject) {
        lock.lock(); defer { lock.unlock() }
        subscribers.remove(subscriber)
        cache.removeAll()
    }

    func removeAll() {
        lock.lock(); defer { lock.unlock() }
        subscribers.removeAllObjects()
        cache.removeAll()
    }

    func dispatch<E: Event>(_ event: E.Type, payload: E.Payload) {
        lock.lock()
        let snapshot = responders(for: event).allObjects
        lock.unlock()
        for subscriber in snapshot {
            E.responder(from: subscriber)?(payload)
        }
    }

    private func responders<E: Event>(for event: E.Type) -> NSHashTable<AnyObject> {
        let key = ObjectIdentifier(E.self)
        if let cached = cache[key] {
            if cached.count == 0 {
                cache.removeValue(forKey: key) // 观察者都释放了，删掉空条目
            } else {
                return cached
            }
        }
        let responders = NSHashTable<AnyObject>.weakObjects()
        for subscriber in subscribers.allObjects where E.canRespond(from: subscriber) {
            responders.add(subscriber)
        }
        if responders.count > 0 {
            cache[key] = responders // 只缓存非空结果，避免产生空条目
        }
        return responders
    }
}
