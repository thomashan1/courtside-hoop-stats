import SwiftUI

/// Shared read-only stat panels (issue #8).
///
/// These are the single implementation of the score card, the player-stats
/// table and the by-period score grid, reused across the post-game **Summary**,
/// the **Live Scoring** screen, a follower's read-only detail, and while
/// **editing** a finished game — so the numbers look identical everywhere and
/// there's one place to change them.

// MARK: - Score card

/// The score panel at the top of a game screen: both teams, their scores, and
/// where the game is up to. Shared by the owner's **Game Summary** and a
/// follower's read-only detail — the follower's screen used to carry Live
/// Scoring's navy banner, which is tuned for reading at ten feet in a gym
/// rather than for a phone in your hand.
///
/// State-aware rather than final-score-only, because a follower opens games at
/// every stage: a scheduled game drawn as a final score reads as a 0–0 tie that
/// has already been played.
struct GameScoreCard: View {
    let game: Game
    /// Whose team this is — the active team, or the followed one. Passed in
    /// rather than read from the store: a follower is looking at someone else's.
    let ourName: String

    /// Score digits scale with Dynamic Type (capped so they can't overflow the
    /// row), matching the live scoreboard's behavior (issue #12).
    @ScaledMetric(relativeTo: .largeTitle) private var scoreSize: CGFloat = 36

    /// A game that hasn't tipped off has no score — nothing to show, rather than
    /// a pair of zeros that would read as a game played to a scoreless tie.
    private var isScoreless: Bool { game.lifecycle == .scheduled }

