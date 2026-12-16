import LambdaCalculus.Reduction

namespace LambdaCalculus

def idTerm : Term :=
  Term.lam "x" (Term.var "x")

def kTerm : Term :=
  Term.lam "x" (Term.lam "y" (Term.var "x"))

/-- Church True: λt. λf. t -/
def cTrue : Term :=
  Term.lam "t" (Term.lam "f" (Term.var "t"))

/-- Church False: λt. λf. f -/
def cFalse : Term :=
  Term.lam "t" (Term.lam "f" (Term.var "f"))

/-- Church AND: λp. λq. p q false -/
def cAnd : Term :=
  Term.lam "p" (Term.lam "q"
    (Term.app (Term.app (Term.var "p") (Term.var "q")) cFalse))

/-- Church NOT: λp. p false true -/
def cNot : Term :=
  Term.lam "p"
    (Term.app (Term.app (Term.var "p") cFalse) cTrue)

/-- 最外層優先的單步 β-歸約函式（供可執行求值使用） -/
def stepOnce : Term → Option Term
  | Term.app (Term.lam x body) arg => some (subst x arg body)
  | Term.app t1 t2 =>
      match stepOnce t1 with
      | some t1' => some (Term.app t1' t2)
      | none =>
          match stepOnce t2 with
          | some t2' => some (Term.app t1 t2')
          | none => none
  | Term.lam x body =>
      match stepOnce body with
      | some body' => some (Term.lam x body')
      | none => none
  | Term.var _ => none

/-- 帶步數上限（fuel）的歸約求值器 -/
def normalize (fuel : Nat) (t : Term) : Term :=
  match fuel with
  | 0 => t
  | fuel' + 1 =>
      match stepOnce t with
      | none => t
      | some t' => normalize fuel' t'

theorem id_beta (a : Term) : BetaStep (Term.app idTerm a) a := by
  have h := BetaStep.beta "x" (Term.var "x") a
  simpa [idTerm, subst] using h

theorem k_two_step (a b : Term) :
    MultiStep (Term.app (Term.app kTerm a) b) a := by
  have h1 : BetaStep (Term.app kTerm a) (Term.lam "y" a) := by
    simpa [kTerm, subst] using (BetaStep.beta "x" (Term.lam "y" (Term.var "x")) a)
  have h2 : BetaStep (Term.app (Term.lam "y" a) b) a := by
    simpa [subst] using (BetaStep.beta "y" a b)
  exact MultiStep.step (BetaStep.appL b h1) (MultiStep.step h2 (MultiStep.refl a))

theorem cNot_true_to_false :
    MultiStep (Term.app cNot cTrue) cFalse := by
  have s1 : BetaStep (Term.app cNot cTrue)
      (Term.app (Term.app cTrue cFalse) cTrue) := by
    simpa [cNot, subst] using
      (BetaStep.beta "p" (Term.app (Term.app (Term.var "p") cFalse) cTrue) cTrue)
  have s2 : BetaStep (Term.app cTrue cFalse) (Term.lam "f" cFalse) := by
    simpa [cTrue, subst] using
      (BetaStep.beta "t" (Term.lam "f" (Term.var "t")) cFalse)
  have s3 : BetaStep (Term.app (Term.lam "f" cFalse) cTrue) cFalse := by
    simpa [subst] using (BetaStep.beta "f" cFalse cTrue)
  exact MultiStep.step s1
    (MultiStep.step (BetaStep.appL cTrue s2)
      (MultiStep.step s3 (MultiStep.refl cFalse)))

#eval normalize 20 (Term.app idTerm (Term.var "z"))
#eval normalize 20 (Term.app (Term.app kTerm (Term.var "a")) (Term.var "b"))
#eval normalize 20 (Term.app cNot cTrue)

end LambdaCalculus