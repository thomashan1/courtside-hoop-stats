import SwiftUI

/// What a follower sees: a team shared with them, read-only (#57).
///
/// Shows **one team at a time**, titled like the Games tab, with a toolbar menu
/// to switch when you follow more than one — most people follow exactly one,
/// and that case shouldn't look like managing a collection (#69). A plain
/// `Menu` in a `ToolbarItem`, not `ToolbarTitleMenu`: the latter never opened
/// when tapped (#121), for reasons that didn't isolate to anything in this
/// file's own code.
///
/// Game rows reuse `GameRowView`, the same component the Games tab uses, so the
/// two lists can't drift apart in font, badge, or layout. Only the destination
/// differs: a follower opens a read-only summary, never an editor.
struct FollowingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.teamSharingService) private var sharing

    /// Persisted, not `@State`: a follower with two teams was thrown back to
    /// whichever sorted first on every launch. `FollowedTeam.id` is
    /// `ownerName|zoneName` — CloudKit-derived and stable across launches — so
    /// it survives being written down. A view preference, not a record, so
    /// `@AppStorage` is the right home for it (UI_GUIDELINES §5).
    @AppStorage("followingSelectedTeamID") private var selectedTeamID: String?
    @State private var isRefreshing = false
    @State private var refreshError: String?
    /// Set while confirming an unfollow (#123); presenting the dialog.
    @State private var pendingUnfollow: FollowedTeam?
    @State private var isUnfollowing = false
    @State private var unfollowError: String?

    /// The team being viewed — the chosen one, or the first followed team.
    private var selected: FollowedTeam? {
        store.viewedTeams.first { $0.id == selectedTeamID } ?? store.viewedTeams.first
    }

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var columns: NavigationSplitViewVisibility = .all
    /// iPad (#232): the game open beside the list. Held here rather than by
    /// a link, so switching teams can close it.
    @State private var openGameID: UUID?
    /// iPad: Season Averages in the detail pane, in place of a game. Its own
    /// state rather than a link pushed from the sidebar, so the list stops
    /// highlighting a game that's no longer the one beside it.
    @State private var showingSeason = false

    var body: some View {
        if sizeClass == .regular, selected != nil {
            // iPad (#232): the team's games beside the one being watched.
            NavigationSplitView(columnVisibility: $columns) {
                content
                    .navigationSplitViewColumnWidth(min: 300, ideal: 360, max: 440)
            } detail: {
                NavigationStack {
                    if let followed = selected, showingSeason {
                        seasonStats(for: followed)
                    } else if let followed = selected, let openGameID {
                        FollowedGameView(followedID: followed.id, gameID: openGameID)
                    } else {
                        ContentUnavailableView {
                            Label("No Game Selected", systemImage: "binoculars")
                        } description: {
                            Text("Pick a game to follow its score and stats.")
                        }
                    }
                }
                .id(openGameID)
                .id(showingSeason)
            }
            .navigationSplitViewStyle(.balanced)
            // Switching teams left the other team's game beside the new
            // team's list. (Not `.id(team)` on the split view: rebuilding it
            // slid its bars up under the tab bar.)
            .onChange(of: selected?.id) { _, _ in openGameID = nil }
            .onChange(of: openGameID) { _, id in if id != nil { showingSeason = false } }
        } else {
            NavigationStack { content }
        }
    }

    private func seasonStats(for followed: FollowedTeam) -> some View {
        SeasonStatsView(teamName: followed.team.name,
                        roster: followed.team.players,
                        games: followed.games,
                        kit: followed.team.kitColor)
    }

    private var content: some View {
        Group {
            if let followed = selected {
                gameList(for: followed)
            } else {
                emptyState
            }
        }
        // Same as the Games list: one or two rows per section, so the
        // default gaps separate almost nothing (#193).
        .listSectionSpacing(.compact)
        // On iPad the list's own header carries the name (see `gameList`).
        .navigationTitle(sizeClass == .regular && selected != nil
                         ? "" : selected?.team.name ?? "Following")
        // Freshness (and who shared it, #120) belongs in chrome, not
        // content: it's always visible, system-styled, and costs no room
        // above the scores. Mail and Podcasts show last-updated the same
        // way.
        .navigationSubtitle(sizeClass == .regular ? "" : selected?.subtitle ?? "")
        // The team being watched, not the active one — a follower's jersey
        // bubbles belong to someone else's team.
        .environment(\.teamKitColor, selected?.team.kitColor ?? .blue)
        .toolbar {
            // A follower has no Roster tab, so the season hangs off the
            // followed team's list — which *is* their team view. Same
            // screen as the owner's, which is safe because it can't change
            // anything (#211).
            if let followed = selected {
                ToolbarItem(placement: .topBarTrailing) {
                    if sizeClass == .regular {
                        Button {
                            openGameID = nil
                            showingSeason = true
                        } label: {
                            Image(systemName: "chart.bar.xaxis")
                                .minimumTapTarget()
                        }
                        .accessibilityLabel("Season Averages")
                    } else {
                        NavigationLink {
                            seasonStats(for: followed)
                        } label: {
                            Image(systemName: "chart.bar.xaxis")
                                .minimumTapTarget()
                        }
                        .accessibilityLabel("Season Averages")
                    }
                }
            }
            // Only a real choice when there's more than one team to pick.
            // A plain toolbar `Menu` (#121) rather than `ToolbarTitleMenu`:
            // the latter never actually opened when tapped — confirmed with
            // hardcoded content, no subtitle, no sibling toolbar item, and
            // unconditionally rendered, so the fix is a menu we control and
            // can verify opens, not a further attempt at the built-in one.
            if store.viewedTeams.count > 1, sizeClass != .regular {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        // A `Picker`, not a hand-built `ForEach` of
                        // `Button`s with a conditional checkmark: passing
                        // `systemImage: ""` for the unselected rows
                        // doesn't reserve icon space the way an actual
                        // (even hidden) icon would, so those rows' text
                        // started further left than the checked one —
                        // visibly misaligned. A native `Picker` inside a
                        // `Menu` renders its own consistent checkmark
                        // column, the same way Files' "Sort By" menu does.
                        teamPicker
                    } label: {
                        // Named, not just drawn. The control was a bare
                        // `person.2.fill`, which reads as *roster* in this
                        // app — the Roster tab is `person.3.fill` — rather
                        // than "change which team you're watching". Two
                        // opposed arrows say "swap this one out", and are
                        // distinct from the circular Refresh arrow beside
                        // them; the words remove the guesswork entirely.
                        // An explicit `HStack`, not `Label` +
                        // `.labelStyle(.titleAndIcon)`: a toolbar collapses
                        // a `Label` to its icon and silently drops the
                        // title, which is the whole point here.
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.left.arrow.right")
                            Text("Switch Team")
                        }
                        .minimumTapTarget()
                    }
                    .accessibilityLabel("Switch Team")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task { await refresh() }
                } label: {
                    if isRefreshing {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .minimumTapTarget()
                    }
                }
                .disabled(isRefreshing)
                .accessibilityLabel("Refresh")
            }
            // Only once there's a team to act on — matches every other
            // toolbar item here in reading `selected`, not `store` directly.
            // Your own team from iCloud isn't a share, so there's nothing
            // to unfollow (#229).
            if let selected, !selected.isOwnFromICloud {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button(role: .destructive) {
                            pendingUnfollow = selected
                        } label: {
                            Label("Unfollow \(selected.team.name)",
                                  systemImage: "binoculars.fill")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .minimumTapTarget()
                    }
                    .accessibilityLabel("More")
                }
            }
        }
        .alert("Couldn't Refresh", isPresented: Binding(
            get: { refreshError != nil },
            set: { if !$0 { refreshError = nil } }
        )) {
            Button("OK", role: .cancel) { refreshError = nil }
        } message: {
            Text(refreshError ?? "")
        }
        .confirmationDialog(
            "Unfollow \"\(pendingUnfollow?.team.name ?? "")\"?",
            isPresented: Binding(get: { pendingUnfollow != nil },
                                 set: { if !$0 { pendingUnfollow = nil } }),
            titleVisibility: .visible
        ) {
            Button("Unfollow", role: .destructive) {
                if let team = pendingUnfollow {
                    Task { await unfollow(team) }
                }
                pendingUnfollow = nil
            }
            Button("Cancel", role: .cancel) { pendingUnfollow = nil }
        } message: {
            Text("You'll stop seeing their games and stats. They can invite you again anytime.")
        }
        .alert("Couldn't Unfollow", isPresented: Binding(
            get: { unfollowError != nil },
            set: { if !$0 { unfollowError = nil } }
        )) {
            Button("OK", role: .cancel) { unfollowError = nil }
        } message: {
            Text(unfollowError ?? "")
        }
        .disabled(isUnfollowing)
        .task { await refresh() }
    }

    /// Removes just this device's acceptance (#123) — the owner's copy and
    /// any other follower are untouched. Local state only updates on success,
    /// so a failed unfollow leaves the team right where it was.
    private func unfollow(_ team: FollowedTeam) async {
        isUnfollowing = true
        defer { isUnfollowing = false }
        do {
            try await sharing.unfollow(team)
            store.removeFollowedTeam(id: team.id)
            if selectedTeamID == team.id { selectedTeamID = nil }
        } catch {
            unfollowError = error.localizedDescription
        }
    }

    /// How to get invited, and a check for an invite that already went
    /// through — the tab is here before anything is shared with someone
    /// who chose Follow a Team on the welcome screen.
    private var emptyState: some View {
        FollowHelpView()
    }

    private var teamPicker: some View {
        Picker("Team", selection: Binding(
            get: { selected?.id ?? "" },
            set: { selectedTeamID = $0 }
        )) {
            ForEach(store.viewedTeams) { followed in
                Text(followed.team.name).tag(followed.id)
            }
        }
    }

    private func sidebarHeader(for followed: FollowedTeam) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if store.viewedTeams.count > 1 {
                Menu {
                    teamPicker
                } label: {
                    HStack(spacing: 6) {
                        Text(followed.team.name)
                        Image(systemName: "chevron.down")
                            .font(.subheadline.weight(.semibold))
                    }
                }
                .accessibilityLabel("Switch Team")
                .accessibilityValue(followed.team.name)
            } else {
                Text(followed.team.name)
            }
            if !followed.subtitle.isEmpty {
                Text(followed.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.title2.bold())
        .foregroundStyle(.primary)
        .textCase(nil)
        .lineLimit(2)
    }

    private func gameList(for followed: FollowedTeam) -> some View {
        List(selection: $openGameID) {
            // iPad (#232): Switch Team, the season and the menu fill the
            // sidebar's bar, and the title is the first thing dropped — the
            // team's name went missing. So the name heads the list instead,
            // and is the team switch.
            if sizeClass == .regular {
                Section {
                } header: {
                    sidebarHeader(for: followed)
                }
            }
            // Same section titles as the Games tab.
            ForEach(gameGroups(for: followed), id: \.title) { group in
                Section {
                    ForEach(group.games) { game in
                        if sizeClass == .regular {
                            NavigationLink(value: game.id) {
                                GameRowView(game: game, ourName: followed.team.name)
                            }
                        } else {
                            NavigationLink {
                                // Identified rather than passed by value: the
                                // view re-reads from the store, so a refresh
                                // reaches a game already open.
                                FollowedGameView(followedID: followed.id, gameID: game.id)
                            } label: {
                                GameRowView(game: game, ourName: followed.team.name)
                            }
                        }
                    }
                } header: {
                    if let tournament = group.tournament {
                        TournamentTitle(title: group.title, isNamed: tournament)
                    } else {
                        Text(group.title)
                    }
                }
            }

            // The read-only line lives here and only here. It used to sit
            // under every list, where it restated what the screen already
            // says — the Following tab, "Shared by Jean", and the complete
            // absence of any edit affordance. Apple's shared Notes and albums
            // convey read-only exactly that way, which the comment on the old
            // footer argued while keeping the footer anyway.
            //
            // With no games there's nothing else on screen, so it earns its
            // place: it explains why the list is empty and whose it is.
            if followed.games.isEmpty {
                Section {
                    Text("No games yet")
                        .foregroundStyle(.secondary)
                } footer: {
                    Text("You can see this team's games and stats, but can't change them.")
                }
            }
        }
        .readableWidth()
        .refreshable { await refresh() }
    }

    /// A team's games split exactly the way the Games tab splits them.
    private func gameGroups(for followed: FollowedTeam) -> [GameGroup] {
        let live = followed.games
            .filter { $0.lifecycle == .inProgress }.sorted { $0.date > $1.date }
        let upcoming = followed.games
            .filter { $0.lifecycle == .scheduled }.sorted { $0.date < $1.date }
        let finished = followed.games
            .filter { $0.lifecycle == .complete }.sorted { $0.date > $1.date }

        // Final scores by tournament once any game has a league, as on the
        // owner's Games tab.
        let tournaments = Tournaments.groups(finished)
        let final = Tournaments.named(tournaments)
            ? tournaments.map { GameGroup(title: $0.title, games: $0.games, tournament: $0.name != nil) }
            : [GameGroup(title: "Final Scores", games: finished)]
        return ([
            GameGroup(title: "Playing Now", games: live),
            GameGroup(title: "Coming Up", games: upcoming),
        ] + final).filter { !$0.games.isEmpty }
    }
    private func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        do {
            try await store.refreshICloudTeams()
            if sharing.isAvailable {
                await store.applyFollowedTeams(try await sharing.fetchFollowedTeams())
            }
        } catch {
            // Keep showing the cached snapshot; only report if we have nothing.
            if store.viewedTeams.isEmpty {
                refreshError = error.localizedDescription
            }
        }
    }
}

