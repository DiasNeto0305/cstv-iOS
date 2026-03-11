import SwiftUI

struct PlayerAvatarView: View {
    let imageURL: URL?
    let size: CGFloat
    @State private var isAnimating = false
    
    private let imageTransition = Animation.easeInOut(duration: 0.24)

    var body: some View {
        content
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: AppSpacing.mediumSmall))
    }

    @ViewBuilder
    private var content: some View {
        if let imageURL {
            AsyncImage(
                url: imageURL,
                transaction: Transaction(animation: imageTransition)
            ) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                case .failure:
                    fallback
                case .empty:
                    placeholder
                @unknown default:
                    fallback
                }
            }
        } else {
            fallback
        }
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: AppSpacing.mediumSmall)
            .fill(AppColors.placeholder.opacity(isAnimating ? 0.28 : 0.14))
            .overlay {
                RoundedRectangle(cornerRadius: AppSpacing.mediumSmall)
                    .stroke(AppColors.placeholder.opacity(0.18), lineWidth: 1)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    isAnimating = true
                }
            }
    }

    private var fallback: some View {
        RoundedRectangle(cornerRadius: AppSpacing.mediumSmall)
            .fill(AppColors.playerAvatarFallbackBackground)
            .overlay {
                Image(systemName: "photo")
                    .font(.system(size: size * 0.28, weight: .medium))
                    .foregroundStyle(AppColors.placeholder.opacity(0.78))
            }
    }
}
