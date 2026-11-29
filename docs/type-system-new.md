<!-- 이 문서는 생성된 type-system.md을 재배열하여 사람이 읽기 좋은 형태로 다시 쓰는 안이다. AI는 이 문서를 수정하지 않는다. -->
# VEL 타입 시스템
Version 26-11-29

DoubleDeltas

## 1. 타입의 구성
VEL 프로그램 내부의 변수, 또는 외부에서 선언된 타겟 프로그래밍 언어의 변수는 VEL 프로그램 내부에서 다뤄질 때 VEL 고유의 **타입**(VEL 타입)을 가지며, 허용되지 않은 의미의 연산을 제한하고 표현 방법과 부수 효과를 명시적으로 기술한다.

VEL의 타입 시스템은 다음 주요 속성을 가진다.
- 타겟 프로그래밍 언어의 자료형(data type)의 대수적인 관심 범위(**대수**)와 구현 시 부수 효과(**포맷**)를 분리한다.
- 벡터, 행렬, 텐서, 함수와 같은 수학적 구조체를 다룬다.
- 안전한 암묵적 형 변환
- 현대적인 타입 프로그래밍 언어의 개념과의 호환 (일급 객체, 제네릭, 지연 연산)

### 타입의 표현
VEL에서 타입은 **대수**와 **포맷**이 결합한 것이다.
- **대수**(algebra)는 객체가 수행할 수 있는 연산을 결정한다.
- **포맷**(format)은 타겟 프로그래밍 언어의 객체의 값을 읽어들이거나 쓰는 방법, 대수 연산이 수행되는 방법을 명시한다.

대수가 $K$, 포맷이 $F$인 타입을 이 문서에서는
$$\underset{F}{\underline{K}}$$와 같이 쓴다.

### `null`의 취급에 대해
대부분의 프로그래머는 대수 연산을 수행하며 `null`이 포함된 연산의 결과를 의도하기보다는 특수한 값으로 취급해 별도 처리하는 것을 논리의 가독성과 오류 가능성 배제를 이유로 선호한다.

VEL의 타입 시스템은 자료형의 대수적인 관심사와 부수 효과를 분리하기로 하였으므로, `null` 가능성(nullability)은 부수 효과로 간주하여 **포맷**에서 다룬다. 대수적 레벨에서는 `null`을 서술할 수 없으며, 모든 값은 `null`이 아니라 간주한다. 한편, 포맷 시스템은 Kotlin 타입 시스템에서 우아하게 정립된 Two Type Universes[^1] 규칙을 수용할 것이다.

VEL의 대수는 null이 아닌 값만 다룬다. null은 대수의 객체가 아니며, VEL 코드에서 null을 선언하거나 생성할 수 없다. 타겟 프로그래밍 언어의 자료형이 null을 허용하는지는 대수가 아니라 포맷에서 표현한다. 따라서 null 가능성이 있는 타겟 값을 VEL에서 사용하려면, VEL의 연산에 넘기기 전에 포맷 규칙에 따라 null이 아님을 확인하거나 별도로 처리해야 한다. 이 확인을 통과한 값의 대수는 그대로 유지된다.

## 2. 대수의 구성
이 절에서 대수에 관한 용어와 기호는 다음과 같다.

- $A$
대수

- $a : A$
객체 $a$의 대수를 $A$로 정의한다.

### 2.1. 대수
**대수**(algebra)는 값이 속하는 수학적 구조다. 값에 수행할 수 있는 연산을 지정한다.

Java에서, `byte`, `short`, `int`, `long`은 기술적으로 서로 다른 타입으로 취급되나, '정수'를 표현하기 위한 목적을 공유하므로 자연스러운 변환 관계가 있다. 이렇게 '정수로 취급되는' 타입에는

- 원시 타입 `byte`, `short`, `int`, `long`
- 제네릭 호환성을 위한 래퍼(Wrapper) 타입 `Byte`, `Short`, `Integer`, `Long`
- `java.math` 패키지의 `BigInteger`

