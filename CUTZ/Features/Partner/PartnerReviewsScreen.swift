import SwiftUI

/// Was Kunden über den eigenen Laden geschrieben haben.
///
/// ── Warum das derselbe Baustein wie beim Kunden ist ───────
///
/// Der Bildschirm benutzt `ReviewsSection` — genau den, der auch im
/// Shop-Profil auf der Kundenseite steht. Der Friseur sieht seine
/// Bewertungen also so, wie ein Kunde sie sieht. Eine eigene
/// Darstellung wäre nicht nur doppelte Arbeit, sie wäre irreführend:
/// Man würde sich über eine Note freuen, die woanders anders aussieht.
///
/// Antworten auf Bewertungen gibt es bewusst noch nicht. Dafür braucht
/// es einen Server und eine Moderation — beides gibt es in Phase 1
/// nicht, und ein Knopf, der nichts tut, ist schlimmer als keiner.
struct PartnerReviewsScreen: View {

    @Environment(PartnerModel.self) private var partnerModel

    var body: some View {
        ScrollView {
            ReviewsSection(
                reviews: partnerModel.reviews,
                isLoading: partnerModel.isLoading,
                averageRating: partnerModel.shop?.averageRating,
                totalReviewCount: partnerModel.shop?.reviewCount
            )
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .navigationTitle("Bewertungen")
        .navigationBarTitleDisplayMode(.inline)
    }
}
