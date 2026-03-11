import SwiftUI

struct ScrollToTopButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.up")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 52, height: 52)
                .background(AppColors.cardBackground)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .stroke(AppColors.divider, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.24), radius: 12, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Voltar ao topo")
    }
}