등 다양하게 있으며, 통일되지 않은 타입으로 인한 불필요한 오버로딩은 소스 코드의 가독성을 해친다.

VEL에서는 이들은 모두 $\mathrm{Int}$라는 하나의 대수로 취급되어 같은 연산의 대상으로 취급하여, VEL 프로그램 코드가 대수적 관심사를 위주로 표현될 수 있도록 한다.

### 2.2. 스칼라 대수
**스칼라 대수**(scalar algebra)는 대수의 원자적 대상이다.

#### 스칼라 값 대수
값을 표현하기 위한 스칼라 대수에는 다음과 같은 것이 있다.
- $\mathrm{Bool}$: 부울 대수 ($\mathbb{B}$)
- $\mathrm{Int}$: 정수 ($\mathbb{Z}$)
- $\mathrm{Real}$: 실수 ($\mathbb{R}$)
- $\mathrm{Complex}$: 복소수 ($\mathbb{C}$)

#### 기수 대수
**기수 $\mathrm{Card}$**

기수는 VEL에서 다룰 벡터, 행렬 등의 배열에서 인덱스를 표현하기 위한 스칼라 대수다.

음이 아닌 자연수와 무한대를 나타내는 원소 $\top$(VEL: `inf`)으로 구성되어 있다. (엄밀하게 $\top$은 가산 무한의 크기 $\aleph_0$와 같다.)
  
벡터, 행렬 등의 배열에 대한 각 방향의 크기를 나타낼 때 사용된다.

```math
\mathrm{Card} := 0 \mid \mathbb{N} \mid \top
```

**인덱스 $\mathrm{Idx}(n)$**
인덱스는 주어진 기수 $n : \mathrm{Card}$에 대해 $0$ 이상 $n$ 미만의 정수만 허용하는 스칼라 대수다.

  벡터, 행렬 등의 배열에 대한 인덱스를 나타낼 때 사용된다. 크기가 $n$인 축에 대한 인덱스는 $\mathrm{Idx}(n)$ 타입을 가진다.

```math
\begin{aligned}
\mathrm{Idx}(n) :=& \ [0,n) \\
=& \left\{ i : \mathrm{Card} \mid 0 \le i \lt n \right\} \\
=& \begin{cases}
0 \mid 1 \mid \cdots \mid n-1 && (n \lt \top) \\
0 \mid \mathbb{N} && (n = \top)
\end{cases}
\end{aligned}
```


#### 특수 대수
다음은 대수 비교의 정합성을 위해 정의된 스칼라 대수다.

**최대 대수 $\mathrm{Any}$ (Anything)**

Java의 `Object` (non-null), Kotlin의 `Any` (non-null), Typescript의 `unknown`에 해당한다. 모든 대수를 부분대수로 갖는 대수로, 모든 객체의 대수는 $\mathrm{Any}$의 부분대수다.

**최소 대수 $\mathrm{Not}$ (Nothing)**
Kotlin의 `Nothing?`, Typescript의 `never`, Rust의 `!`에 해당한다. 모든 대수의 부분대수로, 어떠한 객체도 `Not` 타입을 가지지 않는다. 정의되지 않는 연산, 오류의 결과가 되는 대수다.

### 2.3. 대수의 비교
대수 $A$, $B$에 대해 $A \lt: B$라는 것은 다음을 뜻한다.
<table>
<tr><td>
$A$는 $B$의 <b>부분대수</b>(subalgebra)다. 대수 $B$의 객체를 대입할 수 있는 모든 곳에 $a:A$를 대입할 수 있다.
</td></tr>
</table>

또, $A \lt: B$이면서 $B \lt: A$일 때 $A$와 $B$를 **상호 부분대수**(mutual subalgebras)라 하며 $A \lt:\gt B$로 쓴다.

