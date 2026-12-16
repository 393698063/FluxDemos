# FluxDemoS

一个基于 **Flux 单向数据流** 的 iOS 架构 Demo（Swift + UIKit），并用 **Alamofire** 演示真实网络请求如何接入这套架构。

## 技术栈

- Swift / UIKit
- Alamofire 5.x（Swift Package Manager）
- 架构模式：Flux（单向数据流）
- 部署目标：iOS 27.2

## 目录结构

```text
FluxDemoS/
├── FluxCore/                         # 框架无关的 Flux 核心
│   ├── Action.swift                  # Action 协议
│   ├── Dispatcher.swift              # Dispatcher 协议
│   ├── RootDispatcher.swift          # 全局分发器（单例）
│   ├── Store.swift                   # Store 协议 + BaseStore<State>
│   └── Subscription.swift            # 订阅凭证（持有即订阅，释放即取消）
├── Networking/                       # 网络工具层（与 Flux 解耦）
│   ├── APIConfig.swift               # baseURL / 超时等配置
│   ├── APIError.swift                # 统一错误
│   └── NetworkClient.swift           # Alamofire 封装
└── Modules/                          # 业务模块
    ├── ModuleDispatcher.swift        # 模块级分发器（可转发到 Root）
    ├── ViewController.swift          # 入口页（登录 Demo + 跳转详情页）
    ├── UserModule/                   # 用户模块（登录）
    └── DetailModule/                 # 详情模块（两个网络请求）
```

## 核心思想：单向数据流

所有状态变更都沿同一条链路流动，数据源唯一、方向固定，方便追踪和调试：

```text
用户操作
   │
   ▼
View ── 调用 service ──▶ Service（Action Creator）
  ▲                          │ 发起网络（副作用）
  │                          ▼
  │                    NetworkClient（Alamofire）
  │                          │ 返回结果
  │                          ▼
  └── 订阅状态 ◀── Store ◀── dispatch(结果 Action) ◀──┘
```

关键原则：

- **Action 是「事实」，不是「过程」**。`loginSuccess`、`detailLoaded` 是事实；「发起网络请求」是过程，交给 Service。
- **Store 永远同步、无副作用**。只负责根据 Action 更新状态，绝不写网络代码。
- **Service 是唯一做异步的地方**。网络完成后派发「结果 Action」。
- **View 保持薄**。只调用 service、订阅 store，不拼 Action、不碰网络。

## FluxCore 核心组件

### Action

所有事件遵守 `Action` 协议，通过 `namespace` 标识归属模块；具体事件用类型化枚举承载关联值，避免 `String/Any`。

```swift
protocol Action {
    var namespace: String { get }
}

enum UserAction: Action {
    case loginSuccess(account: String)
    case logout
    var namespace: String { "user" }
}
```

### Dispatcher

分发器负责注册回调和广播 Action。工程里有两个实现：

- `RootDispatcher`：全局单例，跨模块事件走这里。
- `ModuleDispatcher`：模块级，可配置 `forwardFilter` 把部分事件再转发到 `RootDispatcher`。

分发器内部用串行队列串行派发，保证 Action 排队执行，避免并发状态冲突。

### Store

- `Store` 协议：`onAction(_:)`，处理自己关心的 Action。
- `BaseStore<State>`：泛型基类，承载「状态 + 多观察者 + 订阅管理」。
  - `subscribe(_:)`：订阅状态，返回 `Subscription` 凭证。
  - `update(_:)`：整体替换状态并通知订阅者。
  - `modify(_:)`：基于当前状态局部修改后再通知，多字段场景避免整块重建漏字段。

```swift
final class UserStore: BaseStore<UserState>, Store {
    static let shared = UserStore()

    func onAction(_ action: Action) {
        DispatchQueue.main.async { [weak self] in
            guard let self, let a = action as? UserAction else { return }
            switch a {
            case .loginSuccess(let account):
                self.update(UserState(isLogin: true, userName: account))
            case .logout:
                self.update(UserState(isLogin: false, userName: nil))
            }
        }
    }
}
```

### Subscription

订阅凭证采用「持有即订阅、释放即取消」的 RAII 语义：

```swift
final class Subscription {
    private var onCancel: (() -> Void)?
    init(_ onCancel: @escaping () -> Void) { self.onCancel = onCancel }
    func cancel() { onCancel?(); onCancel = nil }
    deinit { cancel() }
}
```

View / Store 把凭证作为属性持有，对象释放时自动退订。

## 网络层

网络层放在 `Networking/`，与 Flux 解耦，任何模块都能复用。

### NetworkClient

基于 Alamofire 的泛型请求工具，只负责请求、校验、解码与错误映射：

```swift
final class NetworkClient {
    static let shared = NetworkClient()

    // GET：参数编码到 query string
    func get<T: Decodable>(_ path: String, parameters: [String: Any]? = nil) async throws -> T

    // POST：参数编码为 JSON body
    func post<T: Decodable>(_ path: String, parameters: [String: Any]? = nil) async throws -> T

    // 通用：外部只传 path、请求方式和参数
    func request<T: Decodable>(_ path: String, method: HTTPMethod, parameters: [String: Any]? = nil) async throws -> T
}
```

