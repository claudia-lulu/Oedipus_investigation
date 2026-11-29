% =========================================================
/* 
 Oedipus Rex: A Logical Investigation in Prolog
 Authora: Cao Phuong Dang and Brunet-Defrenne Claudia 

 Change only ONE current_stage fact at a time:
   Stage 1 = initial report
   Stage 2 = Tiresias and crossroads evidence
   Stage 3 = adoption evidence
   Stage 4 = final recognition
*/
% =========================================================

:- use_module(library(dif)).

:- discontiguous evidence/4.
:- discontiguous withdrawn/2.

% =================== Facts ======================

% ---------- 2. Characters ----------

male(oedipus).
male(laius).
male(creon).
male(tiresias).
male(polybus).
male(corinthian_messenger).
male(theban_shepherd).

female(jocasta).
female(merope).


% ---------- 3. Known relationships ----------

% Oedipus is married to Jocasta.
marriage(oedipus, jocasta).

% Jocasta was previously married to Laius.
marriage(laius, jocasta).
dead(laius).

% Oedipus was raised by Polybus and Merope in Corinth.
raised_by(oedipus, polybus).
raised_by(oedipus, merope).

% The prophecy is taught to oedipus
prophecy(tiresias, murderer(oedipus, X)):- biological_father(X, oedipus).
prophecy(tiresias, marriage(oedipus, X)):- biological_mother(X, oedipus).

% The prophecy is taught to Laius and Jocasta
prophecy(tiresias, murderer(exposed_child, laius)).
prophecy(tiresias, marriage(exposed_child, jocasta)).


% =================== Rules ======================

% ---------- 4. Evidence availability ----------

/* An item of evidence is available if it was added at or before
 the current investigation stage.*/
available(Id, Source, Claim) :-
    current_stage(Stage),
    evidence(AddedAt, Id, Source, Claim),
    AddedAt =< Stage.

/* An item is withdrawn now if its withdrawal occurred at or
 before the current investigation stage.*/
withdrawn_now(Id) :-
    current_stage(Stage),
    withdrawn(At, Id),
    At =< Stage.

/* A claim is accepted if its evidence is available and it has
 not been withdrawn. */
accepted(Claim) :-
    available(Id, _, Claim),
    \+ withdrawn_now(Id).
xor(X, Y):-
    X , \+Y ;
    \+X , Y.
    
% ---------- 5. Inference rules ----------

% ----------> Relationships
spouse(X, Y) :-
    marriage(X, Y);
    marriage(Y, X).

former_marriage(X, Y) :-
    ( dead(X); dead(Y) ),
    spouse(X,Y).

same_person(X, Y) :- accepted(same_person(X, Y)).
same_person(X, X).

% -------------> Family

/* A person is adopted if the messenger received a child from
 a shepherd, delivered that child to Polybus, and the child
 is later identified as that person.*/
adopted(Person) :-
    accepted(received_infant(Messenger, Shepherd, Child)),
    dif(Messenger, Shepherd),
    accepted(delivered_infant(Messenger, polybus, Child)),
    accepted(adult_identity(Child, Person)).

/* The shepherd and messenger chain identifies the exposed child
 as a particular adult.*/
identified_child(Child, Person) :-
    accepted(received_infant(Messenger, Shepherd, Child)),
    accepted(handed_over(Shepherd, Messenger, Child)),
    accepted(adult_identity(Child, Person)).

/* A directly stated biological-parent claim is accepted only if
 its evidence has not been withdrawn, else we verify, if we found nobody it's unknow.*/
biological_parent(Parent, Person) :-
    xor( ( accepted(biological_parent(Parent, Person));
          (
           identified_child(Child, Person),!,
           (   accepted(child_of(Child, Parent, _)) ; accepted(child_of(Child, _, Parent)))
          )
         )
        ,
        (var(Parent), Parent = unknow)
        ).

