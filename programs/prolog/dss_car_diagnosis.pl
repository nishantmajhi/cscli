% Course: CSC483 Decision Support System and Expert System
% Unit 4: Expert Systems - a diagnosis expert system (car will not start)
% Diagnostic rules map observed symptoms to faults with certainty factors.
% The system asks only the questions relevant to the remaining hypotheses,
% ranks the faults, explains each conclusion and suggests a repair.
% Run (scripted demo): swipl -q -g main -t halt dss_car_diagnosis.pl
% Run (interactive):   swipl -q -g run -t halt dss_car_diagnosis.pl
%                      (answer yes. or no.)

:- dynamic answer/2, script/1.

% fault(Fault, [Symptoms that must be present], CF, Repair)
fault(dead_battery,      [engine_does_not_crank, lights_dim],          0.9,
      'Charge or replace the battery.').
fault(loose_battery_cable, [engine_does_not_crank, lights_flicker],    0.8,
      'Clean and tighten the battery terminals.').
fault(starter_motor,     [engine_does_not_crank, clicking_sound, lights_bright], 0.8,
      'Test and repair the starter motor or solenoid.').
fault(out_of_fuel,       [engine_cranks, fuel_gauge_empty],            0.95,
      'Refuel the vehicle.').
fault(fuel_pump,         [engine_cranks, no_fuel_pump_hum],            0.7,
      'Check fuel pump fuse and relay; replace the pump.').
fault(spark_plugs,       [engine_cranks, misfires_when_starting],      0.6,
      'Inspect and replace spark plugs.').
fault(flooded_engine,    [engine_cranks, smell_of_petrol],             0.6,
      'Wait 10 minutes, then start with the accelerator fully pressed.').

question(engine_does_not_crank, 'Does nothing happen when you turn the key (no cranking)?').
question(engine_cranks,         'Does the engine turn over (crank) but not start?').
question(lights_dim,            'Are the headlights dim or dead?').
question(lights_flicker,        'Do the lights flicker when you turn the key?').
question(lights_bright,         'Are the headlights bright?').
question(clicking_sound,        'Do you hear a clicking sound from the engine bay?').
question(fuel_gauge_empty,      'Does the fuel gauge show empty?').
question(no_fuel_pump_hum,      'Is the fuel pump hum absent when the key is turned on?').
question(misfires_when_starting,'Does the engine cough or misfire as it tries to start?').
question(smell_of_petrol,       'Is there a strong smell of petrol?').

% present(S): ask once, remember
present(S) :- answer(S, A), !, A == yes.
present(S) :-
    question(S, Q), format("  ~w ", [Q]),
    ( retract(script([A0|R])) -> assertz(script(R)), writeln(A0) ; read(A0) ),
    ( A0 == yes -> A = yes ; A = no ),
    assertz(answer(S, A)), A == yes.

diagnose :-
    retractall(answer(_, _)),
    findall(CF-F, ( fault(F, Ss, CF, _), forall(member(S, Ss), present(S)) ), Found0),
    sort(0, @>=, Found0, Found),
    (   Found == [] -> writeln('  No fault identified; consult a mechanic.')
    ;   writeln('  Diagnosis (most certain first):'),
        forall(member(CF-F, Found),
               ( fault(F, Ss, _, Fix),
                 format("    ~w (CF ~2f)~n      because: ~w~n      repair: ~w~n", [F, CF, Ss, Fix]) ))
    ).

demo(T, Ans) :-
    format("~n=== ~w ===~n", [T]),
    retractall(script(_)), assertz(script(Ans)), diagnose, retractall(script(_)).

main :-
    demo('Case 1', [yes, yes, no, no, no]),
    demo('Case 2', [no, yes, no, yes, yes, no]).

run :- writeln('Answer yes. or no.'), diagnose.