부분대수는 반사성, 추이성을 가진다. 즉, 부분대수는 **준순서 관계**다.
1. **반사성**: 모든 대수 $A$에 대해 $A \lt: A$
2. **추이성**: 모든 대수 $A, B, C$에 대해 $A \lt: B$이고 $B \lt: C$이면 $A \lt: C$

한편, $A = B$이면 반사성에 의해 $A \lt:\gt B$이지만 $A \lt:\gt B$라고 반드시 $A = B$는 아니다.

**상호 부분대수 사이의 변환**
$A \lt:\gt B$이면 $A$의 객체를 $B$의 자리에, $B$의 객체를 $A$의 자리에 쓸 수 있다. 이때 일어나는 두 변환 $A \to B$, $B \to A$는 서로의 역이다. 즉 $a : A$를 $B$의 객체로 바꾼 뒤 다시 $A$의 객체로 바꾸면 $a$ 자신이다.

부분대수의 성립은 어떤 규칙에 따라 유도되어도 모두 같은 변환이어야 한다.

**인덱싱은 정적 대수를 따른다**
객체 $\mathbf a$의 인덱싱 $\mathbf a[i]$의 결과는 $\mathbf a$가 선언된 대수(정적 대수)의 규칙으로 정한다. 부분대수 관계에 따라 $\mathbf a$를 다른 대수 $B$의 자리에 넘기면, 넘겨받은 쪽은 변환된 객체를 $B$의 규칙으로 인덱싱한다.

예를 들어 $\mathbf v : \mathrm{Real}^3$이면 $\mathbf v[0] : \mathrm{Real}$이고 그 값은 $\mathbf v$의 첫 원소다. $\mathbf v$를 1항 곱 $\ast_1(\mathrm{Real}^3)$의 자리에 넘겨 $\mathbf w$로 받으면 $\mathbf w[0] : \mathrm{Real}^3$이고 그 값은 $\mathbf v$ 자신이다. 두 결과는 서로 다른 정적 대수에서의 인덱싱이므로 충돌하지 않는다.

#### 스칼라 대수의 계층
앞서 소개한 스칼라 대수의 계층 구조는 다음과 같다.

<div align="center">
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 520 420" width="520" height="420" style="display: block; margin: 0 auto; max-width: 100%; height: auto;">
  <title>스칼라 대수의 계층</title>
  <desc>Not &lt;: Bool, Not &lt;: [Idxs] &lt;: Int &lt;: Real &lt;: Complex, [Idxs] &lt;: Card. 위의 가로선은 모든 대수가 Any의 부분대수임을, 아래 가로선은 Not이 모든 대수의 부분대수임을 나타낸다.</desc>
  <defs>
    <marker id="scalar-hierarchy-to" viewBox="-7 -5 9 10" refX="0" refY="0" markerWidth="9" markerHeight="10" markerUnits="userSpaceOnUse" orient="auto">
      <path d="M -6,-4 C -3.5,-1.6 -1.2,-0.4 0,0 C -1.2,0.4 -3.5,1.6 -6,4" fill="none" stroke="#000" stroke-width="1.1" stroke-linecap="round"/>
    </marker>
  </defs>
  <rect x="0" y="0" width="520" height="420" fill="#fff"/>
  <g font-family="'Latin Modern Roman', 'CMU Serif', 'Computer Modern', 'Times New Roman', serif" fill="#000" font-size="22" text-anchor="middle" dominant-baseline="central">
    <text x="260" y="36">Any</text>
    <text x="260" y="110">Complex</text>
    <text x="260" y="170">Real</text>
    <text x="260" y="230">Int</text>
    <text x="260" y="290">Idx(<tspan font-style="italic">n</tspan>)</text>
    <text x="405" y="226">Card</text>
    <text x="90" y="290">Bool</text>
    <text x="260" y="368">Not</text>
    <text x="260" y="402" font-size="15" fill="#333">[Idxs] : Idx(0) → Idx(1) → ⋯ → Idx(⊤)</text>
  </g>
  <g stroke="#000" stroke-width="1" fill="none">
    <line x1="40" y1="62" x2="480" y2="62"/>
    <line x1="40" y1="340" x2="480" y2="340"/>
    <rect x="215" y="273" width="90" height="34"/>
  </g>
  <g stroke="#000" stroke-width="1.1" fill="none" marker-end="url(#scalar-hierarchy-to)">
    <line x1="260" y1="340" x2="260" y2="309"/>
    <line x1="260" y1="272" x2="260" y2="244"/>
    <line x1="260" y1="217" x2="260" y2="184"/>
    <line x1="260" y1="157" x2="260" y2="124"/>
    <line x1="260" y1="97" x2="260" y2="62"/>
    <line x1="306" y1="272" x2="378" y2="237"/>
    <line x1="90" y1="340" x2="90" y2="304"/>
    <line x1="90" y1="276" x2="90" y2="62"/>
  </g>
