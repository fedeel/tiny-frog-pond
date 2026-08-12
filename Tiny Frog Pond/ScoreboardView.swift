import SwiftUI

struct ScoreboardView: View {
    @ObservedObject var scoreboard: ScoreboardStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.76, green: 0.94, blue: 0.91),
                        Color(red: 0.55, green: 0.83, blue: 0.84)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                if scoreboard.entries.isEmpty {
                    ContentUnavailableView(
                        "No pond legends yet",
                        systemImage: "trophy",
                        description: Text("Finish a run and save your name to claim the first spot.")
                    )
                    .foregroundStyle(Color(red: 0.12, green: 0.36, blue: 0.34))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            scoreboardHeader
                            ForEach(Array(scoreboard.entries.enumerated()), id: \.element.id) { rank, entry in
                                scoreRow(rank: rank + 1, entry: entry)
                            }
                        }
                        .padding(18)
                    }
                }
            }
            .navigationTitle("Pond Top 10")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }

    private var scoreboardHeader: some View {
        HStack(spacing: 8) {
            Text("#").frame(width: 30, alignment: .leading)
            Text("Player").frame(maxWidth: .infinity, alignment: .leading)
            Text("Score").frame(width: 54, alignment: .trailing)
            Text("Time").frame(width: 56, alignment: .trailing)
        }
        .font(.system(.caption, design: .rounded, weight: .bold))
        .foregroundStyle(Color(red: 0.20, green: 0.43, blue: 0.41))
        .padding(.horizontal, 14)
    }

    private func scoreRow(rank: Int, entry: ScoreboardEntry) -> some View {
        HStack(spacing: 8) {
            Text("\(rank)")
                .frame(width: 30, alignment: .leading)
            Text(entry.playerName)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("\(entry.score)")
                .frame(width: 54, alignment: .trailing)
            Text(formattedSurvivalTime(entry.survivalTime))
                .monospacedDigit()
                .frame(width: 56, alignment: .trailing)
        }
        .font(.system(.subheadline, design: .rounded, weight: .bold))
        .foregroundStyle(Color(red: 0.10, green: 0.32, blue: 0.31))
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(entry.id == scoreboard.lastSavedEntryID
                    ? Color(red: 1.0, green: 0.90, blue: 0.42).opacity(0.82)
                    : .white.opacity(0.72))
        )
        .accessibilityElement(children: .combine)
    }
}
