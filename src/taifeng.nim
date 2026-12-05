import std/[options, strutils]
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

const OrderValues = [
  Pawn: 100,
  Knight: 350,
  Bishop: 400,
  Rook: 500,
  Queen: 900,
  King: 0
]

func scoreMove(board: Board, move: Move): int =
  if board.isCapture(move):
    let victim = if board.isEnpassant(move): Pawn
                 else:
                   let v = board.pieceTypeAt(move.toSquare)
                   if v.isSome: v.get else: Pawn
    let a = board.pieceTypeAt(move.fromSquare)
    let attacker = if a.isSome: a.get else: PieceType.Pawn
    result = OrderValues[victim] * 10 - OrderValues[attacker]

  if move.promotion.isSome:
    result += 5000 + OrderValues[move.promotion.get] # We like promotions

func orderedMoves(board: Board): seq[Move] =
  var scores: seq[int] = @[]
  result = newSeqOfCap[Move](64)
  for move in board.legalMoves:
    let s = scoreMove(board, move)
    var i = result.len
    while i > 0 and scores[i - 1] < s: dec i
    result.insert(move, i); scores.insert(s, i)

func evaluate(board: Board): int =
  for color in Color:
    let sign = if color == White: 1 else: -1
    for (square, piece) in board.pieceMap(board.occupiedCo[color]):
      let index = if color == White:
                    square.squareFlipVertical.ord
                  else: square.ord

      result += sign * (PieceValues[piece.pieceType] +
                            AllPST[piece.pieceType][index])

  if board.turn == White: result else: -result

func negamax(board: var Board, depth: int, ply: int, alpha = NegInf, beta = Inf): float =
  if board.isCheckmate:
    return float(-1_000_000 + ply)
  if board.isStalemate or board.isInsufficientMaterial:
    return 0.0
  if depth == 0:
    return float(evaluate(board))

  var alpha = alpha
  result = NegInf

  for move in board.orderedMoves():
    board.push(move)
    let score = -negamax(board, depth - 1, ply + 1, -beta, -alpha)
    discard board.pop()

    if score > result:
      result = score
    if score > alpha:
      alpha = score
    if alpha >= beta:
      break

func searchRoot(board: Board, depth: int): tuple[move: Option[Move], score: float] =
  var work = board # Copy so the function can take const board
  var alpha = NegInf
  result.score = NegInf

  result.score = NegInf
  for move in work.orderedMoves():
    work.push(move)
    let score = -negamax(work, depth - 1, 1, NegInf, -alpha)
    discard work.pop()

    if score > result.score:
      result.score = score
      result.move = some(move)
    if score > alpha:
      alpha = score

func applyMoves(board: var Board, moves: string) =
  var rest = moves
  while rest.len > 0:
    let (token, after) = nextToken(rest)
    rest = after
    if token.len == 0:
      break
    let pushed = board.pushUci(token)
    if pushed.isErr:
      break

func setPosition(board: var Board, args: string) =
  ## Handles `position startpos [moves ...]` and `position fen ... [moves ...]`.
  var rest = args
  let (kind, afterKind) = nextToken(rest)
  rest = afterKind

  if kind == "startpos":
    board = initBoard()
  elif kind == "fen":
    var fenParts: seq[string]
    for _ in 0 ..< 6:
      let (token, after) = nextToken(rest)
      if token.len == 0: break
      fenParts.add(token)
      rest = after
    let parsed = Board.fromFen(fenParts.join(" "))
    if parsed.isErr:
      return
    board = parsed.get
  else:
    return

  let (movesKeyword, afterMoves) = nextToken(rest)
  if movesKeyword == "moves":
    applyMoves(board, afterMoves)

proc send(message: string) =
  stdout.writeLine(message)
  stdout.flushFile()

proc main() =
  var board = initBoard()
  var line: string

  while stdin.readLine(line):
    let (command, args) = nextToken(line)
    case command
    of "uci":
      send("id name taifeng")
      send("id author Raynei")
      send("uciok")
    of "isready":
      send("readyok")
    of "position":
      setPosition(board, args)
    of "go":
      let res = searchRoot(board, 3)
      if res.move.isSome:
        send("bestmove " & res.move.get.uci)
      else:
        send("bestmove 0000")
    of "quit":
      break
    else:
      discard

when isMainModule:
  main()
