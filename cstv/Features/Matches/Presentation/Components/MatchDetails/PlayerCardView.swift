import SwiftUI

struct PlayerCardView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    enum Side: Equatable {
        case left
        case right
    }

    let player: PlayerSummary?
    let side: Side
    private let metrics = PlayerCardMetrics()

    var body: some View {
        Group {
            if player == nil {
                Color.clear
            } else {
                ZStack(alignment: side.avatarAlignment) {
                    PlayerCardBackgroundView(side: side, usesFullCorners: usesFullCorners)

                    HStack(alignment: .bottom, spacing: AppSpacing.medium) {
                        if side == .right {
                            avatarSpacer
                        }

                        PlayerCardTextBlockView(player: player, side: side)
                            .frame(maxWidth: .infinity, alignment: side.frameAlignment)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                            .padding(.bottom, AppSpacing.mediumSmall)

                        if side == .left {
                            avatarSpacer
                        }
                    }
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.horizontal, AppSpacing.medium)

                    PlayerAvatarView(imageURL: player?.imageURL, size: metrics.avatarSize)
                        .offset(y: -AppSpacing.extraSmall)
                        .padding(side.avatarPaddingEdge, AppSpacing.medium)
                }
            }
        }
        .frame(maxWidth: shouldLimitWidth ? metrics.landscapeMaxWidth : .infinity)
        .frame(height: metrics.cardHeight)
        .accessibilityHidden(player == nil)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(player == nil ? "" : playerAccessibilityLabel)
    }

    private var playerAccessibilityLabel: String {
        guard let player else { return "Jogador a definir" }
        let nickname = sanitized(player.nickname) ?? ""
        let name = sanitized(player.name) ?? ""
        if nickname.isEmpty && name.isEmpty { return "Jogador a definir" }
        if nickname.isEmpty { return name }
        if name.isEmpty { return nickname }
        return "\(nickname), \(name)"
    }

    private var avatarSpacer: some View {
        Color.clear
            .frame(width: metrics.avatarSize, height: metrics.avatarSize)
    }

    private var isLandscape: Bool {
        verticalSizeClass == .compact
    }

    private var shouldLimitWidth: Bool {
        isLandscape || horizontalSizeClass == .regular
    }

    private var usesFullCorners: Bool {
        isLandscape || horizontalSizeClass == .regular
    }

    private func sanitized(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }

        return value
    }
}

extension PlayerCardView.Side {
    var textAlignment: HorizontalAlignment {
        self == .left ? .trailing : .leading
    }

    var frameAlignment: Alignment {
        self == .left ? .trailing : .leading
    }

    var avatarAlignment: Alignment {
        self == .left ? .topTrailing : .topLeading
    }

    var avatarPaddingEdge: Edge.Set {
        self == .left ? .trailing : .leading
    }

    var cornerRadii: RectangleCornerRadii {
            self == .left
        ? .init(topLeading: 0, bottomLeading: 0, bottomTrailing: AppSpacing.large, topTrailing: AppSpacing.large)
        : .init(topLeading: AppSpacing.large, bottomLeading: AppSpacing.large, bottomTrailing: 0, topTrailing: 0)
    }
}
