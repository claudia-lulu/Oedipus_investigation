% =========================================================
% Oedipus Rex: A Logical Investigation in Prolog
% Authora: Cao Phuong Dang and Claudia Brunet-Defrenne
%
% Change only ONE current_stage fact at a time:
%   Stage 1 = initial report
%   Stage 2 = Tiresias and crossroads evidence
%   Stage 3 = adoption evidence
%   Stage 4 = final recognition
% =========================================================

:- use_module(library(dif)).

:- discontiguous evidence/4.
:- discontiguous withdrawn/2.

% =================== Facts ======================
% ---------- 1. Investigation control ----------

%current_stage(1).
%current_stage(2).
%current_stage(3).
current_stage(4).

% ---------- 2. Characters ----------

male(oedipus).
male(laius).
female(jocasta).
male(creon).
male(tiresias).
male(polybus).
female(merope).
male(corinthian_messenger).
male(theban_shepherd).

% ---------- 3. Known relationships ----------

% Oedipus is married to Jocasta.
marriage(oedipus, jocasta).

% Jocasta was previously married to Laius.
former_marriage(laius, jocasta).

% Oedipus was raised by Polybus and Merope in Corinth.
raised_by(oedipus, polybus).
raised_by(oedipus, merope).




% =================== Rules ======================

% ---------- 4. Evidence availability ----------
% 
% An item of evidence is available if it was added at or before
% the current investigation stage.
available(Id, Source, Claim) :-
    current_stage(Stage),
    evidence(AddedAt, Id, Source, Claim),
    AddedAt =< Stage.

% An item is withdrawn now if its withdrawal occurred at or
% before the current investigation stage.
withdrawn_now(Id) :-
    current_stage(Stage),
    withdrawn(At, Id),
    At =< Stage.

% A claim is accepted if its evidence is available and it has
% not been withdrawn.
accepted(Claim) :-
    available(Id, _, Claim),
    \+ withdrawn_now(Id).

% ---------- 5. Inference rules ----------

spouse(X, Y) :-
    marriage(X, Y);
    marriage(Y, X).

% A person is accused if Tiresias accuses them concerning Laius.
accused(Person) :-
    accepted(accusation(Person, laius)).

% A person is a suspect if they killed a traveler at the same
% place where Laius died, and the descriptions match.
suspect(Person) :-
    accepted(death(laius, Place)),
    accepted(killed(Person, Traveler, Place)),
    accepted(description(laius, Description)),
    accepted(description(Traveler, Description)).

% A person is adopted if the messenger received a child from
% a shepherd, delivered that child to Polybus, and the child
% is later identified as that person.
adopted(Person) :-
    accepted(received_infant(Messenger, Shepherd, Child)),
    accepted(delivered_infant(Messenger, polybus, Child)),
    accepted(adult_identity(Child, Person)),
    dif(Messenger, Shepherd).

% The shepherd and messenger chain identifies the exposed child
% as a particular adult.
identified_child(Child, Person) :-
    accepted(received_infant(Messenger, Shepherd, Child)),
    accepted(handed_over(Shepherd, Messenger, Child)),
    accepted(adult_identity(Child, Person)).

% A directly stated biological-parent claim is accepted only if
% its evidence has not been withdrawn.
biological_parent(Parent, Person) :-
    accepted(biological_parent(Parent, Person)).

% The father is derived from the shepherd's testimony.
biological_parent(Father, Person) :-
    identified_child(Child, Person),
    accepted(child_of(Child, Father, _)).

% The mother is derived from the shepherd's testimony.
biological_parent(Mother, Person) :-
    identified_child(Child, Person),
    accepted(child_of(Child, _, Mother)).

biological_father(Parent, Child):-
    biological_parent(Parent, Child),
    male(Parent).
biological_mother(Parent, Child):-
    biological_parent(Parent, Child),
    female(Parent).

% A person is a murderer if they killed a traveler, the traveler
% is accepted to be the victim, and the victim died at that place.
murderer(Person, Victim) :-
    accepted(killed(Person, Traveler, Place)),
    accepted(same_person(Traveler, Victim)),
    accepted(death(Victim, Place)).

% A person killed a parent if they murdered that person and that
% person is their biological parent.
killed_parent(Person, Parent) :-
    murderer(Person, Parent),
    biological_parent(Parent, Person).

% A person is married to a biological parent if they are spouses
% and the other person is their biological parent.
married_to_parent(Person, Parent) :-
    spouse(Person, Parent),
    biological_parent(Parent, Person).

% Oedipus' true biological identity is established by the
% shepherd's testimony.
true_identity(Person, Father, Mother) :-
    identified_child(Child, Person),
    accepted(child_of(Child, Father, Mother)).




% =================== Investigation ======================
