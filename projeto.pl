:- encoding(utf8).
:- style_check(-discontiguous).
:- set_prolog_flag(answer_write_options,[max_depth(0)]).

% Incluir ficheiros fornecidos
:- ['codigoAuxiliar.pl'].
:- ['bd_estudantes.pl'].
:- ['listas_palavras.pl'].

%---------------------------------
% Parte 1: O Prolog e as Bases de Conhecimento
%---------------------------------

%! media(+Lista, -Media) is det.
%
%  Calcula a media aritmetica dos elementos de uma lista.
%  Lista deve conter numeros. Se a lista for vazia, a media é 0.
%
%  @param Lista Lista de numeros.
%  @param Media Resultado da media (arredondado aa 2 casas decimais).
media([], 0) :- !.
media(Lista, Media) :-
    length(Lista, N),
    N > 0,
    sum_list(Lista, Soma),
    RawMedia is Soma / N,
    arredonda(RawMedia, Media).

%! mediaNotasPorIdade(+IdadeMin, +IdadeMax, -Media) is det.
%
%  Calcula a media das notas dos estudantes com idade no intervalo ]IdadeMin, IdadeMax].
%
%  @param IdadeMin Limite inferior (exclusivo).
%  @param IdadeMax Limite superior (inclusivo).
%  @param Media Media das notas encontradas.
mediaNotasPorIdade(IdadeMin, IdadeMax, Media) :-
    findall(Nota, 
            (estudante(Id, Idade, _), 
             Idade > IdadeMin, 
             Idade =< IdadeMax, 
             exame(Id, Nota)), 
            Notas),
    media(Notas, Media).

%! freqPorGenero(+Genero, -MediaFreq) is det.
%
%  Calcula a frequencia media de atividades para um dado genero.
%
%  @param Genero 'm' ou 'f'.
%  @param MediaFreq Media das frequencias.
freqPorGenero(Genero, MediaFreq) :-
    findall(Freq,
            (estudante(Id, _, Genero),
             atividade(Id, _, _, Freq)),
            Freqs),
    media(Freqs, MediaFreq).

%! alertaSaude(+HorasSonoArg, +ExercicioArg, +SaudeMentalArg, -ListaAlunos) is det.
%
%  Identifica alunos com dieta fraca e indicadores abaixo dos limiares.
%
%  @param HorasSonoArg Limiar minimo de sono.
%  @param ExercicioArg Limiar minimo de exercicio.
%  @param SaudeMentalArg Limiar minimo de saude mental.
%  @param ListaAlunos Lista ordenada de IDs dos alunos em risco.
alertaSaude(HorasSonoArg, ExercicioArg, SaudeMentalArg, ListaAlunos) :-
    findall(Id,
            (saude(Id, H, Qualidade, E, S),
             Qualidade == fraca,
             H < HorasSonoArg,
             E < ExercicioArg,
             S < SaudeMentalArg),
            ListaAlunosRaw),
    sort(ListaAlunosRaw, ListaAlunos).

% probEcraNotasAltas(?ValHorasEcra, ?NotaMin, ?Probabilidade)
% Calcula a probabilidade de (HorasEcra > Val e NotaExame > NotaMin).
% P(A e B) = Count(A e B) / TotalEstudantes.
%! probEcraNotasAltas(+ValHorasEcra, +NotaMin, -Probabilidade) is det.
%
%  Calcula a probabilidade condicional de (NotaExame > NotaMin | HorasEcra > Val).
%  P(Nota > Y | Ecra > X) = Count(Ecra > X e Nota > Y) / Count(Ecra > X).
%
%  @param ValHorasEcra Limiar de horas de ecra.
%  @param NotaMin Limiar de nota minima.
%  @param Probabilidade Resultado da probabilidade condicional (arredondado).
probEcraNotasAltas(ValHorasEcra, NotaMin, Probabilidade) :-
    findall(Id,
            (estudante(Id, _, _),
             atividade(Id, _, Ecra, _),
             Ecra > ValHorasEcra),
            AlunosEcraSup),
    length(AlunosEcraSup, TotalEcra),
    (TotalEcra > 0 ->
        findall(Id,
                (member(Id, AlunosEcraSup),
                 exame(Id, Nota),
                 Nota > NotaMin),
                AlunosTarget),
        length(AlunosTarget, Count),
        RawProb is Count / TotalEcra,
        arredonda(RawProb, Probabilidade)
    ;
        Probabilidade = 0.0
    ).

% subtraiValorDeLista(+Lista, +Valor, -Resultado)
subtraiValorDeLista([], _, []).
subtraiValorDeLista([H|T], Val, [RH|RT]) :-
    RH is H - Val,
    subtraiValorDeLista(T, Val, RT).

