// Course: CSC479 Game Technology
// Unit 1: Structure of Games / Formal Elements - players, objectives, rules, outcome
// Tic-tac-toe with a perfect computer opponent using minimax: the rules
// (legal moves, win check) are separate from the players. By default the
// computer plays both sides (always a draw: a solved game, hence little "fun").
// Type "human" as the first input line to play X yourself (cells 1-9).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Linq;

class TicTacToe
{
    static readonly int[][] Lines =
    {
        new[] {0,1,2}, new[] {3,4,5}, new[] {6,7,8},    // rows
        new[] {0,3,6}, new[] {1,4,7}, new[] {2,5,8},    // columns
        new[] {0,4,8}, new[] {2,4,6}                    // diagonals
    };

    static char Winner(char[] b)
    {
        foreach (var l in Lines)
            if (b[l[0]] != ' ' && b[l[0]] == b[l[1]] && b[l[1]] == b[l[2]]) return b[l[0]];
        return b.Contains(' ') ? '?' : 'D';            // '?' = game continues, 'D' = draw
    }

    static int nodes;

    // score from X's point of view: +10 X wins, -10 O wins, 0 draw; depth prefers quicker wins
    static int Minimax(char[] b, bool xToMove, int depth)
    {
        nodes++;
        char w = Winner(b);
        if (w == 'X') return 10 - depth;
        if (w == 'O') return depth - 10;
        if (w == 'D') return 0;
        int best = xToMove ? int.MinValue : int.MaxValue;
        for (int i = 0; i < 9; i++)
        {
            if (b[i] != ' ') continue;
            b[i] = xToMove ? 'X' : 'O';
            int score = Minimax(b, !xToMove, depth + 1);
            b[i] = ' ';                                    // undo the move
            best = xToMove ? Math.Max(best, score) : Math.Min(best, score);
        }
        return best;
    }

    static int BestMove(char[] b, bool xToMove)
    {
        int bestMove = -1, bestScore = xToMove ? int.MinValue : int.MaxValue;
        for (int i = 0; i < 9; i++)
        {
            if (b[i] != ' ') continue;
            b[i] = xToMove ? 'X' : 'O';
            int s = Minimax(b, !xToMove, 1);
            b[i] = ' ';
            if (xToMove ? s > bestScore : s < bestScore) { bestScore = s; bestMove = i; }
        }
        return bestMove;
    }

    static void Print(char[] b)
    {
        for (int r = 0; r < 3; r++)
            Console.WriteLine($"   {b[3 * r]} | {b[3 * r + 1]} | {b[3 * r + 2]}" + (r < 2 ? "\n  ---+---+---" : ""));
    }

    static void Main()
    {
        bool human = Console.IsInputRedirected
            ? (Console.ReadLine() ?? "").Trim() == "human"
            : Ask("Play as X? (y/n): ") == "y";
        var board = Enumerable.Repeat(' ', 9).ToArray();
        bool xToMove = true;

        while (Winner(board) == '?')
        {
            int move;
            if (human && xToMove)
            {
                Print(board);
                if (!int.TryParse(Ask("Your move (1-9): "), out move) || move < 1 || move > 9 || board[move - 1] != ' ')
                { Console.WriteLine("Illegal move, try again."); continue; }
                move--;
            }
            else
            {
                nodes = 0;
                move = BestMove(board, xToMove);
                Console.WriteLine($"{(xToMove ? 'X' : 'O')} plays cell {move + 1} (searched {nodes} positions)");
            }
            board[move] = xToMove ? 'X' : 'O';
            xToMove = !xToMove;
        }
        Print(board);
        char w = Winner(board);
        Console.WriteLine(w == 'D' ? "Outcome: draw" : $"Outcome: {w} wins");
    }

    static string Ask(string prompt)
    {
        Console.Write(prompt);
        return (Console.ReadLine() ?? "").Trim().ToLower();
    }
}
