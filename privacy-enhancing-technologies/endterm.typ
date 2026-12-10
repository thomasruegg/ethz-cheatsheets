#import "@preview/mannot:0.3.0": markhl

#set page(
  paper: "a4",
  margin: (x: 0.4cm, y: 0.4cm),
  columns: 3,
  flipped: true,
)
#set text(font: "New Computer Modern", size: 6pt)
// #set par(leading: 0.31em, spacing: 0.34em)
#set columns(gutter: 0.42cm)

// Color Palette for Panic-Mode Scannability (Matches Midterm Sheet)
#let c-def-bg = rgb("#eef5ff")
#let c-def-bd = rgb("#1d4ed8")
#let c-hw-bg = rgb("#f5f0ff")
#let c-hw-bd = rgb("#6d28d9")
#let c-dia-bg = rgb("#ecfdf5")
#let c-dia-bd = rgb("#047857")
#let c-tf-bg = rgb("#fff1f2")
#let c-tf-bd = rgb("#be123c")
#let c-sec-bg = rgb("#1e293b")

#let sec-hdr(title) = block(
  fill: c-sec-bg,
  inset: (x: 4pt, y: 2pt),
  radius: 2pt,
  width: 100%,
  above: 3.5pt,
  below: 2.2pt,
  text(fill: white, weight: "bold", size: 6.4pt)[#title],
)

#let box-def(title, body) = block(
  fill: c-def-bg,
  stroke: (left: 1.8pt + c-def-bd),
  inset: (x: 3pt, y: 2pt),
  radius: (right: 2pt),
  width: 100%,
  // above: 2pt,
  // below: 2pt,
  [*#text(fill: c-def-bd)[#title]* #body],
)

#let box-hw(title, body) = block(
  fill: c-hw-bg,
  stroke: (left: 1.8pt + c-hw-bd),
  inset: (x: 3pt, y: 2pt),
  radius: (right: 2pt),
  width: 100%,
  // above: 2pt,
  // below: 2pt,
  [*#text(fill: c-hw-bd)[#title]* #body],
)

#let box-dia(title, body) = block(
  fill: c-dia-bg,
  stroke: 0.6pt + c-dia-bd,
  inset: (x: 3pt, y: 2pt),
  radius: 2pt,
  width: 100%,
  // above: 2pt,
  // below: 2pt,
  [*#text(fill: c-dia-bd)[#title]* \ #body],
)

#let box-tf(title, body) = block(
  fill: c-tf-bg,
  stroke: (left: 1.8pt + c-tf-bd),
  inset: (x: 3pt, y: 2pt),
  radius: (right: 2pt),
  width: 100%,
  // above: 2pt,
  // below: 2pt,
  [*#text(fill: c-tf-bd)[#title]* #body],
)

#block(
  fill: rgb("#0f172a"),
  inset: 3.5pt,
  radius: 2pt,
  width: 100%,
  below: 2.5pt,
  align(center)[
    #text(fill: white, weight: "bold", size: 7.2pt)[PRIVACY ENHANCING TECHNOLOGIES — ENDTERM] \
    #text(fill: rgb("#94a3b8"), size: 5.1pt)[
      *MPC*: Multi-Party Comp. | *GMW*: Goldreich–Micali–Wigderson | *SHE*: Somewhat Homom. Enc. | *SS*: Secret Sharing | *DN*: Dinur–Nissim | *DP/ADP*: (Approx.) Diff. Privacy | *RR*: Randomized Response | *PLRV*: Privacy Loss RV | *PMW*: Private Mult. Weights | *RNM*: Report Noisy Max | *ERM*: Emp. Risk Min. | *MI(A)*: Membership Inference | *LiRA*: Likelihood Ratio Attack
    ]
  ],
)




#sec-hdr[1. Secure MPC, Secret Sharing & Malicious MPC (Lec 17–19, HW6)]

#box-def[MPC Security Models (Real vs. Ideal Trusted Third Party):][
  $n$ parties $P_1, dots, P_n$ with inputs $x_1, dots, x_n$ compute $y <- f(x_1, dots, x_n)$. Corrupt set $C subset.eq [n]$ learns *nothing beyond* what it learns from $f$'s ideal output.
  - *Semi-Honest Security*: Corrupt parties follow protocol, try to infer honest inputs from views. Secure iff $exists$ simulator $"Sim"$ s.t. $forall x_1, dots, x_n$ and $forall C subset.eq [n]$:
    $ "Sim"(C, {x_i : i in C}, y = f(x_1, dots, x_n)) approx {"View"_i : i in C} $
  - *Malicious Security*: Adversary deviates arbitrarily (fake shares, drop msgs, abort).
    1. *Privacy*, 2. *Correctness*, 3. *Input Independence* (can't pick input as func. of honest inputs): achievable for PPT $cal(A)$ corrupting up to *$n-1$* parties (old: ZK proofs; modern: *MAC-authenticated shares*, see HW6.2).
    4. *Fairness* (if $cal(A)$ gets $y$, honest get $y$): requires *honest majority* ($t < n/2$).
  - *Exam Trap*: MPC does *not* hide leakage inherent in $f(x_1, dots, x_n)$ itself (e.g., argmin salary or membership inference on $f(D)$)!
]

