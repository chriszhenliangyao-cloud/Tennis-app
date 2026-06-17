import Foundation
import CoreLocation
import UIKit

/// 高德地图 POI 搜索服务
class AMapService {
    static let shared = AMapService()

    // MARK: - Configuration

    /// 高德 Web API Key（需要在高德开放平台申请）
    /// TODO: 替换为你的真实 API Key
    private let apiKey = "YOUR_AMAP_WEB_API_KEY"

    private let baseURL = "https://restapi.amap.com/v3"

    private init() {}

    // MARK: - POI Search

    /// 搜索网球场 POI
    /// - Parameters:
    ///   - keyword: 搜索关键词（如 "网球场"、"网球馆"）
    ///   - city: 城市名称（如 "北京"）
    ///   - location: 用户当前位置（用于按距离排序）
    ///   - radius: 搜索半径（米），默认 10000
    /// - Returns: 球场列表
    func searchTennisCourts(
        keyword: String = "网球",
        city: String,
        location: CLLocationCoordinate2D? = nil,
        radius: Int = 10000
    ) async throws -> [Court] {
        var components = URLComponents(string: "\(baseURL)/place/text")!

        var queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "keywords", value: keyword),
            URLQueryItem(name: "city", value: city),
            URLQueryItem(name: "citylimit", value: "true"),
            URLQueryItem(name: "offset", value: "50"),  // 每页数量
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "extensions", value: "all"),  // 返回详细信息
            URLQueryItem(name: "output", value: "json")
        ]

        // 如果有用户位置，添加周边搜索参数
        if let loc = location {
            queryItems.append(URLQueryItem(name: "location", value: "\(loc.longitude),\(loc.latitude)"))
            queryItems.append(URLQueryItem(name: "sortrule", value: "distance"))  // 按距离排序
        }

        components.queryItems = queryItems

        guard let url = components.url else {
            throw AMapError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AMapError.requestFailed
        }

        let result = try JSONDecoder().decode(AMapPOIResponse.self, from: data)

        guard result.status == "1" else {
            throw AMapError.apiError(result.info)
        }

        return result.pois?.compactMap { poi in
            convertToCourt(poi: poi, city: city)
        } ?? []
    }

    /// 周边搜索网球场
    /// - Parameters:
    ///   - location: 中心点坐标
    ///   - radius: 搜索半径（米）
    ///   - city: 城市名称
    /// - Returns: 球场列表
    func searchNearbyTennisCourts(
        location: CLLocationCoordinate2D,
        radius: Int = 5000,
        city: String
    ) async throws -> [Court] {
        var components = URLComponents(string: "\(baseURL)/place/around")!

        let queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "location", value: "\(location.longitude),\(location.latitude)"),
            URLQueryItem(name: "keywords", value: "网球"),
            URLQueryItem(name: "radius", value: "\(radius)"),
            URLQueryItem(name: "offset", value: "50"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "extensions", value: "all"),
            URLQueryItem(name: "output", value: "json")
        ]

        components.queryItems = queryItems

        guard let url = components.url else {
            throw AMapError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AMapError.requestFailed
        }

        let result = try JSONDecoder().decode(AMapPOIResponse.self, from: data)

        guard result.status == "1" else {
            throw AMapError.apiError(result.info)
        }

        return result.pois?.compactMap { poi in
            convertToCourt(poi: poi, city: city)
        } ?? []
    }

    // MARK: - Helper Methods

    /// 将高德 POI 转换为 Court 模型
    private func convertToCourt(poi: AMapPOI, city: String) -> Court? {
        // 解析经纬度
        let coordinates = poi.location.split(separator: ",")
        guard coordinates.count == 2,
              let longitude = Double(coordinates[0]),
              let latitude = Double(coordinates[1]) else {
            return nil
        }

        // 解析区域
        let district = poi.adname ?? poi.pname ?? ""

        // 判断是否室内（通过名称或类型推断）
        let isIndoor = poi.name.contains("馆") ||
                       poi.name.contains("室内") ||
                       poi.type?.contains("体育馆") == true

        // 推断场地类型
        let courtType: CourtType = {
            if poi.name.contains("俱乐部") || poi.name.contains("会所") {
                return .club
            } else if poi.name.contains("私人") {
                return .privateCourt
            }
            return .publicCourt
        }()

        // 推断设施
        var amenities: [CourtAmenity] = []
        if isIndoor {
            amenities.append(.indoor)
        } else {
            amenities.append(.outdoor)
        }

        return Court(
            id: poi.id,
            name: poi.name,
            address: poi.address ?? "\(city)\(district)",
            latitude: latitude,
            longitude: longitude,
            city: city,
            district: district,
            surfaceType: .hard,  // 默认硬地
            courtCount: 1,       // 默认1片
            isIndoor: isIndoor,
            hasLighting: true,   // 默认有灯光
            courtType: courtType,
            amenities: amenities,
            isFavorite: false,
            priceRange: nil,
            pricePerHour: nil,
            openingHours: poi.openingHours,
            phoneNumber: poi.tel,
            bookingURL: nil,
            rating: Double(poi.rating ?? "0") ?? 0,
            reviewCount: 0,
            photoURLs: poi.photos?.compactMap { $0.url } ?? [],
            isVerified: false,
            submittedBy: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}

// MARK: - Error Types

enum AMapError: LocalizedError {
    case invalidURL
    case requestFailed
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的请求地址"
        case .requestFailed:
            return "网络请求失败"
        case .apiError(let message):
            return "高德API错误: \(message)"
        }
    }
}

