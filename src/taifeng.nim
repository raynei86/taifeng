import std/options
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

proc negamax(board: var Board, depth: int): float =
  if depth == 0 or board.isGameOver:
    return float(evaluate(board))

  result = NegInf
  for move in board.legalMoves:
    board.push(move)
    let score = -negamax(board, depth - 1)
    discard board.pop()
    if score > result:
      result = score

proc searchRoot(board: Board, depth: int): tuple[move: Option[Move], score: float] =
  var work = board # Copy so the function can take const board

  result.score = NegInf
  for move in work.legalMoves:
    work.push(move)
    let score = -negamax(work, depth - 1)
    discard work.pop()
    if score > result.score:
      result.score = score
      result.move = some(move)
