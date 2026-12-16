//
//  DetailViewController.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import UIKit

/// 详情页：演示「页面实例化 Store + Service + Dispatcher」，POST 请求 /spudetail/get 并转成模型。
final class DetailViewController: UIViewController {

    /// 页面级实例：每个页面一套，页面销毁自动释放，互相隔离。
    private let dispatcher = ModuleDispatcher()
    private let store: DetailStore
    private let service: DetailService
    private var subscription: Subscription?

    private let detailLabel = UILabel()
    private let reloadButton = UIButton(type: .system)
    private let indicator = UIActivityIndicatorView(style: .large)

    init() {
        store = DetailStore(dispatcher: dispatcher)
        service = DetailService(dispatcher: dispatcher)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "SPU 详情"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(close)
        )

        setupUI()

        subscription = store.subscribe { [weak self] state in
            self?.render(state)
        }

        service.loadDetail()
    }

    private func setupUI() {
        detailLabel.numberOfLines = 0

        reloadButton.setTitle("重新加载", for: .normal)
        reloadButton.addTarget(self, action: #selector(reload), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [detailLabel, reloadButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        indicator.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        view.addSubview(indicator)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            indicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    private func render(_ state: DetailState) {
        switch state.spuDetail {
        case .idle:
            detailLabel.text = "等待加载…"
            indicator.stopAnimating()
        case .loading:
            detailLabel.text = "加载中…"
            indicator.startAnimating()
        case .loaded(let response):
            indicator.stopAnimating()
            detailLabel.text = makeText(from: response)
        case .failed(let message):
            indicator.stopAnimating()
            detailLabel.text = "加载失败：\(message)"
        }
    }

    private func makeText(from response: SPUDetailResponse) -> String {
        let product = response.data.product
        let specs = product.dxdSpecifications.map { spec in
            "\(spec.name)：\(spec.values.map(\.optionValue).joined(separator: " / "))"
        }.joined(separator: "\n")

        return """
        名称：\(product.name)
        价格：\(product.price)（\(product.priceRange)）
        原价：\(product.originalPrice)
        销量：\(product.saleCount)
        库存：\(product.restStock)
        图片数：\(product.images.count)
        SKU 数：\(product.skuList.count)
        规格：
        \(specs)
        """
    }

    @objc private func reload() {
        service.loadDetail()
    }

    @objc private func close() {
        dismiss(animated: true)
    }
}
