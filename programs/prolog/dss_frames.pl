% Course: CSC483 Decision Support System and Expert System
% Unit 4: Expert Systems - frame-based knowledge representation
% A frame system for a product catalogue: class frames with default slots,
% instance frames, multiple levels of inheritance, if_needed demons that
% compute slot values, and if_added demons that fire when a slot is set
% (e.g. reorder alert). Slots can also be updated at run time.
% Run: swipl -q -g main -t halt dss_frames.pl

:- dynamic slot/3.     % slot(Frame, SlotName, Facet)

% Facets: value(V), default(V), if_needed(Pred), if_added(Pred)
slot(product,     is_a,          value(top)).
slot(product,     tax_rate,      default(0.13)).          % 13% VAT
slot(product,     reorder_level, default(10)).
slot(product,     price_with_tax, if_needed(price_with_tax)).
slot(product,     stock,         if_added(check_reorder)).
slot(electronics, is_a,          value(product)).
slot(electronics, warranty_years, default(1)).
slot(electronics, reorder_level, default(5)).
slot(laptop,      is_a,          value(electronics)).
slot(laptop,      warranty_years, default(2)).
slot(food,        is_a,          value(product)).
slot(food,        tax_rate,      default(0.0)).           % exempt
slot(food,        shelf_life_days, default(30)).

slot(dell_xps,    instance_of,   value(laptop)).
slot(dell_xps,    price,         value(150000)).
slot(dell_xps,    stock,         value(8)).
slot(phone_a1,    instance_of,   value(electronics)).
slot(phone_a1,    price,         value(30000)).
slot(phone_a1,    stock,         value(3)).
slot(rice_bag,    instance_of,   value(food)).
slot(rice_bag,    price,         value(2500)).
slot(rice_bag,    stock,         value(40)).
slot(rice_bag,    shelf_life_days, value(365)).

parent(F, P) :- slot(F, instance_of, value(P)).
parent(F, P) :- slot(F, is_a, value(P)), P \== top.

% get(Frame, Slot, Value): own value, else demon, else inherited default/value
get(F, S, V) :- slot(F, S, value(V)), !.
get(F, S, V) :- find(F, S, if_needed(P)), !, call(P, F, V).
get(F, S, V) :- find(F, S, default(V)), !.
get(F, S, V) :- parent(F, P), get(P, S, V).

find(F, S, Facet) :- slot(F, S, Facet), !.
find(F, S, Facet) :- parent(F, P), find(P, S, Facet).

% put(Frame, Slot, Value): store and run any if_added demon
put(F, S, V) :-
    retractall(slot(F, S, value(_))), assertz(slot(F, S, value(V))),
    ( find(F, S, if_added(D)) -> call(D, F, V) ; true ).

% Demons
price_with_tax(F, P) :- get(F, price, Pr), get(F, tax_rate, T), P is Pr * (1 + T).
check_reorder(F, Stock) :-
    get(F, reorder_level, L),
    (   Stock =< L -> format("    DEMON: stock of ~w is ~w (<= ~w) - place a reorder!~n", [F, Stock, L])
    ;   true ).

show(F) :-
    format("~nFrame ~w~n", [F]),
    forall(member(S, [instance_of, price, tax_rate, price_with_tax, stock,
                      reorder_level, warranty_years, shelf_life_days]),
           ( get(F, S, V) -> ( float(V) -> format("    ~w~t~20|~2f~n", [S, V]) ; format("    ~w~t~20|~w~n", [S, V]) ) ; true )).

main :-
    maplist(show, [dell_xps, phone_a1, rice_bag]),
    nl, writeln('Selling items (updating the stock slot triggers the if_added demon):'),
    forall(member(F-Sold, [dell_xps-2, phone_a1-1, rice_bag-5]),
           ( get(F, stock, S0), S1 is S0 - Sold,
             format("  sell ~w x ~w: stock ~w -> ~w~n", [Sold, F, S0, S1]),
             put(F, stock, S1) )).
