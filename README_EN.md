# Logic for Programming - Prolog Project
[![pt](https://img.shields.io/badge/lang-pt-green.svg)](README.md)


## Features
- **Data Analysis**: Processing of student knowledge bases, including calculation of averages, Pearson correlations, and conditional probabilities.
- **Word Game**: Implementation of logic for a "Wordle" style game, featuring different hint systems and word list manipulation.
- **Movie Marathon**: Solving movie scheduling problems based on constraints (Constraint Satisfaction Problem).

## Technologies
- **SWI-Prolog**
- **Shell Script** (for test execution)

## Getting Started
1. Ensure you have **SWI-Prolog** installed.
2. Load the main file in the Prolog terminal:
   ```prolog
   swipl -s projeto.pl
   ```
3. To run the automated tests, use the provided script:
   ```bash
   chmod +x run_tests.sh
   ./run_tests.sh
   ```

## Usage
### Part 1: Data Analysis
Example of calculating average grades by age range:
```prolog
?- mediaNotasPorIdade(18, 22, Media).
```

### Part 2: Word Game
Example of generating a hint for a guess:
```prolog
?- pista3('prolog', 'perola', Pista).
```

### Part 3: Movie Marathon
Example of scheduling movies with constraints:
```prolog
?- maratonaFilmes([avatar, up], [antes(avatar, up)], Programacao).
```

## Project Structure
- `projeto.pl`: Main implementation of the project.
- `bd_estudantes.pl`: Student database for analysis.
- `listas_palavras.pl`: Word lists for the game.
- `jogar.pl`: Interface script for the game.
- `codigoAuxiliar.pl`: Auxiliary support functions.
- `testes_publicos.plt`: Set of unit tests.
- `run_tests.sh`: Automation for test execution.

## Tests
The project includes a suite of unit tests that validate all implemented functionalities. To execute:
```bash
./run_tests.sh
```

## Author
- Aires Nélio Chichava

## License
This project is intended for educational purposes only.
