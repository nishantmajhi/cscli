% Course: CSC266 Artificial Intelligence
% Unit 4.2: Knowledge Representation - Semantic Nets
% A semantic network stored as labelled arcs: isa (class links),
% instance_of (object to class) and property arcs. Properties are
% inherited down isa links, and a more specific value overrides a general one.
% Run: swipl -q -g main -t halt ai_semantic_network.pl

% isa(SubClass, SuperClass)
isa(bird, animal).
isa(mammal, animal).
isa(fish, animal).
isa(canary, bird).
isa(penguin, bird).
isa(ostrich, bird).
isa(dog, mammal).
isa(whale, mammal).
isa(shark, fish).

% instance_of(Object, Class)
instance_of(tweety, canary).
instance_of(pingu, penguin).
instance_of(tommy, dog).
instance_of(moby, whale).

% prop(Node, Attribute, Value): an arc labelled Attribute from Node to Value
prop(animal, breathes, yes).
prop(animal, has_skin, yes).
prop(bird, covering, feathers).
prop(bird, can_fly, yes).
prop(bird, lays_eggs, yes).
prop(mammal, covering, fur).
prop(mammal, feeds_young_milk, yes).
prop(fish, lives_in, water).
prop(fish, covering, scales).
prop(canary, colour, yellow).
prop(canary, can_sing, yes).
prop(penguin, can_fly, no).          % exception overrides bird
prop(penguin, lives_in, antarctica).
prop(ostrich, can_fly, no).
prop(dog, sound, bark).
prop(whale, lives_in, water).
prop(whale, covering, skin).         % exception overrides mammal
prop(tweety, owner, ram).
prop(moby, colour, white).

% Transitive class membership
is_a(X, Y) :- isa(X, Y).
is_a(X, Y) :- isa(X, Z), is_a(Z, Y).

% Climb from an object/class to its parent node
up(X, C) :- instance_of(X, C).
up(X, C) :- isa(X, C).

% value(Node, Attr, V): look locally first; only inherit if nothing local.
% The cut makes the most specific value win (default reasoning).
value(Node, Attr, V) :- prop(Node, Attr, V), !.
value(Node, Attr, V) :- up(Node, Parent), value(Parent, Attr, V).

% All attributes known (locally or inherited) for a node
attributes(Node, Pairs) :-
    setof(A, node_attr(Node, A), As),
    findall(A-V, (member(A, As), value(Node, A, V)), Pairs).
node_attr(Node, A) :- prop(Node, A, _).
node_attr(Node, A) :- up(Node, P), node_attr(P, A).

% Class chain of an object, e.g. tweety -> canary -> bird -> animal
chain(X, [X|Rest]) :- ( up(X, P) -> chain(P, Rest) ; Rest = [] ).

main :-
    writeln('Semantic network queries'),
    writeln('------------------------'),
    forall(member(O, [tweety, pingu, tommy, moby]),
           ( chain(O, Ch), atomic_list_concat(Ch, ' -> ', S),
             format("~w~n", [S]),
             attributes(O, Ps),
             forall(member(A-V, Ps), format("    ~w = ~w~n", [A, V])) )),
    nl,
    ( is_a(canary, animal) -> R = yes ; R = no ),
    format("Is a canary an animal?     ~w~n", [R]),
    value(pingu, can_fly, F1), format("Can pingu fly?             ~w (penguin overrides bird)~n", [F1]),
    value(tweety, can_fly, F2), format("Can tweety fly?            ~w (inherited from bird)~n", [F2]),
    findall(X, is_a(X, animal), Xs), format("All kinds of animal:       ~w~n", [Xs]).