</svg>
</div>
<!--
- $\mathrm{Not} <: \mathrm{Bool}$
- $\mathrm{Not} <: [\mathrm{Idxs}] <: \mathrm{Int} <: \mathrm{Real} <: \mathrm{Complex}$
- $[\mathrm{Idxs}] <: \mathrm{Card}$
($[\mathrm{Idxs}]: \mathrm{Idx}(0) <: \mathrm{Idx}(1) <: \cdots <: \mathrm{Idx}(\top)$)
-->

### 2.4. 대수 연산
VEL은 스칼라 뿐만 아니라 벡터, 행렬, 나아가 다차원 배열(텐서)과 함수 같은 고차원적인 수학적 대상도 다룬다. 이에 대한 타입은 대수 사이의 연산을 통해 구성된 새로운 대수로 나타낼 수 있다.

#### 합 대수 "$`\mid`$"
> 합 대수는 VEL에서 직접 다루지 않지만, 아래의 설명을 위해 소개되는 연산이다.

대수 $A, B$에 대해 $A \mid B$는 부분대수 관계 "$`\lt:`$"가 정의되었을 때 $A$와 $B$의 최소 상계(least upper bound)로 정의한다.

```math
A \mid B := \min \left\{ K \ \vert \ A \lt: K, \ B \lt: K \right\}
```

즉, $A \lt: A \mid B$이고 $B \lt: A \mid B$이며, $A \lt: K$이며 동시에 $B \lt: K$인 모든 대수 $K$에 대해 $A \mid B \lt: K$를 만족하는 대수 중 하나다. (어느 것으로 정해도 조건을 만족하는 다른 모든 대수와 서로 상호 부분대수 관계를 가진다.)

교환법칙, 결합법칙을 만족한다.

여러 대수의 합 $K_0 \mid K_1 \mid \cdots \mid K_{n-1}$도 같은 방식으로 모든 $K_i$의 상계 중 최소인 대수로 정한다. $n = 0$이면 모든 대수가 상계이므로 빈 합은 최소 대수 $\mathrm{Not}$이다.

#### 함수 대수 "$`\Rightarrow`$"
2개의 대수 $A, B$이 주어졌을 때 **함수 대수** $A \Rightarrow B$가 존재한다. 이 때 $A$를 **정의역**(domain), $B$를 **공역**(codomain)이라고 한다.

**오른쪽 결합법칙**
$\Rightarrow$는 오른쪽 결합법칙이 성립한다. 이로서 고차 범함수 대수의 표현이 더 간략해진다.

```math
(A \Rightarrow B \Rightarrow C) = (A \Rightarrow (B \Rightarrow C))
```

**공변성, 반공변성**
함수 대수 $A \Rightarrow B$, $A' \Rightarrow B'$에 대해

```math
A' \lt: A \text{ and } B \lt: B' \Longrightarrow (A \Rightarrow B) \lt: (A' \Rightarrow B')
```

즉, 정의역에 대해 **반공변**(contravariant), 공역에 대해 **공변**(covariant)이다.

