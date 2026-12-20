---- MODULE Contract ----
\* sync: da48073f34ca4ad63d13a96ba3659c62fe17b40c
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@da48073
\* anchor accepted: verification/model.k:5@da48073
\* anchor post: verification/model.k:5@da48073
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3}
Observed == {1,2,3}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@da48073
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