#box-def[Secret Sharing (Additive & Shamir $(t, n)$-Threshold):][
  - *Additive SS ($n$-out-of-$n$ over $FF_p$)*: Sample $s_1, dots, s_(n-1) <-^("$") FF_p$, set $s_n = alpha - sum_(i=1)^(n-1) s_i$. Denote $[alpha] = (s_1, dots, s_n)$ with $alpha = sum_(i=1)^n s_i$.
    - *Lemma 1 (IT Privacy)*: Any $n-1$ parties sum to $alpha - s_j$ (uniform in $FF_p$) $==>$ learn nothing. *Downside*: 1 offline party loses secret.
  - *Shamir $(t, n)$-SS ($t <= n$, prime $p$)*:
    - $"Gen"(n, t, alpha)$: Sample $a_1, dots, a_(t-1) <-^("$") ZZ_p$; form $f(X) = alpha + a_1 X + dots + a_(t-1) X^(t-1) in ZZ_p [X]$ (deg $<= t-1$, $f(0) = alpha$). Share $s_i = (i, f(i))$ for $i = 1, dots, n$.
    - $"Recons"(s_(i_1), dots, s_(i_t))$: Interpolate unique $f$ and output $f(0) = alpha$.
    - *Lemma 2 (Poly Interpolation)*: Any $d$ points $(x_1, y_1), dots, (x_d, y_d) in ZZ_p^2$ with *distinct* $x_i != x_j$ uniquely determine $f in ZZ_p [X]$ of degree $<= d-1$.
    - *Lagrange Interpolation* (for $|I| = t$):
      $ g(x) = sum_(i in I) g(i) dot lambda_i (x), quad lambda_i (x) = product_(i' in I without {i}) (x - i') / (i - i') $
    - *IT Privacy*: Any $S$ with $|S| = t-1$ has $"Gen"(n, t, alpha)[S] equiv "Gen"(n, t, alpha')[S]$ (every guess $alpha'$ uniquely fixes a degree-$(t-1)$ poly through $S union {(0, alpha')}$).
]

#box-dia[GMW Arithmetic Circuit MPC & Beaver Triples (Lec 17–19):][
  Parties share inputs $[x_i]$, evaluate gates on shares over $FF_p$, open output shares at end.
  #grid(
    columns: (1fr, 1.32fr),
    gutter: 3pt,
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Linear Gates (Local, 0 Comm!)* \
      - $[x + y] = [x] + [y]$ (add shares) \
      - $[k x] = k [x] = (k x_1, dots, k x_n)$ \
      - $[x + k] = (x_1 + k, x_2, dots, x_n)$ \
        *(only $P_1$ adds public $k$!)* \
      *Efficiency*: \
      - Comp/party: $O(|C|)$ (all gates) \
      - Comm (off+on): $O("# mult gates")$ \
      - *Online security*: IT-secure up to $n-1$ corruptions (OTP argument if each triple used *once*)!
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Mult. Gate $[x dot y]$ via Beaver Triple $([a], [b], [c])$, $c = a b$* \
      *0. Offline (No Dealer, SPDZ)*: Use public-key *SHE* w/ secret-shared $"sk"$. Parties encrypt random $[a], [b]$, homom. eval $(sum a_i)(sum b_i) = a b$, run distributed decryption $-> [c]$. *(Semi-honest sec. from SHE.)* \
      *1. Blind & Open*: Locally compute $[delta] = [x] - [a]$, $[epsilon] = [y] - [b]$; broadcast to open $delta = x - a, epsilon = y - b$. \
      *2. Local Combine* ($x y = (delta + a)(epsilon + b)$): \
      $[x y] = [c] + delta [b] + epsilon [a] + markhl(delta epsilon)$ \
      *(Only ONE party adds public constant $delta epsilon$!)*
    ],
  )
]

#box-hw[HW6 Ideas: Malicious MPC (SPDZ MACs), Beaver Squares & Threshold BLS:][
  - *HW6.2a (Attack on Semi-Honest GMW)*: During final output opening, malicious $P_i$ waits for honest shares, then sends crafted share to force any output $hat(b) in {0,1}$.
  - *HW6.2b (Fair Channel `Push`/`Pull`)*: Over auth. broadcast, use *Commitment Scheme*:
    - `Push`($x^((i))$): Broadcast $c_i = "Commit"(x^((i)), r_i)$.
    - `Pull`: Once all $n$ commitments received, open $(x^((i)), r_i)$ & verify all; if any fails/missing, abort ($bot$). *Security*: Hiding $==>$ no adaptive choice; Binding $==>$ no take-backs.
  - *HW6.2c (Fair Channel Still Broken)*: Corrupt party simply commits to a *wrong share* before opening (or refuses to Push/Pull to force $bot$).
  - *HW6.2d–e (SPDZ Authenticated Shares)*: Global secret-shared MAC key $[a]$. Each $[x]$ carries secret-shared tag $[t] = [a dot x]$.
    - *Add*: $[x+y]$ has tag $[t] + [u] = [a(x+y)]$ (local). *Mult*: $[x y]$ has tag $[t dot y]$ (or $[x dot u]$) via Beaver triple.
    - *Opening Check (1 msg/party, hides $a$)*: After opening $x$, parties open $[z] = x [a] - [t]$. Honest $==> z = x a - x a = 0$ (leaks nothing about $a$). Cheater opening $hat(x)_i = x_i + Delta$ causes $sum z_j = Delta dot a$; to forge $z = 0$ cheater must subtract $Delta dot a$, requiring knowledge of $a$!
  - *HW6.3 (Beaver Squares & Degree-$d$ Poly)*:
    - *Square $[x^2]$ from $([a], [a^2])$*: Open *1 value* $delta = x - a$, locally compute $[x^2] = delta([x] + [a]) + [a^2]$ *(halves comm vs. standard triple! Do NOT reconstruct $[x^2]$!)*.
    - *Poly $[f(x)] = [sum beta_k x^k]$ from $([a], [a^2], dots, [a^d])$*: Open $delta = x - a$; compute $delta^1, dots, delta^d$; use binomial $[x^k] = sum_(i=0)^k binom(k, i) delta^i [a^(k-i)]$, then linear combo with $beta_k$.
  - *HW6.4 (Threshold BLS Signatures)*: Group $GG$ prime order $p$ w/ DDH oracle $cal(O)_"DDH"$.
    - *Interp. in Exponent*: Given ${h^(omega(i))}_(i in I)$ ($|I|=t$), compute $h^(omega(i^*)) = product_(i in I) (h^(omega(i)))^(lambda_i (i^*))$.
    - *Threshold BLS*: $"KeyGen"$: Shamir-share $"sk" = alpha$ into $alpha_1, dots, alpha_N$; $"pk" = g^alpha$, $"pk"_i = g^(alpha_i)$. $"Sign"$: $sigma_i = H(m)^(alpha_i)$. $"Combine"(I)$: $sigma = product_(i in I) sigma_i^(lambda_i (0)) = H(m)^alpha$. $"Verify"$: $cal(O)_"DDH" ("pk", H(m), sigma)$. *Cheat Detection*: Run $"Verify"("pk"_i, m, sigma_i)$ on each share!
]




#sec-hdr[2. Data Anonymization & Reconstruction Attacks (Lec 20–22, HW7)]

#box-def[$k$-Anonymity (Property of a *Database*, NOT a Mechanism!):][
  Dataset is *$k$-anonymous* if for every individual, $>= k-1$ others share the exact same values for all *quasi-identifiers* (ZIP, age, gender), via *suppression* (`*`) and *generalization* (ranges). *4 Classic Attacks*:
  - *Homogeneity*: Everyone in an anonymity group shares the same sensitive attribute.
  - *Background Knowledge*: External facts eliminate possibilities (e.g., Bob got flu shot $==>$ has Heart condition).
  - *Composition*: Intersecting two $k$-anonymous datasets breaks anonymity completely.
  - *Downcoding*: Anonymizer doesn't over-generalize $==>$ range endpoints leak raw values.
]

