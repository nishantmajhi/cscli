% Course: CSC380 Applied Logic
% Unit 6.2: Cause and Effect - Mill's methods of causal analysis
% Method of Agreement, Method of Difference, Joint Method, Method of
% Residues and Method of Concomitant Variation, each applied to a small
% table of cases (the classic food-poisoning example and others).
% Run: swipl -q -g main -t halt logic_mills_methods.pl

% case(Person, CircumstancesPresent, EffectPresent)
case(ram,   [soup, salad, chicken, ice_cream], yes).
case(sita,  [salad, chicken, cake],            yes).
case(hari,  [soup, chicken, fruit],            yes).
case(gita,  [soup, salad, ice_cream],          no).
case(mohan, [salad, cake, fruit],              no).

% --- Method of Agreement: common circumstance in all positive cases ---
agreement(Cause) :-
    findall(C, case(_, C, yes), [First|Rest]),
    foldl([L, A0, A]>>intersection(A0, L, A), Rest, First, Common),
    Common = [Cause].

% --- Method of Difference: one positive and one negative case alike except one ---
difference(Pos, Neg, Cause) :-
    case(Pos, CP, yes), case(Neg, CN, no),
    subtract(CP, CN, [Cause]), subtract(CN, CP, []).
case2(a, [heat, oxygen, fuel], fire).
case2(b, [heat, fuel], no_fire).

% --- Joint method: present in all positives, absent in all negatives ---
joint(Cause) :-
    agreement(Cause),
    forall(case(_, C, no), \+ memberchk(Cause, C)).

% --- Method of Residues: total effect minus known parts ---
residue(Total, Known, Residue) :-
    sum_list(Known, K), Residue is Total - K.

% --- Concomitant variation: correlation coefficient between two series ---
concomitant(Xs, Ys, R) :-
    length(Xs, N), sum_list(Xs, SX), sum_list(Ys, SY),
    MX is SX / N, MY is SY / N,
    foldl([X, Y, A0-B0-C0, A-B-C]>>( A is A0 + (X-MX)*(Y-MY), B is B0 + (X-MX)**2, C is C0 + (Y-MY)**2 ),
          Xs, Ys, 0-0-0, Sxy-Sxx-Syy),
    R is Sxy / sqrt(Sxx * Syy).

main :-
    writeln('Cases (who ate what, and who fell ill):'),
    forall(case(P, C, E), format("  ~w~t~8|~w~t~50|ill: ~w~n", [P, C, E])),
    ( agreement(A) -> format("Method of Agreement: common factor in all ill cases = ~w~n", [A])
    ; writeln('Method of Agreement: no single common factor') ),
    ( joint(J) -> format("Joint Method: ~w is present in every ill case and absent in every well case~n", [J])
    ; true ),
    case2(a, C1, _), case2(b, C2, _),
    subtract(C1, C2, [D]),
    format("Method of Difference: fire with ~w, no fire with ~w -> cause is ~w~n", [C1, C2, D]),
    residue(120, [70, 30], R),
    format("Method of Residues: loaded truck weighs 120 t; truck 70 t and fuel 30 t are known,~n   so the residue ~w t is due to the remaining cause (the load)~n", [R]),
    Hours = [1, 2, 3, 4, 5, 6], Marks = [42, 50, 55, 63, 70, 78],
    concomitant(Hours, Marks, Rc),
    format("Concomitant Variation: study hours ~w vs marks ~w~n   correlation r = ~3f (they vary together)~n",
           [Hours, Marks, Rc]).
