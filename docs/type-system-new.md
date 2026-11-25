<!-- 이 문서는 생성된 type-system.md을 재배열하여 사람이 읽기 좋은 형태로 다시 쓰는 안이다. AI는 이 문서를 수정하지 않는다. -->

# VEL 타입 시스템
Version 26-11-12

DoubleDeltas

## 1. 타입의 구성
VEL 프로그램 내부의 변수, 또는 외부에서 선언된 타겟 프로그래밍 언어의 변수는 VEL 프로그램 내부에서 다뤄질 때 VEL 고유의 **타입**(VEL 타입)을 가지며, 허용되지 않은 의미의 연산을 제한하고 표현 방법과 부수 효과를 명시적으로 기술한다.

VEL의 타입 시스템은 다음 주요 속성을 가진다.
- 대수적인 관심 범위(**대수**)와 부수 효과(**해상도**)를 분리한다.
- 벡터, 행렬, 텐서, 함수와 같은 수학적 구조체를 다룬다.
- 안전한 암묵적 형 변환
- 현대 프로그래밍 언어의 개념과의 호환 (일급 객체, 제네릭, 지연 연산)

또한 VEL에서는 `null`을 허용하지 않는다. 모든 객체는 `null`이 아님을 상정하며, 런타임에 `null`을 대입한 변수를 VEL에서 연산하려 하면 `NullPointerException`을 얻을 것이다.

## 2. 대수의 구성
이 절에서 대수에 관한 용어와 기호는 다음과 같다.

- $A$
대수

- $a : A$
객체 $a$의 대수를 $A$로 정의한다.

- $A \mid B$
$A$와 $B$의 합대수(union algebra). 정의는 2.3절을 참고.

### 2.1. 대수
**대수**(algebra)는 값이 속하는 수학적 구조다. 값에 수행할 수 있는 연산을 지정한다.

Java에서, `byte`, `short`, `int`, `long`은 기술적으로 서로 다른 타입으로 취급되나, '정수'를 표현하기 위한 목적을 공유하므로 자연스러운 변환 관계가 있다. 이렇게 '정수로 취급되는' 타입에는

- 원시 타입 `byte`, `short`, `int`, `long`
- 제네릭 호환성을 위한 래퍼(Wrapper) 타입 `Byte`, `Short`, `Integer`, `Long`
- `java.math` 패키지의 `BigInteger`

등 다양하게 있으며, 통일되지 않은 타입으로 인한 불필요한 오버로딩은 소스 코드의 가독성을 해친다.

VEL에서는 이들은 모두 $\mathrm{Int}$라는 하나의 대수로 취급되어 같은 연산을 수행할 수 있다.

### 2.1. 스칼라 대수
**스칼라 대수**(scalar algebra)는 대수의 원자적 대상이다.

#### 스칼라 값 대수
값을 표현하기 위한 스칼라 대수에는 다음과 같은 것이 있다.
- $\mathrm{Bool}$: 부울 대수 ($\mathbb{B}$)
- $\mathrm{Int}$: 정수 ($\mathbb{Z}$)
- $\mathrm{Real}$: 실수 ($\mathbb{R}$)
- $\mathrm{Complex}$: 복소수 ($\mathbb{C}$)

#### 서수 대수
**서수**
- $\mathrm{Card}$

**서수**는 VEL에서 다룰 벡터, 행렬 등의 배열에서 인덱스를 표현하기 위한 스칼라 대수다.

음이 아닌 자연수와 무한대를 나타내는 원소 $\top$(VEL: `inf`)으로 구성되어 있다. (엄밀하게 $\top$은 가산 무한의 크기 $\aleph_0$와 같다.)
  
벡터, 행렬 등의 배열에 대한 각 방향의 크기를 나타낼 때 사용된다.
$$ \mathrm{Card} := 0 \mid \mathbb{N} \mid \top $$

**인덱스**
- $\mathrm{Idx}(n)$: $n$ 미만의 유한 서수 범위

**인덱스**는 주어진 서수 $n : \mathrm{Card}$에 대해 $0$ 이상 $n$ 미만의 정수만 허용하는 스칼라 대수다.

  벡터, 행렬 등의 배열에 대한 인덱스를 나타낼 때 사용된다. 크기가 $n$인 축에 대한 인덱스는 $\mathrm{Idx}(n)$ 타입을 가진다.