#box-dia[Aggregate Counting Queries & Dinur–Nissim Theorems (Lec 20–22):][
  #grid(
    columns: (0.95fr, 1.4fr),
    gutter: 3pt,
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Interactive Query Setting* \
      DB $D = (z, s)$, row $(z_i, s_i)$: known ID $z_i in cal(Z)$, secret bit $s_i in {0,1}$. \
      `Adv` $-->$ predicate $phi : cal(Z) -> {0,1}$ $-->$ `Curator`($D$) \
      `Adv` $<--$ $"Ans"(phi) = f_phi (D) plus.minus e$ ($0 <= e <= E$) \
      where $f_phi (D) = 1/n sum_(i=1)^n phi(z_i) s_i = (phi(z) dot s)/n$. \
      *(SQL: `SELECT SUM(s)/n WHERE` $phi$)*
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Blatant Non-Privacy*: $cal(A)$ outputs $tilde(s) in {0,1}^n$ differing from $s$ in $o(n)$ coords w.p. $1 - o(1)$ (as $n -> oo$). \
      *Thm DN-I ($2^n$ queries)*: Noise $<= E ==>$ $cal(A)$ finds $tilde(s)$ differing in $<= markhl(4 E n)$ positions. \
      *Thm DN-II ($n$ random queries)*: Noise $E = o(1/sqrt(n)) ==>$ *blatantly non-private*! (Poly-time via LP or SVD!) \
      $==>$ Answering $n$ queries privately needs noise $Omega(1/sqrt(n))$.
    ],
  )
]

#box-hw[HW7 Ideas: Auxiliary De-Anon, SVD Reconstruction & Sensitivities:][
  - *HW7.2 (De-Anon from $k$ Random Transactions)*: DB $D in cal(X)^(n times m)$.
    - (a) If $r, r'$ differ on $alpha$-frac of indices, $Pr[r'_I = "aux"(r)] <= (1 - alpha)^k$.
    - (b) Output any row matching $"aux"(r)$. Union bound over $n$ rows: $Pr["bad match"] <= n(1 - alpha)^k < alpha <==> k > (log(alpha/n)) / (log(1 - alpha))$.
    - (c) If $D$ is *$(alpha, beta)$-sparse* (at most $beta$-frac of rows have another row agreeing on $>= 1-alpha$ indices), same algo recovers exact $hat(r) = r$ w.p. $>= 1 - alpha - beta$.
  - *HW7.3 (SVD Proof of DN-II)*: Solve $y = A s + e$ via SVD $A = P Sigma Q^top$, pseudo-inverse $A^dagger = Q Sigma^dagger P^top$, $tilde(s) = A^dagger y = s + A^dagger e$. Orthogonal $P, Q$ preserve $ell_2$: $norm(tilde(s) - s)_2 <= norm(e)_2 / sigma_n (A)$. Random binary $A$ has $sigma_n (A) = Theta(1/sqrt(n))$, $norm(e)_2 <= E sqrt(n) = o(1) ==> norm(tilde(s) - s)_2 = o(sqrt(n)) ==> o(n)$ entries fail rounding ($|tilde(s)_i - s_i| > 1/2$)!
  - *HW7.4 (Sensitivities vs. Diameter of Range)*:
    - Mean $1/n sum x_i$ over $norm(v)_1 <= 1$: $Delta_1 = 2/n$, diam $= 2$.
    - Median on $[0, 1]$: $Delta_1 = 1$, diam $= 1$ (flip 1 bit in $k+1$ zeros, $k$ ones).
    - Hamming dist to change outcome $M(D)$: $Delta_1 = 1$, diam $= n - 1$.
    - Shortest path length in graph (rows = edges): $Delta_1 = oo$, range $= oo$.
]




#sec-hdr[3. Pure Differential Privacy, RR & Laplace Mechanism (Lec 23–25, HW8)]

#box-def[Pure $epsilon$-DP (Property of a *Mechanism*, NOT a Database!):][
  Neighboring DBs $D tilde D'$: $|D| = |D'|$ differing in $<= 1$ row (or $||D| - |D'|| = 1$).
  Randomized $M : cal(X)^n -> cal(Y)$ is *$epsilon$-DP* iff $forall D tilde D', forall S subset.eq cal(Y)$:
  $ Pr[M(D) in S] <= e^epsilon dot Pr[M(D') in S] $
  - *Pure-DP Shortcut*: Discrete $==>$ equiv. to $Pr[M(D)=y] <= e^epsilon Pr[M(D')=y]$ $forall y$; Continuous $==>$ PDF ratio $f_D (y) <= e^epsilon f_(D') (y)$ $forall y$. *Impossible events*: $Pr=0$ on $D'$ forces $Pr=0$ on $D$!
  - *Post-Processing*: $M$ is $epsilon$-DP $==> f compose M$ is $epsilon$-DP (if $f$ does not touch $D$).
  - *Basic Composition*: $k$ (adaptively chosen) $epsilon_i$-DP mechs $==> (sum_(i=1)^k epsilon_i)$-DP.
  - *Group Privacy*: $D, D'$ differ in $<= k$ rows $==> Pr[M(D) in S] <= e^(k epsilon) Pr[M(D') in S]$ *(hybrid chain $D = D_0, D_1, dots, D_k = D'$)*.
  - *Scope*: DP hides *individual participation*, NOT population correlations (e.g., "smoking causes cancer").
]

#box-dia[Central vs. Local DP & Randomized Response (RR, Lec 23–25):][
  #grid(
    columns: (1fr, 1.32fr),
    gutter: 3pt,
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Central vs. Local Model* \
      - *Central*: Trusted curator collects raw $D$, noises query $M(D)$. Mean err $tilde(O)(1/(epsilon n))$. \
      - *Local*: Untrusted curator; each user noises own $x_i -> y_i$ locally. Whole DB $(y_1..y_n)$ is $epsilon$-DP! Mean err $tilde(O)(1/(epsilon sqrt(n)))$. \
      - *Local $==>$ Central* (by post-proc), *converse FALSE*!
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Randomized Response (Local $epsilon$-DP)* \
      For $x_i in {0,1}$, fix $gamma in [0, 1/2]$: report $y_i = x_i$ w.p. $1/2 + gamma$, and $1 - x_i$ w.p. $markhl(1/2 - gamma)$. \
      - *Privacy*: $(Pr[y_j=b|x_j])/(Pr[y'_j=b|x'_j]) <= (1/2+gamma)/(1/2-gamma) = e^epsilon ==> epsilon = ln((1/2+gamma)/(1/2-gamma))$ (for $gamma = 1/4$: $epsilon = ln 3 approx 1.1$). \
      - *Unbiased Est.*: $hat(p) = 1/(2 gamma) (1/n sum y_i - 1/2 + gamma)$, $EE[hat(p)] = p$, $|p - hat(p)| <= tilde(O)(1/(gamma sqrt(n)))$ (Chernoff/Hoeffding).
    ],
  )
]