#### 곱 대수 "$`\ast_n`$"
$n (\ge 0)$개의 대수 $K_0, K_1, \cdots, K_{n-1}$이 주어졌을 때 **곱 대수** $K_0 \ast K_1 \ast \cdots \ast K_{n-1}$가 존재한다.

대수 연산 $\ast_n$은 다음을 만족한다.

> **원소별 구성**
$n$개 대수의 곱에 대한 객체
곱 대수의 객체 $\mathbf a : K_0 \ast \cdots \ast K_{n-1}$가 존재할 때, 모든 인덱스 $i : \mathrm{Idx}(n)$에 대해 ${\mathbf a}[i] : K_i$를 만족한다.

특히 $0$개 대수의 곱 $\ast_0()$는 유일하며, 이를 **단위대수** $\mathrm{Unit}$로 정의한다.

곱 대수는 다음과 같은 성질이 있다.

**1. $\ast_n$는 타입 간의 이항 연산이 아닌 $n$항 연산이다.**
즉, 연쇄적인 $\ast$ 표기는 다음을 뜻한다.

```math
K_0 \ast K_1 \ast \cdots \ast K_{n-1} := \ast_n(K_0, K_1, \cdots, K_{n-1})
```

**2. 교환법칙, 결합법칙이 성립하지 않는다.**
- 교환법칙: 대수의 순서를 바꾼 곱이 같은 것은 모든 대수가 같을 때, 그리고 그 때에만 성립한다.

```math
K_0 \ast K_1 \ast \cdots \ast K_{n-1} = K_{\sigma(0)} \ast K_{\sigma(1)} \ast \cdots \ast K_{\sigma(n-1)} \\
\iff K_0 = K_{\sigma(0)},\ K_1 = K_{\sigma(1)},\ \cdots,\ K_{n-1} = K_{\sigma(n-1)}
```
- 결합법칙: 왼쪽 곱과 오른쪽 곱 모두 결합법칙이 성립하지 않는다.

```math
(K_0 \ast K_1 \ast \cdots \ast K_{n-1}) \ast K' \ne K_0 \ast K_1 \ast \cdots \ast K_{n-1} \ast K' \\
K' \ast (K_0 \ast K_1 \ast \cdots \ast K_{n-1}) \ne K_0 \ast K_1 \ast \cdots \ast K_{n-1} \ast K'
```

또한 곱 대수끼리 다음과 같은 부분대수 규칙을 가진다.

**단항 곱**
단일 대수의 곱 $\ast_1(K)$은 $K$ 자신과 상호 변환할 수 있다.

```math
\ast_1(K) \lt:\gt K
```

**피연산자에 의한 계층**
$n$개의 모든 인덱스 $i: \mathrm{Idx}(n)$에 대해 $A_i \lt: B_i$가 성립한다면 다음이 성립한다.

```math
A_0\ast A_1\ast\cdots\ast A_{n-1} \lt: B_0\ast B_1\ast\cdots\ast B_{n-1}
```

**함수화**
곱 대수 $K_0\ast K_1\ast\cdots\ast K_{n-1}$에 대해 다음이 성립한다.

```math
K_0\ast K_1\ast\cdots\ast K_{n-1} \lt: \mathrm{Idx}(n) \Rightarrow K_0 \mid K_1 \mid \cdots \mid K_{n-1}
```

특히 $n=0$일 때 합 대수의 항등원이 $\mathrm{Not}$이므로

```math
\mathrm{Unit} \lt: \mathrm{Idx}(0) \Rightarrow \mathrm{Not}
```

#### 배열 대수 $K^\mathbf d$
자연수 $p : \mathbb N$를 길이로 하는 기수 벡터 $\mathbf d := (d_0, d_1, \cdots, d_{p-1})$가 정해졌을 때 배열 대수 $K^{\mathbf d}$가 존재한다. 여기서

```math
K^{\mathbf d} = K^{(d_0, d_1, \cdots, d_{p-1})}
```

