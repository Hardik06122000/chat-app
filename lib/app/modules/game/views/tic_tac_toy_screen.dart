import 'dart:async';
import 'dart:math';
import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:flutter/material.dart';

class Bot {
  Random _random = Random();

  Future<int> makeMove(List<int> player1, List<int> player2) async {
    await Future.delayed(Duration(milliseconds: 500));

    List<int> availableMoves = List.generate(9, (index) => index)
        .where((move) => !player1.contains(move) && !player2.contains(move))
        .toList();

    int? winningMove = findWinningMove(player2, player1, availableMoves);
    if (winningMove != null) return winningMove;

    int? blockingMove = findWinningMove(player1, player2, availableMoves);
    if (blockingMove != null) return blockingMove;

    if (availableMoves.contains(4)) return 4;

    List<int> corners = [0, 2, 6, 8];
    List<int> availableCorners = corners
        .where((corner) => availableMoves.contains(corner))
        .toList();
    if (availableCorners.isNotEmpty)
      return availableCorners[_random.nextInt(availableCorners.length)];

    List<int> sides = [1, 3, 5, 7];
    List<int> availableSides = sides
        .where((side) => availableMoves.contains(side))
        .toList();
    if (availableSides.isNotEmpty)
      return availableSides[_random.nextInt(availableSides.length)];

    return availableMoves[_random.nextInt(availableMoves.length)];
  }

  int? findWinningMove(
    List<int> currentPlayer,
    List<int> opponent,
    List<int> availableMoves,
  ) {
    for (int move in availableMoves) {
      List<int> tempMoves = List.from(currentPlayer)..add(move);
      if (isWinningCombo(tempMoves)) {
        return move;
      }
    }
    return null;
  }

  bool isWinningCombo(List<int> playerMoves) {
    List<List<int>> winningCombinations = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (var combo in winningCombinations) {
      if (combo.every((element) => playerMoves.contains(element))) {
        return true;
      }
    }
    return false;
  }
}

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({Key? key}) : super(key: key);

  @override
  _TicTacToeScreenState createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<int> player1 = [];
  List<int> player2 = [];
  bool playerTurn = true;
  bool gameOver = false;

  Bot bot = Bot();

  List<List<int>> winningCombinations = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  void onClick(int index) {
    if (gameOver || player1.contains(index) || player2.contains(index)) return;

    setState(() {
      if (playerTurn) {
        if (player1.length == 3) player1.removeAt(0);
        player1.add(index);
      } else {
        if (player2.length == 3) player2.removeAt(0);
        player2.add(index);
      }
      playerTurn = !playerTurn;
      checkWinner();
    });

    if (!gameOver && !playerTurn) {
      bot.makeMove(player1, player2).then((botMove) {
        if (!player1.contains(botMove) && !player2.contains(botMove)) {
          onClick(botMove);
        }
      });
    }
  }

  void checkWinner() {
    for (var combo in winningCombinations) {
      if (combo.every((element) => player1.contains(element))) {
        gameOver = true;
        showResultDialog("You Win!");
        return;
      } else if (combo.every((element) => player2.contains(element))) {
        gameOver = true;
        showResultDialog("Bot Wins!");
        return;
      }
    }
  }

  void showResultDialog(String winner) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(winner),
        content: Text(""),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              resetGame();
            },
            child: Text("Play Again"),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void resetGame() {
    setState(() {
      player1.clear();
      player2.clear();
      playerTurn = true;
      gameOver = false;
    });
  }

  String getMark(int index) {
    if (player1.contains(index)) return "X";
    if (player2.contains(index)) return "O";
    return "";
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        automaticallyImplyLeading: false,
        title: Text("Tic Tac Toe", style: TextStyle(color: AppColor.white)),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          width: size.width * 0.9,
          height: size.width * 0.9,
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => onClick(index),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                    color: Colors.grey.shade200,
                  ),
                  child: Text(
                    getMark(index),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: getMark(index) == "X"
                          ? Colors.blue
                          : Colors.redAccent,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