#box-def[Laplace Mechanism & Key $ell_1$-Sensitivities (Lec 25):][
  - *$ell_1$-Sensitivity*: $Delta_1 = max_(D tilde D') norm(f(D) - f(D'))_1 = max_(D tilde D') sum_(i=1)^k |f(D)_i - f(D')_i|$.
  - *Laplace Distribution* $"Lap"(mu, b)$: PDF $f(x|mu, b) = 1/(2b) exp(-|x-mu|/b)$, mean $mu$, var $2b^2$.
  - *Laplace Mechanism*: $M(D) = f(D) + (Y_1, dots, Y_k)$ with $Y_i ~^"iid" "Lap"(0, Delta_1 / epsilon)$ is *$epsilon$-DP*.
    - *Proof*: $(p_D (y))/(p_(D') (y)) = product_i exp((|y_i - f(D')_i| - |y_i - f(D)_i|)/b) <= exp(norm(f(D') - f(D))_1 / b) <= exp(Delta_1 / b) = e^epsilon$ (reverse triangle ineq).
  - *Standard $Delta_1$*: 1 norm. counting query $= 1/n$ (unnorm $= 1$); $k$ norm. counting queries $= k/n$ (max err $tilde(O)(k/(epsilon n))$); *Histogram (disjoint bins)*: $markhl(Delta_1 = 2)$ (replace 1 row changes 2 bins; $1$ for add/remove!).
]

#box-hw[HW8 Ideas: Additive $(0, delta)$-DP, RR Bias & Private $k$-Means:][
  - *HW8.2 (Additive $(0, delta)$-DP Threshold $delta = 1/(2n)$)*:
    - $delta >= 1/(2n) ==>$ *Not private*: $M$ picks random $i in [n]$, outputs $x_i$ w.p. $1/2$ else $bot$ is $(0, 1/(2n))$-DP yet leaks raw $x_i$ w.p. $1/2$!
    - $delta < 1/(2n) ==>$ *Not useful*: Hybrid chain $D_0 = 0^n, dots, D_n = 1^n$ gives total stat. dist $<= n delta < 1/2$, while means differ by $1 ==>$ incurs $Omega(1)$ error w.p. $Omega(1)$. *Lesson*: must set $delta = o(1/n)$!
  - *HW8.3 (RR Large Error & DN Consistency)*: For RR ($gamma = 1/4$), choosing predicate $phi$ selecting *only* indices where $x_i = 0$ prevents noise cancellation $==> Omega(1)$ error w.h.p. Consistent w/ DN-I because $E = Omega(1) ==> 4 E n >= n$ (bound becomes vacuous).
  - *HW8.4 (Private $k$-Means / Lloyd's Algorithm)*:
    - Naive per-cluster Laplace ($Delta_1 = k$): noise $tilde(O)(k/epsilon_1)$ — suboptimal!
    - *Clever Idea (Vector Laplace)*: Changing 1 point moves it between at most *2 clusters* $==>$ treat all $k$ counts $|S_j|$ (and all $k$ sums $sum_(i in S_j) x_i$) as a *single vector* with $Delta_1 = 2 ==> "Lap"(0, 2/epsilon_1)$ gives max noise $tilde(O)(1/epsilon_1)$!
    - *Total Budget ($T$ iters)*: Each iter releases noisy counts ($epsilon_1$) + sums ($epsilon_2$), divides (post-proc, $0$ cost) $==> (epsilon_1 + epsilon_2)$-DP per iter. Adaptive Basic Comp over $T$ iters $==> markhl(T(epsilon_1 + epsilon_2))$-DP *(NO factor of $k$!)*.
]




#sec-hdr[4. Approximate DP, Gaussian, Adv. Comp. & Selection (Lec 26–28, HW9)]

#box-def[Approximate $(epsilon, delta)$-DP & Privacy Loss RV (PLRV):][
  $M : cal(X)^n -> cal(Y)$ is *$(epsilon, delta)$-DP* iff $forall D tilde D', forall S subset.eq cal(Y)$:
  $ Pr[M(D) in S] <= e^epsilon dot Pr[M(D') in S] + delta $
  - *Interpretation*: $epsilon$-DP w.p. $>= 1 - delta$ (often degrades gracefully, e.g., Gaussian). Require $delta = o(1/n)$ (e.g. $1/n^2$). *CRITICAL*: Cannot prove via singleton $=y$; must check all $S$ (or use PLRV)!
  - *Properties*: Closed under post-processing; Basic Composition gives $(sum epsilon_i, sum delta_i)$-DP.
  - *PLRV*: Draw $y <- M(D)$, output $cal(L)_(M(D) bar.v.double M(D')) (y) := ln((Pr[M(D)=y])/(Pr[M(D')=y]))$ (use PDF ratio for continuous; $oo$ if num/denom $= 0$).
    - $M$ is pure $epsilon$-DP $<==> |cal(L)| <= epsilon$ always.
    - *Sufficient for ADP*: $forall D tilde D', Pr_(y <- M(D))[ |cal(L)(y)| > epsilon] <= delta ==> M$ is $(epsilon, delta)$-DP *(converse does not quite hold)*.
]

#box-def[Gaussian Mechanism & Advanced Composition (Lec 26–28):][
  - *$ell_2$-Sensitivity*: $Delta_2 = max_(D tilde D') norm(f(D) - f(D'))_2$. Relation: $Delta_2 <= Delta_1 <= sqrt(k) Delta_2$. For $k$ counting queries: $Delta_1 = k/n$, $Delta_2 = sqrt(k)/n$.
  - *Gaussian PDF* $cal(N)(mu, sigma^2)$: $f(x|mu, sigma^2) = 1/(sigma sqrt(2 pi)) exp(-1/2 ((x - mu)/sigma)^2)$.
  - *Gaussian Mechanism*: $M(D) = f(D) + (Y_1, dots, Y_k)$ where $Y_i ~^"iid" cal(N)(0, sigma^2)$ with:
    $ sigma^2 = markhl((2 ln(1.25 / delta) dot Delta_2^2) / epsilon^2) quad ==> "is" (epsilon, delta)"-DP for " epsilon <= 1, delta > 0. $
    - *PLRV Proof Sketch*: WLOG $f(D)=0, f(D')=Delta_2 ==> cal(L)(y) = (-2 y Delta_2 + Delta_2^2)/(2 sigma^2) ~ cal(N)(Delta_2^2/(2 sigma^2), Delta_2^2 / sigma^2)$ *(PLRV is itself Gaussian $=>$ unbounded!)*. Tail bound gives $Pr[ |cal(L)| > epsilon] <= delta$.
    - *Privacy Profile*: For fixed $sigma$, $(epsilon, delta(epsilon))$-DP for *all* $epsilon > 0$ with $delta(epsilon) = 1.25 exp(-(epsilon^2 sigma^2)/(2 Delta_2^2))$.
  - *Thm 3 (Advanced Composition)*: $k$ adaptive $(epsilon, delta)$-DP mechs ($delta' in (0, 1]$) are *$(tilde(epsilon), tilde(delta))$-DP*:
    $ tilde(epsilon) = epsilon sqrt(2 k ln(1 / delta')) + k epsilon (e^epsilon - 1) / (e^epsilon + 1), quad tilde(delta) = k delta + delta' $
    - *Asymptotics*: Since $(e^epsilon-1)/(e^epsilon+1) approx epsilon/2$, if $epsilon < 1/sqrt(k)$ and $delta' = delta$, get $tilde(epsilon) = Theta(epsilon sqrt(k ln(1/delta)))$ ($sqrt(k)$ instead of $k$! Works for *any* $(epsilon, delta)$-DP mech, incl. Laplace with $delta = 0$!).
]

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    align: center + horizon,
    inset: (2pt, 4pt),
    stroke: 0.4pt + luma(140),
    fill: (x, y) => if y == 0 { rgb("#e2e8f0") } else { none },
    [*Guarantee*], [*Mechanism*], [*Error / query ($k$ queries, $n$ rows)*], [*Lower Bound*],
    [Local $epsilon$-DP], [Rand. Response], [$tilde(O)(1 / (epsilon sqrt(n)))$], [$Omega(1 / (epsilon sqrt(n)))$],
    [Pure $epsilon$-DP], [Laplace], [$tilde(O)(k / (epsilon n))$], [$Omega(k / (epsilon n))$],
    [$(epsilon, delta)$-DP], [Gaussian], [$tilde(O)(sqrt(k) / (epsilon n))$], [$Omega(sqrt(k) / (epsilon n))$],
    [$(epsilon, delta)$-DP], [PMW], [$tilde(O)(((sqrt(log |cal(X)|) log k)/(epsilon n))^(1/2))$], [$tilde(Omega)(((sqrt(log |cal(X)|) log k)/(epsilon n))^(1/2))$],
  )
]

#box-def[Non-Numerical Selection: Exponential Mech. & Report Noisy Max:][
  Outcomes $cal(Y)$, score $q : cal(Y) times cal(X)^n -> RR$ with $|q(y; D) - q(y; D')| <= Delta$ $forall y, D tilde D'$.
  - *Exponential Mechanism*: Sample $y$ with $Pr[Y = y] prop exp(epsilon / (2 Delta) q(y; D))$ *(softmax, temp $2 Delta / epsilon$)*.
    - *Privacy*: *$epsilon$-DP* (numerator shifts $<= e^(epsilon/2)$, normalizing denom shifts $<= e^(epsilon/2)$).
    - *Utility* ($|cal(Y)| = k$, $"OPT"(D) = max_y q(y; D)$, failure prob $delta > 0$ — *NOT DP $delta$!*):
      $ Pr_(y <- M(D))[q(y; D) <= "OPT"(D) - (2 Delta (ln k + ln(1 / delta))) / epsilon] <= delta $
      *(Error $tilde(O)((log k)/epsilon)$ — exponentially better than Gaussian $tilde(O)(sqrt(k)/epsilon)$! Runtime $O(|cal(Y)|)$!)*
  - *Report Noisy Max (HW9.4, finite $cal(Y) = [d]$)*: Sample $Z_y ~^"iid" "Exp"(lambda = epsilon / (2 Delta))$ (PDF $lambda e^(-lambda x)$, survival $Pr[Z > a] = e^(-lambda a)$), return $arg max_y {q(y, D) + Z_y}$.
    - *Advantage over Exp. Mech.*: No partition function / full dist. needed; easy to sample!
    - *$epsilon$-DP Proof*: Fix $Z_i = z_i$ ($i != y$). Let $i^* = arg max_(i != y) (q(i, D') - q(y, D') + z_i)$, $c' = q(i^*, D') - q(y, D') + z_(i^*)$, $c = q(i^*, D) - q(y, D) + z_(i^*)$. By sensitivity, $|c - c'| <= 2 Delta$. Then $Pr[M(D)=y | z_(-y)] <= Pr[Z_y > c] <= Pr[Z_y > c' - 2 Delta] = e^(2 Delta lambda) Pr[Z_y > c'] = e^epsilon Pr[M(D')=y | z_(-y)]$.
]

#box-hw[HW9 Ideas: Tightness of Dinur–Nissim & Leaky RR Adv. Comp. Proof:][
  - *HW9.2a ($epsilon$-DP Reconstruction LB)*: For uniform $x in {0,1}^n$ and any $epsilon$-DP $A$, any adversary $B(A(x))$ has $Pr["bit " i " correct"] <= e^epsilon Pr["bit " i " wrong"] ==> Pr["wrong"] >= 1/(e^epsilon+1) ==> EE["errors"] >= n/(e^epsilon + 1)$ (linearity of exp.).
  - *HW9.2b (Gaussian DN Tightness)*: Gaussian mech for $k=n$ queries with $sigma = o(sqrt(n)/(n log n)) = o(1/(sqrt(n) log n))$ is *blatantly non-private*: Union bound + Gaussian tail ($t = 2 sqrt(ln n)$) gives $Pr[max_i |Z_i| > t sigma] <= 2 n e^(-t^2/2) = 2/n = o(1)$, and $E := t sigma = o(1/sqrt(n)) ==>$ invoke DN-II as black box!
  - *HW9.3 (Proving Adv. Comp. via Leaky RR $M_"LRR"$)*: Output $y in {0, 1, bot, top}$ where $bot, top$ are "smoking guns" (prob $delta$); else RR w/ probs $(1-delta) e^epsilon/(e^epsilon+1)$ and $(1-delta)/(e^epsilon+1)$.
    - (a) $B_1 = $"any $y_i$ smoking gun": union bound $Pr[B_1] <= k delta$.
    - (b) Given $not B_1$ ($y in {0,1}$): $L(y) = ln((e^(epsilon(1-y)))/(e^(epsilon y))) = epsilon(1 - 2y) in [-epsilon, epsilon]$.
    - (c) Mean drift: $EE[L(y) | not B_1] = epsilon (e^epsilon - 1)/(e^epsilon + 1) = O(epsilon^2)$. (d) Over $k$ steps: $mu = k epsilon (e^epsilon - 1)/(e^epsilon + 1)$.
    - (e) $B_2 = {L(vec(y)) > mu + t}$, $t = epsilon sqrt(2 k ln(1/delta'))$: Hoeffding on $k$ iid RVs in $[-epsilon, epsilon]$ gives $Pr[B_2 | not B_1] <= exp(-(2 t^2)/(k (2 epsilon)^2)) = delta'$. (f) $Pr[B_1 union B_2] <= k delta + delta' = tilde(delta)$.
]




#sec-hdr[5. Differentially Private Learning & DP-SGD (Lec 29–30, HW10)]

#box-def[ERM & Private Learning in the Convex Setting:][
  Model $f_theta : cal(X) -> cal(Y)$ ($theta in RR^d$), loss $ell(theta, x, y)$. Pop. risk $cal(L)(theta) = EE_((x,y)~cal(P))[ell(theta, x, y)]$; Emp. risk $hat(cal(L))_D (theta) = 1/n sum_(i=1)^n ell(theta, x_i, y_i)$; *ERM*: $theta^* = arg min_theta hat(cal(L))_D (theta)$; *Gen. Gap*: $|cal(L)(theta^*) - hat(cal(L))_D (theta^*)|$.
  - *3 Convex Approaches*: (1) *Output Pert.*: noise $theta^*$ (hard to bound ERM sensitivity); (2) *Objective Pert.*: add $b^top theta$ ($b ~ cal(N)$) to regularized objective; (3) *Gradient Pert.* (Alg 1): emp. risk grows by $approx sqrt(d)/epsilon$ (worse train fit, not always worse gen.).
]

#box-dia[Private Projected GD (Alg 1) & Deep Learning DP-SGD (Alg 2):][
  #grid(
    columns: (1fr, 1.35fr),
    gutter: 3pt,
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd, width: 100%)[
      *Alg 1: Private Projected GD* \
      $theta_0 <-^("$") Theta$ \
      *for* $t = 0, dots, T-1$: \
      $g <- 1/n sum_(i=1)^n nabla_(theta_t) ell(theta_t, x_i, y_i)$ \
      $theta_(t+1) <- theta_t - eta(g + markhl(cal(N)(0, sigma^2 I_(d times d))))$ \
      $theta_(t+1) <- Pi_Theta (theta_(t+1))$ *(project)*
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd, width: 100%)[
      *Alg 2: DP-SGD (Non-Convex Deep Nets)* \
      $theta_0 <-^("$") Theta$; *for* $t = 0, dots, T-1$: \
      1. Sample batch $S subset.eq [n]$ of size $m$ ($rho = m/n$) \
      2. Per-sample grad: $g_i <- nabla_(theta_t) ell(theta_t, x_i, y_i)$ $forall i in S$ \
      3. *Clip* ($ell_2$): $g_i <- C dot g_i / max(C, norm(g_i)_2)$ \
      4. Avg + Noise: $bar(g) <- 1/m sum_(i in S) g_i$, \
         $theta_(t+1) <- theta_t - eta(bar(g) + markhl(cal(N)(0, sigma^2 I_(d times d))))$
    ],
  )
  - *Clipping $C$*: Bounds batch avg sensitivity ($Delta_2 <= 2 C / m$ or $C/m$ add/rem). Large $C ->$ overestimates $Delta_2,$ too much noise; small $C ->$ biased/worse optimization. *(Releases all intermediate $theta_t$ for free by post-proc!)*
  - *Amplification by Subsampling*: If $M$ is $(epsilon, delta)$-DP, applying $M$ to a random $rho$-fraction ($rho = m/n$) is $(epsilon', delta')$-DP with $markhl(epsilon' = ln(1 + rho(e^epsilon - 1)) approx rho epsilon)$ and $delta' = rho delta$.
  - *DP-SGD Privacy ($T$ steps)*: Adv. Comp $==> (epsilon sqrt(T ln(1/delta)), delta T)$; + Subsampling $==> (epsilon rho sqrt(T ln(1/delta)), delta rho T)$; + *Rényi DP / Gaussian-specific comp.* $==> markhl(O(epsilon rho sqrt(T), delta))$! *(Central DP; practice uses non-private pretraining for utility.)*
]

#box-hw[HW10 Ideas: Subsampling vs. DP, Grad Compression & Private PAC:][
  - *HW10.2a (Subsampling Defeats Reconstruction, NOT DP)*: $M(D)$ samples $n/2$ pts u.a.r. and returns their mean.
    1. *Not blatantly non-private*: $n/2$ pts unsampled $==>$ adversary guesses half wrong ($Omega(n)$ errors).
    2. *Useful*: $n/2$ i.i.d. samples from $cal(P) ==>$ error $tilde(O)(1/sqrt(n))$ w.h.p. (Hoeffding/Chernoff).
    3. *NOT $(epsilon, delta)$-DP for $delta < 1/2$*: On $D = 0^n$ vs $D' = 0^(n-1) 1$, output $2/n$ is a *smoking gun*: $Pr[M(D')=2/n]=1/2$ vs $Pr[M(D)=2/n]=0 ==> delta >= 1/2$!
  - *HW10.3 (DP-SGD Grad Compression $P in RR^(p times d)$, orthonormal rows)*:
    - $\|P g_i\| <= \|g_i\| <= C ==> Delta_2$ unchanged; $P^top$ is post-proc $==>$ same $(epsilon, delta)$-DP.
    - Residual $r(g) = P^top P g - g$. If $r(g) = 0$: error drops $d sigma^2 -> p sigma^2$. If $r(g) != 0$: biased ($EE = g + r(g)$).
    - *Unbiased Fix* ($p = d/100$, $\|r(g_i)\| <= C/10$): Split budget $epsilon/2, epsilon/2$; release $G = P^top (P g + Z^((1))) + (-r(g) + Z^((2)))$ with $sigma_2^2 = sigma_1^2 / 100 ==> (epsilon, 2 delta)$-DP, unbiased, error $<= 8 p sigma^2$!
  - *HW10.4 (Private PAC Learning, class $cal(C)$, error $< alpha$ w.p. $>= 1 - beta$)*:
    - *Non-private ERM*: Hoeffding + union bound over $|cal(C)|$ ($2|cal(C)| e^(-2 n alpha^2) <= beta$) $==> n = O((log((|cal(C)|)/beta))/alpha^2)$ (ERM has train err $0$ since $f in cal(C)$).
    - *Private ($epsilon$-DP)*: Run *Exp. Mech.* with score $q(h; D) = -hat(L)(h)$ ($Delta = 1/n$, $"OPT" = 0$) $==>$ train err $<= alpha/2$ w.p. $1 - beta/2$ for $n = O((log((|cal(C)|)/beta))/(alpha epsilon))$. Combine w/ gen. err $<= alpha/2 ==> n = O((log((|cal(C)|)/beta))/alpha^2 + (log((|cal(C)|)/beta))/(alpha epsilon))$.
]




