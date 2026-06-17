import SwiftUI

struct CourtCard: View {
    let court: Court
    var distance: String?
    var onTap: (() -> Void)?

    var body: some View {
        Button(action: { onTap?() }) {
            VStack(alignment: .leading, spacing: 12) {
                // Header with name and rating
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(court.name)
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                            .lineLimit(1)

                        Text(court.address)
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    // Rating
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(court.ratingString)
                            .fontWeight(.semibold)
                        Text("(\(court.reviewCount))")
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

                // Footer
                HStack {
                    // Price
                    if let price = court.priceRange {
                        HStack(spacing: 4) {
                            Image(systemName: "yensign.circle")
                                .font(.caption)
                            Text(price)
                                .font(.caption)
                        }
                        .foregroundColor(.textSecondary)
                    }

                    Spacer()

                    // Distance
                    if let distance = distance {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.caption)
                            Text(distance)
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.accentColor)
                    }
                }
            }
            .padding(16)
            .background(Color.backgroundSecondary)
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

struct CourtTag: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.backgroundTertiary)
            .cornerRadius(4)
    }
}

struct CourtListRow: View {
    let court: Court
    var distance: String?
    var onTap: (() -> Void)?

    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 12) {
                // Placeholder image
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "tennisball.fill")
                            .foregroundColor(.accentColor)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(court.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)

                    Text(court.district)
                        .font(.caption)
                        .foregroundColor(.textSecondary)

                    HStack(spacing: 8) {
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.caption2)
                            Text(court.ratingString)
                                .font(.caption)
                        }

                        Text(court.surfaceType.displayName)
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                }

                Spacer()

                if let distance = distance {
                    Text(distance)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.accentColor)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Court Card") {
    ScrollView {
        VStack(spacing: 16) {
            CourtCard(court: .preview, distance: "1.2km")
            CourtCard(court: Court.previewList[1], distance: "3.5km")
        }
        .padding()
    }
}

#Preview("Court List Row") {
    List {
        ForEach(Court.previewList) { court in
            CourtListRow(court: court, distance: "1.2km")
        }
    }
}
