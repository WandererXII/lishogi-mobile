package org.lichess.mobileV2.widgets

enum class ShogiSide {
  SENTE, GOTE;

  val opposite get() = if (this == SENTE) GOTE else SENTE
}

/** [role] is the letter of the piece in SFEN, with a plus sign if it is promoted. */
data class ShogiPiece(val side: ShogiSide, val role: String)

/** A file from 1 to 9, from the right for sente, and a rank from 1 to 9, from the top. */
data class ShogiSquare(val file: Int, val rank: Int)

/** A position of standard shogi, with what is needed to draw it. It does not know the rules. */
class ShogiPosition private constructor(
  val board: Map<ShogiSquare, ShogiPiece>,
  val hands: Map<ShogiPiece, Int>,
  val sideToMove: ShogiSide,
  /** The squares of the last move. */
  val lastMove: Set<ShogiSquare>,
) {
  companion object {
    const val SIZE = 9

    /** Reads an SFEN. Throws an [IllegalArgumentException] if it is not one of standard shogi. */
    fun parse(sfen: String): ShogiPosition {
      val fields = sfen.split(" ")
      require(fields.size >= 3) { "Incomplete SFEN: $sfen" }
      return ShogiPosition(
        parseBoard(fields[0]),
        parseHands(fields[2]),
        if (fields[1] == "b") ShogiSide.SENTE else ShogiSide.GOTE,
        emptySet(),
      )
    }

    private fun parseBoard(field: String): Map<ShogiSquare, ShogiPiece> {
      val ranks = field.split("/")
      require(ranks.size == SIZE) { "Not a board of standard shogi: $field" }
      val board = mutableMapOf<ShogiSquare, ShogiPiece>()
      ranks.forEachIndexed { rankIndex, rank ->
        var file = SIZE
        var prefix = ""
        for (char in rank) {
          when {
            char.isDigit() -> file -= char.digitToInt()
            char == '+' -> prefix = "+"
            else -> {
              require(file >= 1) { "Too many squares: $rank" }
              board[ShogiSquare(file, rankIndex + 1)] = parsePiece(char, prefix)
              file--
              prefix = ""
            }
          }
        }
        require(file == 0) { "Wrong number of squares: $rank" }
      }
      return board
    }

    private fun parseHands(field: String): Map<ShogiPiece, Int> {
      val hands = mutableMapOf<ShogiPiece, Int>()
      var count = ""
      for (char in field) {
        when {
          char == '-' -> {}
          char.isDigit() -> count += char
          else -> {
            hands[parsePiece(char)] = count.toIntOrNull() ?: 1
            count = ""
          }
        }
      }
      return hands
    }

    private fun parsePiece(char: Char, prefix: String = "") = ShogiPiece(
      if (char.isUpperCase()) ShogiSide.SENTE else ShogiSide.GOTE,
      prefix + char.uppercaseChar(),
    )

    private fun parseSquare(usi: String) = ShogiSquare(usi[0].digitToInt(), usi[1] - 'a' + 1)
  }

  /** Plays a legal move in USI, like `7g7f`, `2b3c+` or `P*5e`. */
  fun play(usi: String): ShogiPosition {
    val board = board.toMutableMap()
    val hands = hands.toMutableMap()
    val to = parseSquare(usi.substring(2, 4))

    if (usi[1] == '*') {
      val piece = ShogiPiece(sideToMove, usi.substring(0, 1))
      val count = hands.getValue(piece)
      if (count > 1) hands[piece] = count - 1 else hands.remove(piece)
      board[to] = piece
      return ShogiPosition(board, hands, sideToMove.opposite, setOf(to))
    }

    val from = parseSquare(usi.substring(0, 2))
    val piece = requireNotNull(board.remove(from)) { "No piece to move: $usi" }
    board[to]?.let { captured ->
      hands.merge(ShogiPiece(sideToMove, captured.role.removePrefix("+")), 1, Int::plus)
    }
    board[to] = if (usi.endsWith("+")) piece.copy(role = "+${piece.role}") else piece
    return ShogiPosition(board, hands, sideToMove.opposite, setOf(from, to))
  }
}