% somaQuadrados(+Lista, -Resultado)
somaQuadrados([], 0).
somaQuadrados([H|T], Resultado) :-
    somaQuadrados(T, R1),
    Resultado is H*H + R1.

% produtoEscalar(+L1, +L2, -Resultado)
produtoEscalar([], [], 0).
produtoEscalar([H1|T1], [H2|T2], Resultado) :-
    produtoEscalar(T1, T2, R1),
    Resultado is H1*H2 + R1.

% correlacao(+Lista1, +Lista2, -Resultado)
% Calcula a correlacao de Pearson entre duas listas.
correlacao(L1, L2, Resultado) :-
    media(L1, Media1),
    media(L2, Media2),
    subtraiValorDeLista(L1, Media1, Desvios1),
    subtraiValorDeLista(L2, Media2, Desvios2),
    produtoEscalar(Desvios1, Desvios2, Numerador),
    somaQuadrados(Desvios1, SqSum1),
    somaQuadrados(Desvios2, SqSum2),
    Denominador is sqrt(SqSum1 * SqSum2),
    (Denominador =:= 0 ->
        Resultado = 0
    ;
        RawRes is Numerador / Denominador,
        arredonda(RawRes, Resultado)
    ).


%---------------------------------
% Parte 2: Sai um joguinho (de palavras) em Prolog
%---------------------------------

% tamanho(?Palavra, ?N)
% N e o numero de carateres da Palavra (atomo ou string).
tamanho(Palavra, N) :- atom(Palavra), !, atom_length(Palavra, N).
tamanho(Palavra, N) :- string(Palavra), !, string_length(Palavra, N).

% verificaECalcula(?Palavra, ?Palpite, ?ListaPalavra, ?ListaPalpite)
% Verifica se têm o mesmo tamanho e converte em listas de caracteres.
verificaECalcula(Palavra, Palpite, ListaPalavra, ListaPalpite) :-
    tamanho(Palavra, N1),
    tamanho(Palpite, N2),
    N1 =:= N2,
    (atom(Palavra) -> 
        atom_chars(Palavra, ListaPalavra) 
    ; 
        string_chars(Palavra, ListaPalavra)
    ),
    (atom(Palpite) -> 
        atom_chars(Palpite, ListaPalpite) 
    ; 
        string_chars(Palpite, ListaPalpite)
    ).

% quantasN(?ID, ?N, ?Quantas)
% Conta quantas palavras da lista ID têm tamanho N.
quantasN(ID, N, Quantas) :-
    lista_palavras(ID, Palavras),
    findall(P, (member(P, Palavras), tamanho(P, N)), L),
    length(L, Quantas).

% quantasC(?ID, ?Char, ?Quantas)
% Conta quantas palavras da lista ID COMEÇAM pelo caracter Char (case-insensitive?).
% Assumindo case-sensitive conforme exemplos anteriores, mas "comegam" é a chave.
quantasC(ID, Char, Quantas) :-
    lista_palavras(ID, Palavras),
    findall(P, 
            (member(P, Palavras), 
             % Obter primeiro char
             (atom(P) -> 
                sub_atom(P, 0, 1, _, Char) 
             ; 
                string(P), sub_string(P, 0, 1, _, Char))
             ), 
            L),
    length(L, Quantas).

% apagaElemento(?Elem, ?Lista, ?NovaLista)
% Remove a primeira ocorrencia de Elem na Lista.
% Se não existe, devolve a lista original.
apagaElemento(Elem, Lista, NovaLista) :-
    select(Elem, Lista, NovaLista), !.
apagaElemento(_, Lista, Lista).

% posicoesPalavra(?Palavra, ?Posicoes)
% Devolve lista de (Char, Indice) ordenada por Char.
posicoesPalavra(Palavra, Posicoes) :-
    (atom(Palavra) -> atom_chars(Palavra, Chars) ; string_chars(Palavra, Chars)),
    findall((Char, Indice),
            (nth1(Indice, Chars, Char)),
            Pares),
    sort(Pares, Posicoes).


%-- Pistas implementadas --

% pista1(?Palavra, ?Palpite, ?Pista)
% Devolve lista com 2 se acertou posicao e letra, 0 caso contrario.
pista1(Palavra, Palpite, Pista) :-
    verificaECalcula(Palavra, Palpite, LPal, LPalp),
    maplist(compare_pista1, LPal, LPalp, Pista).

compare_pista1(C, C, 2) :- !.
compare_pista1(_, _, 0).

% pista2(?Palavra, ?Palpite, ?Pista)
% 2 se certo, 1 se existe noutra posicao, 0 se nao existe.
pista2(Palavra, Palpite, Pista) :-
    verificaECalcula(Palavra, Palpite, LPal, LPalp),
    pista2_aux(LPal, LPalp, LPal, Pista).

