import Vel.Alg
import Mathlib.Basic.Complex.Basic

/-!
# 대수의 의미 (denotation)

각 VEL 대수 `A`에 그 객체들의 Lean 타입 `⟪A⟫`(`denote A`)를 대응시킨다.

| VEL 대수 | 의미 |
| --- | --- |
| `Bool`, `Int`, `Real`, `Complex` | `Bool`, `ℤ`, `ℝ`, `ℂ` |
| `Card` | `ℕ∞` |
| `Idx(n)` | `{i : ℕ // i < n}` |
| `Not` | `Empty` (객체가 없다) |
| `A ⇒ B` | `⟪A⟫ → ⟪B⟫` |
| `∗ₙ(K₀, …, Kₙ₋₁)` | `⟪K₀⟫ × (⋯ × (⟪Kₙ₋₁⟫ × Unit))` (`Unit = ∗₀()`의 의미는 `Unit`) |
| `K^(d₀, …, dₚ₋₁)` | `Idx(d₀) × ⋯ × Idx(dₚ₋₁) × Unit → ⟪K⟫` |
| `Any` | `Any`를 포함하지 않는 모든 대수 `A`와 `⟪A⟫`의 객체 쌍 |

## `Any` (결정됨 2026-12-02)

`Any`는 **`Any`를 쓰지 않고** 스칼라 대수와 대수 연산(곱, 배열, 함수)으로 만들 수 있는 모든 대수의 객체를
포함한다. 객체는 원래 대수를 꼬리표로 가진다(`Σ A, ⟪A⟫`). `Any`를 포함하는 대수(`Any` 자신, `Any ⇒ Int` 등)는
`Any`의 의미에 들어가지 않으므로, `Any`의 의미가 자기 자신을 참조하는 순환이 생기지 않는다.

이를 위해 의미를 `Any`의 의미 `X`에 대한 매개변수로 먼저 정의하고(`denoteWith X`), `Any`가 없는 대수의 의미는
`X`와 관계없다는 것(`denoteWith_anyFree`)을 이용한다.
-/

namespace Vel

open Alg

/-! ## 인덱스 -/

/-- `Idx(n) := [0, n)`의 의미: `n`보다 작은 자연수. `n = ⊤`이면 모든 자연수다. -/
def Idx (n : Card) : Type := { i : ℕ // (i : ℕ∞) < n }

/-- 배열 정의역 `Idx(d₀) ∗ ⋯ ∗ Idx(dₚ₋₁)`의 의미. -/
def Idxs : List Card → Type
  | [] => Unit
  | n :: ds => Idx n × Idxs ds

/-! ## `Any`의 의미를 매개변수로 둔 의미 -/

mutual
/-- `Any`의 의미가 `X`일 때 대수의 의미. -/
def denoteWith (X : Type) : Alg → Type
  | .bool => Bool
  | .int => ℤ
  | .real => ℝ
  | .complex => ℂ
  | .card => ℕ∞
  | .idx n => Idx n
  | .any => X
  | .not => Empty
  | .fn A B => denoteWith X A → denoteWith X B
  | .prod Ks => denoteListWith X Ks
  | .arr K d => Idxs d → denoteWith X K

/-- 곱 `∗ₙ(K₀, …, Kₙ₋₁)`의 의미: 항목들의 의미를 오른쪽으로 묶은 튜플. -/
def denoteListWith (X : Type) : List Alg → Type
  | [] => Unit
  | K :: Ks => denoteWith X K × denoteListWith X Ks
end

mutual
/-- `Any`가 없는 대수의 의미는 `Any`의 의미와 관계없다. -/
theorem denoteWith_anyFree (X Y : Type) :
    (A : Alg) → A.anyFree = true → denoteWith X A = denoteWith Y A
  | .bool, _ | .int, _ | .real, _ | .complex, _ | .card, _ | .idx _, _ | .not, _ => by
      simp [denoteWith]
  | .any, h => by simp [Alg.anyFree] at h
  | .fn A B, h => by
      simp only [Alg.anyFree, Bool.and_eq_true] at h
      simp only [denoteWith]
      rw [denoteWith_anyFree X Y A h.1, denoteWith_anyFree X Y B h.2]
  | .prod Ks, h => by
      simp only [Alg.anyFree] at h
      simp only [denoteWith]
      exact denoteListWith_anyFree X Y Ks h
  | .arr K d, h => by
      simp only [Alg.anyFree] at h
      simp only [denoteWith]
      rw [denoteWith_anyFree X Y K h]

theorem denoteListWith_anyFree (X Y : Type) :
    (Ks : List Alg) → Alg.anyFreeList Ks = true → denoteListWith X Ks = denoteListWith Y Ks
  | [], _ => by simp [denoteListWith]
  | K :: Ks, h => by
      simp only [Alg.anyFreeList, Bool.and_eq_true] at h
      simp only [denoteListWith]
      rw [denoteWith_anyFree X Y K h.1, denoteListWith_anyFree X Y Ks h.2]
end

/-! ## `Any`와 최종 의미 -/

/-- `Any`를 포함하지 않는 대수. -/
def FreeAlg : Type := { A : Alg // A.anyFree = true }

/-- `Any`의 의미: `Any`가 없는 대수 `A`와 그 객체의 쌍.
    `A`에 `Any`가 없으므로 `X`에 무엇을 넣어도 같다(`denoteWith_anyFree`). 여기서는 `Empty`를 넣는다. -/
def AnyVal : Type := Σ A : FreeAlg, denoteWith Empty A.1

/-- 대수의 의미 `⟪A⟫`. -/
def denote : Alg → Type := denoteWith AnyVal

/-- `⟪A⟫ = denote A`. Mathlib의 몫 표기 `⟦a⟧`와 겹치지 않게 `⟪⟫`를 쓴다. -/
scoped notation "⟪" A "⟫" => denote A

theorem denote_any : ⟪Alg.any⟫ = AnyVal := by
  unfold denote; rw [denoteWith]

/-- `Any`가 없는 대수의 객체를 `Any`의 객체로 넣는다(`A <: Any`의 변환). -/
def toAny (A : Alg) (h : A.anyFree = true) (a : ⟪A⟫) : AnyVal :=
  ⟨⟨A, h⟩, cast (denoteWith_anyFree AnyVal Empty A h) a⟩

/-- `toAny`는 단사다: 서로 다른 객체는 `Any` 안에서도 다르다. -/
theorem toAny_injective (A : Alg) (h : A.anyFree = true) :
    Function.Injective (toAny A h) := by
  intro a b hab
  have hc : Equiv.cast (denoteWith_anyFree AnyVal Empty A h) a
      = Equiv.cast (denoteWith_anyFree AnyVal Empty A h) b :=
    eq_of_heq (Sigma.mk.inj hab).2
  exact (Equiv.cast _).injective hc

end Vel
