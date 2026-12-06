import SwiftUI

/// Read/edit view for a completed game: final score, period grid, per-player
/// stats, editable opponent totals, and free-text notes.
struct GameSummaryView: View {
    @EnvironmentObject var store: AppStore

    let gameID: UUID
    @State private var game: Game
    /// Presents the full scoring view to edit a finished game's events (#8).
    @State private var isEditingScores = false
    @State private var showDetails = false
    /// The rendered box-score PDF backing the Share button (#55). Regenerated
    /// whenever the game is loaded or edited so it never shares stale scores.
    @State private var pdfURL: URL?
    /// Presents the PDF preview, from which it can be shared.
    @State private var showingPDF = false

    init(gameID: UUID) {
        self.gameID = gameID
        _game = State(initialValue: Game(opponent: ""))
    }

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var width: CGFloat = 0

    /// Two columns once there's room for a box score beside the game (#232):
    /// the result on the left, who scored and how on the right.
    private var isWide: Bool { sizeClass == .regular && width >= 880 }

    var body: some View {
        Group {
            if isWide {
                HStack(spacing: 0) {
                    List {
                        finalScoreSection
                        periodSection
                        notesSection
                        detailsSection
                    }
                    // A list leaves no margin on the edge it shares with the
                    // other, so without these the two columns' cards touched.
                    .contentMargins(.trailing, ColumnGap.half, for: .scrollContent)
                    .frame(maxWidth: 420)
                    List {
                        statsSection
                        eventLogSection
                    }
                    .contentMargins(.leading, ColumnGap.half, for: .scrollContent)
                }
            } else {
                List {
                    finalScoreSection
                    periodSection
                    statsSection
                    eventLogSection
                    notesSection
                    detailsSection
                }
                .readableWidth(ReadableWidth.boxScore)
            }
        }
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        .navigationTitle(game.opponent.isEmpty ? "Game" : "vs \(game.opponent)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Box score as a PDF (#55). Opens a preview — sharing happens from
            // there, so you see what's going out before it goes. The file is
            // rendered up front (it's one page, so this is cheap); the button is
            // omitted rather than disabled if rendering ever fails.
            if pdfURL != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingPDF = true
                    } label: {
                        Label("Box Score PDF", systemImage: "square.and.arrow.up")
                            .minimumTapTarget()
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showDetails = true
                } label: {
                    Label("Details", systemImage: "info.circle")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isEditingScores = true
                } label: {
                    Label("Edit Scores", systemImage: "square.and.pencil")
                }
            }
        }
        .onAppear(perform: loadGameIfNeeded)
        // An edit from the owner's other device (#229) shows up here too.
        .onReceive(store.$games) { games in
            guard game.id == gameID,
                  let latest = games.first(where: { $0.id == gameID }), latest != game else { return }
            game = latest
            regeneratePDF()
        }
        .sheet(isPresented: $showingPDF) {
            if let pdfURL {
                GameSummaryPDFPreview(url: pdfURL, shareTitle: shareTitle)
            }
        }
        .sheet(isPresented: $showDetails) {
            // Details + notes editor (Cancel/Save). Format is locked — the game
            // is played, so its periods are fixed.
            EditGameSheet(game: game, allowsFormatChange: false) { updated in
                store.updateGame(updated)
                game = updated
            }
        }
        // Re-open the same two-tap scoring screen so editing a finished game
        // "looks the same" as entering it live (#8). Reload on dismiss so the
        // summary reflects any edits.
        .fullScreenCover(isPresented: $isEditingScores, onDismiss: reloadGame) {
            // Live Scoring provides its own Back button (its scoreboard top bar),
            // which dismisses this cover.
            NavigationStack {
                LiveScoringView(gameID: gameID)
            }
        }
    }

    // MARK: - Final score

    private var finalScoreSection: some View {
        Section {
            GameHeaderCard(game: game, ourName: store.team.name, kit: store.team.kitColor) {
                // Day only, no tip-off time. `gameDayCompact` reads
                // "Wed, Jul 8 at 10:00 AM", which wraps to two lines in this
                // band from xLarge upwards and shoulders the kit label into the
                // edge. The time is on the same screen under Details, where a
                // full-width row has room for it.
                Label {
                    Text(game.date.gameDayShort)
                        .font(.subheadline.weight(.semibold))
                } icon: {
                    Image(systemName: "basketball.fill").font(.caption)
                }
            } trailing: {
                // The kit named, not drawn. A swatch of the jersey they wore
                // vanishes whenever that's the team colour — the common case —
                // because it's then the same colour as the band behind it.
                Text("\(game.isHome ? "HOME" : "AWAY") · \(store.team.jersey(isHome: game.isHome).label.uppercased())")
                    .font(.caption2.weight(.heavy))
                    .opacity(0.9)
            }
        }
    }

    private var periodSection: some View {
        Section("By Period") {
            // Shared read-only grid (#8) — same component used in Live Scoring.
            // Editing opponent totals lives behind "Edit Scores" now (#23).
            PeriodBreakdownGrid(game: game, ourName: store.team.name)
        }
    }

    // MARK: - Player stats table

    private var statsSection: some View {
        Section {
            // Shared table (#8) — the same component used in Live Scoring.
            // It's the horizontally-scrollable Grid version that also fixes #12.
            // Pass the whole roster: `stats(for:)` drops benched players itself,
            // but keeps any who actually scored so the points column still adds
            // up to the final score (#59).
            PlayerStatsTable(stats: game.stats(for: store.team.players),
                             didNotPlay: game.didNotPlay(from: store.team.players))
        } header: {
            Text("Player Stats")
        } footer: {
            // The key, because three units sit side by side here: points,
            // baskets made, and made/attempted. Without it the bare integers
            // beside FT's "5/6" get read as attempts (#205). Deliberately not
            // on the live Stats panel, which has no room to spare.
            Text("2s / 3s are baskets made. FT is made/attempted.")
        }
    }

    // MARK: - Event log (read-only — edit via "Edit Scores", #23)

    private var eventLogSection: some View {
        Section("Score Log") {
            EventLogView(game: $game, players: store.team.players, isEditable: false,
                         teamName: store.team.name) { edited in
                store.updateGame(edited)
            }
        }
    }

    // MARK: - Notes (read-only — edit via the Details button, #23/consistency)

    @ViewBuilder
    private var notesSection: some View {
        if !game.notes.isEmpty {
            Section("Notes") {
                Text(game.notes)
            }
        }
    }

    // MARK: - Metadata

    private var detailsSection: some View {
        Section("Details") {
            LabeledContent("Date", value: game.date.gameDayAndTime)
            LabeledContent("Home / Away", value: game.isHome ? "Home" : "Away")
            if !game.league.isEmpty { LabeledContent("League", value: game.league) }
            if !game.location.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    LabeledContent("Location", value: game.location)
                    if !game.locationAddress.isEmpty {
                        Text(game.locationAddress).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            LabeledContent("Format", value: game.periodFormat.displayName)
        }
    }

    // MARK: - Helpers

    private func loadGameIfNeeded() {
        if game.id != gameID, let loaded = store.game(id: gameID) {
            game = loaded
        }
        regeneratePDF()
    }

    /// Reload from the store after the edit sheet closes so score edits made in
    /// the scoring view are reflected here (#8).
    private func reloadGame() {
        if let loaded = store.game(id: gameID) {
            game = loaded
        }
        regeneratePDF()
    }

    /// Title shown on the preview screen and in the share sheet.
    private var shareTitle: String {
        GameSummaryPDF.title(for: game, teamName: store.team.name)
    }

    private func regeneratePDF() {
        // The full roster — the PDF lists benched players as DNP rows itself.
        pdfURL = GameSummaryPDF.render(game: game,
                                       teamName: store.team.name,
                                       roster: store.team.players,
                                       kit: store.team.kitColor)
    }
}
