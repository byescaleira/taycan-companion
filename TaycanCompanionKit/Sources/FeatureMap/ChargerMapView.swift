import MapKit
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ChargerMapView: View {
    @Environment(MapModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var position: MapCameraPosition = .automatic

    var body: some View {
        @Bindable var model = model
        Map(position: $position, selection: $model.selectedChargerID) {
            if let origin = model.origin {
                Annotation(
                    model.status?.status.location?.name ?? "", coordinate: origin.location
                ) {
                    Image(systemName: "car.side")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.conceptBackground)
                        .padding(.spaceXS)
                        .background(Color.conceptPrimary, in: .circle)
                        .accessibilityLabel(model.selectedVehicle?.displayName ?? "")
                }
            }
            ForEach(model.rows) { row in
                if let charger = model.map?.chargers.first(where: { $0.id == row.id }) {
                    Marker(
                        row.name, systemImage: row.symbol, coordinate: charger.coordinate.location
                    )
                    .tint(row.isFast ? Color.conceptSuccess : Color.conceptInfo)
                    .tag(row.id)
                }
            }
            if let destination = model.destination {
                Marker(
                    destination.name, systemImage: "flag.checkered",
                    coordinate: destination.coordinate.location
                )
                .tint(Color.conceptPrimary)
            }
        }
        .mapControls { MapCompass() }
        .onChange(of: model.origin, initial: true) { _, _ in frame() }
        .onChange(of: model.destinationID) { _, _ in frame() }
        .accessibilityLabel(Text("Map of sample chargers"))
    }

    private func frame() {
        let points = model.reachPoints.isEmpty ? model.origin.map { [$0] } ?? [] : model.reachPoints
        guard !points.isEmpty else { return }
        let target = Self.camera(for: points)
        if reduceMotion {
            position = target
        } else {
            withAnimation(.smooth) { position = target }
        }
    }

    static func camera(for points: [Coordinate]) -> MapCameraPosition {
        guard points.count > 1 else {
            return .region(
                MKCoordinateRegion(
                    center: points[0].location,
                    span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12)))
        }
        let rects = points.map {
            MKMapRect(origin: MKMapPoint($0.location), size: MKMapSize(width: 1, height: 1))
        }
        let union = rects.dropFirst().reduce(rects[0]) { $0.union($1) }
        let padding = max(union.size.width, union.size.height) * 0.25
        return .rect(union.insetBy(dx: -padding, dy: -padding))
    }
}

extension Coordinate {
    var location: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
