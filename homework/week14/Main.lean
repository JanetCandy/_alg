import LambdaCalculus.Church

open LambdaCalculus

def main : IO Unit := do
  let ex1 := Term.app idTerm (Term.var "u")
  let ex2 := Term.app (Term.app kTerm (Term.var "m")) (Term.var "n")
  let ex3 := Term.app (Term.app cAnd cTrue) cFalse
  IO.println s!"id u       => {normalize 20 ex1}"
  IO.println s!"K m n      => {normalize 20 ex2}"
  IO.println s!"and T F    => {normalize 20 ex3}"