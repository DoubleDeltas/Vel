import Vel.Alg

/-!
# 부분대수 `A <: B` (type-system.md 2.3, 2.4)

`A <: B`: `B`의 객체를 대입할 수 있는 모든 곳에 `A`의 객체를 대입할 수 있다.
문서가 명시한 규칙만 구성자로 둔다. 반사성·추이성(준순서)도 문서의 규칙이므로 구성자다.

이 관계는 아직 **구문적** 정의다. 건전성(각 규칙에 대응하는 변환이 존재하고, 유도 경로와 관계없이
같은 변환이라는 2.3절의 요구)은 대수의 의미(denotation)를 정한 뒤 증명한다.
-/

namespace Vel

open Alg

/-- 부분대수 관계. -/
inductive SubAlg : Alg → Alg → Prop where
  /-- 반사성 -/
  | refl (A : Alg) : SubAlg A A
  /-- 추이성 -/
  | trans {A B C : Alg} : SubAlg A B → SubAlg B C → SubAlg A C
  /-- `Not`은 모든 대수의 부분대수다. -/
  | not_sub (A : Alg) : SubAlg .not A
  /-- `Any`를 포함하지 않는 모든 대수는 `Any`의 부분대수다(`Any` 자신은 반사성으로). -/
  | sub_any {A : Alg} : A.anyFree = true → SubAlg A .any
  /-- `Idx(0) <: Idx(1) <: ⋯ <: Idx(⊤)` -/
  | idx_mono {m n : Card} : m ≤ n → SubAlg (.idx m) (.idx n)
  /-- `Idx(n) <: Card` -/
  | idx_card (n : Card) : SubAlg (.idx n) .card
  /-- `Idx(n) <: Int` -/
  | idx_int (n : Card) : SubAlg (.idx n) .int
  /-- `Int <: Real` -/
  | int_real : SubAlg .int .real
  /-- `Real <: Complex` -/
  | real_complex : SubAlg .real .complex
  /-- 함수 대수: 정의역에 반공변, 공역에 공변. -/
  | fn {A A' B B' : Alg} : SubAlg A' A → SubAlg B B' → SubAlg (A ⇒ B) (A' ⇒ B')
  /-- 곱 대수: 항목별 계층. -/
  | prod {As Bs : List Alg} (hlen : As.length = Bs.length)
      (h : ∀ (i : Nat) (h₁ : i < As.length) (h₂ : i < Bs.length), SubAlg (As[i]'h₁) (Bs[i]'h₂)) :
      SubAlg (.prod As) (.prod Bs)
  /-- 단항 곱 `∗₁(K) <: K` -/
  | prod_one_left (K : Alg) : SubAlg (.prod [K]) K
  /-- 단항 곱 `K <: ∗₁(K)` -/
  | prod_one_right (K : Alg) : SubAlg K (.prod [K])
  /-- 곱의 함수화 `K₀ ∗ ⋯ ∗ Kₙ₋₁ <: Idx(n) ⇒ K₀ | ⋯ | Kₙ₋₁`.
      합 대수(최소 상계) 대신 임의의 상계 `U`로 쓴다. 공역의 공변성 때문에 두 형태는 같은 규칙이다. -/
  | prod_fn {Ks : List Alg} {U : Alg} :
      (∀ K ∈ Ks, SubAlg K U) → SubAlg (.prod Ks) (.idx (Ks.length : Card) ⇒ U)
  /-- 배열: 밑 대수에 의한 계층. -/
  | arr {A B : Alg} {d : List Card} : SubAlg A B → SubAlg (.arr A d) (.arr B d)
  /-- 거듭 곱 `K^n <: K ∗ ⋯ ∗ K` (`n ≥ 1`) -/
  | arr_pow_left (K : Alg) {n : Nat} : 0 < n →
      SubAlg (.arr K [(n : Card)]) (.prod (List.replicate n K))
  /-- 거듭 곱 `K ∗ ⋯ ∗ K <: K^n` (`n ≥ 1`) -/
  | arr_pow_right (K : Alg) {n : Nat} : 0 < n →
      SubAlg (.prod (List.replicate n K)) (.arr K [(n : Card)])
  /-- `K^0 <: Unit` (역은 성립하지 않는다) -/
  | arr_zero_unit (K : Alg) : SubAlg (.arr K [(0 : Card)]) .unit
  /-- 배열의 함수화 `K^(d₀, …, dₚ₋₁) <: Idx(d₀) ∗ ⋯ ∗ Idx(dₚ₋₁) ⇒ K` -/
  | arr_fn (K : Alg) (d : List Card) : SubAlg (.arr K d) (.prod (d.map Alg.idx) ⇒ K)
  /-- 페이징 `K^(d₀, d₁, …) <: Idx(d₀) ⇒ K^(d₁, …)` (랭크 ≥ 2) -/
  | arr_page (K : Alg) (d₀ d₁ : Card) (ds : List Card) :
      SubAlg (.arr K (d₀ :: d₁ :: ds)) (.idx d₀ ⇒ .arr K (d₁ :: ds))

@[inherit_doc] scoped infix:50 " <: " => SubAlg

/-- 상호 부분대수 `A <:> B`. -/
def Mutual (A B : Alg) : Prop := A <: B ∧ B <: A

@[inherit_doc] scoped infix:50 " <:> " => Mutual

namespace Mutual

theorem refl (A : Alg) : A <:> A := ⟨SubAlg.refl A, SubAlg.refl A⟩

theorem symm {A B : Alg} (h : A <:> B) : B <:> A := ⟨h.2, h.1⟩

theorem trans {A B C : Alg} (h₁ : A <:> B) (h₂ : B <:> C) : A <:> C :=
  ⟨SubAlg.trans h₁.1 h₂.1, SubAlg.trans h₂.2 h₁.2⟩

end Mutual

/-! ## 문서의 유도 결과 -/

/-- 단항 곱 `∗₁(K) <:> K` -/
theorem prod_one (K : Alg) : .prod [K] <:> K :=
  ⟨SubAlg.prod_one_left K, SubAlg.prod_one_right K⟩

/-- 거듭 곱 `K^n <:> K ∗ ⋯ ∗ K` (`n ≥ 1`) -/
theorem arr_pow (K : Alg) {n : Nat} (hn : 0 < n) :
    .arr K [(n : Card)] <:> .prod (List.replicate n K) :=
  ⟨SubAlg.arr_pow_left K hn, SubAlg.arr_pow_right K hn⟩

/-- `K^1 <:> K` (거듭 곱과 단항 곱에서 유도, 2.4절) -/
theorem arr_one (K : Alg) : .arr K [(1 : Card)] <:> K :=
  Mutual.trans (arr_pow K Nat.zero_lt_one) (prod_one K)

/-- `Unit <: Idx(0) ⇒ Not` (빈 곱의 함수화, 2.4절) -/
theorem unit_fn : Alg.unit <: (.idx 0 ⇒ .not) :=
  SubAlg.prod_fn (Ks := []) (fun _ h => nomatch h)

/-- 벡터의 함수화 `K^d <: Idx(d) ⇒ K` (배열의 함수화와 단항 곱에서 유도) -/
theorem vec_fn (K : Alg) (d : Card) : Alg.vec K d <: (.idx d ⇒ K) :=
  SubAlg.trans (SubAlg.arr_fn K [d]) (SubAlg.fn (SubAlg.prod_one_right (.idx d)) (SubAlg.refl K))

end Vel
