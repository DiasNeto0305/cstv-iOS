import SwiftUI

struct PlayerCardTextBlockView: View {
    let player: PlayerSummary?
    let side: PlayerCardView.Side

    var body: some View {
        VStack(alignment: side.textAlignment, spacing: AppSpacing.extraSmall) {
            Text(displayNickname)
                .font(.appRoboto(size: 14))
                .fontWeight(.bold)
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
                .truncationMode(.tail)

            Text(displayName)
                .font(.appRoboto(size: 12))
                .foregroundStyle(AppColors.playerSecondaryText)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }

    private var displayNickname: String {
        sanitized(player?.nickname) ?? ""
    }

    private var displayName: String {
        sanitized(player?.name) ?? ""
    }

    private func sanitized(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }

        return value
    }
}
