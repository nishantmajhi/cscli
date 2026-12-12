% Course: CSC380 Applied Logic
% Unit 5: Fallacies - classification and identification
% A small knowledge base of informal fallacies (relevance, defective
% induction, presumption, ambiguity) with their distinguishing features.
% Given the features observed in an argument, the program identifies the
% fallacy and its class. Formal fallacies are detected from argument forms.
% Run: swipl -q -g main -t halt logic_fallacies.pl

% fallacy(Name, Class, Features)
fallacy(ad_hominem,             relevance,  [attacks_person]).
fallacy(appeal_to_force,        relevance,  [threat]).
fallacy(appeal_to_pity,         relevance,  [emotion_pity]).
fallacy(appeal_to_emotion,      relevance,  [emotion_crowd]).
fallacy(red_herring,            relevance,  [changes_subject]).
fallacy(straw_man,              relevance,  [distorts_opponent_view]).
fallacy(missing_the_point,      relevance,  [conclusion_differs_from_evidence]).
fallacy(appeal_to_ignorance,    defective_induction, [not_proved_false_so_true]).
fallacy(appeal_to_authority,    defective_induction, [cites_unqualified_authority]).
fallacy(false_cause,            defective_induction, [after_therefore_because]).
fallacy(hasty_generalization,   defective_induction, [few_cases_general_rule]).
fallacy(slippery_slope,         defective_induction, [chain_of_unlikely_consequences]).
fallacy(begging_the_question,   presumption, [conclusion_in_premise]).
fallacy(complex_question,       presumption, [question_presupposes_answer]).
fallacy(false_dilemma,          presumption, [only_two_options_given]).
fallacy(accident,               presumption, [general_rule_to_exception]).
fallacy(suppressed_evidence,    presumption, [ignores_important_evidence]).
fallacy(equivocation,           ambiguity,  [word_two_meanings]).
fallacy(amphiboly,              ambiguity,  [grammatical_ambiguity]).
fallacy(composition,            ambiguity,  [parts_to_whole]).
fallacy(division,               ambiguity,  [whole_to_parts]).

identify(Example, Features) :-
    format("~nArgument: ~w~n", [Example]),
    (   fallacy(N, C, Fs), subset(Fs, Features)
    ->  format("  Fallacy: ~w  (fallacy of ~w)~n", [N, C])
    ;   writeln('  No informal fallacy recognised.')
    ).

% Formal fallacies from the logical form (letters p, q)
formal([if(P, Q), Q], P, affirming_the_consequent).
formal([if(P, Q), not(P)], not(Q), denying_the_antecedent).
formal([or(P, Q), P], not(Q), affirming_a_disjunct).
formal([if(P, Q), P], Q, none_valid_modus_ponens).
formal([if(P, Q), not(Q)], not(P), none_valid_modus_tollens).

check_form(Ps, C) :-
    format("~nForm: ~w  /.:  ~w~n", [Ps, C]),
    ( formal(Ps, C, N) -> format("  ~w~n", [N]) ; writeln('  form not in table') ).

main :-
    writeln('Informal fallacies:'),
    identify('You cannot trust his argument for tax reform; he was divorced twice.', [attacks_person]),
    identify('Nobody has proved ghosts do not exist, so ghosts exist.', [not_proved_false_so_true]),
    identify('I wore my lucky shirt and we won, so the shirt made us win.', [after_therefore_because]),
    identify('Every part of this machine is light, so the machine is light.', [parts_to_whole]),
    identify('Either you support this bill or you hate the country.', [only_two_options_given]),
    identify('A feather is light; what is light cannot be dark; so a feather cannot be dark.', [word_two_meanings]),
    identify('I met two rude people from that city, so everyone there is rude.', [few_cases_general_rule]),
    identify('Have you stopped cheating in exams?', [question_presupposes_answer]),
    nl, writeln('Formal fallacies:'),
    check_form([if(rain, wet), wet], rain),
    check_form([if(rain, wet), not(rain)], not(wet)),
    check_form([if(rain, wet), not(wet)], not(rain)).
