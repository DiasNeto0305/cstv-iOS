import SwiftUI

struct MatchListHeaderView: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 32, weight: .medium))
            .foregroundStyle(AppColors.primaryText)
    }
}