#sec-hdr[6. Membership Inference, Auditing & Lower Bounds (Lec 31–34, HW11)]

#box-dia[Membership Inference (MI) Game, DP Equivalence & Gaussian LB:][
  #grid(
    columns: (1.05fr, 1.3fr),
    gutter: 3pt,
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *MI Game* (`Adv` $cal(A)$ $arrow.l.r$ `Chal` $cal(C)$) \
      1. $cal(A) -> cal(C)$: DB $D$, target $x$ \
      2. $cal(C)$: $D_0 = D$, $D_1 = D union {x}$, $b <-^("$") {0,1}$ \
      3. $cal(C) -> cal(A)$: Output $M(D_b)$ \
      4. $cal(A)$ outputs guess $b' in {0,1}$ (wins if $b'=b$) \
      $"TPR" = Pr[b'=1|b=1]$, $"FPR" = Pr[b'=1|b=0]$ \
      $"TNR" = Pr[b'=0|b=0]$, $"FNR" = Pr[b'=0|b=1]$
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Thm 1 [KOV15] ($epsilon, delta$-DP $<==>$ MI Bounds)*: \
      $M$ is $(epsilon, delta)$-DP iff $forall cal(A)$ in MI game: \
      $e^epsilon dot "FNR" >= "TNR" - delta$ *and* $e^epsilon dot "FPR" >= "TPR" - delta$ \
      *Cor. (Audit LB)*: $e^epsilon >= markhl(max(("TNR" - delta)/"FNR", ("TPR" - delta)/"FPR"))$ \
      *(Ex: $"TPR"=90\%, "FPR"=1\%, delta=0 ==> epsilon >= ln 90 approx 4.5$)* \
      *Thm 2 (Gaussian MIA LB)*: $D = 0^n, vec(x) = vec(1)$, $z = chevron.l vec(y), vec(x) chevron.r >= k/n$: $b=0 -> cal(N)(0, k sigma^2)$, $b=1 -> cal(N)(k/n, k sigma^2) ==> "TPR"=1/2, "FPR" <= e^(-(k/n)^2/(2 k sigma^2)) = o(1)$ if $sigma = o(sqrt(k)/n) ==> epsilon = omega(1)$!
    ],
  )
]