pista2_aux([], [], _, []).
pista2_aux([C|T1], [C|T2], FullPal, [2|TR]) :- !,
    pista2_aux(T1, T2, FullPal, TR).
pista2_aux([_|T1], [X|T2], FullPal, [1|TR]) :-
    member(X, FullPal), !,
    pista2_aux(T1, T2, FullPal, TR).
pista2_aux([_|T1], [_|T2], FullPal, [0|TR]) :-
    pista2_aux(T1, T2, FullPal, TR).

% pista3(?Palavra, ?Palpite, ?Pista)
% Igual a pista2 mas desconta as ocorrencias ja "gastas".
pista3(Palavra, Palpite, Pista) :-
    verificaECalcula(Palavra, Palpite, LPal, LPalp),
    % 1. Identificar 2s e remover esses caracteres da "pool" disponível
    conta_restantes(LPal, LPalp, RestoPalavra),
    % 2. Calcular 1s e 0s baseado na pool restante
    pista3_calc(LPal, LPalp, RestoPalavra, Pista).

% conta_restantes(+LPal, +LPalp, -Resto)
% Retorna os caracteres de LPal que NAO foram correspondidos com 2.
conta_restantes([], [], []).
conta_restantes([C|T1], [C|T2], R) :- !, conta_restantes(T1, T2, R).
conta_restantes([C|T1], [_|T2], [C|R]) :- conta_restantes(T1, T2, R).

% pista3_calc(+LPal, +LPalp, +Pool, -Pista)
pista3_calc([], [], _, []).
pista3_calc([C|T1], [C|T2], Pool, [2|TR]) :- !,
    pista3_calc(T1, T2, Pool, TR).
pista3_calc([_|T1], [X|T2], Pool, [1|TR]) :-
    select(X, Pool, NewPool), !, % Usa uma ocorrência da pool
    pista3_calc(T1, T2, NewPool, TR).
pista3_calc([_|T1], [_|T2], Pool, [0|TR]) :-
    pista3_calc(T1, T2, Pool, TR).


%---------------------------------
% Parte 3: And now for something completely different
%---------------------------------

% maratonaFilmes(?Filmes, ?Restricoes, ?Programacao)
maratonaFilmes(Filmes, Restricoes, Programacao) :-
    length(Filmes, N),
    ( N =< 7 ->
        % 1. Encontra todas as soluções possíveis (findall para nao falhar se vazio)
        findall(Prog, solve_maratona(Filmes, N, Restricoes, Prog), Solucoes),
        sort(Solucoes, Programacao)
    ;
        Programacao = []
    ).

solve_maratona(Filmes, N, Restricoes, Prog) :-
    K is 7 - N,
    length(Empties, K),
    maplist(=(empty), Empties),
    append(Filmes, Empties, ListaCompleta),
    permutation(ListaCompleta, Prog),
    verifica_restricoes(Prog, Restricoes).

verifica_restricoes(_, []).
verifica_restricoes(Prog, [R|Rest]) :-
    valida_restricao(Prog, R),
    verifica_restricoes(Prog, Rest).

% Regras de validação
valida_restricao(Prog, terror(Filme)) :-
    % Terror só nas sessões 3, 4 ou 7 (indices)
    ( memberchk(Filme, Prog) ->
        nth1(Pos, Prog, Filme),
        member(Pos, [3, 4, 7])
    ;
        true
    ).

valida_restricao(Prog, soPode(Filme, Sessao)) :-
    ( memberchk(Filme, Prog) ->
        nth1(Sessao, Prog, Filme)
    ;
        true
    ).

valida_restricao(Prog, nunca(Filme, Sessao)) :-
    ( memberchk(Filme, Prog) ->
        nth1(Pos, Prog, Filme),
        Pos \= Sessao
    ;
        true
    ).

% "seguido(A, B)" -> A imediatamente antes de B
valida_restricao(Prog, seguido(A, B)) :-
    ( memberchk(A, Prog), memberchk(B, Prog) ->
        nextto(A, B, Prog)
    ;
        true
    ).

% "naoSeguido(A, B)" -> A nem B podem estar imediatamente a seguir ao outro
% Simetrico: Proibe A->B e B->A
valida_restricao(Prog, naoSeguido(A, B)) :-
    ( memberchk(A, Prog), memberchk(B, Prog) ->
        \+ nextto(A, B, Prog),
        \+ nextto(B, A, Prog)
    ;
        true
    ).

% "antes(A, B)" -> A numa sessão anterior a B
valida_restricao(Prog, antes(A, B)) :-
    ( memberchk(A, Prog), memberchk(B, Prog) ->
        nth1(PosA, Prog, A),
        nth1(PosB, Prog, B),
        PosA < PosB
    ;
        true
    ).