% The father is derived from the shepherd's testimony.
biological_father(laius, exposed_child).
biological_father(Parent, Person):-
    biological_parent(Parent, Person),
    (   \+ (Parent == unknow), male(Parent),!;
    Parent == unknow).

% The mother is derived from the shepherd's testimony.
biological_mother(jocasta, exposed_child).
biological_mother(Parent, Person):-
    biological_parent(Parent, Person),
    (   \+ (Parent == unknow), female(Parent),!;
    Parent == unknow).
    

/* Oedipus' true biological identity is established by the
 shepherd's testimony. */
true_identity(Person, Father, Mother) :-
    identified_child(Child, Person),
    accepted(child_of(Child, Father, Mother)).


% ---------------> Crime

% A person is accused if Tiresias accuses them concerning Laius.
accused(Person) :-
    accepted(accusation(Person, laius)).

/* A person is a suspect if they killed a traveler at the same
 place where Laius died, and the descriptions match.*/
suspect(Person) :-
    accepted(death(laius, Place)),
    accepted(killed(Person, Traveler, Place)),
    accepted(description(laius, Description)),
    accepted(description(Traveler, Description)).

/* A person is a murderer if they killed a traveler, the traveler
 is accepted to be the victim, and the victim died at that place.*/
murderer(Person, Victim) :-
    accepted(killed(Person, Traveler, Place)),
    same_person(Traveler, Victim),!,
    accepted(death(Victim, Place)).

/* A person killed a parent if they murdered that person and that
 person is their biological parent.*/
killed_parent(Person, Parent) :-
    murderer(Person, Parent),
    biological_parent(Parent, Person),!.

/* A person is married to a biological parent if they are spouses
 and the other person is their biological parent.*/
married_to_parent(Person, Parent) :-
    spouse(Person, Parent),
    biological_parent(Parent, Person),!.


% -----------------> Prophetie
%killed your father and marry your mother
prophecy_part_realized(X):-
    prophecy(_, murderer(X, Y)),
    biological_father(Y, X),
    murderer(X, Y).
prophecy_part_realized(Y):-
    prophecy(_, murderer(X, Y)),
    biological_father(Y, X),
    murderer(X, Y).

prophecy_part_realized(X):-
    prophecy(_, marriage(X, Y)),
    biological_mother(Y, X),
    spouse(X, Y),!.
prophecy_part_realized(Y):-
    prophecy(_, marriage(X, Y)),
    biological_mother(Y, X),
    spouse(X, Y),!.

prophecy_realized(X):-
    prophecy_part_realized(X),!,
    prophecy_part_realized(X).
    
% if the person is part of a prophecy where she/He can be killed, murdered, or married somenone 
prophecy_victim(X) :- prophecy(_, murderer(X, _)).
prophecy_victim(X) :- prophecy(_, murderer(_, X)).
prophecy_victim(X) :- prophecy(_, marriage(X, _)).
prophecy_victim(X) :- prophecy(_, marriage(_, X)).

% =================== Investigation Stage Clues ======================

% ---------- 6. Stage 1: Initial beliefs ----------
/*init*/

% Oedipus initially believes Polybus is his biological father.
evidence(1, e3, oedipus,
         biological_parent(polybus, oedipus)).

% Oedipus initially believes Merope is his biological mother.
evidence(1, e4, oedipus,
         biological_parent(merope, oedipus)).

% He tries to escape to his destiny like his parents
evidence(2, e17, oedipus,
         leaves_corinth_to_avoid_prophecy).

% Creon reports that Laius was killed at the crossroads.
evidence(1, e1, creon,
         death(laius, crossroads_phocis)).

% The initial report says several robbers killed Laius.
evidence(1, e2, survivor_report_via_creon,
         killed(sevral_robbers, laius, crossroads_phocis)).


% ---------- 7. Stage 2: Suspicion ----------
/* oedipus is the murderer of Laius */

