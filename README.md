# Lógica para Programação - Projeto Prolog
[![en](https://img.shields.io/badge/lang-en-red.svg)](README_EN.md)


## Funcionalidades
- **Análise de Dados**: Processamento de bases de conhecimento de estudantes, incluindo cálculo de médias, correlações de Pearson e probabilidades condicionais.
- **Jogo de Palavras**: Implementação da lógica de um jogo estilo "Wordle", com diferentes sistemas de pistas e manipulação de listas de palavras.
- **Maratona de Filmes**: Resolução de problemas de escalonamento de filmes baseado em restrições (Constraint Satisfaction Problem).

## Tecnologias
- **SWI-Prolog**
- **Shell Script** (para execução de testes)

## Como começar
1. Certifique-se de ter o **SWI-Prolog** instalado.
2. Carregue o ficheiro principal no terminal Prolog:
   ```prolog
   swipl -s projeto.pl
   ```
3. Para correr os testes automáticos, utilize o script fornecido:
   ```bash
   chmod +x run_tests.sh
   ./run_tests.sh
   ```

## Utilização
### Parte 1: Análise de Dados
Exemplo de cálculo de média de notas por intervalo de idade:
```prolog
?- mediaNotasPorIdade(18, 22, Media).
```

### Parte 2: Jogo de Palavras
Exemplo de geração de pista para um palpite:
```prolog
?- pista3('prolog', 'perola', Pista).
```

### Parte 3: Maratona de Filmes
Exemplo de agendamento de filmes com restrições:
```prolog
?- maratonaFilmes([avatar, up], [antes(avatar, up)], Programacao).
```

## Estrutura do Projeto
- `projeto.pl`: Implementação principal do projeto.
- `bd_estudantes.pl`: Base de dados de estudantes para análise.
- `listas_palavras.pl`: Listas de palavras para o jogo.
- `jogar.pl`: Script de interface para o jogo.
- `codigoAuxiliar.pl`: Funções auxiliares de suporte.
- `testes_publicos.plt`: Conjunto de testes unitários.
- `run_tests.sh`: Automatização da execução dos testes.

## Testes
O projeto inclui uma suite de testes unitários que validam todas as funcionalidades implementadas. Para executar:
```bash
./run_tests.sh
```

## Autor
- Aires Nélio Chichava

## Licença
Este projeto destina-se apenas a fins educativos.
