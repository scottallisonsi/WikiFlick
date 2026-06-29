import SwiftUI

struct CityCollectionView: View {
    @ObservedObject var viewModel: CityViewModel
    @State private var showingAddCity = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.cities.isEmpty {
                    emptyState
                } else {
                    collectionGrid
                }
            }
            .navigationTitle("My Cities")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddCity = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddCity) {
                AddCityView(viewModel: viewModel)
            }
        }
    }

    private var statsHeader: some View {
        HStack(spacing: 20) {
            statBadge(value: "\(viewModel.cities.count)", label: "Cities")
            statBadge(value: "\(viewModel.totalCountries)", label: "Countries")
            statBadge(value: "\(viewModel.totalContinents)", label: "Continents")
        }
        .padding(.vertical, 8)
    }

    private func statBadge(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
    }

    private var collectionGrid: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                statsHeader
                    .padding(.top, 4)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(viewModel.cities) { card in
                        CityCardView(card: card)
                            .contextMenu {
                                Button(role: .destructive) {
                                    withAnimation {
                                        viewModel.removeCity(card)
                                    }
                                } label: {
                                    Label("Remove", systemImage: "trash")
                                }
                            }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Text("🌍")
                .font(.system(size: 64))

            Text("Start Your Collection")
                .font(.system(size: 22, weight: .bold, design: .rounded))

            Text("Add cities you've visited or lived in\nand build your travel card album.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                showingAddCity = true
            } label: {
                Label("Add Your First City", systemImage: "plus")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.blue)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .padding()
    }
}

#Preview {
    CityCollectionView(viewModel: CityViewModel())
}
