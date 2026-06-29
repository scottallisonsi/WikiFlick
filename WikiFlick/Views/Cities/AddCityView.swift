import SwiftUI
import MapKit

struct AddCityView: View {
    @ObservedObject var viewModel: CityViewModel
    @StateObject private var searchService = CitySearchService()
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var selectedItem: MKMapItem?
    @State private var isLoadingDetails = false

    @State private var visitType: VisitType = .visited
    @State private var visitCount = 1
    @State private var includeDate = false
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
    @State private var selectedYear = Calendar.current.component(.year, from: Date())

    @State private var showDuplicateAlert = false
    @State private var errorMessage: String?

    private let months = Calendar.current.monthSymbols
    private var years: [Int] {
        let current = Calendar.current.component(.year, from: Date())
        return Array((1950...current).reversed())
    }

    var body: some View {
        NavigationStack {
            Group {
                if let item = selectedItem {
                    customizeView(for: item)
                } else {
                    searchView
                }
            }
            .navigationTitle(selectedItem == nil ? "Add City" : "Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if selectedItem != nil {
                        Button("Back") {
                            withAnimation { selectedItem = nil }
                        }
                    } else {
                        Button("Cancel") { dismiss() }
                    }
                }
            }
            .alert("Already Collected", isPresented: $showDuplicateAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("You already have this city in your collection.")
            }
        }
    }

    // MARK: - Search

    private var searchView: some View {
        List {
            if searchService.isSearching {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }

            ForEach(searchService.results, id: \.self) { completion in
                Button {
                    selectCity(completion)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(completion.title)
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundStyle(.primary)
                        if !completion.subtitle.isEmpty {
                            Text(completion.subtitle)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .disabled(isLoadingDetails)
            }

            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search for a city...")
        .onChange(of: searchText) { _, newValue in
            searchService.search(query: newValue)
        }
        .overlay {
            if searchText.isEmpty && searchService.results.isEmpty {
                ContentUnavailableView(
                    "Search Cities",
                    systemImage: "magnifyingglass",
                    description: Text("Type a city name to get started.")
                )
            }
        }
    }

    // MARK: - Customize

    private func customizeView(for item: MKMapItem) -> some View {
        let cityName = item.placemark.locality ?? item.placemark.name ?? "Unknown"
        let country = item.placemark.country ?? "Unknown"
        let countryCode = item.placemark.countryCode ?? ""

        return Form {
            Section {
                cardPreview(cityName: cityName, country: country, countryCode: countryCode)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 8, leading: 40, bottom: 8, trailing: 40))

            Section("How did you experience this city?") {
                Picker("Visit type", selection: $visitType) {
                    ForEach(VisitType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)

                Stepper("Times: \(visitCount)", value: $visitCount, in: 1...99)
            }

            Section("When? (optional)") {
                Toggle("Add a date", isOn: $includeDate)

                if includeDate {
                    Picker("Month", selection: $selectedMonth) {
                        ForEach(1...12, id: \.self) { month in
                            Text(months[month - 1]).tag(month)
                        }
                    }
                    Picker("Year", selection: $selectedYear) {
                        ForEach(years, id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }
                }
            }

            Section {
                Button {
                    collectCity(item: item)
                } label: {
                    HStack {
                        Spacer()
                        Label("Add to Collection", systemImage: "plus.circle.fill")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                        Spacer()
                    }
                }
                .listRowBackground(Color.blue)
                .foregroundStyle(.white)
            }
        }
    }

    private func cardPreview(cityName: String, country: String, countryCode: String) -> some View {
        let continent = Continent.from(countryCode: countryCode)
        let previewCard = CityCard(
            id: UUID(),
            cityName: cityName,
            country: country,
            countryCode: countryCode,
            continent: continent,
            latitude: 0,
            longitude: 0,
            collectDate: Date(),
            visitType: visitType,
            visitCount: visitCount,
            visitMonth: includeDate ? selectedMonth : nil,
            visitYear: includeDate ? selectedYear : nil
        )
        return CityCardView(card: previewCard)
    }

    // MARK: - Actions

    private func selectCity(_ completion: MKLocalSearchCompletion) {
        isLoadingDetails = true
        errorMessage = nil
        Task {
            do {
                let item = try await searchService.getDetails(for: completion)
                selectedItem = item
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoadingDetails = false
        }
    }

    private func collectCity(item: MKMapItem) {
        let cityName = item.placemark.locality ?? item.placemark.name ?? "Unknown"
        let countryCode = item.placemark.countryCode ?? ""

        if viewModel.cityExists(name: cityName, countryCode: countryCode) {
            showDuplicateAlert = true
            return
        }

        let card = CityCard(
            id: UUID(),
            cityName: cityName,
            country: item.placemark.country ?? "Unknown",
            countryCode: countryCode,
            continent: Continent.from(countryCode: countryCode),
            latitude: item.placemark.coordinate.latitude,
            longitude: item.placemark.coordinate.longitude,
            collectDate: Date(),
            visitType: visitType,
            visitCount: visitCount,
            visitMonth: includeDate ? selectedMonth : nil,
            visitYear: includeDate ? selectedYear : nil
        )

        withAnimation {
            viewModel.addCity(card)
        }
        dismiss()
    }
}

#Preview {
    AddCityView(viewModel: CityViewModel())
}
