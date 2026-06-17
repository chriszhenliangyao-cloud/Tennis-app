import SwiftUI

struct CourtAmenityTag: View {
    let amenity: CourtAmenity

    var body: some View {
        Text(amenity.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(foregroundColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(borderColor, lineWidth: hasBorder ? 1 : 0)
            )
    }

    private var hasBorder: Bool {
        switch amenity {
        case .indoor, .outdoor:
            return true
        default:
            return false
        }
    }

    private var foregroundColor: Color {
        switch amenity {
        case .indoor, .outdoor:
            return .textPrimary
        default:
            return .textSecondary
        }
    }

    private var backgroundColor: Color {
        switch amenity {
        case .indoor, .outdoor:
            return .clear
        default:
            return Color.gray.opacity(0.1)
        }
    }

    private var borderColor: Color {
        switch amenity {
        case .indoor, .outdoor:
            return .gray.opacity(0.3)
        default:
            return .clear
        }
    }
}

struct CourtTypeTag: View {
    let courtType: CourtType

    var body: some View {
        Text(courtType.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(foregroundColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(borderColor, lineWidth: hasBorder ? 1 : 0)
            )
    }

    private var hasBorder: Bool {
        courtType == .publicCourt
    }

    private var foregroundColor: Color {
        switch courtType {
        case .publicCourt:
            return .green
        case .club:
            return .textSecondary
        case .privateCourt:
            return .orange
        }
    }

    private var backgroundColor: Color {
        switch courtType {
        case .publicCourt:
            return .clear
        case .club:
            return Color.gray.opacity(0.15)
        case .privateCourt:
            return Color.orange.opacity(0.1)
        }
    }

    private var borderColor: Color {
        switch courtType {
        case .publicCourt:
            return .green.opacity(0.5)
        default:
            return .clear
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        Text("Court Types")
            .font(.headline)
        HStack {
            CourtTypeTag(courtType: .publicCourt)
            CourtTypeTag(courtType: .club)
            CourtTypeTag(courtType: .privateCourt)
        }

        Text("Amenities")
            .font(.headline)
        FlowLayout(spacing: 6) {
            ForEach(CourtAmenity.allCases, id: \.self) { amenity in
                CourtAmenityTag(amenity: amenity)
            }
        }
    }
    .padding()
}

// MARK: - Flow Layout Helper

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return CGSize(width: proposal.width ?? 0, height: result.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            let point = result.positions[index]
            subview.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var positions: [CGPoint] = []
        var height: CGFloat = 0

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: currentX, y: currentY))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }

            height = currentY + lineHeight
        }
    }
}
