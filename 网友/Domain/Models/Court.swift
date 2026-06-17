import Foundation
import CoreLocation

struct Court: Identifiable, Codable, Equatable, Hashable {
    let id: String
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double
    var city: String
    var district: String

    var surfaceType: SurfaceType
    var courtCount: Int
    var isIndoor: Bool
    var hasLighting: Bool

    // 新增字段
    var courtType: CourtType
    var amenities: [CourtAmenity]
    var isFavorite: Bool

    var priceRange: String?
    var pricePerHour: Int?  // 每小时价格（元）
    var openingHours: String?
    var phoneNumber: String?
    var bookingURL: String?

    var rating: Double
    var reviewCount: Int
    var photoURLs: [String]

    var isVerified: Bool
    var submittedBy: String?

    let createdAt: Date
    var updatedAt: Date

    // MARK: - Computed Properties

    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var ratingString: String {
        return String(format: "%.1f", rating)
    }

    var facilityTags: [String] {
        var tags: [String] = []
        tags.append(surfaceType.displayName)
        if isIndoor {
            tags.append("室内")
        } else {
            tags.append("室外")
        }
        if hasLighting {
            tags.append("灯光")
        }
        tags.append("\(courtCount)片场地")
        return tags
    }

    /// 获取显示用的设施标签（包含类型）
    var displayAmenities: [CourtAmenity] {
        var result = amenities
        // 确保室内/室外标签存在
        if isIndoor && !result.contains(.indoor) {
            result.insert(.indoor, at: 0)
        } else if !isIndoor && !result.contains(.outdoor) {
            result.insert(.outdoor, at: 0)
        }
        // 确保灯光标签存在
        if hasLighting && !result.contains(.lights) {
            result.append(.lights)
        }
        return result
    }

    var shortAddress: String {
        // Return district + simplified address
        return "\(district) · \(name)"
    }

    func distance(from location: CLLocation) -> CLLocationDistance {
        let courtLocation = CLLocation(latitude: latitude, longitude: longitude)
        return courtLocation.distance(from: location)
    }

    func distanceString(from location: CLLocation) -> String {
        let meters = distance(from: location)
        if meters < 1000 {
            return "\(Int(meters))m"
        } else {
            return String(format: "%.1fkm", meters / 1000)
        }
    }
}

// MARK: - Preview Data

extension Court {
    static let preview = Court(
        id: "court_1",
        name: "朝阳公园网球中心",
        address: "北京市朝阳区朝阳公园南路1号",
        latitude: 39.9312,
        longitude: 116.4745,
        city: "北京",
        district: "朝阳区",
        surfaceType: .hard,
        courtCount: 8,
        isIndoor: false,
        hasLighting: true,
        courtType: .publicCourt,
        amenities: [.outdoor, .lights, .parking],
        isFavorite: false,
        priceRange: "¥100-200/小时",
        pricePerHour: 150,
        openingHours: "06:00-22:00",
        phoneNumber: "010-12345678",
        bookingURL: "https://example.com/booking",
        rating: 4.5,
        reviewCount: 128,
        photoURLs: [],
        isVerified: true,
        submittedBy: nil,
        createdAt: Date(),
        updatedAt: Date()
    )

    static let previewList: [Court] = [
        .preview,
        Court(
            id: "court_2",
            name: "望京网球馆",
            address: "北京市朝阳区望京西路50号",
            latitude: 40.0030,
            longitude: 116.4833,
            city: "北京",
            district: "朝阳区",
            surfaceType: .hard,
            courtCount: 4,
            isIndoor: true,
            hasLighting: true,
            courtType: .club,
            amenities: [.indoor, .lights, .airConditioning, .shower, .locker],
            isFavorite: true,
            priceRange: "¥150-250/小时",
            pricePerHour: 200,
            openingHours: "08:00-22:00",
            phoneNumber: "010-87654321",
            bookingURL: nil,
            rating: 4.2,
            reviewCount: 56,
            photoURLs: [],
            isVerified: true,
            submittedBy: nil,
            createdAt: Date(),
            updatedAt: Date()
        ),
        Court(
            id: "court_3",
            name: "国家网球中心",
            address: "北京市朝阳区林萃路2号",
            latitude: 40.0124,
            longitude: 116.3892,
            city: "北京",
            district: "朝阳区",
            surfaceType: .hard,
            courtCount: 20,
            isIndoor: false,
            hasLighting: true,
            courtType: .publicCourt,
            amenities: [.outdoor, .lights, .parking, .shower, .locker, .equipment],
            isFavorite: false,
            priceRange: "¥200-400/小时",
            pricePerHour: 300,
            openingHours: "06:00-22:00",
            phoneNumber: "010-11112222",
            bookingURL: "https://example.com/ntc",
            rating: 4.8,
            reviewCount: 320,
            photoURLs: [],
            isVerified: true,
            submittedBy: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
    ]
}
