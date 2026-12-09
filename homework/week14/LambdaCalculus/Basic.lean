namespace LambdaCalculus

inductive Term : Type where
  | var : String → Term
  | app : Term → Term → Term
  | lam : String → Term → Term
  deriving Repr, DecidableEq

def toStringTerm : Term → String
  | Term.var x => x
  | Term.app t1 t2 => s!"({toStringTerm t1} {toStringTerm t2})"
  | Term.lam x body => s!"(λ{x}. {toStringTerm body})"

instance : ToString Term where
  toString := toStringTerm

/-- 將 Term 中自由出現的變數 `x` 替換為 `s`（遇同名繫結變數時停止向內替換） -/
def subst (x : String) (s : Term) : Term → Term
  | Term.var y => if x == y then s else Term.var y
  | Term.app t1 t2 => Term.app (subst x s t1) (subst x s t2)
  | Term.lam y body =>
      if x == y then Term.lam y body
      else Term.lam y (subst x s body)

@[simp]
lemma subst_var_eq (x : String) (s : Term) :
    subst x s (Term.var x) = s := by
  simp [subst]

@[simp]
lemma subst_lam_same (x : String) (s body : Term) :
    subst x s (Term.lam x body) = Term.lam x body := by
  simp [subst]

end LambdaCalculus