    var body: some View {
        HStack {
            teamColumn(name: ourName, score: game.ourScore, highlight: true)
            VStack {
                statusBadge
                Text(caption)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            teamColumn(name: game.opponent.isEmpty ? "Opponent" : game.opponent,
                       score: game.opponentScore,
                       highlight: false)
        }
        .padding(.vertical, 8)
    }

    private func teamColumn(name: String, score: Int, highlight: Bool) -> some View {
        VStack(spacing: 4) {
            Text(name).font(.subheadline).bold().lineLimit(1).minimumScaleFactor(0.6)
            if isScoreless {
                // Small and grey: a placeholder shouldn't carry the visual
                // weight of a score, which at this size reads as a black bar.
                Text("—").font(.title2).foregroundStyle(.tertiary)
            } else {
                Text("\(score)")
                    .font(.system(size: min(scoreSize, 64), weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .foregroundStyle(highlight ? Color.teamAccent : .primary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var statusBadge: some View {
        let (text, color): (String, Color) = {
            switch game.lifecycle {
            case .complete:
                switch game.result {
                case .win:  return ("WIN", .teamAccent)
                case .loss: return ("LOSS", .red)
                case .tie:  return ("TIE", .secondary)
                }
            case .inProgress:
                // The period stands in for the result there isn't one of yet.
                // Pickup games have no periods, so they say they're live.
                return (game.periodFormat == .pickup
                        ? "LIVE"
                        : game.periodFormat.periodLabel(game.currentPeriod),
                        .teamAccent)
            case .scheduled:
                return ("SCHEDULED", .secondary)
            }
        }()
        return StatusBadge(text: text, color: color)
    }

    /// Under the badge, saying what the scores mean — for a game not yet
    /// played, when it tips off is more use than restating "scheduled".
    ///
    /// The day is on its own line above the time. A follower's band says
    /// "Following" where the owner's says the date, so this caption is the
    /// **only** place a follower can see *when* an upcoming game is — and a
    /// bare "2:45 PM" doesn't say which day. It wraps rather than running on
    /// because this column is the narrow one between the two teams.
    private var caption: String {
        switch game.lifecycle {
        case .complete:   return "Final"
        case .inProgress: return "In Progress"
        case .scheduled:
            return "\(game.date.gameDayShort)\n\(game.date.formatted(date: .omitted, time: .shortened))"
        }
    }
}

/// A game's header: a band in the team's colour above the shared score card.
///
/// One implementation for both sides. The owner's finished game and a
/// follower's live one show the same thing and must keep looking like it —
/// they had drifted into two copies of the band before this existed, each with
/// its own padding, background and contrast handling.
///
/// Only the band's **contents** differ, because only they should: a follower
/// gets "Following" and a live indicator, the owner gets the date and the kit
/// they wore. Everything structural — the colour, the readable foreground, the
/// inset onto the card — lives here.
struct GameHeaderCard<Leading: View, Trailing: View>: View {
    let game: Game
    /// Whose team this is: the active team, or the followed one.
    let ourName: String
    /// The team's kit colour. Drives the band and, via `onSwatch`, its text.
    let kit: JerseyColor
    /// The band's two halves, given separately so the card can re-arrange them.
    @ViewBuilder var leading: Leading
    @ViewBuilder var trailing: Trailing

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            // Side by side when they fit, stacked when they don't. At large
            // Dynamic Type the date alone wraps to two lines and shoulders the
            // right-hand label off the edge; `ViewThatFits` gives each half a
            // full line instead of letting them fight over one.
            // Side by side normally, stacked from xxxLarge upwards.
            //
            // Switched on the type size rather than left to `ViewThatFits`:
            // a wrapping `Text` always reports that it fits — it just gets
            // taller — so `ViewThatFits` never reached the second candidate and
            // the two halves squeezed into one row, each wrapping to three
            // lines. `.lineLimit(1)` on the candidate didn't change that
            // either.
            //
            // The threshold is **xxxLarge, not `isAccessibilitySize`**: xxxLarge
            // is the top of iOS's ordinary text slider, reachable without
            // turning on Larger Accessibility Sizes at all. Gating on
            // accessibility sizes missed every user of the normal slider — which
            // is how this shipped looking unfixed.
            Group {
                if typeSize >= .xxxLarge {
                    VStack(alignment: .leading, spacing: 4) {
                        leading
                        trailing
                    }
                } else {
                    HStack(spacing: 8) {
                        leading
                        Spacer(minLength: 8)
                        trailing
                    }
                }
            }
            .foregroundStyle(kit.onSwatch)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(kit.swatch)

            // Scores stay on the solid card: content is legible before it's
            // decorative, and a score on a coloured field is harder to read
            // than one on white.
            GameScoreCard(game: game, ourName: ourName)
                .padding(.horizontal, 4)
        }
        .listRowInsets(EdgeInsets())
    }
}

// MARK: - Player stats table

/// A horizontally-scrollable per-player stat table. At large Dynamic Type the
/// columns grow and the table scrolls sideways instead of clipping the numbers
/// or squeezing the player name (issue #12). `Grid` keeps header and rows
/// column-aligned.
///
/// The spacing and name width are deliberately tight. Scrolling only rescues
/// a column someone knows to look for: iOS shows a horizontal scroll
/// indicator while scrolling, never at rest, so anything past the right edge
/// isn't merely out of view, it's invisible. AST was added, screenshotted and
/// off the edge here at the default text size. Count the width before adding
/// a column.
///
/// **FT sits last**, after AST, for the same reason. `1/1 (100%)` is three
/// times the width of any other value, so wherever it sits it pushes
/// everything to its right off the edge — and it's the least urgent number on
/// the table mid-game. Last, it's the thing that degrades: the narrow
/// counting stats all stay visible and a squeeze clips `(100%)` rather than a
/// whole column. It also stops a short `0/0` leaving a ragged gap mid-table,
/// since the column is as wide as its widest value either way.
///
/// The live Stats panel is narrower than the Game Summary's row — it's the
/// container to check a column against, not the Summary.
///
/// **REB (#174) is the seventh column**, inserted before FT so FT stays last.
/// That was the last of the slack at the default text size — verified against
/// the live Stats panel, not just the Summary. Anything further needs a column
/// removed, not added.
struct PlayerStatsTable: View {
    let stats: [PlayerStats]
    /// Players who sat the game out, listed below the scorers as **DNP**
    /// instead of being dropped — a roster that silently loses people reads as
    /// a bug, and zeroes would wrongly say "played, didn't score".
    var didNotPlay: [Player] = []

    /// A stat that recedes when the player did none of it.
    ///
    /// A youth roster has several players with nothing in most columns, and a
    /// wall of identical `0`s buries the two or three who carried the game.
    /// Greying the zeros lets the scorers shape the table.
    ///
    /// Deliberately *not* a dash. `—` already means "no data" here — MIN for a
    /// player with no lineup history — and the DNP row exists precisely to keep
    /// "played, didn't score" distinct from "wasn't there". A zero drawn as a
    /// dash collapses both of those into one glyph.
    private func cell(_ text: String, isNothing: Bool, bold: Bool = false) -> some View {
        Text(text)
            .bold(bold)
            .foregroundStyle(isNothing ? AnyShapeStyle(.tertiary) : AnyShapeStyle(.primary))
            // Never narrower than the number: an equal share truncated FT's
            // "5/8" to "5/…" on a phone. Too wide for the screen and the
            // table scrolls instead, which beats a number nobody can read.
            .fixedSize()
            // Flexible so the columns share whatever width the table is given.
            // Without it the grid keeps its ideal width and the whole table
            // huddles at the left of a wide screen (#216).
            .frame(maxWidth: .infinity)
    }

    /// Whether anyone in this game has a rebound.
    ///
    /// Rebounds are hard to catch while scoring live, so a column of zeroes is
    /// the common case — and it costs width in a table that already had to move
    /// FT% to the PDF to fit. Worse, it reads as "nobody got a rebound" rather
    /// than "nobody recorded one" (#187).
    ///
    /// A live game gains the column the moment the first one is tapped, which
    /// is right: the table describes what's been recorded.
    private var showsRebounds: Bool {
        stats.contains { $0.rebounds > 0 }
    }

    /// Stat columns after the player name — what the DNP row has to span.
    private var statColumnCount: Int {
        showsRebounds ? 6 : 5
    }

    /// The table's own width, measured — see `StatsColumns`.
    @State private var width: CGFloat = 0

    var body: some View {
        WidthFillingTable {
            Grid(alignment: .leading, horizontalSpacing: StatsColumns.spacing(in: width),
                 verticalSpacing: 10) {
                GridRow {
                    Text("Player").frame(minWidth: 100, alignment: .leading)
                    // Never "P…": a header is as wide as its label, the same
                    // rule as the numbers under it.
                    Text("PTS").fixedSize().frame(maxWidth: .infinity)
                    // "2s"/"3s", not "2P"/"3P": these are shots **made**, and
                    // beside FT's "5/6" the bare integers were being read as
                    // attempts — the wrong guess, which is worse than an
                    // ambiguous one (#205). "2PM"/"3PM" is the conventional
                    // fix, but it's a character wider on two columns and this
                    // table has no width to give (UI_GUIDELINES §9).
                    Text("2s").fixedSize().frame(maxWidth: .infinity)
                    Text("3s").fixedSize().frame(maxWidth: .infinity)
                    Text("AST").fixedSize().frame(maxWidth: .infinity)
                    if showsRebounds { Text("REB").fixedSize().frame(maxWidth: .infinity) }
                    // Last on purpose — see the note above.
                    Text("FT").fixedSize().frame(maxWidth: .infinity)
                }
                .font(.caption).bold()
                .foregroundStyle(.secondary)

                ForEach(stats) { stat in
                    GridRow {
                        HStack(spacing: 8) {
                            JerseyBadge(number: stat.player.number, size: 26)
                            Text(stat.player.firstName).lineLimit(1)
                        }
                        // Where there's room (the iPad), the name keeps its
                        // full width and the stat columns share what's left;
                        // flexible stat cells used to cut it to "Nichol…". A
                        // narrow phone still truncates rather than push FT
                        // off the edge.
                        .fixedSize(horizontal: StatsColumns.isRoomy(width), vertical: false)
                        .frame(minWidth: 100, alignment: .leading)
                        cell("\(stat.points)", isNothing: stat.points == 0, bold: true)
                        cell("\(stat.twoPointers)", isNothing: stat.twoPointers == 0)
                        cell("\(stat.threePointers)", isNothing: stat.threePointers == 0)
                        cell("\(stat.assists)", isNothing: stat.assists == 0)
                        if showsRebounds {
                            cell("\(stat.rebounds)", isNothing: stat.rebounds == 0)
                        }
                        // Only "no attempts" recedes. `0/1 (0%)` is a real
                        // trip to the line and reads as such.
                        cell(stat.freeThrowDisplay, isNothing: stat.ftAttempts == 0)
                    }
                    .font(.subheadline)
                    .monospacedDigit()
                }

                // Below the scorers: they contributed nothing to the numbers
                // above, so listing them among them would imply otherwise.
                ForEach(didNotPlay) { player in
                    GridRow {
                        HStack(spacing: 8) {
                            JerseyBadge(number: player.number, size: 26)
                            Text(player.firstName).lineLimit(1)
                        }
                        .fixedSize(horizontal: StatsColumns.isRoomy(width), vertical: false)
                        .frame(minWidth: 100, alignment: .leading)
                        Text("DNP")
                            .gridCellColumns(statColumnCount)
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 2)
            // Matches the inset the Score Log's row cards apply, so the jersey
            // bubbles in both sections line up down the Game Summary instead of
            // sitting 10pt apart.
            .padding(.horizontal, 10)
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width = $0 }
    }
}

/// Column spacing for the stats tables.
///
/// At 12pt a narrow phone (iPhone 17e) ran the last column off the edge —
/// GP on the season table, the headers truncated to "P…" on a game's. A
/// column past the edge is invisible (§9), so a narrow table closes the
/// gaps instead. Wider phones, the iPad and the store screenshots keep 12.
enum StatsColumns {
    static func spacing(in width: CGFloat) -> CGFloat {
        isRoomy(width) ? 12 : 6
    }

    /// Wide enough for names never to be cut short.
    static func isRoomy(_ width: CGFloat) -> Bool {
        !(width > 0 && width < 380)
    }
}

// MARK: - By-period score grid

/// The read-only period-by-period score grid — a **cumulative** running
/// linescore (score at the end of each period; the last row is the final).
/// Our column is derived from events; the opponent column from the recorded
/// running totals. Display-only.
struct PeriodBreakdownGrid: View {
    let game: Game
    let ourName: String

    /// The period-label column. Scaled, because the labels aren't all "Q1":
    /// a pickup game's period is labelled **"Game"**, which is already tight in
    /// 44pt at default text size and truncates outright at accessibility sizes.
    @ScaledMetric private var labelColumn: CGFloat = 44

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("").frame(width: labelColumn, alignment: .leading)
                Text(ourName).font(.caption).bold().frame(maxWidth: .infinity)
                Text(game.opponent).font(.caption).bold().frame(maxWidth: .infinity)
            }
            .foregroundStyle(.secondary)

            ForEach(game.periodBreakdownCumulative(), id: \.period) { row in
                HStack {
                    Text(game.periodFormat.periodLabel(row.period))
                        .font(.subheadline).bold()
                        .frame(width: labelColumn, alignment: .leading)
                    Text("\(row.our)")
                        .monospacedDigit()
                        .frame(maxWidth: .infinity)
                    Text("\(row.opponent)")
                        .monospacedDigit()
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

/// Lets a table fill the width it's given while still scrolling when it can't.
///
/// A `Grid` inside a horizontal `ScrollView` is sized to its **ideal** width,
/// so it never grows into the space beside it — the columns bunch at the left
/// with the rest of the screen empty, which is most obvious in landscape and
/// on a wide phone. Giving the grid a `minWidth` of whatever the scroll view
/// was offered spreads it across the full width, and because it's a *minimum*,
/// content that genuinely needs more room still scrolls (#216).
struct WidthFillingTable<Content: View>: View {
    @ViewBuilder var content: Content

    @State private var available: CGFloat = 0

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            content
                .frame(minWidth: available, alignment: .leading)
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { available = $0 }
    }
}

/// The space between two side-by-side lists on a wide iPad: each list gives
/// half on the edge it shares with the other.
enum ColumnGap {
    static let half: CGFloat = 12
}
