import SwiftUI
import CoreLocation

struct CourtListCard: View {
    let court: Court
    let availability: CourtAvailability?
    let selectedDuration: Int
    let userLocation: CLLocation?
    let onFavoriteToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header: Name + Favorite + Distance
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(court.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)

                    // Tags
                    tagsView
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 8) {
                    // Favorite button
                    Button(action: onFavoriteToggle) {
                        Image(systemName: court.isFavorite ? "heart.fill" : "heart")
                            .font(.title3)
                            .foregroundColor(court.isFavorite ? .red : .gray)
                    }

                    // Distance
                    if let location = userLocation {
                        Text(court.distanceString(from: location))
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                    }
                }
            }

            // Availability status
            availabilityView

            // Last checked
            if let availability = availability {
                HStack {
                    Spacer()
                    Text("最后检查: \(availability.lastCheckedString)")
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                        .italic()
                }
            }
        }
        .padding(16)
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    // MARK: - Tags View

    @ViewBuilder
    private var tagsView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                CourtTypeTag(courtType: court.courtType)

                ForEach(court.displayAmenities.prefix(4), id: \.self) { amenity in
                    CourtAmenityTag(amenity: amenity)
                }
            }
        }
    }

    // MARK: - Availability View

    @ViewBuilder
    private var availabilityView: some View {
        if let availability = availability {
            let availableSlots = availability.slots(forDuration: selectedDuration)

            if availableSlots.isEmpty {
                // No availability
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.subheadline)
                    Text("该日期暂无可用时段")
                        .font(.subheadline)
                }
                .foregroundColor(.textTertiary)
            } else {
                // Show available slots
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundColor(.green)
                        Text("可预订")
                            .font(.subheadline)
                            .foregroundColor(.green)
                    }

                    // Time slots
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(availableSlots.prefix(6)) { slot in
                                TimeSlotChip(slot: slot)
                            }

                            if availableSlots.count > 6 {
                                Text("+\(availableSlots.count - 6)")
                                    .font(.caption)
                                    .foregroundColor(.textSecondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 6)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
            }
        } else {
            // Loading state
            HStack(spacing: 6) {
                ProgressView()
                    .scaleEffect(0.8)
                Text("正在检查可用时段...")
                    .font(.subheadline)
                    .foregroundColor(.textTertiary)
            }
        }
    }
}

// MARK: - Time Slot Chip

struct TimeSlotChip: View {
    let slot: CourtTimeSlot

    var body: some View {
        VStack(spacing: 2) {
            Text(slot.timeString)
                .font(.subheadline)
                .fontWeight(.medium)

            if let price = slot.priceString {
                Text(price)
                    .font(.caption2)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.accentColor.opacity(0.1))
        .foregroundColor(.accentColor)
        .cornerRadius(8)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            // With availability
            CourtListCard(
                court: .preview,
                availability: .preview(courtId: "court_1"),
                selectedDuration: 60,
                userLocation: CLLocation(latitude: 39.9, longitude: 116.4),
                onFavoriteToggle: {}
            )

            // No availability
            CourtListCard(
                court: Court.previewList[1],
                availability: .previewEmpty,
                selectedDuration: 60,
                userLocation: CLLocation(latitude: 39.9, longitude: 116.4),
                onFavoriteToggle: {}
            )

            // Loading
            CourtListCard(
                court: Court.previewList[2],
                availability: nil,
                selectedDuration: 60,
                userLocation: CLLocation(latitude: 39.9, longitude: 116.4),
                onFavoriteToggle: {}
            )
        }
        .padding()
    }
    .background(Color.backgroundPrimary)
}
