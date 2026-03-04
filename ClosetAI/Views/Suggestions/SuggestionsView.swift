import SwiftUI

struct SuggestionsView: View {
    @ObservedObject var viewModel: SuggestionsViewModel
    @ObservedObject var closetViewModel: ClosetViewModel
    @ObservedObject var outfitViewModel: OutfitViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                querySection

                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                        .scaleEffect(1.2)
                    Spacer()
                } else if !viewModel.suggestions.isEmpty {
                    suggestionsList
                } else {
                    emptyState
                }
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Suggestions")
        }
    }

    private var querySection: some View {
        VStack(spacing: AppSpacing.md) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(AppColors.textSecondary)

                TextField("Ask for outfit ideas...", text: $viewModel.queryText)
                    .font(AppFonts.body)
                    .autocorrectionDisabled()
                    .onSubmit {
                        if !viewModel.queryText.isEmpty {
                            viewModel.processQuery(viewModel.queryText)
                        }
                    }

                if !viewModel.queryText.isEmpty {
                    Button {
                        viewModel.processQuery(viewModel.queryText)
                    } label: {
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundColor(AppColors.accent)
                    }
                }
            }
            .padding(AppSpacing.md)
            .background(Color.white)
            .cornerRadius(12)

            quickSuggestionsChips
        }
        .padding(AppSpacing.md)
        .background(Color.white)
    }

    private var quickSuggestionsChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.sm) {
                ForEach(viewModel.quickSuggestions, id: \.self) { suggestion in
                    Button {
                        viewModel.queryText = suggestion
                        viewModel.processQuery(suggestion)
                    } label: {
                        Text(suggestion)
                            .font(AppFonts.caption)
                            .padding(.horizontal, AppSpacing.md)
                            .padding(.vertical, AppSpacing.sm)
                            .background(Color.gray.opacity(0.1))
                            .foregroundColor(AppColors.textPrimary)
                            .cornerRadius(20)
                    }
                }
            }
        }
    }

    private var suggestionsList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text(viewModel.message)
                    .font(AppFonts.h3)
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.horizontal, AppSpacing.md)

                ForEach(viewModel.suggestions) { suggestion in
                    SuggestionResultView(
                        suggestion: suggestion,
                        closetViewModel: closetViewModel,
                        outfitViewModel: outfitViewModel
                    )
                }
            }
            .padding(.vertical, AppSpacing.md)
        }
    }

    private var emptyState: some View {
        VStack(spacing: AppSpacing.lg) {
            Spacer()

            Image(systemName: "lightbulb")
                .font(.system(size: 64))
                .foregroundColor(AppColors.accent)

            VStack(spacing: AppSpacing.sm) {
                Text("Get Outfit Ideas")
                    .font(AppFonts.h2)
                    .foregroundColor(AppColors.textPrimary)

                Text("Ask me anything like \"casual summer outfits\" or \"what are my most worn tops?\"")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.xl)
            }

            Spacer()
        }
    }
}

#Preview {
    SuggestionsView(
        viewModel: SuggestionsViewModel(),
        closetViewModel: ClosetViewModel(),
        outfitViewModel: OutfitViewModel()
    )
}
