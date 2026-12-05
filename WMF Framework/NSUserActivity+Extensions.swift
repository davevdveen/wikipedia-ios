import Foundation

public extension NSUserActivity {
    @objc var shouldSkipOnboarding: Bool {
        guard let path = webpageURL?.wikiResourcePath,
              let languageCode = webpageURL?.wmf_languageCode else {
            return false
        }

        let namespaceAndTitle = path.namespaceAndTitleOfWikiResourcePath(with: languageCode)
        let namespace = namespaceAndTitle.0
        let title = namespaceAndTitle.1

        return namespace == .special && title == "ReadingLists"
    }
    
    @objc var wmf_location: CLLocationCoordinate2D {
        guard let locationString = userInfo?["WMFLocation"] as? String else {
            return kCLLocationCoordinate2DInvalid
        }

        let coordinates = locationString
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .compactMap(Double.init)

        guard coordinates.count == 2 else { return kCLLocationCoordinate2DInvalid }

        let coordinate = CLLocationCoordinate2D(latitude: coordinates[0], longitude: coordinates[1])
        return CLLocationCoordinate2DIsValid(coordinate) ? coordinate : kCLLocationCoordinate2DInvalid
    }
}
