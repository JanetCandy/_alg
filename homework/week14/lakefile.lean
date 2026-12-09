import Lake
open Lake DSL

package «lambda-lean» where
  version := v!"0.1.0"

lean_lib «LambdaCalculus» where
  roots := #[`LambdaCalculus]

@[default_target]
lean_exe «lambda-lean» where
  root := `Main