#box-def[Attacks on Deep NNs & Auditing DP-SGD (Lec 32–34):][
  - *Global Loss Thresholding*: Output $1$ if $ell(theta, x, y) <= tau$. *Weak at low FPR* ($<1\%$) because easy non-members also have low loss ($"TPR" approx "FPR"$ on low-loss tail; distinguishable only on high-loss tail!).
  - *Likelihood Ratio Test (Neyman–Pearson Optimal)*: $H_0$: $x$ NOT member; $H_1$: $x$ IS member. Reject $H_0$ (predict member) if $Lambda("View") = (Pr["View"|H_0]) / (Pr["View"|H_1]) <= tau$.
  - *LiRA [CCN+22]*: Train $N$ shadow models $"IN"$ on $D_"atk" union {x}$ & $N$ $"OUT"$ on $D_"atk"$. Fit Gaussians $cal(N)(mu_"IN", sigma_"IN"^2)$ & $cal(N)(mu_"OUT", sigma_"OUT"^2)$ to target's losses; run LRT. Succeeds strongly on *outliers* (privacy is worst-case!).
  - *Auditing DP-SGD*: Empirically lower-bound $epsilon$ to catch bugs (e.g., dividing noise by batch $m$). DP-SGD analysis is *tight* in worst case: (1) all other $g_i = vec(0)$ (or orthogonal to $g(x)$) & $g(x) = [C, 0..0]$; (2) attacker sees *all* intermediate $theta_0, dots, theta_T$.
]

