package org.lichess.mobileV2.widgets

import android.content.res.AssetManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF

/** Draws the board with the hands on both sides of it, as seen by the side to move. */
class ShogiDiagram(private val assets: AssetManager) {

  companion object {
    /** The size of a square, by its width. */
    private const val SQUARE_ASPECT_RATIO = 12f / 11f

    /** The width of the diagram, in squares: the board, and a hand and a small gap on each side. */
    private const val WIDTH_IN_SQUARES = ShogiPosition.SIZE + 2 * 1.2f

    private const val HEIGHT_IN_SQUARES = ShogiPosition.SIZE * SQUARE_ASPECT_RATIO

    private const val PIECES_PATH =
      "flutter_assets/packages/shogiground/assets/piece_sets/standard/ryoko_1kanji"

    private val HAND_ROLES = listOf("R", "B", "G", "S", "N", "L", "P")

    private val IMAGE_NAMES = mapOf(
      "P" to "pawn",
      "L" to "lance",
      "N" to "knight",
      "S" to "silver",
      "G" to "gold",
      "B" to "bishop",
      "R" to "rook",
      "K" to "king",
      "+P" to "tokin",
      "+L" to "promotedlance",
      "+N" to "promotedknight",
      "+S" to "promotedsilver",
      "+B" to "horse",
      "+R" to "dragon",
    )
  }

  private val boardPaint = Paint().apply { color = Color.parseColor("#E0B060") }
  private val lastMovePaint = Paint().apply { color = Color.parseColor("#809CC700") }
  private val imagePaint = Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG)

  /** Draws [position] as large as it fits in the given size. The text has the color [textColor]. */
  fun draw(position: ShogiPosition, maxWidth: Float, maxHeight: Float, textColor: Int): Bitmap {
    val squareWidth =
      maxOf(minOf(maxWidth / WIDTH_IN_SQUARES, maxHeight / HEIGHT_IN_SQUARES), 1f)
    val squareHeight = squareWidth * SQUARE_ASPECT_RATIO
    val width = squareWidth * WIDTH_IN_SQUARES
    val height = squareWidth * HEIGHT_IN_SQUARES
    val boardLeft = (width - ShogiPosition.SIZE * squareWidth) / 2
    val boardRight = width - boardLeft
    val pov = position.sideToMove

    val bitmap = Bitmap.createBitmap(width.toInt(), height.toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    canvas.drawRect(boardLeft, 0f, boardRight, height, boardPaint)

    /** The square at a [column] from the left and a [row] from the top, which can be a fraction. */
    fun squareRect(column: Float, row: Float) = RectF(
      boardLeft + column * squareWidth,
      row * squareHeight,
      boardLeft + (column + 1) * squareWidth,
      (row + 1) * squareHeight,
    )

    fun squareRect(square: ShogiSquare) =
      if (pov == ShogiSide.SENTE) {
        squareRect((ShogiPosition.SIZE - square.file).toFloat(), (square.rank - 1).toFloat())
      } else {
        squareRect((square.file - 1).toFloat(), (ShogiPosition.SIZE - square.rank).toFloat())
      }

    for (square in position.lastMove) canvas.drawRect(squareRect(square), lastMovePaint)
    drawGrid(canvas, boardLeft, squareWidth, squareHeight)

    val images = mutableMapOf<ShogiPiece, Bitmap>()
    fun drawPiece(piece: ShogiPiece, rect: RectF) {
      val image = images.getOrPut(piece) { loadImage(piece, facingUp = piece.side == pov) }
      canvas.drawBitmap(image, null, rect, imagePaint)
    }

    for ((square, piece) in position.board) drawPiece(piece, squareRect(square))

    val countPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
      color = textColor
      textSize = squareWidth * 0.5f
      textAlign = Paint.Align.CENTER
    }
    // The hand of the player is next to the lower right corner of the board, with the pawns at the
    // bottom. That of the opponent is opposite.
    for (side in ShogiSide.entries) {
      val pieces = HAND_ROLES.map { ShogiPiece(side, it) }.filter { it in position.hands }
      pieces.forEachIndexed { index, piece ->
        val rowFromPlayer = (pieces.size - 1 - index) * 1.25f
        val rect =
          if (side == pov) squareRect(9.2f, 8f - rowFromPlayer - 0.25f)
          else squareRect(-1.2f, rowFromPlayer)
        drawPiece(piece, rect)
        val count = position.hands.getValue(piece)
        if (count > 1) {
          canvas.drawText(
            "$count",
            rect.centerX(),
            rect.bottom + squareHeight * 0.18f,
            countPaint,
          )
        }
      }
    }
    images.values.forEach { it.recycle() }
    return bitmap
  }

  private fun drawGrid(canvas: Canvas, left: Float, squareWidth: Float, squareHeight: Float) {
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
      color = Color.BLACK
      strokeWidth = squareWidth * 0.03f
    }
    val right = left + ShogiPosition.SIZE * squareWidth
    val bottom = ShogiPosition.SIZE * squareHeight
    // The outer lines are drawn inside the board.
    val inset = paint.strokeWidth / 2
    for (i in 0..ShogiPosition.SIZE) {
      val x = (left + i * squareWidth).coerceIn(left + inset, right - inset)
      val y = (i * squareHeight).coerceIn(inset, bottom - inset)
      canvas.drawLine(x, 0f, x, bottom, paint)
      canvas.drawLine(left, y, right, y, paint)
    }
    for (column in listOf(3, 6)) {
      for (row in listOf(3, 6)) {
        canvas.drawCircle(left + column * squareWidth, row * squareHeight, squareWidth * 0.08f, paint)
      }
    }
  }

  private fun loadImage(piece: ShogiPiece, facingUp: Boolean): Bitmap {
    val direction = if (facingUp) "up" else "down"
    val name =
      if (piece == ShogiPiece(ShogiSide.SENTE, "K")) "tama" else IMAGE_NAMES.getValue(piece.role)
    return assets.open("$PIECES_PATH/${direction}_$name.webp").use {
      requireNotNull(BitmapFactory.decodeStream(it)) { "Not an image: $name" }
    }
  }
}