% Tiresias accuses Oedipus of being involved in Laius' death.
evidence(2, e5, tiresias,
         accusation(oedipus, laius)).

% Oedipus recalls killing an older traveler at the crossroads.
evidence(2, e6, oedipus,
         killed(oedipus, older_traveler, crossroads_phocis)).

% Jocasta describes Laius as an older man in a carriage.
evidence(2, e7, jocasta,
         description(laius, older_man_in_carriage)).

% Oedipus describes the traveler he killed in the same way.
evidence(2, e8, oedipus,
         description(older_traveler, older_man_in_carriage)).

% ---------- 8. Stage 3: Adoption evidence ----------
/* oedipus is adopted */

% polybus is dead
evidence(3, e18, corinthian_messenger,
         death(polybus, corinth)).

/* The Corinthian messenger received an exposed baby from
 a Theban shepherd.*/
evidence(3, e9, corinthian_messenger,
         received_infant(corinthian_messenger,
                         theban_shepherd, exposed_child)).

% The Corinthian messenger delivered that baby to Polybus.
evidence(3, e10, corinthian_messenger,
         delivered_infant(corinthian_messenger,
                          polybus, exposed_child)).

% The exposed child grew up to be Oedipus.
evidence(3, e11, corinthian_messenger,
         adult_identity(exposed_child, oedipus)).

/* The initial beliefs that Polybus and Merope were Oedipus'
 biological parents are withdrawn.*/
withdrawn(3, e3).
withdrawn(3, e4).

% ---------- 9. Stage 4: Final recognition ----------
/* true identity of oedipus's parents is revealed*/ 

% Laius and Jocasta abandon their child
evidence(4, e17, theban_shepherd,
         abandoned_child(laius, jocasta, exposed_child)).

/* The Theban shepherd states that the exposed child was the
 child of Laius and Jocasta.*/
evidence(4, e12, theban_shepherd,
         child_of(exposed_child, laius, jocasta)).

/* The shepherd confirms that he gave the child to the
 Corinthian messenger.*/
evidence(4, e13, theban_shepherd,
         handed_over(theban_shepherd,
                     corinthian_messenger, exposed_child)).

/* The investigation accepts that the older traveler killed by
 Oedipus was Laius. This is an investigative conclusion,
 not a new eyewitness statement.*/
evidence(4, e14, investigative_resolution,
         same_person(older_traveler, laius)).

/* The original report that several robbers killed Laius is
 no longer accepted.*/
withdrawn(4, e2).

% =================== Demonstration queries ======================
% ---------- 1. Investigation control ----------

%current_stage(1).
%current_stage(2).
%current_stage(3).
current_stage(4).

% ---------- 10. Demonstration queries ----------
/*
 Load the file:
   ?- consult('oedipus.pl').

 Stage 1 queries:
   ?- prophecy_victim(X).
   ?- accepted(killed(sevral_robbers, laius, crossroads_phocis)).
   ?- murderer(X, laius).
   ?- accepted(biological_parent(polybus, oedipus)).
   ?- prophecy_victim(polybus).
   ?- prophecy_part_realized(laius).

 Stage 2 queries:
   ?- accused(oedipus).
   ?- suspect(oedipus).
   ?- murderer(oedipus, laius). %just a suspect so false

 Stage 3 queries:
   ?- adopted(oedipus).
   ?- accepted(biological_parent(polybus, oedipus)).
   ?- raised_by(oedipus, polybus).
   ?- biological_parent(Parent, oedipus).
   ?- prophecy_victim(X).

 Stage 4 queries:
   ?- murderer(oedipus, laius).
   ?- true_identity(oedipus, Father, Mother).
   ?- killed_parent(oedipus, Parent).
   ?- married_to_parent(oedipus, Parent).
   ?- accepted(killed(sevral_robbers, laius, crossroads_phocis))..
   ?- prophecy_realized(oedipus).
*/