### 调用方式

外部只需传 path、参数和请求方式，内部根据 GET / POST 自动选择 query 或 JSON body 编码：

```swift
// GET，无参数
let post: Post = try await NetworkClient.shared.get("/posts/1")

// GET，带参数（进入 query string）
let comments: [Comment] = try await NetworkClient.shared.get("/comments", parameters: ["postId": 1])

// POST，参数进入 JSON body
let user: User = try await NetworkClient.shared.post("/login", parameters: ["account": "a", "password": "b"])
```

### 错误统一

`APIError` 把 Alamofire 的错误收敛成业务可读文案：`httpStatus(code:)`、`decodingFailed`、`underlying(error)`。

## 网络请求如何触发：Action Creator（Service）模式

不要「把网络请求封装成让 Dispatcher 同步执行的 Action」。正确做法是拆成两层：

1. **Service（Action Creator）**：发起网络这个副作用，完成后派发「结果 Action」。
2. **结果 Action**：Store 只响应这些事实。

以登录为例，`UserModuleService` 就是 Action Creator 入口：

```swift
protocol UserModuleService {
    func login(account: String, pwd: String)
}
```

实现里先派发 loading，网络返回后再派发成功 / 失败。

## 多请求与 Loadable

一个页面的多个请求，不需要「一个请求一个 State」。State 的粒度是页面/领域，每个请求用 `Loadable` 占一个字段：

```swift
enum Loadable<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}

struct DetailState: Equatable {
    var post = Loadable<Post>.idle
    var comments = Loadable<[Comment]>.idle
}
```

更新时用 `modify` 只改对应字段，避免一个请求完成时把另一个请求的状态清掉：

```swift
case .postChanged(let value):
    self.modify { $0.post = value }
```

## 页面实例化 Store

`DetailModule` 演示「页面级 Store」：每个 `DetailViewController` 持有自己的一套 `Dispatcher + Store + Service`，而不是单例。

```swift
final class DetailViewController: UIViewController {
    private let dispatcher = ModuleDispatcher()
    private let store: DetailStore
    private let service: DetailService

    init() {
        store = DetailStore(dispatcher: dispatcher)
        service = DetailService(dispatcher: dispatcher)
        super.init(nibName: nil, bundle: nil)
    }
}
```

这样做的原因：

- 页面销毁时，`Subscription` 随对象一起释放，自动退订。
- 多个页面实例互相隔离，不会因共享 Dispatcher 而互相串数据。
- 适合「进入 → 加载 → 离开」这种生命周期和页面绑定、不需要全局共享的数据。

而像登录态这种跨页面共享的全局状态，仍然用 `UserStore.shared` 单例是合适的。

## 示例：DetailModule 详情页

详情页并发发两个请求（文章详情 + 评论列表），完整链路如下：

```text
DetailViewController.viewDidLoad
   └─ service.load(postId: 1)
        ├─ fetchPost    → dispatch(.postChanged(.loading/.loaded/.failed))
        └─ fetchComments → dispatch(.commentsChanged(.loading/.loaded/.failed))

DetailStore.onAction
   └─ modify { $0.post = value } 或 modify { $0.comments = value }

DetailViewController.subscribe
   └─ render(state)：分别渲染 post / comments / loading
```

## 如何新增一个模块

1. 定义类型化 Action 和 namespace。
2. 定义模块入口协议（Service 协议），如 `xxxModuleService`。
3. 实现 Service（Action Creator），内部调用 `NetworkClient`，派发结果 Action。
4. 定义 `State` 和 `Store`（继承 `BaseStore`），在 `init` 里注册对应 Dispatcher。
5. 在 View 中实例化并订阅 Store，触发 Service。

## 线程与并发

- 工程开启了 `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`，默认代码在主线程隔离。
- `Dispatcher` 内部用串行队列派发，保证 Action 顺序执行。
- Store 的 `onAction` 统一 `DispatchQueue.main.async`，状态更新收敛到主线程，避免与 UI 读状态产生竞争。
- Alamofire 的网络 I/O 仍在其内部队列执行，不阻塞主线程。

## 构建与运行

1. 用 Xcode 打开 `FluxDemoS.xcodeproj`。
2. 选择 `FluxDemoS` scheme 与一个 iOS 模拟器。
3. 直接 Run，Alamofire 依赖已通过 SPM 解析并链接到 target。

## 接入真实后端

- 修改 `Networking/APIConfig.swift` 的 `baseURL`。
- 在 Service 中调用 `NetworkClient.shared.get/post`，传入对应的 path 与参数。
- 替换 `DetailModels.swift`（或各模块 Model）为真实响应模型。

当前 Demo 使用 JSONPlaceholder（`https://jsonplaceholder.typicode.com`）作为可运行的占位后端。
