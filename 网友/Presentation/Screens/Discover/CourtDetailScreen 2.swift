import SwiftUI
import MapKit

struct CourtDetailScreen: View {
    let court: Court
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Photo placeholder
                Rectangle()
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(height: 200)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 48))
                            .foregroundColor(.accentColor.opacity(0.5))
                    )

                VStack(alignment: .leading, spacing: 16) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(court.name)
                                .font(.title2)
                                .fontWeight(.bold)

                            if court.isVerified {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.blue)
                            }
                        }

                        // Rating
                        HStack(spacing: 4) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < Int(court.rating) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                                    .font(.caption)
                            }
                            Text(court.ratingString)
                                .fontWeight(.semibold)
                            Text("(\(court.reviewCount)条评价)")
                                .foregroundColor(.textSecondary)
                        }
                        .font(.subheadline)
                    }

                    // Tags
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(court.facilityTags, id: \.self) { tag in
                                CourtTag(text: tag)
                            }
                        }
                    }

                    Divider()

                    // Info section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("场地信息")
                            .font(.headline)

                        if let price = court.priceRange {
                            InfoRow(icon: "yensign.circle", title: "价格", value: price)
                        }

                        if let hours = court.openingHours {
                            InfoRow(icon: "clock", title: "营业时间", value: hours)
                        }

                        InfoRow(icon: "tennisball.fill", title: "场地数量", value: "\(court.courtCount)片")
                        InfoRow(icon: "square.grid.2x2", title: "场地类型", value: court.surfaceType.displayName)
                    }

                    Divider()

                    // Location section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("位置")
                            .font(.headline)

                        // Map
                        Map(initialPosition: .region(MKCoordinateRegion(
                            center: court.coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        ))) {
                            Marker(court.name, coordinate: court.coordinate)
                        }
                        .frame(height: 150)
                        .cornerRadius(12)
                        .allowsHitTesting(false)

                        Text(court.address)
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                    }

                    Divider()

                    // Contact section
                    if court.phoneNumber != nil || court.bookingURL != nil {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("联系方式")
                                .font(.headline)

                            if let phone = court.phoneNumber {
                                Button {
                                    callPhone(phone)
                                } label: {
                                    HStack {
                                        Image(systemName: "phone.fill")
                                            .foregroundColor(.accentColor)
                                        Text(phone)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.textTertiary)
                                    }
                                    .padding()
                                    .background(Color.backgroundSecondary)
                                    .cornerRadius(12)
                                }
                                .foregroundColor(.textPrimary)
                            }

                            if let url = court.bookingURL {
                                Button {
                                    openBookingURL(url)
                                } label: {
                                    HStack {
                                        Image(systemName: "globe")
                                            .foregroundColor(.accentColor)
                                        Text("在线预订")
                                        Spacer()
                                        Image(systemName: "arrow.up.right")
                                            .foregroundColor(.textTertiary)
                                    }
                                    .padding()
                                    .background(Color.backgroundSecondary)
                                    .cornerRadius(12)
                                }
                                .foregroundColor(.textPrimary)
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("球场详情")
                    .font(.headline)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                Button {
                    openInMaps()
                } label: {
                    HStack {
                        Image(systemName: "map")
                        Text("导航")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.backgroundSecondary)
                    .cornerRadius(12)
                }

                Button {
                    // TODO: Create post with this court pre-selected
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("在此约球")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
            .padding()
            .background(Color.backgroundPrimary)
        }
    }

    private func openInMaps() {
        // 使用高德地图导航
        MapNavigationService.shared.navigateTo(
            coordinate: court.coordinate,
            name: court.name
        )
    }

    private func callPhone(_ phone: String) {
        if let url = URL(string: "tel://\(phone.replacingOccurrences(of: "-", with: ""))") {
            UIApplication.shared.open(url)
        }
    }

    private func openBookingURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(.accentColor)
                .frame(width: 24)

            Text(title)
                .font(.subheadline)
                .foregroundColor(.textSecondary)

            Spacer()

            Text(value)
                .font(.subheadline)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        CourtDetailScreen(court: .preview)
    }
}
