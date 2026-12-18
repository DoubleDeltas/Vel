# vel-lean

VEL 타입 시스템(`docs/type-system.md`)의 Lean 4 형식화. 목표는 타입 시스템의 건전성 증명이다.

| 파일 | 내용 | 문서 |
| --- | --- | --- |
| `Vel/Card.lean` | 기수 `Card := ℕ∞` (Mathlib `ENat`, 순서는 Mathlib이 제공) | 2.2 |
| `Vel/Alg.lean` | 대수 `Alg`: 스칼라, `Idx(n)`, `Any`, `Not`, 함수 `⇒`, `n`항 곱, 배열 `K^𝐝` | 2.2, 2.4 |
| `Vel/Subalg.lean` | 부분대수 `<:`(문서 규칙을 구성자로), 상호 부분대수 `<:>`, 유도 결과 | 2.3, 2.4 |
| `Vel/Type.lean` | 타입 = 대수 + 포맷 (포맷은 3장이 정해질 때까지 매개변수) | 1 |
| `Vel/Denote.lean` | 각 대수의 Lean 타입 의미, `Any`를 `Any` 없는 대수들의 태그된 합으로 해석 | 2.2–2.4 |

빌드: `lake exe cache get` 후 `lake build` (툴체인은 `lean-toolchain`, elan이 설치한다)

의존성: Mathlib(`lakefile.toml`의 `[[require]]`, 버전은 `lake-manifest.json`이 고정). Mathlib 소스와 빌드 결과는 `.lake/`에 받아지며 Git에 넣지 않는다(`.gitignore`). `lake exe cache get`은 미리 빌드된 Mathlib을 내려받아 직접 빌드하는 시간을 아낀다.

## 모델링 결정
- 곱은 이항 연산이 아니라 목록 하나를 받는 `prod (Ks : List Alg)`다. 결합법칙이 없다는 성질이 구문에서 바로 드러난다.
- 합 대수 `A | B`는 VEL에서 직접 다루지 않으므로 구성자로 두지 않는다. 곱의 함수화 규칙은 "모든 항목의 상계 `U`"로 쓴다. 공역의 공변성 때문에 최소 상계로 쓴 규칙과 같다.
- `Any`는 `Any`를 포함하지 않는 대수만을 태그로 가진 합(`Σ A : FreeAlg, denote A`)이다. 따라서 자기참조가 없고, 각 태그가 보존되어 `Any` 안의 값도 원래 대수별로 구별된다.
- `denoteWith X A`는 `Any`의 의미를 임의의 `X`로 매개변수화한다. `Any`가 없는 대수는 `X`와 무관하다는 정리로 `AnyVal`을 구성한다.
- `SubAlg`는 아직 구문적 정의다. 다음 증명 단계는 각 규칙이 의미상 값을 보존하는 변환을 유도함을 연결하는 것이다. 그 뒤 중복 유도 경로가 같은 변환을 준다는 문서의 일관성 조건을 증명해야 한다.