이다. 특히
- $p=1$일 때 **벡터 대수**
- $p=2$일 때 **행렬 대수**

라 한다.

이때 자연수 $p$를 **랭크**라 하고, 기수 벡터 $\mathbf d$를 배열 대수의 **모양**(shape)이라 한다.

벡터 대수 $K^{(n)}$은 간단히 $K^n$로도 쓴다.

배열 대수는 다음을 만족한다.

> **(i) 원소별 구성**
배열 대수 $K^{(d_0, d_1, \cdots, d_{p-1})}$의 원소 $\mathbf A : K^{(d_0, d_1, \cdots, d_{p-1})}$가 존재할 때 모든 인덱스 $i_0 : \mathrm{Idx}(d_0), \cdots, i_{p-1} : \mathrm{Idx}(d_{p-1})$에 대해

```math
\mathbf A[i_0, \cdots, i_{p-1}] : K
```

를 만족한다.

> **(ii) 페이징 (paging)**
랭크 $p \ge 2$인 배열 대수 $K^{(d_0, d_1, \cdots, d_{p-1})}$의 원소 $\mathbf A : K^{(d_0, d_1, \cdots, d_{p-1})}$에 대해, 가장 왼쪽 인덱스 $i_0 : \mathrm{Idx}(d_0)$로 페이징한 결과는 다음 대수에 속한다.

```math
\mathbf A[i_0] : K^{(d_1, \cdots, d_{p-1})}
```

이를 반복 적용하면

```math
\mathbf A[i_0][i_1]\cdots[i_{p-1}] = \mathbf A[i_0, \cdots, i_{p-1}] : K
```

주의: (ii)에서 $\mathbf A[i_0][i_1]\cdots[i_{p-1}] = \mathbf A[i_0, \cdots, i_{p-1}] : K$가 성립한다고 해서 반드시 $\mathbf A : K^{(d_0, d_1, \cdots, d_{p-1})}$인 것은 아니다.

배열 대수에 관한 부분대수 규칙은 다음과 같다.

**밑 대수에 의한 계층**
모양이 $\mathbf d$로 주어졌을 때, 대수 $A$, $B$에 대해,

```math
A \lt: B \Longrightarrow A^{\mathbf d} \lt: B^{\mathbf d}
```

**거듭 곱**
길이가 $1$ 이상인 벡터 대수는 같은 대수를 $n$항 곱한 곱 대수와 상호 부분대수다.

```math
K^n \lt:\gt \underbrace{K \ast K \ast \cdots \ast K}_{n} = \ast_n(K, K, \cdots, K)
```

특히 $n=1$인 경우 곱의 부분대수성을 적용하면 다음을 얻을 수 있다.

```math
K^1 \lt:\gt K
```

한편 길이가 $0$인 벡터 대수 $K^0$를 $\mathrm{Unit}$으로 취급할 수는 있지만, 역은 성립하지 않는다. $\mathrm{Unit}$으로 변환되면서 대수 정보를 잃기 때문이다.

```math
K^0 \lt: \mathrm{Unit}, \quad \mathrm{Unit} \cancel{\lt:} K^0
```

**함수화**
배열 대수 $K^{(d_0, d_1, \cdots, d_{p-1})}$에 대해 다음이 성립한다.

```math
K^{(d_0, d_1, \cdots, d_{p-1})} \lt: \mathrm{Idx}(d_0) \ast \mathrm{Idx}(d_1) \ast \cdots \ast \mathrm{Idx}(d_{p-1}) \Rightarrow K
```

랭크 $p \ge 2$이면 페이징에 따라 다음도 성립한다.

```math
K^{(d_0, d_1, \cdots, d_{p-1})} \lt: \mathrm{Idx}(d_0) \Rightarrow K^{(d_1, \cdots, d_{p-1})}
```


## 3. 포맷의 구성

[^1]: https://kotlinlang.org/spec/type-system.html