import SwiftUI

struct CityCardView: View {
    let card: CityCard

    var body: some View {
        VStack(spacing: 8) {
            Spacer()

            Text(card.flagEmoji)
                .font(.system(size: 44))

            Text(card.cityName)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(card.country)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
                .lineLimit(1)

            Spacer()

            HStack(spacing: 6) {
                Text(card.visitType.rawValue)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.white.opacity(0.2))
                    .clipShape(Capsule())

                if card.visitCount > 1 {
                    Text("×\(card.visitCount)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(.white.opacity(0.2))
                        .clipShape(Capsule())
                }

                Spacer()

                if let date = card.formattedVisitDate {
                    Text(date)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .aspectRatio(0.75, contentMode: .fit)
        .background(
            LinearGradient(
                colors: card.continent.colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: card.continent.colors[0].opacity(0.3), radius: 8, y: 4)
    }
}

#Preview {
    let sampleCard = CityCard(
        id: UUID(),
        cityName: "Paris",
        country: "France",
        countryCode: "FR",
        continent: .europe,
        latitude: 48.8566,
        longitude: 2.3522,
        collectDate: Date(),
        visitType: .lived,
        visitCount: 3,
        visitMonth: 6,
        visitYear: 2019
    )

    return CityCardView(card: sampleCard)
        .frame(width: 170)
        .padding()
}
