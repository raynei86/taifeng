import std/options
import nimblechess
from nimblechess/engine/uci import nextToken

import pst

const PieceValues = [
  Pawn: 100,
  Knight: 350,
  Bishop: 400,
  Rook: 500,
  Queen: 900,
  King: 72742
]

func evaluate(board: Board): int =
  for color in Color:
    let sign = if color == White: 1 else: -1
    for (square, piece) in board.pieceMap(board.occupiedCo[color]):
      let index = if color == White: square.ord else: 63 - square.ord # Need to flip board for black
      result += sign * (PieceValues[piece.pieceType] +
                            AllPST[piece.pieceType][index])
      
  if board.turn == White: result else: -result

func negamax(board: var Board, depth: int): float =
  if depth == 0 or board.isGameOver:
    return float(evaluate(board))

  result = NegInf
  for move in board.legalMoves:
    board.push(move)
    let score = -negamax(board, depth - 1)
    discard board.pop()
    if score > result:
      result = score

func searchRoot(board: Board, depth: int): tuple[move: Option[Move], score: float] =
  var work = board # Copy so the function can take const board

  result.score = NegInf
  for move in work.legalMoves:
    work.push(move)
    let score = -negamax(work, depth - 1)
    discard work.pop()
    if score > result.score:
      result.score = score
      result.move = some(move)

proc main() =
  var board = initBoard()
  var line: string

  while stdin.readLine(line):
    let (command, args) = nextToken(line)
    case command
    of "uci":
      stdout.writeLine("id name taifeng")
      stdout.writeLine("id author Raynei")
      stdout.writeLine("uciok")
    of "isready":
      stdout.writeLine("readyok")
    of "go":
      let res = searchRoot(board, 3)
      if res.move.isSome:
        stdout.writeLine("bestmove " & uci(res.move.get()))
      else:
        stdout.writeLine("bestmove 0000")
    of "quit":
      break;
    else:
      discard

when isMainModule:
  main()