// MARK: - API Response Models

struct AMapPOIResponse: Codable {
    let status: String
    let info: String
    let count: String?
    let pois: [AMapPOI]?
}

struct AMapPOI: Codable {
    let id: String
    let name: String
    let location: String        // "经度,纬度"
    let address: String?
    let tel: String?
    let type: String?           // POI 类型
    let pname: String?          // 省份
    let cityname: String?       // 城市
    let adname: String?         // 区县
    let rating: String?         // 评分
    let openingHours: String?   // 营业时间
    let photos: [AMapPhoto]?

    enum CodingKeys: String, CodingKey {
        case id, name, location, address, tel, type, pname, cityname, adname, rating, photos
        case openingHours = "business_hours"
    }
}

struct AMapPhoto: Codable {
    let url: String?
}

// MARK: - Navigation Helper

extension AMapService {
    /// 生成高德地图导航 URL Scheme
    /// - Parameters:
    ///   - destination: 目的地坐标
    ///   - destinationName: 目的地名称
    /// - Returns: 高德地图 URL（如未安装则返回网页版）
    static func navigationURL(
        to destination: CLLocationCoordinate2D,
        destinationName: String
    ) -> URL? {
        // 高德地图 App URL Scheme
        let amapURLString = "iosamap://path?sourceApplication=网友&dlat=\(destination.latitude)&dlon=\(destination.longitude)&dname=\(destinationName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&dev=0&t=0"

        if let amapURL = URL(string: amapURLString),
           UIApplication.shared.canOpenURL(amapURL) {
            return amapURL
        }

        // 备用：高德网页版
        let webURLString = "https://uri.amap.com/navigation?to=\(destination.longitude),\(destination.latitude),\(destinationName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&mode=car&src=网友"

        return URL(string: webURLString)
    }

    /// 生成高德地图 POI 详情 URL
    static func poiDetailURL(poiId: String, poiName: String) -> URL? {
        let urlString = "iosamap://poi?sourceApplication=网友&poiid=\(poiId)&name=\(poiName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"

        if let amapURL = URL(string: urlString),
           UIApplication.shared.canOpenURL(amapURL) {
            return amapURL
        }

        // 备用网页版
        return URL(string: "https://www.amap.com/search?query=\(poiName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")")
    }
}
