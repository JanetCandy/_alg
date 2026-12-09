import LambdaCalculus.Basic

namespace LambdaCalculus

/-- 單步 β-歸約關係 -/
inductive BetaStep : Term → Term → Prop where
  | beta (x : String) (body arg : Term) :
      BetaStep (Term.app (Term.lam x body) arg) (subst x arg body)
  | appL {t1 t1' : Term} (t2 : Term) :
      BetaStep t1 t1' → BetaStep (Term.app t1 t2) (Term.app t1' t2)
  | appR (t1 : Term) {t2 t2' : Term} :
      BetaStep t2 t2' → BetaStep (Term.app t1 t2) (Term.app t1 t2')
  | lam (x : String) {body body' : Term} :
      BetaStep body body' → BetaStep (Term.lam x body) (Term.lam x body')

/-- 反身遞移閉包：零步或多步 β-歸約 -/
inductive MultiStep : Term → Term → Prop where
  | refl (t : Term) : MultiStep t t
  | step {t1 t2 t3 : Term} :
      BetaStep t1 t2 → MultiStep t2 t3 → MultiStep t1 t3

lemma single_to_multi {t1 t2 : Term} (h : BetaStep t1 t2) : MultiStep t1 t2 :=
  MultiStep.step h (MultiStep.refl t2)

lemma multi_trans {t1 t2 t3 : Term} (h1 : MultiStep t1 t2) (h2 : MultiStep t2 t3) :
    MultiStep t1 t3 := by
  induction h1 with
  | refl _ => exact h2
  | step hs _ ih => exact MultiStep.step hs (ih h2)

lemma multi_appL {t1 t1' : Term} (t2 : Term) (h : MultiStep t1 t1') :
    MultiStep (Term.app t1 t2) (Term.app t1' t2) := by
  induction h with
  | refl _ => exact MultiStep.refl _
  | step hs _ ih => exact MultiStep.step (BetaStep.appL t2 hs) ih

lemma multi_appR (t1 : Term) {t2 t2' : Term} (h : MultiStep t2 t2') :
    MultiStep (Term.app t1 t2) (Term.app t1 t2') := by
  induction h with
  | refl _ => exact MultiStep.refl _
  | step hs _ ih => exact MultiStep.step (BetaStep.appR t1 hs) ih

end LambdaCalculus