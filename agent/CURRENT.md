# 진행 중인 작업 (2026-11-20)

`CONTEXT.md`가 전체 맥락이고, 이 파일은 **지금 하던 작업**만 적는다. 작업이 끝나면 내용을 `CONTEXT.md`로 옮기고 이 파일은 비우거나 지운다.

## 지금 상태

- `24b801f`: 아래 1, 2의 문서 반영 커밋 (푸시됨). 코드는 아직 안 바뀜.
- **커밋 안 한 문서 변경**: 아래 3(함수 대수 표기 `A => B`, 커링).

### 3. 함수 대수 표기 `A => B` (문서 반영 완료, 2026-11-20)
`CONTEXT.md` 5절 "함수 대수 표기"에 요약. `Func(A, B)` → `A => B`(수식 `\Rightarrow`), 오른쪽 결합 연쇄 = 커링, 함수 값 호출 `e(…)` 추가.

### 4. 기수 범위 `Idx(n) := [0, n)`와 배열 호출 `A(I)` (문서 반영 완료, 2026-11-20)
`CONTEXT.md` 5절 "기수 범위 `Idx`와 배열 호출"에 요약.

### 1. VEL 함수 오버로딩 설계 (문서 반영 완료)
`CONTEXT.md` 5절 "곱과 오버로딩 (결정됨 2026-11-19)"에 요약. 문서: `type-system.md` 1.4.1(곱), 1.10, 1.11(함수 이름과 오버로딩), `vel-grammar.md` 2.5(`null`, `Unit`), 3.2, 4.11.
- 곱 `A * B`는 결합하지 않고, 항등원 `Unit`, 같은 모양 곱은 배열, 모양 다른 곱은 대입·분해·인자만.
- 함수는 인자 하나(매개변수 목록 = 구조 분해). `f(x: Real, y: Real)`의 시그니처는 `f{Real * Real}` = `f{Real^2}`(= `f{Vec(2, Real)}`).
- 정의 `abs(x: Real, y: Real): Real => …`, `f{S} = 식`, `x = null`, `f{S} = null`(삭제).
- Card의 ⊥ 폐지: 기수가 될 수 없는 결과는 그냥 오류(Not처럼 취급, 실행 시 NPE).

### 2. 거듭 곱 표기 (문서 반영 거의 완료)
결정(2026-11-20): `Vec(n, K)` → `K^n`, `Mat(m, n, K)` → `K^{(m, n)}`, `Array(d…, K)` → `K^{(d…)}`. 벡터 `K^n = K^{(n, 1)}`(열벡터 유지).
- 문서 수식은 `\mathbb K^{n}`, `\mathrm{Real}^{(3, 4)}` 등으로 바꿈(4개 문서 완료).
- VEL 문법: **거듭 곱 연산 `^`** 추가(`Real^3`, `Real^(3, 4)`, `Real^inf`). `Vec`, `Mat`, `Array`는 **별칭**으로 남김. `vel-grammar.md` 4.11과 5절 요약(`algebraPower`)에 반영.
- `CONTEXT.md`에 결정 항목과 수식 표기 관례를 추가함. 이전 항목의 `Vec(…)` 표기는 "별칭으로 읽는다"고 적어 두고 그대로 둠.
- 확인함: `type-system.md` 1.1의 표·별칭과 `vel-grammar.md` 4.11의 `^` 설명(`(Real^3)^2 = Real^(2, 3)`, 1.4.1의 `K^2 * K^2 * K^2 = K^(3, 2)`)이 서로 맞음.
  - 커밋은 사용자가 요청할 때(요청하면 푸시까지).

## 다음 단계 (사용자와 합의된 순서)
1. 위 문서 변경 마무리 → 사용자 확인 → 커밋.
2. **제네릭 규칙 설계**(대수를 생략한 매개변수 `i => x[i]`, `f(x, y) => …`): 사용자가 "확립하자"고 함. 아직 시작 안 함.
3. 문법 구현: `Vel.g4`에 함수 정의, `f{대수}` 시그니처, `null`, `Unit`, 곱 `*`, 거듭 곱 `^` 반영.
4. 함수 대수 모델(`Func`, 곱) + VEL 함수 호출 구현(C 방식: 호출마다 인자 해상도로 구체화, 재귀는 인자 타입별 함수).