$$ \begin{aligned}
\mathrm{Idx}(n) :=& [0,n) \\
=& \left\{ i : \mathrm{Card} \mid 0 \le i < n \right\} \\
=& \begin{cases}
0 \mid 1 \mid \cdots \mid n-1 && (n < \top) \\
0 \mid \mathbb{N} && (n = \top)
\end{cases}
\end{aligned} $$


#### 특수 대수
대수 연산(2.2절)의 정합성을 위해 정의된 스칼라 대수다.

**Unit**
- $\mathrm{Unit}$: 단위대수

Kotlin의 `Unit`과 같다. 인자를 받지 않는 함수의 정의역이고, 반환값이 없는 함수의 공역이다.

**Anything**
- $\mathrm{Any}$: 최대대수

Java의 `Object`, Kotlin의 `Any?`, Typescript의 `unknown`에 해당한다. 모든 대수를 부분대수로 갖는 대수로, 모든 객체의 대수는 $\mathrm{Any}$의 부분대수다.

**Nothing**
- $\mathrm{Not}$: 영대수

Kotlin의 `Nothing`, Typescript의 `never`, Rust의 `!`에 해당한다. 모든 대수의 부분대수로, 어떠한 원소도 가지지 않는다. 정의되지 않는 연산, 오류의 결과가 되는 대수다. `null`을 허용하는 타겟 프로그래밍 언어의 `null`도 $\mathrm{Not}$ 타입으로 추상화한다.

### 2.2. 대수 연산
VEL은 스칼라 뿐만 아니라 벡터, 행렬, 나아가 다차원 배열(텐서)과 함수 같은 고차원적인 수학적 대상도 다룬다. 이에 대한 타입은 대수 사이의 연산을 통해 구성된 새로운 대수로 나타낼 수 있다.

#### 함수 대수 "$\Rightarrow$"
2개의 대수 $A, B$이 주어졌을 때 **함수 대수** $A \Rightarrow B$가 존재한다.

**정의역과 공역**
함수 대수 $A \Rightarrow B$에서 $A$를 **정의역**(domain), $B$를 **공역**(codomain)이라고 한다.

**오른쪽 결합법칙**
$\Rightarrow$는 오른쪽 결합법칙이 성립한다. 이로서 고차 범함수 대수의 표현이 더 간략해진다.
$$ (A \Rightarrow B \Rightarrow C) = (A \Rightarrow (B \Rightarrow C)) $$

#### 곱 대수 "$*_n$"
$n$개의 대수 $K_0, K_1, \cdots K_{n-1}$이 주어졌을 때 **곱 대수** $K_0 * K_1 * \cdots * K_{n-1}$를 다음과 같이 정의한다.
<table>
  <tr>
    <td> $$K_0 * K_1 * \cdots * K_{n-1} := \mathrm{Idx}(n) \Rightarrow K_0 \mid K_1 \mid \cdots \mid K_{n-1}$$
 <p>이때 모든 $\mathbf p : K_0 * K_1 * \cdots * K_{n-1}$는 모든 $i : \mathrm{Idx}(n)$에 대해 $\mathbf p(i) : K_i$를 만족한다.</p></td>
  </tr>
</table>

대수 연산 $*_n$은 다음과 같은 성질이 있다.

**1. $*_n$는 타입 간의 이항 연산이 아닌 $n$항 연산이다.**
즉, 연쇄적인 $*$ 표기는 다음을 뜻한다.
$$K_0 * K_1 * \cdots * K_{n-1} := *_n(K_0, K_1, \cdots, K_{n-1})$$

**2. 교환법칙, 결합법칙이 성립하지 않는다.**
- 교환법칙: 대수의 순서를 바꾼 곱이 같은 것은 모든 대수가 같을 때, 그리고 그 때에만 성립한다.
$$K_0 * K_1 * \cdots * K_{n-1} = K_{\sigma(0)} * K_{\sigma(1)} * \cdots * K_{\sigma(n-1)} \\
\iff K_0 = K_{\sigma(0)},\ K_1 = K_{\sigma(1)},\ \cdots,\  K_{n-1} = K_{\sigma(n-1)} $$
- 결합법칙: 왼쪽 곱과 오른쪽 곱 모두 결합법칙이 성립하지 않는다.
$$(K_0 * K_1 * \cdots * K_{n-1}) * K' \ne K_0 * K_1 * \cdots * K_{n-1} * K' \\
K' * (K_0 * K_1 * \cdots * K_{n-1}) \ne K_0 * K_1 * \cdots * K_{n-1} * K'$$

