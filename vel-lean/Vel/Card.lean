import Mathlib.Data.ENat.Basic

/-!
# 기수 `Card` (type-system.md 2.2 "기수 대수")

`Card := 0 | ℕ | ⊤`. 배열의 각 방향 크기를 나타낸다. `⊤`(VEL: `inf`)는 가산 무한 `ℵ₀`이다.

Mathlib의 `ℕ∞`(`ENat = WithTop ℕ`)를 그대로 쓴다. 순서 `0 < 1 < 2 < ⋯ < ⊤`와
반사성·추이성·반대칭성(`le_refl`, `le_trans`, `le_antisymm`)은 Mathlib의 `LinearOrder`가 준다.
-/

namespace Vel

/-- 기수. 자연수 `n`은 `(n : Card)`, `⊤`는 `⊤`로 쓴다. -/
abbrev Card := ℕ∞

end Vel
