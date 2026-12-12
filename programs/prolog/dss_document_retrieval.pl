% Course: CSC483 Decision Support System and Expert System
% Unit 3: Building Data and Document-driven DSS - document retrieval
% A document-driven DSS finds the policy documents relevant to a manager's
% question. Documents are tokenised, stop words removed, and ranked by
% TF-IDF weighted cosine similarity to the query.
% Run: swipl -q -g main -t halt dss_document_retrieval.pl

doc(d1, "Travel policy: employees travelling abroad must get approval from the department head and submit receipts within 7 days.").
doc(d2, "Leave policy: annual leave of 18 days; sick leave requires a medical certificate after 3 days.").
doc(d3, "Procurement policy: purchases above 50000 rupees need three quotations and approval from the finance committee.").
doc(d4, "Expense claims: submit receipts for travel, meals and lodging; claims without receipts are rejected.").
doc(d5, "Remote work policy: employees may work from home two days a week with approval of their manager.").

stop(W) :- memberchk(W, [a, an, the, of, for, from, and, or, to, with, must, may, are, is, be,
                         their, within, after, above, need, needs, get, what, do, i, how, my, on, in]).

tokens(Text, Ws) :-
    string_lower(Text, L),
    split_string(L, " .,;:?!()", " .,;:?!()", Parts),
    exclude(==(""), Parts, P1), maplist(atom_string, Ws0, P1),
    exclude(stop, Ws0, Ws1), exclude([W]>>atom_number(W, _), Ws1, Ws).

tf(Ws, T, F) :- include(==(T), Ws, L), length(L, N), length(Ws, Len), F is N / Len.

idf(T, IDF) :-
    aggregate_all(count, doc(_, _), N),
    aggregate_all(count, ( doc(_, X), tokens(X, Ws), memberchk(T, Ws) ), DF),
    IDF is log((N + 1) / (DF + 1)) + 1.

vector(Ws, Vec) :-
    sort(Ws, Terms),
    findall(T-W, ( member(T, Terms), tf(Ws, T, F), idf(T, I), W is F * I ), Vec).

cosine(V1, V2, C) :-
    findall(P, ( member(T-A, V1), memberchk(T-B, V2), P is A * B ), Ps), sum_list(Ps, Dot),
    norm(V1, N1), norm(V2, N2),
    ( N1 * N2 =:= 0 -> C = 0 ; C is Dot / (N1 * N2) ).
norm(V, N) :- foldl([_-X, S0, S]>>(S is S0 + X * X), V, 0, S2), N is sqrt(S2).

search(Query) :-
    format("~nQuery: ~w~n", [Query]),
    tokens(Query, QW), vector(QW, QV),
    findall(S-D, ( doc(D, Text), tokens(Text, DW), vector(DW, DV), cosine(QV, DV, S), S > 0 ), R0),
    sort(0, @>=, R0, R),
    (   R == [] -> writeln('  no relevant documents')
    ;   forall(( nth1(I, R, S-D), I =< 3 ),
               ( doc(D, T), sub_string(T, 0, 60, _, Snip),
                 format("  ~w. ~w (score ~3f) ~w...~n", [I, D, S, Snip]) ))
    ).

main :-
    search("How do I claim travel receipts?"),
    search("approval needed for purchases"),
    search("can employees work from home"),
    search("medical certificate for sick leave").