#### 배열 대수 $K^n$, $K^\mathbf d$
같은 대수 $K$를 $n$항 곱한 것을 **벡터 대수**라 하며 $K^{(n)}$ 또는 $K^n$로 쓴다.
$$K^{n} = K^{(n)} := *_n(K, K, \cdots, K) =\underbrace{K * K * \cdots * K}_{n\text{개}}$$

마찬가지로, $K^n$을 $m$항 곱한 것을 **행렬 대수**라 하며 $K^{(n, m)}$으로 쓴다.
$$K^{(n, m)} := (K^n)^m = *_m(K^n, K^n, \cdots, K^n) = \underbrace{K^n * K^n * \cdots * K^n}_{m\text{개}} $$

일반화하여, $2$ 이상의 자연수 $p$에 대해 $K^{(d_1, d_2, \cdots, d_p)}$을 재귀적으로 정의한다.
$$ K^{(d_1, d_2, \cdots, d_p)} := \left(K^{(d_1, d_2, \cdots, d_{p-1})}\right)^{d_p} $$

벡터 대수, 행렬 대수와 위의 일반화한 대수를 통틀어 **배열 대수**라 한다.

배열 대수의 지수로 올라간 서수 벡터 $\mathbf d := (d_1, d_2, \cdots, d_p)$를 배열 대수의 **모양**(shape)이라 하고, $\mathbf d$의 길이 $p$를 **랭크**라 한다.

### 2.3. 대수의 계층
대수 $A$, $B$에 대해 $A <: B$라는 것은 다음을 뜻한다.
<table>
<tr><td>
$A$는 $B$의 <b>부분대수</b>(subalgebra)다. 대수 $B$의 객체를 대입할 수 있는 모든 곳에 $a:A$를 대입할 수 있다.
</td></tr>
</table>

또, $A <: B$이면서 $B <: A$일 때 $A$와 $B$를 **상호 부분대수**(mutual subalgebras)라 하며 $A <:> B$로 쓴다.

부분대수는 반사성, 추이성을 가진다. 즉, 부분대수는 **준순서 관계**다.
1. **반사성**: 모든 대수 $A$에 대해 $A <: A$
2. **추이성**: 모든 대수 $A, B, C$에 대해 $A <: B$이고 $B <: C$이면 $A <: C$

한편, $A = B$이면 반사성에 의해 $A <:> B$이지만 $A <:> B$라고 반드시 $A = B$는 아니다.

#### 합 대수
대수 $A, B$에 대해 $A \mid B$는 $A$와 $B$의 최소 상계(least upper bound)다.
$A <: K$이며 동시에 $B <: K$인 모든 대수 $K$에 대해 $A \mid B <: K$를 만족하는 대수다.

교환법칙, 결합법칙을 만족하며, VEL에서는 지원하지 않는 연산이다.

#### 스칼라 대수의 계층
- $\mathrm{Not} <: \mathrm{Bool}$
- $\mathrm{Not} <: [\mathrm{Idxs}] <: \mathrm{Int} <: \mathrm{Real} <: \mathrm{Complex}$
- $[\mathrm{Idxs}] <: \mathrm{Card}$
- $\mathrm{Not} <: \mathrm{Unit}$
($[\mathrm{Idxs}]: \mathrm{Idx}(0) <: \mathrm{Idx}(1) <: \cdots <: \mathrm{Idx}(\top)$)

#### 배열 대수의 계층
**밑 대수에 의한 계층**
모양이 $\mathbf d$로 주어졌을 때, 대수 $A$, $B$에 대해,
$$A <: B \Longrightarrow A^{\mathbf d} <: B^{\mathbf d} $$

**랭크가 다른 배열의 상호 부분성**
대수는 그 자체로 자신의 길이 1인 벡터로 취급할 수 있다고 정의한다.
$$A <:> A^{(1)}$$

$A=K^{\mathbf d}$를 대입해, 배열 대수는 자신보다 높은 랭크의 방향에 대해 길이 $1$인 배열로 취급할 수 있음을 보일 수 있다.
$$K^{\mathbf d} <:> \left(K^{\mathbf d}\right)^{(1)} = K^{(\mathbf d, 1)}$$

이는 예를 들어, 스칼라 대수를 $1 \times 1$ 행렬로, 벡터를 열벡터($n \times 1$ 행렬)로 취급할 수 있음을 뜻한다.

#### 함수 대수의 계층
함수 대수 $A \Rightarrow B$, $C \Rightarrow D$에 대해
$$C <: A \text{ 그리고 } B <: D \Longrightarrow (A \Rightarrow B) <: (C \Rightarrow D)$$

## 3. 해상도의 구성