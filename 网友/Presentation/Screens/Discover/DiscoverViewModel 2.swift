import Foundation
import SwiftUI
import MapKit
import CoreLocation

@MainActor
class DiscoverViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var courts: [Court] = []
    @Published var courtAvailabilities: [String: CourtAvailability] = [:]  // courtId -> availability
    @Published var isLoading = false
    @Published var isLoadingAvailability = false

    // Map
    @Published var cameraPosition: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.9042, longitude: 116.4074),  // Beijing
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    ))

    // Filters
    @Published var selectedDate: Date = Calendar.current.startOfDay(for: Date())
    @Published var selectedDuration: Int = 60  // 分钟
    @Published var searchText: String = ""
    @Published var showOnlyAvailable: Bool = false
    @Published var selectedCourtTypes: Set<CourtType> = []
    @Published var selectedAmenities: Set<CourtAmenity> = []
    @Published var maxDistance: Int = 10  // km

    // Location
    @Published var userLocation: CLLocation?

    // UI State
    @Published var mapHeight: CGFloat = 250

    // MARK: - Computed Properties

    var dateRange: [Date] {
        DateSelector.generateDateRange(days: 7)
    }

    var filteredCourts: [Court] {
        var result = courts

        // 搜索文本筛选
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.address.localizedCaseInsensitiveContains(searchText) ||
                $0.district.localizedCaseInsensitiveContains(searchText)
            }
        }

        // 场地类型筛选
        if !selectedCourtTypes.isEmpty {
            result = result.filter { selectedCourtTypes.contains($0.courtType) }
        }

        // 设施筛选
        if !selectedAmenities.isEmpty {
            result = result.filter { court in
                selectedAmenities.isSubset(of: Set(court.displayAmenities))
            }
        }

        // 仅显示有空位
        if showOnlyAvailable {
            result = result.filter { court in
                guard let availability = courtAvailabilities[court.id] else { return false }
                return !availability.slots(forDuration: selectedDuration).isEmpty
            }
        }

        // 按距离排序
        if let location = userLocation {
            result = result.sorted { $0.distance(from: location) < $1.distance(from: location) }
        }

        return result
    }

    var courtsWithAvailability: [(court: Court, availability: CourtAvailability?)] {
        filteredCourts.map { court in
            (court: court, availability: courtAvailabilities[court.id])
        }
    }

    var courtCount: Int {
        filteredCourts.count
    }

    var hasActiveFilters: Bool {
        !selectedCourtTypes.isEmpty ||
        !selectedAmenities.isEmpty ||
        showOnlyAvailable ||
        maxDistance != 10
    }

    // MARK: - Load Methods

    func loadCourts() async {
        guard !isLoading else { return }

        isLoading = true

        // TODO: Fetch from Firestore based on user location
        try? await Task.sleep(nanoseconds: 500_000_000)

        courts = Court.previewList

        // 模拟用户位置
        userLocation = CLLocation(latitude: 39.92, longitude: 116.46)

        isLoading = false

        // 加载可用时段
        await loadAvailabilities()
    }

    func loadAvailabilities() async {
        guard !isLoadingAvailability else { return }

        isLoadingAvailability = true

        // TODO: Fetch from backend API
        try? await Task.sleep(nanoseconds: 800_000_000)

        // 模拟数据
        for court in courts {
            let hasSlots = Bool.random()  // 随机有/无空位
            courtAvailabilities[court.id] = .preview(courtId: court.id, hasSlots: hasSlots)
        }

        isLoadingAvailability = false
    }

    func refreshAvailabilities() async {
        courtAvailabilities.removeAll()
        await loadAvailabilities()
    }

    // MARK: - Actions

    func toggleFavorite(for court: Court) {
        guard let index = courts.firstIndex(where: { $0.id == court.id }) else { return }
        courts[index].isFavorite.toggle()
        // TODO: Save to Firestore
    }

    func resetFilters() {
        selectedCourtTypes.removeAll()
        selectedAmenities.removeAll()
        showOnlyAvailable = false
        maxDistance = 10
        searchText = ""
    }

    // MARK: - Date Change Handler

    func onDateChange() {
        Task {
            await refreshAvailabilities()
        }
    }
}
