import SwiftUI

struct MatchesErrorView: View {
    @State private var isRetrying = false

    let message: String
    let retryAction: () -> Void
    private let minimumRetryFeedbackDelay: TimeInterval = 0.5

    var body: some View {
        ZStack {
            AppColors.screenBackground
                .ignoresSafeArea()

            backgroundGlow

            VStack(spacing: AppSpacing.extraLarge) {
                Spacer()

                VStack(spacing: AppSpacing.mediumLarge) {
                    statusBadge

                    VStack(spacing: AppSpacing.mediumSmall) {
                        Text("Conexao indisponivel")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(AppColors.primaryText)
                            .multilineTextAlignment(.center)

                        Text(message)
                            .font(.system(size: 18, weight: .regular))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(AppColors.primaryText.opacity(0.9))
                            .accessibilityAddTraits(.isStaticText)
                    }

                    Button {
                        guard !isRetrying else { return }
                        isRetrying = true

                        DispatchQueue.main.asyncAfter(deadline: .now() + minimumRetryFeedbackDelay) {
                            retryAction()
                            isRetrying = false
                        }
                    } label: {
                        Group {
                            if isRetrying {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(AppColors.primaryText)
                                    .scaleEffect(0.95)
                                    .frame(width: 20, height: 20)
                            } else {
                                HStack(spacing: AppSpacing.small) {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 15, weight: .semibold))

                                    Text("Tentar novamente")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                            }
                        }
                        .foregroundStyle(AppColors.primaryText.opacity(isRetrying ? 0.9 : 1))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.07, green: 0.49, blue: 1.0),
                                            Color(red: 0.0, green: 0.39, blue: 0.94)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(isRetrying)
                    .accessibilityHint("Toca para recarregar as partidas")
                }
                .padding(.horizontal, AppSpacing.large)
                .padding(.vertical, 30)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Color.white.opacity(0.04))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                }
                .shadow(color: Color.black.opacity(0.28), radius: 24, y: 14)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .screenPadding()
        }
    }

    private var backgroundGlow: some View {
        ZStack {
            Circle()
                .fill(AppColors.liveBadge.opacity(0.16))
                .frame(width: 220, height: 220)
                .blur(radius: 24)
                .offset(x: -120, y: -250)

            Circle()
                .fill(Color.blue.opacity(0.12))
                .frame(width: 260, height: 260)
                .blur(radius: 34)
                .offset(x: 130, y: -180)
        }
        .allowsHitTesting(false)
    }

    private var statusBadge: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.04))
                .frame(width: 92, height: 92)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            AppColors.liveBadge.opacity(0.24),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 8,
                        endRadius: 46
                    )
                )
                .frame(width: 92, height: 92)

            Circle()
                .fill(Color.white.opacity(0.06))
                .frame(width: 64, height: 64)

            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
        }
    }
}
