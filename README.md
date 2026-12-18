
# Escape Room: The Code Breaker

An interactive escape room game developed using **32-bit x86 Assembly Language (MASM)** and the **Irvine32 library**.

The player must solve three different puzzles to escape the room. Each level has a different difficulty, and players must solve the puzzles before running out of lives.

## Features

- Three puzzle types: Riddles, Math Puzzles, and Word Scrambles.
- Three difficulty levels: Easy, Medium, and Hard.
- Scoring system with a maximum score of 300 points.
- Lives system where incorrect answers reduce lives and points.
- Difficulty progression based on game performance.
- Text-based graphics, pixel art, and animations.
- Interactive menu and help screen.
- Case-insensitive answer checking.

## Technologies Used

- MASM (Microsoft Macro Assembler)
- 32-bit x86 Assembly Language
- Irvine32 Library
- Win32 Console API

## How the Game Works

1. Start the game from the main menu.
2. Solve the first lock by answering a riddle.
3. Complete a mathematical puzzle.
4. Solve a scrambled word.
5. Try to complete all three puzzles without losing all your lives.
6. Successfully completing the game increases the difficulty level.

Each lock starts with 100 points and 3 lives. Incorrect answers reduce the score and lives.

## Technical Concepts Implemented

- Registers and addressing modes
- Stack operations
- Loops and conditional jumps
- Procedures and modular programming
- String comparison and input handling
- XOR operations for word scrambling
- Console graphics and cursor positioning
- Data tables and memory addressing

## Requirements

- Windows operating system
- MASM assembler
- Irvine32 library
- 32-bit x86 development environment
- Console window configured for 80 x 25 characters

## Project Team

- Ailah Manal Malik
- Zainab Khan

## Academic Project

Developed as part of the Computer Organization and Assembly Language (COAL) Lab, Fall 2026, at Bahria University, Islamabad Campus.

## Future Improvements

- Add a larger collection of puzzles.
- Implement randomized word scrambling.
- Improve input validation.
- Optimize console graphics and drawing performance.
  ## Screenshots

### Riddle Lock
![Riddle Lock](screenshots/riddle.png)

### Number Puzzle
![Number Puzzle](screenshots/number-puzzle.png)

### Word Scramble
![Word Scramble](screenshots/word-scramble.png)

### Winning Screen
![Winning Screen](screenshots/winning-screen.png)