/// One titled group of a followed team's games.
private struct GameGroup {
    let title: String
    let games: [Game]
    /// Set for a tournament's final scores: whether it has a name (Other
    /// Games doesn't). Nil for Playing Now, Coming Up and Final Scores.
    var tournament: Bool? = nil
}

// MARK: - Read-only game detail

/// A followed game, showing everything the owner's Game Summary shows — the
/// same box score and the same play-by-play — minus every way to change it.
///
/// Reuses `GameScoreCard`, `PlayerStatsTable`, `PeriodBreakdownGrid`, and
/// `EventLogView` rather than reimplementing them, so a follower's numbers can
/// never drift from the owner's. `EventLogView` already has a display-only mode
/// (no tap-to-edit, no swipe-to-delete), and the game is passed as a constant
/// binding, so there's nothing for an edit to write back to.
private struct FollowedGameView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.teamSharingService) private var sharing
    let followedID: String
    let gameID: UUID

    /// The rendered box score (#91). Regenerated whenever the game changes, so
    /// a follower never shares a score that's already moved on.
    @State private var pdfURL: URL?
    @State private var showingPDF = false

    /// How often a live game re-fetches while you're watching it. Long enough
    /// not to drain a phone sitting on the bleachers, short enough that the
    /// score doesn't feel stale. Until push notifications land, this is what
    /// makes watching a game hands-off.
    private let livePollInterval: Duration = .seconds(20)

    /// The most recent basket, shown as a banner. A push notification is
    /// suppressed by iOS while the app is foregrounded, so without this a
    /// follower staring at the game gets the least feedback of anyone.
    @State private var flash: ScoreFlash?
    /// Drives the live dot's pulse in the team-colour banner.
    @State private var livePulse = false
    /// Scales with the label beside it — a fixed 9pt dot next to accessibility-
    /// sized LIVE text reads as a speck.
    @ScaledMetric(relativeTo: .caption2) private var liveDotSize: CGFloat = 9
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Events already seen, so only genuinely new ones flash. Seeded on first
    /// appearance rather than empty — otherwise opening a game mid-way would
    /// announce a basket from ten minutes ago.
    @State private var seenEventIDs: Set<UUID>?
    /// The game `seenEventIDs` belongs to. On iPad (#232) this view stays put
    /// while the list beside it picks another game, so without it the other
    /// game's last basket looked new and flashed.
    @State private var seenGameID: UUID?

    private var followed: FollowedTeam? {
        store.viewedTeams.first { $0.id == followedID }
    }
    private var game: Game? {
        followed?.games.first { $0.id == gameID }
    }
    private var roster: [Player] { followed?.team.players ?? [] }
    private var teamName: String { followed?.team.name ?? "" }
    private var stats: [PlayerStats] { game?.stats(for: roster) ?? [] }

    var body: some View {
        Group {
            if let game {
                content(for: game)
            } else {
                // The game vanished from the share — deleted by the owner, or
                // the team was unshared while this screen was open.
                ContentUnavailableView {
                    Label("Game Unavailable", systemImage: "questionmark.circle")
                } description: {
                    Text("This game is no longer being shared with you.")
                }
            }
        }
        .navigationTitle(game.map { $0.opponent.isEmpty ? "Game" : "vs. \($0.opponent)" } ?? "Game")
        // Only while it's live: watching a game in progress, how far behind the
        // score might be is the most useful thing on screen. A final can't go
        // stale, so there the same line would be noise.
        .navigationSubtitle(game?.lifecycle == .inProgress
                            ? (followed?.updatedAt.updatedLabel ?? "") : "")
        .environment(\.teamKitColor, followed?.team.kitColor ?? .blue)
        .navigationBarTitleDisplayMode(.inline)
        .scoreToast($flash)
        .toolbar {
            // A follower has as much reason to send the box score to family as
            // the tracker does. Finished games only, matching the owner: the
            // page is a box score — it stamps FINAL and a win/loss result, so
            // rendering a game still in progress would state an outcome that
            // hasn't happened.
            if let game, game.lifecycle == .complete, pdfURL != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingPDF = true
                    } label: {
                        Label("Box Score PDF", systemImage: "square.and.arrow.up")
                            .minimumTapTarget()
                    }
                }
            }
        }
        .sheet(isPresented: $showingPDF) {
            if let pdfURL, let game {
                GameSummaryPDFPreview(url: pdfURL,
                                      shareTitle: GameSummaryPDF.title(for: game,
                                                                       teamName: teamName))
            }
        }
        .onChange(of: game?.events.count) { _, _ in regeneratePDF() }
        .onChange(of: game?.lifecycle) { _, _ in regeneratePDF() }
        .task { regeneratePDF() }
        .refreshable { await refresh() }
        .onChange(of: game?.events.count) { _, _ in flashNewestScore() }
        // Seed the baseline as soon as a game is on screen, so its first new
        // basket flashes rather than being taken for the baseline.
        .onAppear { flashNewestScore() }
        .onChange(of: gameID) { _, _ in flashNewestScore() }
        .task(id: game?.lifecycle) {
            // Only poll a game actually in progress; a finished game can't
            // change, and polling it would be pure battery cost.
            guard game?.lifecycle == .inProgress else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: livePollInterval)
                guard !Task.isCancelled else { return }
                await refresh()
            }
        }
    }

    /// Banner the newest basket that wasn't there before.
    private func flashNewestScore() {
        guard let game else { return }
        let ids = Set(game.events.map(\.id))

        // First look at this game establishes the baseline silently.
        guard let seen = seenEventIDs, seenGameID == game.id else {
            seenEventIDs = ids
            seenGameID = game.id
            return
        }
        seenEventIDs = ids

        guard let event = game.events.last(where: { !seen.contains($0.id) }),
              event.type.points > 0,
              let player = roster.first(where: { $0.id == event.playerID }) else { return }

        flash = ScoreFlash(id: event.id,
                           playerName: player.firstName,
                           jerseyNumber: player.number,
                           label: event.type.scoreLogLabel,
                           teamScore: game.ourScore,
                           opponentScore: game.opponentScore)
    }

    /// Renders from the followed team's own roster — never `store.team`, which
    /// is a different team entirely.
    private func regeneratePDF() {
        guard let game, game.lifecycle == .complete else {
            pdfURL = nil
            return
        }
        pdfURL = GameSummaryPDF.render(game: game, teamName: teamName, roster: roster,
                                       kit: followed?.team.kitColor ?? .blue)
    }

    private func refresh() async {
        if followed?.isOwnFromICloud == true {
            try? await store.refreshICloudTeams()
            return
        }
        guard sharing.isAvailable else { return }
        guard let teams = try? await sharing.fetchFollowedTeams() else { return }
        // Don't wipe a good cache on a transient failure returning nothing.
        if !teams.isEmpty { await store.applyFollowedTeams(teams) }
    }

    /// The "live now" marker, in the shape everything else uses: a green dot
    /// and the word LIVE.
    ///
    /// Two things stop the convention breaking on a team's own colour. The dot
    /// carries a ring, so it still reads as a dot when the band behind it is
    /// **green** — one of the nine kit colours, where a bare green dot would
    /// vanish. And the pair sits on a wash of the band's foreground colour,
    /// which separates the badge from any kit without needing a colour of its
    /// own.
    private var liveBadge: some View {
        let kit = followed?.team.kitColor ?? .blue
        return HStack(spacing: 5) {
            Circle()
                .fill(Color(.systemGreen))
                .overlay(Circle().strokeBorder(kit.onSwatch.opacity(0.7), lineWidth: 1))
                .frame(width: liveDotSize, height: liveDotSize)
                // Pulsing opacity rather than scale: a dot that changes size
                // nudges the text beside it.
                .opacity(livePulse ? 0.35 : 1)
                .animation(reduceMotion ? nil
                           : .easeInOut(duration: 0.9).repeatForever(autoreverses: true),
                           value: livePulse)
            Text("LIVE")
                .font(.caption2.weight(.heavy))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Capsule().fill(kit.onSwatch.opacity(0.16)))
        .onAppear { livePulse = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Live now")
    }

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var width: CGFloat = 0

    /// Two columns on a wide iPad (#232): the score and the box score on the
    /// left, the Score Log running down the right.
    private func isWide(_ game: Game) -> Bool {
        sizeClass == .regular && width >= 880 && !game.events.isEmpty
    }

    private func content(for game: Game) -> some View {
        Group {
            if isWide(game) {
                HStack(spacing: 0) {
                    List {
                        headerSections(game)
                        statsSections(game)
                    }
                    // The box score gets the larger share: an even split left
                    // its six columns squeezed together and names cut short,
                    // while the Score Log beside it had room to spare.
                    // A list leaves no margin on the edge it shares with the
                    // other, so without these the two columns' cards touched.
                    .contentMargins(.trailing, ColumnGap.half, for: .scrollContent)
                    .frame(width: min(580, width * 0.56))
                    List { logSection(game) }
                        .contentMargins(.leading, ColumnGap.half, for: .scrollContent)
                }
            } else {
                List {
                    headerSections(game)
                    logSection(game)
                    statsSections(game)
                }
                .readableWidth(ReadableWidth.boxScore)
            }
        }
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
    }

    @ViewBuilder
    private func headerSections(_ game: Game) -> some View {
        Section {
            GameHeaderCard(game: game, ourName: teamName,
                           kit: followed?.team.kitColor ?? .blue) {
                Label {
                    Text("Following").font(.subheadline.weight(.semibold))
                } icon: {
                    Image(systemName: "binoculars.fill").font(.caption)
                }
            } trailing: {
                // The owner's band carries the date here; a follower's
                // carried nothing, so a finished game showed *no* day
                // anywhere on the screen — the caption under the badge
                // only names a date for a game that hasn't tipped off
                // yet (#203).
                //
                // A live game keeps the pill instead and loses nothing:
                // it's being played now, so the date is today.
                if game.lifecycle == .inProgress {
                    liveBadge
                } else if game.lifecycle == .complete {
                    Text(game.date.gameDayShort)
                        .font(.subheadline.weight(.semibold))
                }
            }
        }

        // Nothing else on the screen for a game that hasn't tipped off, and
        // a blank page reads as a failure to load rather than as "not yet".
        if game.lifecycle == .scheduled {
            Section {
                Text("Scores and stats appear here once the game starts.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
        }
    }

    @ViewBuilder
    private func logSection(_ game: Game) -> some View {
        // Log first, oldest at the top like everywhere else (the scoring
        // screen and the PDF). It used to run newest-first here, and a log
        // that reads the other way on one screen reads as out of order.
        if !game.events.isEmpty {
            Section {
                EventLogView(game: .constant(game),
                             players: roster,
                             isEditable: false,
                             teamName: teamName,
                             persist: { _ in })
            } header: {
                Text("Score Log")
            }
        }
    }

    @ViewBuilder
    private func statsSections(_ game: Game) -> some View {
        // A game that hasn't tipped off would otherwise get a full roster of
        // zeros, contradicting the card above it.
        if game.lifecycle != .scheduled, !stats.isEmpty {
            Section {
                PlayerStatsTable(stats: stats, didNotPlay: game.didNotPlay(from: roster))
            } header: {
                Text("Player Stats")
            } footer: {
                // A follower is the *most* likely reader to need this:
                // they never see the scoring screen the numbers come from
                // (#205).
                Text("2s / 3s are baskets made. FT is made/attempted.")
            }
        }

        if !game.periodBreakdown().isEmpty {
            Section("By Period") {
                PeriodBreakdownGrid(game: game, ourName: teamName)
            }
        }

        // Where it was played and in which league or tournament — the owner's
        // summary has always shown these; a follower's screen never did.
        if !game.league.isEmpty || !game.location.isEmpty {
            Section("Details") {
                if !game.league.isEmpty { LabeledContent("League", value: game.league) }
                if !game.location.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        LabeledContent("Location", value: game.location)
                        if !game.locationAddress.isEmpty {
                            Text(game.locationAddress).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }

        // The tracker's note on the game. It was always being published —
        // a game goes over the wire as one encoded blob, so `notes` has
        // been sitting on every follower's device all along with no screen
        // to show it. That was an oversight rather than a decision: this
        // view's own doc comment claims it shows everything the owner's
        // Game Summary does.
        //
        // Last, below the numbers: a follower opens this for the score,
        // and the note is colour rather than the thing they came for.
        if !game.notes.isEmpty {
            Section {
                Text(game.notes)
            } header: {
                // Say whose words these are. The follower's *list* carries
                // "Shared by Jean (Nicky's mom)" in the navigation
                // subtitle, but that's two screens away by the time anyone
                // reads a note — and an unattributed opinion about a game
                // reads oddly on a screen that's otherwise all numbers.
                //
                // Degrades to plain "Notes" when the owner hasn't set a
                // name (it's optional, and #166 only prompts for it).
                if let owner = followed?.team.ownerDisplayName, !owner.isEmpty {
                    Text("Notes from \(owner)")
                } else {
                    Text("Notes")
                }
            }
        }
    }
}