## 이 작업에서 확인한 사실
- 이전 대화 기록은 `C:\Users\구본웅\.claude\projects\D--My-Dream-whatIMade-Vel\*.jsonl`. 원문이 필요하면 Grep으로 찾는다(파이썬으로 열면 자동 모드가 막음).
- Windows Git Bash에서 heredoc 안의 `\\`가 깨질 수 있다. 문서 일괄 수정 스크립트는 파일로 쓴 뒤 실행하고 바로 지운다.
- `D:\tmp_velx`(javap 확인용 임시 폴더)는 안전 검사로 못 지웠다. 사용자에게 알렸다.

## Lean 형식화 시작 (2026-11-30)
- `docs/type-system.md`가 새 판본(사람이 쓴 문서, AI는 수정하지 않음)이다. 옛 판본은 `docs/type-system-legacy.md`.
- `vel-lean/`: Lean 4 프로젝트(`lakefile.toml`, `lean-toolchain`). `Vel/Card.lean`(기수와 순서), `Vel/Alg.lean`(대수 구문), `Vel/Subalg.lean`(부분대수 `SubAlg`, 문서 규칙을 구성자로 + 유도 결과), `Vel/Type.lean`(대수 + 포맷, 포맷은 매개변수).
- 툴체인 `leanprover/lean4:v4.36.0`(elan 4.4.0). `lake build` 통과(2026-11-30).
- elan은 `%USERPROFILE%\.elan\bin`에 있다. 사용자 PATH에는 들어 있지만 이미 열린 셸에는 없을 수 있으니 `$env:Path = "$env:USERPROFILE\.elan\bin;$env:Path"`를 앞에 붙인다.
- Mathlib 의존(2026-12-02): `lakefile.toml`의 `[[require]] mathlib`(rev `v4.36.0`), 정확한 커밋은 `lake-manifest.json`이 고정하며 이 파일은 Git에 넣는다. Mathlib 소스·빌드(약 6.8GB)는 `.lake/`에 있고 `.gitignore`로 제외된다. 새로 받은 뒤에는 `lake exe cache get` → `lake build`.
- `Card`는 직접 정의하지 않고 Mathlib의 `ℕ∞`(`abbrev Card := ℕ∞`)를 쓴다. 자연수는 `(n : Card)`, 무한은 `⊤`. 순서 성질은 Mathlib `LinearOrder`에서 온다.
- 빌드 경고: Mathlib이 모듈 시스템용이라 `Vel/Card.lean` 맨 앞에 `module`을 붙이라는 경고가 나온다(오류 아님, 아직 대응 안 함).
- 의미 해석 구현 (2026-12-02): `Vel/Denote.lean`에서 `Alg → Type` 해석 구현. `Bool`/`ℤ`/`ℝ`/`ℂ`/`ℕ∞`, 인덱스 서브타입, `Not = Empty`, 함수, 리스트형 이종 곱(빈 곱 `Unit`), 배열을 정의역 인덱스 튜플에서 원소 대수로 가는 함수로 해석. Mathlib 실수·복소수는 `Mathlib.Basic.Complex.Basic`이 가져옴.
- 사용자의 Any 결정: `Any`는 Any를 포함하지 않는 모든 대수(기저 scalar + 곱/배열/함수로 유한 구성)의 값을 원래 대수 태그와 함께 포함. `Alg.anyFree`가 구문상 Any 부재를 판정. `denoteWith X`로 Any 해석을 매개변수화하고 Any-free 대수 해석이 `X`와 무관하다는 정리를 증명해 `AnyVal := Σ A : FreeAlg, denoteWith Empty A`로 순환 없이 정의. `toAny` 삽입 및 단사도 증명.
- `SubAlg.sub_any`를 Any-free 대수에만 적용되도록 제한(Any 자체는 반사성). 아직 그 밖의 변환/경로 일관성 증명은 안 됨.
- `lake build` 성공, `lake env lean Vel/Denote.lean` 직접 검증 성공(2026-12-02). `sorry` 없음. IDE 진단은 변경 전 stale 상태로 보였음.
- 다음: 대수의 의미(denotation) 정의 → 각 부분대수 규칙의 변환 존재 + 유도 경로 무관(일관성, 2.3절) 증명.
