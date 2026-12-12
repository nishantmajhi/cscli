% Course: CSC266 Artificial Intelligence
% Unit 6.1: Expert Systems - animal identification with explanation
% A backward-chaining expert system (after Winston's zoo example). It asks
% yes/no questions, remembers answers, and explains HOW it concluded.
% Run (scripted demo):  swipl -q -g main -t halt ai_animal_expert_system.pl
% Run (interactive):    swipl -q -g run -t halt ai_animal_expert_system.pl
%                       then answer each question with yes. or no.

:- dynamic known/2.      % known(Attribute, yes/no) - answers so far
:- dynamic scripted/1.   % scripted(Answers) - used by the demo instead of the user

% ---- Knowledge base: hypothesis(Animal) :- conditions -------------------
hypothesis(cheetah)   :- mammal, carnivore, verify(tawny_colour), verify(dark_spots).
hypothesis(tiger)     :- mammal, carnivore, verify(tawny_colour), verify(black_stripes).
hypothesis(giraffe)   :- ungulate, verify(long_neck), verify(long_legs), verify(dark_spots).
hypothesis(zebra)     :- ungulate, verify(black_stripes).
hypothesis(ostrich)   :- bird, verify(does_not_fly), verify(long_neck), verify(black_and_white).
hypothesis(penguin)   :- bird, verify(does_not_fly), verify(swims), verify(black_and_white).
hypothesis(albatross) :- bird, verify(flies_well).

% Intermediate rules
mammal    :- verify(has_hair), !.
mammal    :- verify(gives_milk).
bird      :- verify(has_feathers), !.
bird      :- verify(flies), verify(lays_eggs).
carnivore :- verify(eats_meat), !.
carnivore :- verify(pointed_teeth), verify(claws), verify(forward_eyes).
ungulate  :- mammal, verify(has_hooves), !.
ungulate  :- mammal, verify(chews_cud).

% Explanation text for each conclusion
because(cheetah,  'it is a carnivorous mammal with a tawny colour and dark spots').
because(tiger,    'it is a carnivorous mammal with a tawny colour and black stripes').
because(giraffe,  'it is an ungulate with a long neck, long legs and dark spots').
because(zebra,    'it is an ungulate with black stripes').
because(ostrich,  'it is a flightless black-and-white bird with a long neck').
because(penguin,  'it is a flightless black-and-white bird that swims').
because(albatross,'it is a bird that flies well').

% ---- Asking questions ---------------------------------------------------
verify(A) :- known(A, yes), !.
verify(A) :- known(A, no), !, fail.
verify(A) :- ask(A, Ans), assertz(known(A, Ans)), Ans == yes.

ask(A, Ans) :-
    format("Does the animal have this property: ~w? ", [A]),
    (   retract(scripted(Facts))           % demo mode: answer from a list
    ->  ( memberchk(A, Facts) -> Ans = yes ; Ans = no ),
        assertz(scripted(Facts)),
        writeln(Ans)
    ;   read(R), ( R == yes -> Ans = yes ; Ans = no )
    ).

% ---- Inference driver ---------------------------------------------------
identify :-
    retractall(known(_, _)),
    (   hypothesis(Animal)
    ->  format("~nI think the animal is a ~w.~n", [Animal]),
        because(Animal, Why),
        format("HOW: I concluded this because ~w.~n", [Why]),
        explain_facts
    ;   writeln('Sorry, I cannot identify this animal.')
    ).

explain_facts :-
    findall(A, known(A, yes), Yes),
    findall(A, known(A, no), No),
    format("Facts you confirmed: ~w~n", [Yes]),
    format("Facts you denied:    ~w~n", [No]).

% Scripted demo: two animals described by their true properties
demo(Name, Facts) :-
    format("~n=== Demo: ~w ===~n", [Name]),
    retractall(scripted(_)), assertz(scripted(Facts)),
    identify,
    retractall(scripted(_)).

main :-
    demo('a striped hoofed animal',
         [has_hair, has_hooves, black_stripes]),
    demo('a swimming bird',
         [has_feathers, does_not_fly, swims, black_and_white]),
    demo('a spotted big cat',
         [gives_milk, pointed_teeth, claws, forward_eyes, tawny_colour, dark_spots]).

run :- writeln('Answer each question with  yes.  or  no.'), identify.