#box-hw[HW11 & Final 2025 Ideas: Homer, Packing LB, Canaries & Histograms:][
  - *HW11.2 (Homer's Genomic Attack)*: $m$ indep. SNPs, true freq $p_i$, emp. freq $hat(p)_i = c_i/n$. $H_0$: $c ~ "Bin"(n, p)$; $H_1$: $c - x ~ "Bin"(n-1, p)$. Single SNP LRT $= (p/hat(p))^x ((1-p)/(1-hat(p)))^(1-x)$. $m$ SNPs: $log Lambda = sum_(i=1)^m [x_i log(p_i/hat(p)_i) + (1-x_i) log((1-p_i)/(1-hat(p)_i))]$.
  - *HW11.3 (Packing Lower Bound for Pure $epsilon$-DP)*: Let $D_1, dots, D_m$ be at distance $<= t$ from fixed $D$, and $Y_1, dots, Y_m$ be *disjoint* output sets with $Pr[M(D_i) in Y_i] >= alpha$ $forall i$. Then:
    $ 1 >= sum_(i=1)^m Pr[M(D) in Y_i] >= sum_(i=1)^m e^(-t epsilon) Pr[M(D_i) in Y_i] >= m e^(-t epsilon) alpha ==> markhl(e^(t epsilon) >= alpha m) $
    *App ($d$ means, err $< 1/2$, prob $>= 1\%$)*: $m = 2^d$ DBs ($n$ copies of $w in {0,1}^d$), $t = n$, disjoint $ell_oo$-balls radius $0.5 ==> e^(n epsilon) >= 0.01 dot 2^d ==> n = Omega(d/epsilon)$ (tight for Laplace!).
  - *HW11.4 (Canary Auditing)*: Insert random $c <-^("$") U$ ($|U|=10^6$). Blind guess prob $<= 1/|U|$ (pigeonhole $==> exists c^*$ w/ prob $<= 1/|U|$). If attacker guesses $c$ w.p. $1\%$ when $c in D$: $e^epsilon >= (1\%)/(1/10^6) = 10^4 ==> epsilon >= ln(10^4) approx 9.21$.
  - *Final 2025 (Private Histograms & StableHistogram)*:
    - *Laplace Histogram*: $Delta_1 = 2 ==> "Lap"(2/epsilon)$ per bin is $epsilon$-DP.
    - *StableHistogram* (poly-time $O(n)$ even if $|cal(X)| = 2^n$!): Only noise non-zero bins $c_i > 0$ w/ $"Lap"(2/epsilon)$, zero out $tilde(c)_i < tau = 1 + (2 ln(2/delta))/epsilon$. *Proof*: $\le 2$ bins change; each is $epsilon/2$-DP (if both $>0$, + post-proc) or $(0, delta/2)$-DP (if one $=0$, tail $Pr[1+"Lap"(2/epsilon) >= tau] <= delta/2$) $==>$ Basic Comp gives *$(epsilon, delta)$-DP*! Max err $O((log(2/delta))/epsilon)$.
    - *HistogramCount*: Compute noisy histogram once, sum $1/n sum phi(i) tilde(c)_i$ ($epsilon$-DP by post-proc!). Answers $k$ queries w/ err $tilde(O)((sqrt(|cal(X)| log k))/(epsilon n))$ — beats Laplace ($tilde(O)(k/(epsilon n))$) when $|cal(X)| = o(k^2)$!
    - *HistogramLearner*: Split $D$ into $t$ chunks of size $m$, run super-stable learner ($Pr[A(S)=h^*] >= 3/4$), run StableHistogram on ${h_1..h_t}$ (1 row changes $\le 1$ chunk $==> (epsilon, delta)$-DP), output argmax. Chernoff + $t = tilde(O)(log(1/delta)/epsilon)$ recovers $h^*$ w.h.p.!
]




