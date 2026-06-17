import Foundation
import CoreLocation
import UIKit

/// 地图导航服务 - 处理跳转到高德地图
class MapNavigationService {
    static let shared = MapNavigationService()

    private init() {}

    // MARK: - Navigation

    /// 导航到指定位置（优先使用高德地图，未安装则用网页版）
    /// - Parameters:
    ///   - coordinate: 目的地坐标
    ///   - name: 目的地名称
    func navigateTo(coordinate: CLLocationCoordinate2D, name: String) {
        // 尝试打开高德地图 App
        let amapURLString = "iosamap://path?sourceApplication=网友&dlat=\(coordinate.latitude)&dlon=\(coordinate.longitude)&dname=\(name.urlEncoded)&dev=0&t=0"

        if let amapURL = URL(string: amapURLString),
           UIApplication.shared.canOpenURL(amapURL) {
            UIApplication.shared.open(amapURL)
            return
        }

        // 备用：高德网页版导航
        let webURLString = "https://uri.amap.com/navigation?to=\(coordinate.longitude),\(coordinate.latitude),\(name.urlEncoded)&mode=car&src=网友"

        if let webURL = URL(string: webURLString) {
            UIApplication.shared.open(webURL)
        }
    }

    /// 在高德地图中查看位置
    /// - Parameters:
    ///   - coordinate: 位置坐标
    ///   - name: 位置名称
    func showLocation(coordinate: CLLocationCoordinate2D, name: String) {
        // 尝试打开高德地图 App 显示位置
        let amapURLString = "iosamap://viewMap?sourceApplication=网友&lat=\(coordinate.latitude)&lon=\(coordinate.longitude)&name=\(name.urlEncoded)&dev=0"

        if let amapURL = URL(string: amapURLString),
           UIApplication.shared.canOpenURL(amapURL) {
            UIApplication.shared.open(amapURL)
            return
        }

        // 备用：高德网页版
        let webURLString = "https://uri.amap.com/marker?position=\(coordinate.longitude),\(coordinate.latitude)&name=\(name.urlEncoded)&src=网友"

        if let webURL = URL(string: webURLString) {
            UIApplication.shared.open(webURL)
        }
    }

    /// 在高德地图中搜索附近
    /// - Parameters:
    ///   - keyword: 搜索关键词
    ///   - coordinate: 中心点坐标（可选）
    func searchNearby(keyword: String, around coordinate: CLLocationCoordinate2D? = nil) {
        var urlString: String

        if let coord = coordinate {
            // 有坐标时搜索附近
            urlString = "iosamap://poi?sourceApplication=网友&keywords=\(keyword.urlEncoded)&lat=\(coord.latitude)&lon=\(coord.longitude)"
        } else {
            // 无坐标时全局搜索
            urlString = "iosamap://poi?sourceApplication=网友&keywords=\(keyword.urlEncoded)"
        }

        if let amapURL = URL(string: urlString),
           UIApplication.shared.canOpenURL(amapURL) {
            UIApplication.shared.open(amapURL)
            return
        }

        // 备用：高德网页版
        let webURLString = "https://www.amap.com/search?query=\(keyword.urlEncoded)"
        if let webURL = URL(string: webURLString) {
            UIApplication.shared.open(webURL)
        }
    }

    // MARK: - Check Installation

    /// 检查是否安装了高德地图
    var isAMapInstalled: Bool {
        guard let url = URL(string: "iosamap://") else { return false }
        return UIApplication.shared.canOpenURL(url)
    }
}

// MARK: - String Extension

private extension String {
    var urlEncoded: String {
        return self.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? self
    }
}
