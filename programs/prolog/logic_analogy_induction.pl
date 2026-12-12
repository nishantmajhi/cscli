% Course: CSC380 Applied Logic
% Unit 6.1-6.2: Arguments by Analogy, Induction by Enumeration and their limits
% (1) Analogical argument: the more relevant properties two things share
% (and the fewer disanalogies), the stronger the inference that they share
% a further property. (2) Induction by enumeration: "all observed A are B,
% so all A are B" - one counterexample overturns it.
% Run: swipl -q -g main -t halt logic_analogy_induction.pl

:- dynamic observed/2.   % we add a new observation at run time

% has(Thing, Property)
has(earth, atmosphere). has(earth, water). has(earth, moderate_temp).
has(earth, rocky_surface). has(earth, orbits_sun). has(earth, life).
has(mars, atmosphere). has(mars, rocky_surface). has(mars, orbits_sun).
has(mars, polar_ice).
has(proxima_b, rocky_surface). has(proxima_b, moderate_temp). has(proxima_b, water).
has(proxima_b, atmosphere).
has(moon, rocky_surface).

relevant(atmosphere). relevant(water). relevant(moderate_temp). relevant(rocky_surface).

% strength = shared relevant properties / relevant properties of the source
analogy(Source, Target, Prop, Strength, Shared, Missing) :-
    findall(P, ( relevant(P), has(Source, P), has(Target, P) ), Shared),
    findall(P, ( relevant(P), has(Source, P), \+ has(Target, P) ), Missing),
    findall(P, ( relevant(P), has(Source, P) ), All),
    length(Shared, S), length(All, N),
    Strength is S / N,
    has(Source, Prop).

verdict(St, V) :- ( St >= 0.75 -> V = strong ; St >= 0.5 -> V = moderate ; V = weak ).

% --- Induction by enumeration over observed swans ---
observed(swan1, white). observed(swan2, white). observed(swan3, white).
observed(swan4, white). observed(swan5, white).

generalise(Colour, Count) :-
    findall(S, observed(S, _), All), length(All, Count),
    forall(observed(_, C), C == Colour).

main :-
    writeln('Arguments by analogy (conclusion: the target may have life):'),
    forall(member(T, [proxima_b, mars, moon]),
           ( analogy(earth, T, life, St, Sh, Mi), verdict(St, V),
             format("  ~w: shares ~w, lacks ~w~n     strength ~2f (~w)~n", [T, Sh, Mi, St, V]) )),
    nl, writeln('Induction by enumeration:'),
    ( generalise(white, N) -> format("  ~w swans observed, all white -> \"all swans are white\" (probable)~n", [N]) ; true ),
    assertz(observed(swan6, black)),
    ( generalise(white, _) -> true
    ; writeln('  A black swan is observed -> the generalisation is refuted (limits of induction).') ).

