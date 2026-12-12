% Course: CSC266 Artificial Intelligence
% Unit 6.1: Expert Systems - medical diagnosis with WHY/HOW explanation
% Diseases are described by symptom lists. The system asks about symptoms
% (backward chaining), and the user may type "why." to see which disease
% hypothesis the question is testing. Afterwards it explains HOW it decided.
% Run (scripted demo): swipl -q -g main -t halt ai_medical_diagnosis.pl
% Run (interactive):   swipl -q -g run -t halt ai_medical_diagnosis.pl
%                      answer yes. / no. / why.   (Not real medical advice.)

:- dynamic symptom_known/2.
:- dynamic script/1.

% disease(Name, RequiredSymptoms, Advice)
disease(common_cold, [runny_nose, sneezing, sore_throat],
        'Rest, warm fluids; it usually clears in a week.').
disease(influenza,   [fever, headache, body_ache, chills],
        'Rest, fluids, paracetamol for fever; see a doctor if it worsens.').
disease(typhoid,     [fever, abdominal_pain, weakness, loss_of_appetite],
        'Needs a blood test (Widal) and antibiotics from a doctor.').
disease(malaria,     [fever, chills, sweating, headache],
        'Needs a blood smear test; antimalarial drugs from a doctor.').
disease(dengue,      [fever, headache, joint_pain, skin_rash],
        'Platelet count check; plenty of fluids; avoid aspirin.').
disease(gastritis,   [abdominal_pain, nausea, bloating],
        'Avoid spicy food; antacids; consult if persistent.').

% has(Symptom, Disease): ask the user (or the demo script) once and remember
has(S, _) :- symptom_known(S, yes), !.
has(S, _) :- symptom_known(S, no), !, fail.
has(S, D) :- ask(S, D, A), assertz(symptom_known(S, A)), A == yes.

ask(S, D, A) :-
    format("  Does the patient have ~w? ", [S]),
    get_answer(R),
    (   R == why
    ->  format("~n  WHY: I am testing the hypothesis '~w'.~n", [D]),
        disease(D, Ss, _),
        format("       '~w' requires all of ~w.~n", [D, Ss]),
        ask(S, D, A)
    ;   ( R == yes -> A = yes ; A = no )
    ).

get_answer(R) :-
    (   retract(script([R|Rest])) -> assertz(script(Rest)), writeln(R)
    ;   read(R)
    ).

% A disease is diagnosed when every symptom in its list is present.
diagnose(D) :-
    disease(D, Symptoms, _),
    forall(member(S, Symptoms), has(S, D)).

consult :-
    retractall(symptom_known(_, _)),
    (   diagnose(D)
    ->  disease(D, Ss, Advice),
        format("~nDiagnosis: ~w~n", [D]),
        format("HOW: all required symptoms ~w were confirmed.~n", [Ss]),
        format("Advice: ~w~n", [Advice])
    ;   writeln('No disease in my knowledge base matches these symptoms.')
    ).

demo(Title, Answers) :-
    format("~n=== ~w ===~n", [Title]),
    retractall(script(_)), assertz(script(Answers)),
    consult,
    retractall(script(_)).

main :-
    % Answers are given in the order the questions are asked.
    demo('Patient 1', [no, why, yes, yes, yes, yes]),
    demo('Patient 2', [no, yes, no, yes, yes, yes]).

run :- writeln('Answer yes. / no. / why.'), consult.
