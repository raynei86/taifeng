import nimblechess

import pst

const PieceValues = [
  Pawn: 100,
  Knight: 350,
  Bishop: 400,
  Rook: 500,
  Queen: 900,
  King: 72742
]

proc evaluate(board: Board): int =
  for color in Color:
    let sign = if color == White: 1 else: -1
    for (square, piece) in board.pieceMap(board.occupiedCo[color]):
      let index = if color == White: square.ord else: 63 - square.ord # Need to flip board for black
      result += sign * (PieceValues[piece.pieceType] +
                            AllPST[piece.pieceType][index])
      
  if board.turn == White: result else: -result