#sec-hdr[7. Math Toolkit (Tail Bounds / Landau) & True/False]

#box-def[Inequalities, Tail Bounds, Norms & Landau Notation:][
  - *Laplace Tail* ($Z ~ "Lap"(0, b)$): $Pr[ |Z| >= t b] <= e^(-t)$ ($forall t > 0$).
  - *Gaussian Tail* ($Z ~ cal(N)(0, sigma^2)$): $Pr[ |Z| > t sigma] <= 2 e^(-t^2/2)$; one-sided $Pr[Z >= t] <= e^(-t^2/(2 sigma^2))$. *(To bound $|Z| <= B$ w.p. $1-beta$: solve $2 e^(-B^2/(2 sigma^2)) = beta$.)*
  - *Hoeffding* (indep. $X_i in [a_i, b_i]$, $S_n = sum X_i$): $Pr[ |S_n - EE[S_n]| >= t] <= 2 exp(-(2 t^2)/(sum (b_i - a_i)^2))$. *Bernoulli mean*: $Pr[ |S_n/n - mu| >= t] <= 2 e^(-2 n t^2)$.
  - *Chernoff* (indep. Bern($p$), $S = sum Z_i$): $Pr[ |S - p k| >= alpha p k] <= e^(-C_alpha k)$.
  - *Markov* ($X >= 0$): $Pr[X >= t] <= (EE[X])/t$. *Chebyshev*: $Pr[ |X - EE[X]| >= t] <= ("Var"[X])/t^2$.
  - *Union Bound*: $Pr[union.big_i A_i] <= sum_i Pr[A_i]$. *Rev. Triangle*: $||a|-|b|| <= |a-b|$.
  - *Norms*: $norm(v)_2 <= norm(v)_1 <= sqrt(d) norm(v)_2$.
  - *Landau*: $f = O(g) <==> |f| <= C|g|$; $f = o(g) <==> f/g -> 0$; $f = Theta(g) <==> O and Omega$; $f = Omega(g) <==> f >= c g$; $f = omega(g) <==> f/g -> oo$.
]

#box-tf[True/False (HW6–HW11 + Final 2025):][
  - *If $P = "NP"$*: Additive SS & semi-honest MPC for $x_1+x_2$ still exist: *TRUE* (IT-secure).
  - *2PC reveals if inputs equal*: *FALSE* (violates ideal functionality unless $f$ leaks it).
  - *$d+1$ points in $ZZ_p^2$ fix unique deg-$d$ poly*: *FALSE* ($x_i$ must be *distinct*!).
  - *MPC hides lowest-salary info*: *FALSE* (part of ideal functionality $f = arg min x_i$).
  - *$k$-anon & DP are both algo properties*: *FALSE* (DP = algo, $k$-anon = database).
  - *Outputting $x_1$ is blatantly non-private*: *FALSE* (blatant = reconstruct almost *all* $n$ rows).
  - *Counting query + $plus.minus 2$ w.p. $1/2$*: *TRUE* reconstructable in $n$ queries ($>0 => -2$, $<0 => +2$, query $S_i = [i]$).
  - *Deterministic $M$ is never $epsilon$-DP*: *FALSE* (constant $M$ is $0$-DP).
  - *OTP of $D$ is $1$-DP*: *TRUE* (uniform, indep. of $D$). *Sem.-secure $"Enc"(D)$ is $1$-DP*: *FALSE* (decryption set has prob $1$ vs $0$; DP is info-theoretic!).
  - *Denoise $z' = (z + z_"true")/2$ is $1$-DP*: *FALSE* (touches raw $D$, NOT post-proc!).
  - *Sum of 2 disjoint halves each $+ "Lap"(1)$ is $1$-DP*: *TRUE* (disjoint subsets $==>$ parallel comp. + post-proc).
  - *Mean $+ U[-1,1]$ or $f(D) + |"Lap"|$ is $epsilon$-DP*: *FALSE* (support shift gives $Pr=0$ vs $>0$).
  - *DP stops smoking $->$ higher insurance*: *FALSE* (population correlation, not individual).
  - *Gaussian PLRV bounded by $plus.minus T$ w.p. $1$*: *FALSE* (PLRV is Gaussian $==>$ unbounded).
  - *Exp. Mech. runs in poly($n$)*: *FALSE* (linear in $|cal(Y)|$, which can be exponential in $n$).
  - *$k$ Laplace mechs each $(1/sqrt(k))$-DP $==> (tilde(Theta)(epsilon sqrt(k log(1/delta))), delta)$-DP*: *TRUE* (Adv. Comp. w/ $delta_i = 0$).
  - *For $k = n$ queries, RR $approx$ Gaussian*: *TRUE* (both error $tilde(O)(1/(epsilon sqrt(n)))$).
  - *DP-SGD w/ $ell_1$-clip + Laplace gets same $O(epsilon rho sqrt(T), delta)$*: *FALSE* (final step needs Gaussian-specific composition!).
  - *DP-SGD stays private if all $theta_0..theta_(T-1)$ released*: *TRUE* (post-proc of noisy grads).
  - *MPC stops MI; or $epsilon = ln 6$ ensures $<5\%$ TPR at $1\%$ FPR*: *BOTH FALSE* (MPC $!=$ DP; need $epsilon <= ln 5$!).
  - *DP-SGD prevents Model Inversion*: *FALSE* (DP protects *training data*, not $f(x)$ invertibility; $M(D) = "id"$ is $0$-DP!).
  - *MI $"TPR"/"FPR" = 10 ==>$ not $ln(9)$-DP*: *TRUE* ($epsilon >= ln 10$; it's a *lower bound*, NOT $=$!).
]