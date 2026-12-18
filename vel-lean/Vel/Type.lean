import Vel.Subalg

/-!
# 타입 = 대수 + 포맷 (type-system.md 1장)

대수가 `K`, 포맷이 `F`인 타입(문서 표기: `K` 아래 밑줄, 그 아래 `F`).
포맷의 구성(3장)은 아직 정해지지 않았으므로 매개변수 `Fmt`로 둔다.
-/

namespace Vel

/-- VEL 타입. -/
structure Ty (Fmt : Type) where
  /-- 객체가 수행할 수 있는 연산 -/
  alg : Alg
  /-- 값을 읽고 쓰는 방법, 연산이 수행되는 방법(null 가능성 포함) -/
  fmt : Fmt

end Vel
