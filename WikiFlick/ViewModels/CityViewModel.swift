import Foundation

@MainActor
class CityViewModel: ObservableObject {
    @Published var cities: [CityCard] = []

    private let storageKey = "collected_cities"

    init() {
        loadCities()
    }

    func addCity(_ city: CityCard) {
        cities.insert(city, at: 0)
        saveCities()
    }

    func removeCity(_ city: CityCard) {
        cities.removeAll { $0.id == city.id }
        saveCities()
    }

    func updateCity(_ city: CityCard) {
        guard let index = cities.firstIndex(where: { $0.id == city.id }) else { return }
        cities[index] = city
        saveCities()
    }

    func cityExists(name: String, countryCode: String) -> Bool {
        cities.contains {
            $0.cityName.lowercased() == name.lowercased() && $0.countryCode == countryCode
        }
    }

    var totalCountries: Int {
        Set(cities.map(\.countryCode)).count
    }

    var totalContinents: Int {
        Set(cities.map(\.continent)).count
    }

    var citiesByContinent: [Continent: [CityCard]] {
        Dictionary(grouping: cities, by: \.continent)
    }

    private func saveCities() {
        guard let data = try? JSONEncoder().encode(cities) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func loadCities() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([CityCard].self, from: data) else { return }
        cities = decoded
    }
}
