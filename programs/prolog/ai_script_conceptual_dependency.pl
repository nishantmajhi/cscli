% Course: CSC266 Artificial Intelligence
% Unit 4.2: Knowledge Representation - Conceptual Dependency and Scripts
% Sentences are stored as CD structures built from primitive ACTs (PTRANS,
% ATRANS, INGEST, MTRANS ...). A restaurant script fills in the events a
% story leaves out, so the program can answer questions about them.
% Run: swipl -q -g main -t halt ai_script_conceptual_dependency.pl

% cd(Act, Actor, Object, From, To)
% "Ram gave a book to Sita"   -> ATRANS (transfer of possession)
% "Sita went to Pokhara"      -> PTRANS (physical transfer)
% "Ram ate an apple"          -> INGEST
% "Hari told Gita the news"   -> MTRANS (mental transfer)
sentence('Ram gave a book to Sita',   cd(atrans, ram, book, ram, sita)).
sentence('Sita went to Pokhara',      cd(ptrans, sita, sita, unknown, pokhara)).
sentence('Ram ate an apple',          cd(ingest, ram, apple, unknown, ram_mouth)).
sentence('Hari told Gita the news',   cd(mtrans, hari, news, hari_mind, gita_mind)).

act_meaning(atrans, 'transfer of an abstract relationship such as possession').
act_meaning(ptrans, 'transfer of the physical location of an object').
act_meaning(ingest, 'taking something into the body').
act_meaning(mtrans, 'transfer of mental information').

% Inference from CD: after ATRANS, the receiver has the object
infer(cd(atrans, _, O, _, To), has(To, O)).
infer(cd(ptrans, _, O, _, To), at(O, To)).
infer(cd(ingest, A, O, _, _),  not_hungry(A, O)).
infer(cd(mtrans, _, I, _, ToMind), knows(ToMind, I)).

% ---- Restaurant script: ordered scenes with roles ----
script(restaurant,
       [ scene(entering, cd(ptrans, customer, customer, street, restaurant)),
         scene(entering, cd(ptrans, customer, customer, door, table)),
         scene(ordering, cd(mtrans, customer, food_order, customer, waiter)),
         scene(ordering, cd(ptrans, waiter, food, kitchen, table)),
         scene(eating,   cd(ingest, customer, food, plate, customer)),
         scene(exiting,  cd(atrans, customer, money, customer, cashier)),
         scene(exiting,  cd(ptrans, customer, customer, restaurant, street)) ]).

% A story only mentions some events; the script supplies the rest.
story([cd(ptrans, ram, ram, street, restaurant),
       cd(ingest, ram, momo, plate, ram),
       cd(ptrans, ram, ram, restaurant, street)]).

instantiate(Bind, cd(A, X, O, F, T), cd(A, X1, O1, F1, T1)) :-
    maplist([R, V]>>( memberchk(R=V, Bind) -> true ; V = R ), [X, O, F, T], [X1, O1, F1, T1]).

main :-
    writeln('Conceptual dependency representations:'),
    forall(sentence(S, CD),
           ( CD = cd(Act, _, _, _, _), act_meaning(Act, M), infer(CD, I),
             format("  ~w~n     CD: ~w~n     ~w = ~w~n     inference: ~w~n", [S, CD, Act, M, I]) )),
    nl, writeln('Story: Ram went to a restaurant. He ate momo. He left.'),
    story(Story), script(restaurant, Scenes),
    Bind = [customer=ram, food=momo],
    writeln('Understanding the story with the restaurant script:'),
    forall(member(scene(Sc, Ev), Scenes),
           ( instantiate(Bind, Ev, E1),
             ( memberchk(E1, Story) -> Tag = 'stated in story' ; Tag = 'inferred by script' ),
             format("  [~w] ~w~t~60|~w~n", [Sc, E1, Tag]) )),
    nl, writeln('Q: Did Ram pay for the momo?'),
    member(scene(exiting, Ev), Scenes), Ev = cd(atrans, _, money, _, _), !,
    instantiate(Bind, Ev, E1),
    format("A: Probably yes - the script contains ~w~n", [E1]).
