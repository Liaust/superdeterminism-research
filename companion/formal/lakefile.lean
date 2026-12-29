import Lake
open Lake DSL

package «bell-dependence-sensitivity» where
  leanOptions := #[⟨`autoImplicit, false⟩, ⟨`warningAsError, true⟩]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @
  "56a005855ea17e0b0958f73ec801ae140b0a1679"

lean_lib PathA
lean_lib Pilot
lean_lib Hour
@[default_target]
lean_lib BellSensitivity
