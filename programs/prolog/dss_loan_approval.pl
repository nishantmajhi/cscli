% Course: CSC483 Decision Support System and Expert System
% Unit 3: Building Knowledge-driven DSS - loan / credit decision
% A rule-based credit expert system. It computes derived measures (debt-to-
% income ratio, EMI), scores the applicant on the five Cs of credit,
% applies knock-out rules, and returns approve / refer / reject with the
% reasons, as a bank loan officer's decision support tool would.
% Run: swipl -q -g main -t halt dss_loan_approval.pl

% applicant(Name, Age, MonthlyIncome, MonthlyDebt, CreditScore, YearsEmployed,
%           LoanAmount, TermMonths, CollateralValue)
applicant(ram,   32, 120000, 20000, 760, 6, 2000000, 120, 3000000).
applicant(sita,  45, 100000, 15000, 690, 12, 1500000, 84, 1000000).
applicant(hari,  23,  40000, 18000, 580, 1, 1000000, 60, 0).
applicant(gita,  70, 150000, 10000, 800, 30, 1000000, 120, 2500000).

interest_rate(0.11).                              % 11% per year

% EMI = P r (1+r)^n / ((1+r)^n - 1), r = monthly rate
emi(P, N, E) :- interest_rate(Y), R is Y / 12, E is P * R * (1 + R) ** N / ((1 + R) ** N - 1).

% Knock-out rules: any one of these rejects the application
knockout(A, 'credit score below 600') :- app(A, credit, C), C < 600.
knockout(A, 'age plus term exceeds 70 years') :-
    app(A, age, Ag), app(A, term, T), Ag + T / 12 > 70.
knockout(A, 'EMI would exceed 50% of income') :-
    app(A, income, I), app(A, debt, D), app(A, emi, E), (D + E) / I > 0.5.

% Scoring rules (points)
score_rule(A, 'excellent credit score (>= 750)', 30) :- app(A, credit, C), C >= 750.
score_rule(A, 'good credit score (650-749)', 20)     :- app(A, credit, C), C >= 650, C < 750.
score_rule(A, 'low debt-to-income ratio (< 30%)', 25) :- app(A, dti, R), R < 0.30.
score_rule(A, 'moderate debt-to-income (30-40%)', 10) :- app(A, dti, R), R >= 0.30, R < 0.40.
score_rule(A, 'stable employment (>= 5 years)', 20)  :- app(A, years, Y), Y >= 5.
score_rule(A, 'some employment history (2-4 years)', 10) :- app(A, years, Y), Y >= 2, Y < 5.
score_rule(A, 'fully collateralised loan', 25)       :- app(A, collateral, C), app(A, loan, L), C >= L.
score_rule(A, 'partly collateralised loan', 10)      :- app(A, collateral, C), app(A, loan, L), C >= 0.5 * L, C < L.

% Accessors, including derived attributes
app(A, age, X)        :- applicant(A, X, _, _, _, _, _, _, _).
app(A, income, X)     :- applicant(A, _, X, _, _, _, _, _, _).
app(A, debt, X)       :- applicant(A, _, _, X, _, _, _, _, _).
app(A, credit, X)     :- applicant(A, _, _, _, X, _, _, _, _).
app(A, years, X)      :- applicant(A, _, _, _, _, X, _, _, _).
app(A, loan, X)       :- applicant(A, _, _, _, _, _, X, _, _).
app(A, term, X)       :- applicant(A, _, _, _, _, _, _, X, _).
app(A, collateral, X) :- applicant(A, _, _, _, _, _, _, _, X).
app(A, emi, E)        :- app(A, loan, L), app(A, term, T), emi(L, T, E).
app(A, dti, R)        :- app(A, income, I), app(A, debt, D), app(A, emi, E), R is (D + E) / I.

decide(A, Decision, Reasons) :-
    findall(R, knockout(A, R), KOs),
    (   KOs \== [] -> Decision = reject, Reasons = KOs
    ;   findall(P-R, score_rule(A, R, P), PRs),
        foldl([P-_, S0, S]>>(S is S0 + P), PRs, 0, Score),
        (   Score >= 70 -> Decision = approve
        ;   Score >= 45 -> Decision = 'refer to credit committee'
        ;   Decision = reject
        ),
        findall(R2, ( member(P-R0, PRs), format(atom(R2), "+~w ~w", [P, R0]) ), Rs),
        format(atom(SA), "total score ~w / 100", [Score]),
        append(Rs, [SA], Reasons)
    ).

main :-
    forall(applicant(A, _, _, _, _, _, L, T, _),
           ( app(A, emi, E), app(A, dti, R),
             format("~nApplicant ~w: loan Rs ~w for ~w months, EMI Rs ~0f, DTI ~1f%~n",
                    [A, L, T, E, R * 100]),
             decide(A, D, Rs),
             format("  Decision: ~w~n", [D]),
             forall(member(X, Rs), format("    - ~w~n", [X])) )).
