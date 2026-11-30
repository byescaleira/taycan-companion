import FeatureCore
import FeatureTrips
import SwiftUI

struct RouteScreen: View {
    let route: Route

    var body: some View {
        switch route.kind {
        case .trip(let trip, let cachedAt):
            TripDetailScreen(trip: trip, cachedAt: cachedAt)
        }
    }
}
