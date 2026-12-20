---- MODULE Contract ----
\* sync: a62794410ce4daf1d36234bbef75d5ef70ac4acf
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@a627944
\* anchor accepted: verification/model.k:5@a627944
\* anchor post: verification/model.k:5@a627944
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3}
Observed == {1,2,3}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@a627944
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
