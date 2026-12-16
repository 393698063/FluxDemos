//
//  DetailModels.swift
//  FluxDemoS
//
//  Created by Jorgon on 2026/12/13.
//

import Foundation

/// /spudetail/get 的顶层响应
struct SPUDetailResponse: Decodable, Equatable {
    let errno: Int
    let errmsg: String
    let reqid: String
    let data: SPUDetailData
}

struct SPUDetailData: Decodable, Equatable {
    let product: SPUProduct
    let inspirationEnable: Int?
    let inspirationWaitTime: Int?
}

/// 商品（SPU）信息。只建模详情页用到的关键字段，其余字段解码时自动忽略。
struct SPUProduct: Decodable, Equatable {
    let spuId: String
    let skuId: String
    let name: String
    let isMultiSpec: Int
    let price: String
    let priceRange: String
    let state: Int
    let restStock: String
    let originalPrice: String
    let saleCount: String
    let interval: String
    let minPriceSkuId: String
    let restStockNoSpike: String
    let supportPayType: String
    let images: [String]
    let sellingPoints: String?
    let isRegion: Bool?
    let dxdSpecifications: [SPUSpecification]
    let skuList: [SPUSKU]
}

/// 规格组（如「规格」）
struct SPUSpecification: Decodable, Equatable {
    let key: String
    let name: String
    let values: [SPUSpecValue]
    let specDesc: String
}

/// 规格选项
struct SPUSpecValue: Decodable, Equatable {
    let optionId: String
    let optionValue: String
}

/// SKU
struct SPUSKU: Decodable, Equatable {
    let skuId: String
    let price: String
    let longPrice: String
    let originPrice: String
    let longOriginPrice: String
    let priceUnit: String
    let sales: String
    let restStock: String
    let picUrl: String
    let lockedStock: String
    let restStockNoSpike: String
    let specChoose: String
    let originalSkuPicUrl: String
}
