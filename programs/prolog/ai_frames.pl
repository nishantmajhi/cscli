% Course: CSC266 Artificial Intelligence
% Unit 4.2: Knowledge Representation - Frames
% Frames are records of slots. Each slot has a facet: value (stored),
% default (used if no value), or if_needed (a procedure that computes it).
% Slots are inherited through ako ("a kind of") and instance links.
% Run: swipl -q -g main -t halt ai_frames.pl

% frame(Name, [Slot-Facet, ...])   Facet = value(V) | default(V) | if_needed(Goal)
frame(person, [
    legs-default(2),
    can_think-value(yes)
]).
frame(employee, [
    ako-value(person),
    company-default('ABC Pvt. Ltd.'),
    salary-default(30000),
    tax-if_needed(compute_tax)
]).
frame(manager, [
    ako-value(employee),
    salary-default(80000),
    has_office-value(yes)
]).
frame(hari, [
    instance_of-value(employee),
    age-value(28)
]).
frame(sita, [
    instance_of-value(manager),
    age-value(40),
    salary-value(120000)
]).
frame(ram, [
    instance_of-value(manager),
    age-value(52),
    legs-value(1)                   % overrides the default of 2
]).

% Demon attached to the tax slot: 10% of whatever salary the frame has.
compute_tax(Frame, Tax) :- get_slot(Frame, salary, S), Tax is S * 0.10.

% get_slot(Frame, Slot, Value)
%   1. a stored value in the frame itself
%   2. an if_needed procedure found in the frame or its ancestors
%   3. a default found in the frame or its ancestors
get_slot(F, S, V) :- local(F, S, value(V)), !.
get_slot(F, S, V) :- find_facet(F, S, if_needed(P)), !, call(P, F, V).
get_slot(F, S, V) :- find_facet(F, S, default(V)), !.
get_slot(F, S, V) :- parent_frame(F, P), get_slot_value_only(P, S, V).

% Values stored in an ancestor are also inherited.
get_slot_value_only(F, S, V) :- local(F, S, value(V)), !.
get_slot_value_only(F, S, V) :- parent_frame(F, P), get_slot_value_only(P, S, V).

local(F, S, Facet) :- frame(F, Slots), member(S-Facet, Slots).

parent_frame(F, P) :- local(F, instance_of, value(P)).
parent_frame(F, P) :- local(F, ako, value(P)).

find_facet(F, S, Facet) :- local(F, S, Facet).
find_facet(F, S, Facet) :- \+ local(F, S, value(_)),
    parent_frame(F, P), find_facet(P, S, Facet).

show_frame(F) :-
    format("Frame ~w~n", [F]),
    forall(member(S, [instance_of, ako]),       % links are not inherited
           ( local(F, S, value(V)) -> format("    ~w~t~16|: ~w~n", [S, V]) ; true )),
    forall(member(S, [age, legs, can_think, company,
                      salary, tax, has_office]),
           ( get_slot(F, S, V) -> format("    ~w~t~16|: ~w~n", [S, V]) ; true )).

main :-
    show_frame(hari),
    show_frame(sita),
    show_frame(ram),
    nl,
    writeln('Notes: hari gets salary from the employee default,'),
    writeln('sita overrides it with her own value, ram inherits the'),
    writeln('manager default; tax is computed on demand by an if_needed demon.').
