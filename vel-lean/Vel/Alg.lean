import Vel.Card

/-!
# 대수 (type-system.md 2장)

대수는 값에 수행할 수 있는 연산을 정한다. 값의 표현 방법(해상도, null 가능성 등)은 대수가 아니라
포맷이 다루므로 여기에는 없다(1장 "`null`의 취급에 대해").

합 대수 `A | B`는 VEL에서 직접 다루지 않으므로(2.4절) 구성자로 두지 않는다. 필요한 곳(곱의 함수화)에서는
"모든 항목의 상계"로 바꿔 쓴다(`Vel.SubAlg.prod_fn` 참고).
-/

namespace Vel

/-- VEL 대수. -/
inductive Alg where
  /-- `Bool`: 부울 대수 𝔹 -/
  | bool
  /-- `Int`: 정수 ℤ -/
  | int
  /-- `Real`: 실수 ℝ -/
  | real
  /-- `Complex`: 복소수 ℂ -/
  | complex
  /-- `Card`: 기수 `0 | ℕ | ⊤` -/
  | card
  /-- `Idx(n) := [0, n)`: 크기가 `n`인 축의 인덱스 -/
  | idx (n : Card)
  /-- `Any`: 최대 대수 -/
  | any
  /-- `Not`: 최소 대수. 어떤 객체도 이 대수를 갖지 않는다. -/
  | not
  /-- 함수 대수 `A ⇒ B` -/
  | fn (A B : Alg)
  /-- `n`항 곱 대수 `∗ₙ(K₀, …, Kₙ₋₁)`. 이항 연산이 아니라 목록 하나로 받는다(결합법칙 없음). -/
  | prod (Ks : List Alg)
  /-- 배열 대수 `K^𝐝`. 목록 `d`의 길이가 랭크, `d`가 모양이다. -/
  | arr (K : Alg) (d : List Card)

namespace Alg

/-- 단위대수 `Unit := ∗₀()`. -/
def unit : Alg := prod []

/-- 벡터 대수 `K^n := K^(n)`. -/
def vec (K : Alg) (n : Card) : Alg := arr K [n]

/-- 행렬 대수 `K^(m, n)`. -/
def mat (K : Alg) (m n : Card) : Alg := arr K [m, n]

/-- `A ⇒ B`. 오른쪽 결합: `A ⇒ B ⇒ C = A ⇒ (B ⇒ C)`. -/
scoped infixr:25 " ⇒ " => Alg.fn

end Alg

mutual
/-- 대수가 `Any`를 포함하지 않는가. `Any`는 이런 대수의 객체만 포함한다(결정됨 2026-12-02). -/
def Alg.anyFree : Alg → Bool
  | .any => false
  | .fn A B => A.anyFree && B.anyFree
  | .prod Ks => Alg.anyFreeList Ks
  | .arr K _ => K.anyFree
  | .bool | .int | .real | .complex | .card | .idx _ | .not => true

/-- 목록의 모든 대수가 `Any`를 포함하지 않는가. -/
def Alg.anyFreeList : List Alg → Bool
  | [] => true
  | K :: Ks => K.anyFree && Alg.anyFreeList Ks
end

end Vel
