#import "@preview/mannot:0.3.0": markhl

#set page(
  paper: "a4",
  margin: (x: 0.35cm, y: 0.35cm),
  columns: 3,
  flipped: true,
)
// Adjust font size (e.g. 5.2pt–5.6pt) or image width below if needed to stay on 2 pages
#set text(size: 5.4pt)
#set par(leading: 0.40em, spacing: 0.30em)
#set list(spacing: 0.24em, indent: 0pt, body-indent: 3pt)
#set enum(spacing: 0.24em, indent: 0pt, body-indent: 3pt)
#set columns(gutter: 0.35cm)

// Color Palette for Panic-Mode Scannability
#let c-def-bg = rgb("#eef5ff")
#let c-def-bd = rgb("#1d4ed8")
#let c-hw-bg = rgb("#f5f0ff")
#let c-hw-bd = rgb("#6d28d9")
#let c-dia-bg = rgb("#ecfdf5")
#let c-dia-bd = rgb("#047857")
#let c-cook-bg = rgb("#fffbeb")
#let c-cook-bd = rgb("#d97706")
#let c-tf-bg = rgb("#fff1f2")
#let c-tf-bd = rgb("#be123c")
#let c-sec-bg = rgb("#1e293b")

#let sec-hdr(title) = block(
  fill: c-sec-bg,
  inset: (x: 4pt, y: 1.8pt),
  radius: 2pt,
  width: 100%,
  above: 3pt,
  below: 1.8pt,
  text(fill: white, weight: "bold", size: 6.0pt)[#title],
)

#let box-def(title, body) = block(
  fill: c-def-bg,
  stroke: (left: 1.8pt + c-def-bd),
  inset: (x: 3pt, y: 1.8pt),
  radius: (right: 2pt),
  width: 100%,
  above: 1.8pt,
  below: 1.8pt,
  [*#text(fill: c-def-bd)[#title]* #body],
)

#let box-hw(title, body) = block(
  fill: c-hw-bg,
  stroke: (left: 1.8pt + c-hw-bd),
  inset: (x: 3pt, y: 1.8pt),
  radius: (right: 2pt),
  width: 100%,
  above: 1.8pt,
  below: 1.8pt,
  [*#text(fill: c-hw-bd)[#title]* #body],
)

#let box-dia(title, body) = block(
  fill: c-dia-bg,
  stroke: 0.6pt + c-dia-bd,
  inset: (x: 3pt, y: 1.8pt),
  radius: 2pt,
  width: 100%,
  above: 1.8pt,
  below: 1.8pt,
  [*#text(fill: c-dia-bd)[#title]* \ #body],
)

#let box-cook(title, body) = block(
  fill: c-cook-bg,
  stroke: (left: 1.8pt + c-cook-bd),
  inset: (x: 3pt, y: 1.8pt),
  radius: (right: 2pt),
  width: 100%,
  above: 1.8pt,
  below: 1.8pt,
  [*#text(fill: c-cook-bd)[#title]* #body],
)

#let box-tf(title, body) = block(
  fill: c-tf-bg,
  stroke: (left: 1.8pt + c-tf-bd),
  inset: (x: 3pt, y: 1.8pt),
  radius: (right: 2pt),
  width: 100%,
  above: 1.8pt,
  below: 1.8pt,
  [*#text(fill: c-tf-bd)[#title]* #body],
)

#block(
  fill: rgb("#0f172a"),
  inset: 3pt,
  radius: 2pt,
  width: 100%,
  below: 2pt,
  align(center)[
    #text(fill: white, weight: "bold", size: 6.8pt)[PRIVACY ENHANCING TECHNOLOGIES — ENDTERM] \
    #text(fill: rgb("#ffffff"), size: 4.8pt)[
      *MPC*: Multi-Party Comp. | *GMW*: Goldreich–Micali–Wigderson | *SHE*: Somewhat Homom. Enc. | *SS*: Secret Sharing | *DN*: Dinur–Nissim | *DP/ADP*: (Approx.) Diff. Privacy | *RR*: Randomized Response | *PLRV*: Privacy Loss RV | *PMW*: Private Mult. Weights | *RNM*: Report Noisy Max | *ERM*: Emp. Risk Min. | *MI(A)*: Membership Inference | *LiRA*: Likelihood Ratio Attack
    ]
  ],
)


#sec-hdr[0. EXAM PROOF COOKBOOKS]

#box-cook[Cookbook A — Prove a Mechanism $M$ is Pure $epsilon$-DP:][
  - *Route 1 (Building Blocks — ALWAYS try first!)*:
    1. Compute $ell_1$-sensitivity $Delta_1 = max_(D tilde D') norm(f(D) - f(D'))_1$. *Vector trick*: if changing 1 row shifts $<= 2$ coordinates (histograms, $k$-means clusters), treat ALL outputs as ONE vector ($Delta_1 = 2$, NOT $k$!).
    2. Invoke Laplace ($"Lap"(0, Delta_1 / epsilon)$) or Exp. Mech. ($"Pr" prop "exp"(epsilon q / (2 Delta))$).
    3. Combine calls: *Basic Comp* ($sum epsilon_i$) on same $D$; *Parallel Comp* ($max epsilon_i$) on *disjoint* subsets of $D$.
    4. Apply *Post-Processing* (0 cost!) to any step that does NOT touch raw $D$ (must be public & data-independent).
  - *Route 2 (From Scratch — Ratio Proof)*: Fix arbitrary $D tilde D'$ and arbitrary output $y in cal(Y)$.
    - Discrete: prove $Pr[M(D)=y] / Pr[M(D')=y] <= e^epsilon$. Continuous: prove PDF ratio $(p_D (y)) / (p_(D') (y)) <= e^epsilon$.
    - *Why single $y$ suffices*: Summing/integrating over any $S subset.eq cal(Y)$ gives $Pr[M(D) in S] <= e^epsilon Pr[M(D') in S]$.
    - *Conditioning trick (RNM)*: If $M$ uses indep. RVs $Z_1..Z_d$, fix $Z_(-y) = z_(-y)$, prove ratio $<= e^epsilon$ for the 1 remaining RV $Z_y$, then take $EE_(Z_(-y))[dot]$ (law of total prob.).
]

#box-cook[Cookbook B — Prove a Mechanism $M$ is $(epsilon, delta)$-DP:][
  *CRITICAL*: Unlike pure DP, checking singletons $= y$ is *NOT* enough! Pick ONE of 3 routes:
  - *Route 1 (Building Blocks)*: Compute $Delta_2 = max_(D tilde D') norm(f(D)-f(D'))_2 ==>$ Gaussian noise $sigma^2 = (2 ln(1.25/delta) Delta_2^2)/epsilon^2$ (valid for $epsilon <= 1$). Combine via Basic Comp $(sum epsilon_i, sum delta_i)$, Adv. Comp (Thm 3, saves $k -> sqrt(k)$), Subsampling ($epsilon' approx rho epsilon, delta' = rho delta$), and Post-Proc.
  - *Route 2 ("Good vs. Bad Event" Split — HW8.2a, Final 2025 StableHistogram)*:
    1. Fix $D tilde D'$ and ANY event $S subset.eq cal(Y)$. Define bad event $B$ (e.g., leaking the changed index $j$, or a zero-count bin exceeding threshold $tau$) with $Pr[B] <= delta$.
    2. Split by law of total prob: $Pr[M(D) in S] = Pr[M(D) in S inter not B] + Pr[M(D) in S inter B]$.
    3. Show on $not B$: $Pr[M(D) in S inter not B] <= e^epsilon Pr[M(D') in S]$ (often $e^0 = 1$ if $M(D) equiv M(D')$ given $not B$!).
    4. Bound bad part trivially by $Pr[M(D) in S inter B] <= Pr[B] <= delta$. Sum $==> e^epsilon Pr[M(D') in S] + delta$.
  - *Route 3 (Privacy Loss RV — Gaussian, HW9.3 Adv. Comp)*:
    1. Write $cal(L)_(M(D) bar.v.double M(D')) (y) = ln((p_D (y)) / (p_(D') (y)))$ (use PDFs for continuous!).
    2. Prove *one-sided* tail bound $Pr_(y <- M(D))[markhl(cal(L)(y) > epsilon, color: #rgb("00FF00"))] <= delta$ (and symmetric $(D', D)$) — OR stronger two-sided $Pr[abs(cal(L)(y)) > epsilon] <= delta$. *(One-sided drops factor 2 in Hoeffding!)*
    3. *Why it implies $(epsilon, delta)$-DP*: Partition $S = G union markhl(B, color: #rgb("00FF00"))$ with $G = {y in S : cal(L)(y) <= epsilon}$, $B = {y in S : markhl(cal(L)(y) > epsilon, color: #rgb("00FF00"))}$. Then $Pr[M(D) in S] = Pr[M(D) in G] + Pr[markhl(M(D) in B, color: #rgb("00FF00"))] <= e^epsilon Pr[M(D') in G] + markhl(delta, color: #rgb("00FF00")) <= e^epsilon Pr[M(D') in S] + delta$.
]

#box-cook[Cookbook C — Disprove DP / Prove Lower Bounds on $epsilon, delta, n$:][
  - *1. Smoking Gun (fails pure DP or forces $delta >= p$)*: Pick concrete $D tilde D'$ (e.g. $0^n$ vs $0^(n-1) 1$) and event $S$ with $Pr[M(D) in S] = 0$ but $Pr[M(D') in S] = p > 0 ==> p <= e^epsilon dot 0 + delta ==>$ fails pure DP ($delta=0$) and forces $delta >= p$. *(HW8.1vi, HW10.2a, Final 2025 P1.4)*
  - *2. Hybrid Chain / Group Privacy*: Chain $D_0 = 0^n, D_1, dots, D_n = 1^n$. For $(0, delta)$-DP: $Pr[M(D_0) in S] <= Pr[M(D_n) in S] + n delta$. Pick *unbounded* midpoint $S = (-oo, 1/2)$ so $M(D_0) in.not S$ AND $M(D_n) in S$ both mean err $>= 1/2$. *(HW8.2b)*
  - *3. MIA / Canary Lower Bound*: Build attacker $cal(A)$ distinguishing $D_0 = D$ vs $D_1 = D union {x}$, compute $"TPR", "FPR"$ (use pigeonhole for canaries!). *Symmetric: put larger prob on top*: $e^epsilon >= max(("TNR"-delta)/"FNR", ("TPR"-delta)/"FPR")$. *(Thm 2, HW11.4)*
  - *4. Packing Lower Bound (Pure $epsilon$-DP)*: When we have datasets $D_1..D_m$ each at $<=t$ distance from a common anchor set $D$, and pairwise *disjoint* output sets $Y_1..Y_m$, pair Group Privacy  with #highlight[finite additivity of probs], and use remaining assumptions: $Pr[M(D_i) in Y_i] >= alpha ==> markhl(1 >=, color: #rgb("FFFF00")) sum Pr[M(D) in Y_i] >= m e^(-t epsilon) alpha ==> e^(t epsilon) >= alpha m$. *(HW11.3)*
]

#box-cook[Cookbook D — Bound Max Noise / Accuracy "w.h.p." (as $n -> oo$):][
  1. *Single RV tail*: Lap($0, b$): $Pr[abs(Z_i) >= t b] <= e^(-t)$; Gauss($0, sigma^2$): $Pr[abs(Z_i) > t sigma] <= 2 e^(-t^2/2)$; Hoeffding (mean of $n$ bits): $Pr[abs(hat(mu)-mu) >= t] <= 2 e^(-2 n t^2)$.
  2. *Max over $k$ queries $==>$ Union Bound*: $Pr[max_(i in [k]) abs(Z_i) >= "err"] <= k dot ("single tail")$.
  3. *Pick CONCRETE $t$ to kill $k$ & make fail prob $<= 1/n = o(1)$* *(NEVER divide $o(dot)/o(dot)$!)*:
    - *Laplace*: $k e^(-t) <= 1/n ==>$ set $t = ln(n k) ==> max abs(Z_i) <= b ln(n k) = tilde(O)(b)$.
    - #v(2pt) *Gaussian*: $2 k e^(-t^2/2) <= 2/n ==>$ set $t = sqrt(2 ln(n k))$ (or $2 sqrt(ln n)$ for $k=n$) $==> max abs(Z_i) <= sigma sqrt(2 ln(n k))$.
    - *Hoeffding*: $2 abs(cal(C)) e^(-2 n t^2) <= beta ==>$ solve $n >= (ln(2 abs(cal(C)) / beta)) / (2 t^2)$.
]

#box-cook[Cookbook E — Design a Custom DP Algorithm (e.g., HW10.3d / Final 2025):][
  1. *Decode target budget*: $(epsilon, 2 delta) ==>$ 2 Gaussian queries each at $(epsilon/2, delta)$; $(epsilon, delta)$ over 2 changed bins $==>$ $(epsilon/2, delta/2)$ per bin.
  2. *Fix bias/utility algebraically*: Write noiseless identity (e.g., $g = P^top P g + (-r(g))$). Check if any term has smaller individual norm ($C/10 ==>$ variance shrinks by $10^2 = 100$!).
  3. *Verify 3 boxes*: (a) *Unbiased*: $EE[Z]=0$ + linearity; (b) *Privacy*: sensitivity + comp. + post-proc; (c) *Squared Error*: for indep. zero-mean $Z^((1)), Z^((2))$, cross-term $EE[chevron.l P^top Z^((1)), Z^((2)) chevron.r] = 0 ==> EE[norm(P^top Z^((1)) + Z^((2)))^2] = EE[norm(Z^((1)))^2] + EE[norm(Z^((2)))^2]$.
]

#box-cook[Cookbook F — MPC Secret-Shared Algebra & MAC Checks (HW6):][
  - *Compute non-linear $[f(x)]$*: Rewrite $x = (x - a) + a = delta + a$ using random pre-shared powers $([a], [a^2], dots)$. Open ONLY masked $delta = x - a$ (IT-secure by OTP!). Expand algebraically into linear combo of pre-shared shares (only $P_1$ adds pure public constants!).
  - *Verify opened $x$ w/o leaking $[a]$*: Open $[z] = x[a] - [t]$; abort if $z != 0$. Honest: $z = x a - x a = 0$. Cheat $hat(x)_i = x_i + Delta ==> sum z_j = Delta a$ (forging $z=0$ requires knowing $a$).
]


#sec-hdr[1. Secure MPC, Secret Sharing & Malicious MPC (Lec 17–19, HW6)]

#box-def[MPC Security Models (Real vs. Ideal Trusted Third Party):][
  $n$ parties $P_1, dots, P_n$ with inputs $x_1, dots, x_n$ compute $y <- f(x_1, dots, x_n)$. Corrupt set $C subset.eq [n]$ learns *nothing beyond* what it learns from $f$'s ideal output.
  - *Semi-Honest Security*: Corrupt parties follow protocol, try to infer honest inputs from views. Secure iff $exists$ simulator $"Sim"$ s.t. $forall x_1, dots, x_n$ and $forall C subset.eq [n]$:
    $"Sim"(C, {x_i : i in C}, y = f(x_1, dots, x_n)) approx {"View"_i : i in C}$
  - *Malicious Security*: Adversary deviates arbitrarily (fake shares, drop msgs, abort).
    1. *Privacy*, 2. *Correctness*, 3. *Input Independence* (can't pick input as func. of honest inputs): achievable for PPT $cal(A)$ corrupting up to *$n-1$* parties (old: ZK proofs; modern: *MAC-authenticated shares*, HW6.2).
    4. *Fairness* (if $cal(A)$ gets $y$, honest get $y$): requires *honest majority* ($t < n/2$).
  - *Exam Trap*: MPC does *not* hide leakage inherent in $f(x_1, dots, x_n)$ itself (e.g., argmin salary or membership inference on $f(D)$)!
]

#box-def[Secret Sharing (Additive & Shamir $(t, n)$-Threshold):][
  - *Additive SS ($n$-out-of-$n$ over $FF_p$)*: Sample $s_1, dots, s_(n-1) <-^("$") FF_p$, set $s_n = alpha - sum_(i=1)^(n-1) s_i$. Denote $[alpha] = (s_1, dots, s_n)$ with $alpha = sum_(i=1)^n s_i$.
    - *Lemma 1 (IT Privacy)*: Any $n-1$ parties sum to $alpha - s_j$ (uniform in $FF_p$) $==>$ learn nothing. *Downside*: If only 1 party offline/loses share, then whole secret $alpha$ is unrecoverable.
  - *Shamir $(t, n)$-SS ($t <= n$, prime $p$)*:
    - $"Gen"(n, t, alpha)$: Sample $a_1, dots, a_(t-1) <-^("$") ZZ_p$; form $f(X) = alpha + a_1 X + dots + a_(t-1) X^(t-1) in ZZ_p [X]$ (deg $<= t-1$, $f(0) = alpha$). Share $s_i = (i, f(i))$ for $i = 1, dots, n$.
    - $"Recons"(s_(i_1), dots, s_(i_t))$: Interpolate unique $f$ and output $f(0) = alpha$.
    - *Lemma 2 (Poly Interpolation)*: Any $d$ points $(x_1, y_1), dots, (x_d, y_d) in ZZ_p^2$ with *distinct* $x_i != x_j$ uniquely determine $f in ZZ_p [X]$ of degree $<= d-1$.
    - *Lagrange Interpolation* (for $|I| = t$):
      $
        g(x) = sum_(i in I) g(i) dot lambda_i (x), quad lambda_i (x) = product_(i' in I without {i}) (x - i') / (i - i')
      $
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
      *Mult. $[x dot y]$ via Beaver Triple $([a], [b], [c])$, $c = a b$* \
      *0. Offline (No Dealer, SPDZ)*: Use public-key *SHE* w/ secret-shared $"sk"$. Parties encrypt random $[a], [b]$, homom. eval $(sum a_i)(sum b_i) = a b$, run distributed decryption $-> [c]$. *(Semi-honest sec. from SHE.)* \
      *1. Blind & Open*: Locally compute $[delta] = [x] - [a]$, \ $[epsilon] = [y] - [b]$; broadcast to open $delta = x - a, epsilon = y - b$. \
      *2. Local Combine* ($x y = (delta + a)(epsilon + b)$): \
      $[x y] = [c] + delta [b] + epsilon [a] + markhl(delta epsilon)$ \
      *(Only ONE party adds public constant $delta epsilon$!)*
    ],
  )
]

#box-hw[HW6: Malicious MPC (SPDZ), Beaver Squares & Threshold BLS:][
  - *HW6.2a (Attack on Semi-Honest GMW)*: At final output opening, corrupt $P_n$ waits for honest shares $s_1..s_(n-1)$, then broadcasts crafted share $hat(s)_n = hat(b) - sum_(j=1)^(n-1) s_j$ to force output $sum s_j = hat(b) in {0,1}$.
  - *HW6.2b (Fair Channel `Push`/`Pull`)*: Over auth. broadcast, use *Commitment Scheme*:
    - `Push`($x^((i))$): Broadcast $c_i = "Commit"(x^((i)), r_i)$.
    - `Pull`: Only *after* receiving all $n$ commitments, broadcast opening $(x^((i)), r_i)$. Each party verifies all $n$ openings; if any fails/missing, abort ($bot$). *Why secure*: *Hiding* $==>$ no party sees others' values before pushing; *Binding* $==>$ no party can change value at Pull.
  - *HW6.2c (Still Broken)*: Corrupt party simply commits to a *wrong share* before opening (still forces $hat(b) != C(x)$).
  - *HW6.2d–e (SPDZ Authenticated Shares)*: Global secret-shared MAC key $[a]$. Each $[x]$ carries tag $[t] = [a dot x]$; $[y]$ carries $[u] = [a dot y]$.
    - *Add tag*: $[a(x+y)] = [a x] + [a y] = [t] + [u]$ (local!).
    - *Mult tag*: $[a x y] = [t dot y]$ (or $[x dot u]$), computed via standard Beaver-triple multiplication!
    - *Opening Check (1 msg/party)*: After opening $x$, each $P_j$ broadcasts share of $[z] = x [a] - [t]$ (i.e., $z_j = x a_j - t_j$). Sum: $z = sum z_j = x sum a_j - sum t_j = x a - t$.
    - *Privacy (honest)*: Honest $t = x a ==> z = 0$ always (each $P_j$ learns only that $z = 0$, nothing about $a$).
    - *Soundness (cheat)*: If corrupt $P_i$ opens $hat(x)_i = x_i + Delta$, reconstructed value is $hat(x) = x + Delta$, so honest shares sum with corrupt share to $sum z_j = (x + Delta) a - x a = Delta dot a$. To make $z = 0$, cheater must subtract $Delta dot a$ from their share of $z$ or $t$, which requires knowing global secret $a$!
  - *HW6.3 (Beaver Squares & Degree-$d$ Poly)*:
    - *(a) Using Beaver triple* $([a],[b],[c])$: open *2 values* $delta = x-a, epsilon = x-b$, combine as $[x^2] = [c] + delta[b] + epsilon[a] + delta epsilon$. *(b) Using Beaver square* $([a], [a^2])$: Algebraic identity:
      $ x^2 = ((x+a)-a)^2 = (x+a)^2 - 2a(x+a) + a^2 = (x+a)(x-a) + a^2 = delta(x+a) + a^2 $
      Open *1 value* $[delta] = [x] - [a]$; locally compute $[x^2] = delta([x] + [a]) + [a^2]$. *Comm halved* (1 opend val vs 2)
    - *(c) Degree-$d$ poly* $f(x) = sum_(k=0)^d beta_k x^k$ from dealer shares $([a], [a^2], dots, [a^d])$:
      1. Open *1 value* $delta = x - a$; each party locally computes $delta^1, delta^2, dots, delta^d$.
      2. Expand $x^k = ((x-a)+a)^k = (delta + a)^k = sum_(i=0)^k binom(k, i) delta^i a^(k-i) ==> [x^k] = sum_(i=0)^k binom(k, i) delta^i [a^(k-i)]$ (local! Only $P_1$ adds pure public term $delta^k$ for $i=k$).
      3. Locally compute $[f(x)] = beta_0 + sum_(k=1)^d beta_k [x^k]$ (only $P_1$ adds $beta_0$).
  - *HW6.4 (Threshold BLS Signatures)*: Group $GG$ prime order $p$, gen $g$, DDH oracle $cal(O)_"DDH"$.
    - *(a) Lagrange Proof*: RHS $sum_(i in I) g(i) lambda_i (x)$ has deg $<= d$ (sum of products of $d$ linear terms) and satisfies $lambda_i (j) = 1$ if $i=j$, $0$ if $i != j ==>$ equals $g(i)$ at all $d+1$ distinct pts $i in I ==>$ equals $g(x)$ by Lemma 2.
    - *(b) Interp. in Exponent*: Given ${h^(omega(i))}_(i in I)$ ($|I|=t$, $deg omega <= t-1$), compute $lambda_i (i^*)$ from $I, i^*$ alone, then:
      $quad quad quad quad quad h^(omega(i^*)) = h^(sum_(i in I) omega(i) lambda_i (i^*)) = product_(i in I) (h^(omega(i)))^(lambda_i (i^*))$
    - *(c) Threshold BLS Sig Scheme*: $"KeyGen"(N, t)$: sample $alpha <-^("$") ZZ_p$, $"pk" = g^alpha$, Shamir-share $alpha -> alpha_1..alpha_N$, set $"pk"_i = g^(alpha_i)$. $"Sign"(m, alpha_i)$: $sigma_i = H(m)^(alpha_i)$. $"Combine"(I)$: compute $lambda_i (0)$ for $i in I$, output $sigma = product_(i in I) sigma_i^(lambda_i (0)) = H(m)^(sum alpha_i lambda_i (0)) = H(m)^alpha$. $"Verify"$: $cal(O)_"DDH" ("pk", H(m), sigma)$. *Security*: $<= t-1$ shares leak nothing about $alpha$; BLS sec $==> sigma_i$ leaks nothing about $alpha_i$.
    - *(d) Cheat Detection*: Each $sigma_i$ is a valid BLS sig under $"pk"_i ==>$ run $"Verify"("pk"_i, m, sigma_i) = cal(O)_"DDH" ("pk"_i, H(m), sigma_i)$!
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
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd, width: 100%)[
      *Interactive Query Setting* \
      DB $D = (z, s)$, row $(z_i, s_i)$: known ID $z_i in cal(Z)$, secret bit $s_i in {0,1}$. \
      `Adv` $-->$ predicate $phi : cal(Z) -> {0,1}$ $-->$ `Curator`($D$) \
      `Adv` $<--$ $"Ans"(phi) = f_phi (D) plus.minus e$ ($0 <= e <= E$) \
      where $f_phi (D) = 1/n sum_(i=1)^n phi(z_i) s_i = (phi(z) dot s)/n$. \
      *(SQL: `SELECT SUM(s)/n WHERE` $phi$)*
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd, width: 100%)[
      *Blatant Non-Privacy*: $cal(A)$ outputs $tilde(s) in {0,1}^n$ differing from $s$ in $o(n)$ coorinates w.p. $1 - o(1)$ (as $n -> oo$). I.e. $cal(A)$ reconstructs most!\
      *Thm DN-I ($2^n$ queries)*: Noise $<= E ==>$ $cal(A)$ finds $tilde(s)$ differing in $<= markhl(4 E n)$ positions. I.e. $cal(A)$ can reconstruct some $s_i$!\
      *Thm DN-II ($n$ random queries)*: Noise $E = o(1/sqrt(n)) ==>$ *#highlight[blatantly non-private]*! (Poly-time via LP or SVD!) \
      $==>$ Answering $n$ queries privately needs noise $Omega(1/sqrt(n))$.
    ],
  )
]

#box-hw[HW7: Auxiliary De-Anon, SVD Proof of DN-II & Sensitivities:][
  - *HW7.2 (De-Anon from $k$ Random Transactions)*: DB $D in cal(X)^(n times m)$; $"aux"(r)$ reveals $k$ random indices $I$.
    - *(a)* $r, r'$ differ on $alpha$-frac of indices $==>$ agree on $<= (1 - alpha)$-frac. Each of $k$ indep. picks lands in agreeing set w.p. $<= 1 - alpha ==> Pr[r'_I = "aux"(r)] <= (1 - alpha)^k$.
    - *(b) Algo*: Find all rows $hat(r) in D$ consistent w/ $"aux"(r)$ (true row $r$ always matches!), output one u.a.r.
      - *Union bound* over $<= n$ "bad" rows (differing from $r$ in $> alpha$-frac): $Pr["any bad row matches"] <= n (1 - alpha)^k$.
      - Set $n (1 - alpha)^k < alpha <=> (1 - alpha)^k < alpha / n <=> k ln(1 - alpha) < ln(alpha / n) <=> k > (ln(alpha / n)) / (ln(1 - alpha))$ *(ineq. flips bc $ln(1-alpha) < 0$)*
    - *(c) $(alpha, beta)$-sparse*: At most $beta$-frac of rows $r$ have another $r' in D$ agreeing on $>= 1-alpha$ indices. Run algo from (b). Let $E_1 =$ "algo fails (outputs $>alpha$-apart row)" ($Pr[E_1] <= alpha$), $E_2 =$ "$exists r' != r$ within $(1-alpha)$ of $r$ " ($Pr[E_2] <= beta$). Union bound: $Pr[hat(r) != r] <= Pr[E_1] + Pr[E_2] <= alpha + beta ==> Pr[hat(r) = r] >= 1 - alpha - beta$.
  - *HW7.3 (SVD Least-Squares Proof of DN-II)*:
    - *(a) Cast DN*: $y = A s + e$ where $s in {0,1}^n$ are secret bits, row $i in [m]$ of $A$ is query $1/n phi_i (z)$, noise $abs(e_i) <= E$.
    - *(b) SVD*: $A = P Sigma Q^top$ ($P, Q$ orthogonal), pseudo-inverse $A^dagger = Q Sigma^dagger P^top$ ($Sigma^dagger_(i,i) = 1/Sigma_(i,i)$). Assuming $A^dagger A = I_n$: $tilde(s) = A^dagger y = A^dagger (A s + e) = s + A^dagger e$.
    - *(c) $ell_2$ Error Bound*: Orthog. matrices preserve $ell_2$-norm ($norm(Q v)_2 = norm(v)_2$, $norm(P^top e)_2 = norm(e)_2$):
      $norm(tilde(s) - s)_2 = norm(A^dagger e)_2 = norm(Q Sigma^dagger P^top e)_2 = norm(Sigma^dagger P^top e)_2 <= norm(Sigma^dagger)_2 norm(P^top e)_2 = (norm(e)_2) / (sigma_n (A))$
      *(since largest entry of $Sigma^dagger$ is $1/sigma_n (A)$)*.
    - *(d) Derive DN-II*: For $m = n$ random binary queries, $sigma_n (A) = Theta(1/sqrt(n))$ w.h.p., and $abs(e_i) <= E = o(1/sqrt(n)) ==> norm(e)_2 <= E sqrt(n) = o(1) ==> norm(tilde(s) - s)_2 <= o(1) / Theta(1/sqrt(n)) = o(sqrt(n))$. Round $tilde(s)$ to $\{0,1\}^n$: each wrong bit has $abs(tilde(s)_i - s_i) > 1/2$ (adds $> 1/4$ to $norm(tilde(s)-s)_2^2 = o(n)$) $==>$ at most $4 norm(tilde(s)-s)_2^2 = o(n)$ errors!
  - *HW7.4 (Sensitivities $Delta_1$ vs. Range Diameter — with Witnesses)*:
    - *Mean* $1/n sum x_i$ over $norm(v)_1 <= 1$: $Delta_1 = 2/n$ (change $x_i = (-1,0..)$ to $(+1,0..)$); diam $= 2$ (range $= cal(X)$ by convexity).
    - *Median* on $[0, 1]$ ($n = 2k+1$): $Delta_1 = 1$ (witness: $k+1$ zeros & $k$ ones $-->$ flip 1 zero to 1, med jumps $0 -> 1$); diam $= 1$ ($0^n$ vs $1^n$).
    - *Hamming dist to change $M(D)$*: $Delta_1 = 1$ (1 row change shifts Hamming dist by $<= 1$); diam $= n - 1$ (witness: $M$ gives all seats to ZH iff $>= 1$ in ZH: all-ZH has $f=n$, all-GE has $f=1 ==> n-1$).
    - *Shortest path (rows = edges)*: $Delta_1 = oo$, range $= oo$ (remove 1 edge on unique path jumps dist from finite to $oo$)
]


#sec-hdr[3. Pure Differential Privacy, RR & Laplace Mechanism (Lec 23–25, HW8)]

#box-def[Pure $epsilon$-DP (Property of a *Mechanism*, NOT a Database!):][
  Neighboring DBs $D tilde D'$: $|D| = |D'|$ differing in $<= 1$ row (or $abs(|D| - |D'|) = 1$).
  Randomized $M : cal(X)^n -> cal(Y)$ is *$epsilon$-DP* iff $forall D tilde D', forall S subset.eq cal(Y)$:
  $ Pr[M(D) in S] <= e^epsilon dot Pr[M(D') in S] $
  - *Pure-DP Shortcut*: Discrete $==>$ equiv. to $Pr[M(D)=y] <= e^epsilon Pr[M(D')=y]$ $forall y$; Continuous $==>$ PDF ratio $f_D (y) <= e^epsilon f_(D') (y)$ $forall y$. *Impossible events*: $Pr=0$ on $D'$ forces $Pr=0$ on $D$!
  - *Post-Processing*: $M$ is $epsilon$-DP $==> f compose M$ is $epsilon$-DP (if $f$ does not touch $D$).
    - Proof: $Pr[f(M(D)) in S] = Pr[M(D) in f^(-1)(S)] <= e^epsilon Pr[M(D') in f^(-1)(S)] = e^epsilon Pr[f(M(D')) in S]$. If $f$ randomized, then $f(y) = h(y,r)$ with $h$ det., and $r$ indep. random. Conditioning on $r$, ineq. still holds for each $r$, so holds after averaging over $r$.
  - *Basic Composition*: $k$ (adaptively chosen) $epsilon_i$-DP mechs $==> (sum_(i=1)^k epsilon_i)$-DP.
  - *Group Privacy*: $D, D'$ differ in $<= k$ rows $==> Pr[M(D) in S] <= e^(k epsilon) Pr[M(D') in S]$ *(hybrid chain $D = D_0, D_1, dots, D_k = D'$)*.
  - *Scope*: DP hides *individual participation*, NOT population correlations (e.g., "smoking causes cancer").
]

#box-dia[Central vs. Local DP & Randomized Response (RR, Lec 23–25):][
  #grid(
    columns: (1fr, 1.32fr),
    gutter: 3pt,
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd, width: 100%)[
      *Central vs. Local Model* \
      - *Central*: Trusted curator collects raw $D$, noises query $M(D)$. Mean err $tilde(O)(1/(epsilon n))$. \
      - *Local*: Untrusted curator; each user noises own $x_i -> y_i$ locally. Whole DB $(y_1..y_n)$ is $epsilon$-DP! Mean err $tilde(O)(1/(epsilon sqrt(n)))$. \
      - *Local $==>$ Central* (by post-proc), *converse FALSE*!
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd, width: 100%)[
      *Randomized Response (Local $epsilon$-DP)* \
      For $x_i in {0,1}$, fix $gamma in [0, 1/2]$: report $y_i = cases(x_i quad med med med "w.p." 1/2 + gamma, 1 - x_i "w.p." markhl(1/2 - gamma))$. \ #v(0.8pt)
      - *Privacy*: $Pr[M(D) = arrow(b)]/Pr[M(D') = arrow(b)] = (product Pr[y_i = b_i])/(product Pr[y_i^' = b_i]) = (Pr[y_j=b_j|x_j])/(Pr[y'_j=b_j|x'_j]) <= (1/2+gamma)/(1/2-gamma) = e^epsilon ==> epsilon = ln((1/2+gamma)/(1/2-gamma))$  (e.g. for $gamma = 1/4$: $epsilon = ln 3 approx 1.1$). \
      - *Unbiased Est.*: $hat(p) = 1/(2 gamma) (1/n sum y_i - 1/2 + gamma)$, $EE[hat(p)] = p$, $abs(p - hat(p)) <= tilde(O)(1/(gamma sqrt(n)))$ (Chernoff/Hoeffding).
    ],
  )
]

#box-def[Laplace Mechanism & Key $ell_1$-Sensitivities (Lec 25):][
  - *$ell_1$-Sensitivity*: $Delta_1 = max_(D tilde D') norm(f(D) - f(D'))_1 = max_(D tilde D') sum_(i=1)^k abs(f(D)_i - f(D')_i)$.
  - *Laplace Distribution* $"Lap"(mu, b)$: PDF $f(x|mu, b) = 1/(2b) exp(-abs(x-mu)/b)$, mean $=mu$, var $=2b^2$.
  - *Laplace Mechanism*: $M(D) = f(D) + (Y_1, dots, Y_k)$ with $Y_i tilde^"iid" "Lap"(0, b = Delta_1 / epsilon)$ is *$epsilon$-DP*.
    - *Proof*: $(p_D (y))/(p_(D') (y)) = product_i exp((abs(y_i - f(D')_i) - abs(y_i - f(D)_i))/b) <= exp(norm(f(D') - f(D))_1 / b) <= exp(Delta_1 / b) = e^epsilon$ (reverse triangle ineq).
  - *Standard $Delta_1$*: 1 norm. counting query $= 1/n$ (unnorm $= 1$); $k$ norm. counting queries $= k/n$ (max err $tilde(O)(k/(epsilon n))$); *Histogram (disjoint bins)*: $markhl(Delta_1 = 2)$ (replace 1 row changes 2 bins; $1$ for add/remove!).
]

#box-hw[HW8: Additive $(0, delta)$-DP, RR Bias & Private $k$-Means:][
  - *HW8.2 (Additive $(0, delta)$-DP Threshold $delta = 1/(2n)$)*:
    - *(a) $delta >= 1/(2n) ==>$ Not Private*: Define $M(D)$: w.p. $1/2$ output $bot$; w.p. $1/2$ pick $i <-^("$") [n]$ and output $(i, x_i)$ (leaks raw $x_i$ w.p. $1/2 = Theta(1)$!).
      *Proof of $(0, delta)$-DP*: Let $D tilde D'$ differ at $j$. Let $E_j = {markhl("leak") "AND pick" j}$; $Pr[E_j] = markhl(1/2) dot 1/n = 1/(2n)$. Given $not E_j$, $M(D) equiv M(D')$. By total prob:
      $Pr[M(D) in S] = Pr[M(D) in S | not E_j] Pr[not E_j] + Pr[M(D) in S | E_j] Pr[E_j] <= Pr[M(D') in S] + 1/(2n) <= e^0 Pr[M(D') in S] + delta$ #v(
        1.2pt,
      )
    - *(b) $delta < 1/(2n) ==>$ Not Useful*: Hybrid chain $D_k = (1^k, 0^(n-k))$ from $D_0 = 0^n$ (mean $0$) to $D_n = 1^n$ (mean $1$). Chaining $(0, delta)$-DP $n$ times:
      $Pr[M(D_0) in S] <= Pr[M(D_n) in S] + n delta < Pr[M(D_n) in S] + 1/2$.
      Set *unbounded* midpoint $S = (-oo, 1/2)$ *(must start at $-oo$ since noisy $M(D)$ can be $< 0$!)*. Replace $Pr[M(D_0) in S] = 1 - Pr[M(D_0) in.not S]$: #v(-7pt)
      $
        underbrace(Pr[M(D_0) in.not S], "err" >= 1/2 "on" D_0) + underbrace(Pr[M(D_n) in S], "err" > 1/2 "on" D_n) > 1/2
      $
      Hence at least one of $D_0, D_n$ incurs error $>= 1/2 = Omega(1)$ w.p. $> 1/4$! *Lesson*: need $delta = o(1/n)$.
  - *HW8.3 (Randomized Response Large Error & DN Consistency)*: RR w/ $gamma = 1/4$ ($Pr["flip"] = 1/4$).
    - *(a)* WLOG majority of $x_i$ are $0$; let $B = {i : x_i = 0}$ ($abs(B) >= n/2$) and $phi(i) = bb(1)[i in B]$. True sum $= 0$, so $e(phi) = 1/n sum_(i in B) x'_i$ is normalized sum of $abs(B)$ iid $"Bern"(1/4)$ RVs, $EE[e(phi)] = abs(B)/(4n)$. Apply Hoeffding w/ $t = abs(B)/(8n)$:
      $ Pr[abs(e(phi) - EE[e(phi)]) >= t] <= 2 exp(-2 n t^2) = 2 exp(-abs(B)^2/(32 n)) <= 2 exp(-n/128) = o(1) $ #v(
        -6pt,
      )
      Thus $e(phi) >= abs(B)/(8n) >= 1/16 = Omega(1)$ w.h.p.!
    - *(b)* Guess $D'$: expected fraction right $= EE[1/n sum bb(1)[x_i = x'_i]] = 3/4$.
    - *(c)* Consistent w/ DN-I: $e(phi) <= 1$ gives $4 E n <= 4 n$ (trivial/vacuous bound, so no contradiction!).
  - *HW8.4 (Private $k$-Means / Lloyd's Algorithm — $markhl(norm(x_i)_1 <= 1, color: #rgb(0, 255, 0))$)*:
    - *(a) Naive*: _Each_ $|S_j|$ has $Delta_1 = 1 =>$for all $k$: $Delta_1=k$. Split budget $epsilon_1 / k$ per cluster $==> b = k/epsilon_1$. Union bound (Cookbook D) w/ $t = ln(n k)$: $Pr[max_j abs(Z_j) >= (k/epsilon_1) ln(n k)] <= k e^(-ln(n k)) = 1/n = o(1) ==>$ err $tilde(O)(k/epsilon_1)$.
    - *(b) Vector Laplace for $|S_j|$ counters*: Treat $f(D) = (|S_1|, dots, |S_k|) in RR^k$ as ONE vector. Changing 1 point moves it from at most 1 cluster $S_a$ to 1 cluster $S_b$ $==> Delta_1 = sum_(j=1)^k abs(|S_j (D)| - |S_j (D')|) <= 1 + 1 + 0 = 2$. Add iid $"Lap"(0, 2/epsilon_1)$ using FULL budget $epsilon_1$ *(For Privacy Analysis: use Laplace Theorem, NOT Basic Comp, which would give $k epsilon_1 / 2$!)*. Union bound w/ $t = ln(n k) ==> max_j abs(Z_j) <= (2/epsilon_1) ln(n k) = tilde(O)(1/epsilon_1)$ w.p. $1 - 1/n$.
    - *(c) Vector Laplace for Sums*: Treat $v(D) = (sum_(i in S_1) x_i, dots, sum_(i in S_k) x_i) in RR^(k d)$ as ONE vector. Replacing $x_m -> x'_m$ changes at most 2 sub-vectors: $norm(x_m)_1 + norm(x'_m)_1 markhl(<=, color: #rgb(0, 255, 0)) 1 + 1 = 2$ (or $norm(x_m - x'_m)_1 <= 2$ if same cluster) $==> Delta_1 = 2$ bc here it's about the SUM, not the COUNTER like in `ex8.4b`. Add iid $"Lap"(0, 2/epsilon_2)$ to each of $k d$ coords!
    - *(d) Total Budget ($T$ iters)*: Init is $0$-DP. Each iter: counts ($epsilon_1$) + sums ($epsilon_2$) $==>$ Basic Comp gives $(epsilon_1 + epsilon_2)$-DP; dividing $tilde(v)_j / tilde(|S_j|)$ is Post-Proc (0 cost). Adaptive Basic Comp over $T$ iters $==> markhl(T(epsilon_1 + epsilon_2))$-DP *(NO factor of $k$!)*.
]


#sec-hdr[4. Approximate DP, Gaussian, Adv. Comp. & Selection (Lec 26–28, HW9)]

#box-def[Approximate $(epsilon, delta)$-DP & Privacy Loss RV (PLRV):][
  $M : cal(X)^n -> cal(Y)$ is *$(epsilon, delta)$-DP* iff $forall D tilde D', forall S subset.eq cal(Y)$:
  $ Pr[M(D) in S] <= e^epsilon dot Pr[M(D') in S] + delta $
  - *Interpretation*: $M$ is $epsilon$-DP w.p. $>= 1 - delta$ (often degrades gracefully, e.g., Gaussian). Require $delta = o(1/n)$ (e.g. $1/n^2$). *CRITICAL*: Cannot prove via singleton $=y$; must check all $S$ (or use PLRV)! Bc in pure DP, the $e^epsilon$ factors straight out when summing over all $y in S$, but in $(epsilon, delta)$-DP, the additive $delta$ term *does not* factor out.
  - *Properties*: Closed under post-processing; Basic Composition gives $(sum epsilon_i, sum delta_i)$-DP.
  - *Privacy Loss RV*: Draw $y <- M(D)$, output $ cal(L)_(M(D) bar.v.double M(D')) (y) := ln((Pr[M(D)=y])/(Pr[M(D')=y])) quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad $ #v(-1.3em) $quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad quad$(use PDF ratio $(p_D (y)) / (p_(D') (y))$ for continuous; $oo$ if num/denom $= 0$). // ugly, I know
    - *$M$ is pure $epsilon$-DP $<==> abs(cal(L)) <= epsilon$ always.*
    - *Sufficient for Approximate DP*: $forall D tilde D', Pr_(y <- M(D))[cal(L)(y) > epsilon] <= delta$ (or $Pr[abs(cal(L)) > epsilon] <= delta$) $markhl(==>) M$ is $(epsilon, delta)$-DP *(converse fails: PLRV treats tiny breaches of $epsilon$ as total failures!)*.
]

#box-def[Gaussian Mechanism & Advanced Composition (Lec 26–28):][
  - *$ell_2$-Sensitivity*: $Delta_2 = max_(D tilde D') norm(f(D) - f(D'))_2$. For $k$ counting queries: $Delta_1 = k/n$, $Delta_2 = sqrt(k)/n$. \ Relation: $Delta_2 <= Delta_1 <= sqrt(k) Delta_2$.
  - *Gaussian PDF* $cal(N)(mu, sigma^2)$: $f(x|mu, sigma^2) = 1/(sigma sqrt(2 pi)) exp(-1/2 ((x - mu)/sigma)^2)$.
  - *Gaussian Mechanism*: $M(D) = f(D) + (Y_1, dots, Y_k)$ where $Y_i tilde^"iid" cal(N)(0, sigma^2)$ with:
    $
      sigma^2 = markhl((2 ln(1.25 / delta) dot Delta_2^2) / epsilon^2) quad ==> "is" (epsilon, delta)"-DP for " epsilon <= 1, delta > 0.
    $ #v(-0.5em)
  - *PLRV $cal(L)$ Proof Sketch*: WLOG $f(D)=0, f(D')=Delta_2 ==> cal(L)(y) = ln((exp(-y^2/(2 sigma^2)))/(exp(-(y-Delta_2)^2/(2 sigma^2)))) = (-2 y Delta_2 + Delta_2^2)/(2 sigma^2) tilde cal(N)(Delta_2^2/(2 sigma^2), Delta_2^2 / sigma^2)$ *(PLRV $cal(L)$ is itself Gaussian too $=>$ unbounded!)*. Tail bound gives $Pr[abs(cal(L)) > epsilon] <= delta$.
  - *Privacy Profile*: For fixed $sigma$, $(epsilon, delta(epsilon))$-DP for *all* $epsilon > 0$ with $delta(epsilon) = 1.25 exp(-(epsilon^2 sigma^2)/(2 Delta_2^2))$. #v(0.3em)
  - *Thm 3 (Advanced Composition)*: $k$ adaptive $(epsilon, delta)$-DP mechs ($delta' in (0, 1]$) together are *$(tilde(epsilon), tilde(delta))$-DP*:
    $
      tilde(epsilon) = underbrace(epsilon sqrt(2 k ln(1 / delta')), "random walk (Hoeffding bound)") + underbrace(k epsilon (e^epsilon - 1) / (e^epsilon + 1), "tiny average drift"), quad quad quad quad underbrace(tilde(delta) = k delta + delta', "unlucky random walk outside bound")
    $
  - *Asymptotics*: Since $(e^epsilon-1)/(e^epsilon+1) approx epsilon/2$, if $epsilon < 1/sqrt(k)$ and $delta' = delta$, get $tilde(epsilon) = Theta(epsilon sqrt(k ln(1/delta)))$ ($sqrt(k)$ instead of $k$! Works for *any* $(epsilon, delta)$-DP mech, incl. Laplace with $delta = 0$!).
]

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    align: center + horizon,
    inset: (1.8pt, 2pt),
    stroke: 0.4pt + luma(140),
    fill: (x, y) => if y == 0 { rgb("#e2e8f0") } else { none },
    [*Guarantee*], [*Mechanism*], [*Error / query ($k$ queries, $n$ rows)*], [*Lower Bound*],
    [Local $epsilon$-DP], [Rand. Response], [$tilde(O)(1 / (epsilon sqrt(n)))$], [$Omega(1 / (epsilon sqrt(n)))$],
    [Pure $epsilon$-DP], [Laplace], [$tilde(O)(k / (epsilon n))$], [$Omega(k / (epsilon n))$],
    [$(epsilon, delta)$-DP], [Gaussian], [$tilde(O)(sqrt(k) / (epsilon n))$], [$Omega(sqrt(k) / (epsilon n))$],
    [$(epsilon, delta)$-DP],
    [PMW],
    [$tilde(O)(((sqrt(log |cal(X)|) log k)/(epsilon n))^(1/2))$],
    [$tilde(Omega)(((sqrt(log |cal(X)|) log k)/(epsilon n))^(1/2))$],
  )
]
#show math.cancel: set math.cancel(stroke: gray)

#box-def[Non-Numerical Selection: Exponential Mech. (PURE $epsilon$-DP) & Report Noisy Max (HW9.4):][
  Outcomes $cal(Y)$, score $q : cal(Y) times cal(X)^n -> RR$ with $abs(q(y; D) - q(y; D')) <= Delta$ (here sensitivity is looked at per outcome, e.g. 1 student can change each class's score by 1 $=>Delta =1$) $forall y, D tilde D'$.
  - *Exponential Mechanism*: Sample $y$ with $markhl(Pr[Y = y] prop exp(epsilon / (2 Delta) q(y; D)))$ *(softmax, temp $=(2 Delta) / epsilon$)*. #v(0.2em)
    - *Privacy*: *$epsilon$-DP* (numerator shifts $<= e^(epsilon/2)$, normalizing denom shifts $<= e^(epsilon/2) ==> e^epsilon$):
      $exp(epsilon / (2 Delta) q(y; D)) <= exp(epsilon / (2 Delta) (q(y; D') + Delta)) = exp(epsilon / 2) exp(epsilon / (2 Delta) q(y; D')).$ And thus, $(Pr[Y = y | D]) / (Pr[Y = y | D'])
      &= (exp(epsilon / (2 Delta) q(y; D))) / (exp(epsilon / (2 Delta) q(y; D'))) dot (sum_(y' in cal(Y)) exp(epsilon / (2 Delta) q(y'; D'))) / (sum_(y' in cal(Y)) exp(epsilon / (2 Delta) q(y'; D)))
      &<= (exp(epsilon / 2) cancel(exp(epsilon / (2 Delta) q(y; D')))) / (cancel(exp(epsilon / (2 Delta) q(y; D')))) dot (sum_(y' in cal(Y)) exp(epsilon / 2) cancel(exp(epsilon / (2 Delta) q(y'; D)))) / (sum_(y' in cal(Y)) cancel(exp(epsilon / (2 Delta) q(y'; D))))
      &= exp(epsilon / 2) dot exp(epsilon / 2) = exp(epsilon).$
    - *Utility* ($|cal(Y)| = k$, $"OPT"(D) = max_y q(y; D)$, fail prob $delta > 0$ — *NOT SAME $delta$ as in $(epsilon, delta)$-DP! Exp is pure $epsilon$*):
      $
        Pr_(y <- M(D))[q(y; D) <= "OPT"(D) - (2 Delta (ln k + ln(1 / delta))) / epsilon] <= delta quad "\"score more than" (2Delta (ln...))/epsilon "apart of OPT w.p."<=delta"\""
      $
      Error $tilde(O)((log k)/epsilon)$ — exponentially better than Gaussian $tilde(O)(sqrt(k)/epsilon)$! $markhl("But runtime " O(|cal(Y)|))$ bc "proportional"!
  - *Report Noisy Max (HW9.4, finite $cal(Y) = [d]$)*: Sample $Z_y tilde^"iid" "Exp"(lambda = epsilon / (2 Delta))$ (PDF $lambda e^(-lambda x)$ on $[0, oo)$, survival $Pr[Z > a] = e^(-lambda max(0, a))$), return $arg max_y {q(y, D) + Z_y}$. *Adv*: No partition function needed; easy to sample!
    - *Full $epsilon$-DP Proof*: Fix $D tilde D'$, $y in [d]$, and freeze $Z_(-y) = {Z_i = z_i}_(i != y)$. Conditioned on $Z_(-y)$, $y$ wins on $D$ iff $Z_y > c := max_(i != y)(q(i, D) - q(y, D) + z_i)$, and on $D'$ iff $Z_y > c' := max_(i != y)(q(i, D') - q(y, D') + z_i)$.
      - *Shift bound*: By $Delta$-sensitivity, $q(i, D) >= q(i, D') - Delta$ and $q(y, D) <= q(y, D') + Delta$, so $c >= c' - 2 Delta ==> max(0, c') <= max(0, c) + 2 Delta$ *(handles $c' < 0$ support edge case!)*.
      - *Tail ratio*: $Pr[M(D)=y | Z_(-y)] = e^(-lambda max(0, c)) <= e^(-lambda(max(0, c') - 2 Delta)) = e^(2 Delta lambda) e^(-lambda max(0, c')) = e^epsilon Pr[M(D')=y | Z_(-y)]$.
      - *Uncondition*: Take $EE_(Z_(-y))[dot]$ (law of total prob) $==> Pr[M(D)=y] <= e^epsilon Pr[M(D')=y]$.
]

#box-hw[HW9: Tightness of DN & Leaky RR Adv. Comp. Proof:][
  - *HW9.2a ($epsilon$-DP Reconstruction LB)*: Uniform $x <-^("$") {0,1}^n$, $epsilon$-DP $A$, adversary $B(A(x)) -> tilde(x)$.
    1. By linearity of exp: $EE[\#"err"] = sum_(i=1)^n Pr[tilde(x)_i != x_i]$. Focus on bit 1; let $M(x) := B(A(x))_1$ ($epsilon$-DP by *post-proc*).
    2. Fix $x_(-1)$. Neighboring $(0, x_(-1)) tilde (1, x_(-1))$. Let $p_0 = Pr[M(0, x_(-1))=0], p_1 = Pr[M(1, x_(-1))=1]$.
    3. By $epsilon$-DP: $p_0 <= e^epsilon (1 - p_1)$ and $p_1 <= e^epsilon (1 - p_0)$. Add both: $(e^epsilon + 1)(p_0 + p_1) <= 2 e^epsilon$.
    4. Since $x_1$ is uniform: $Pr[tilde(x)_1 = x_1 | x_(-1)] = 1/2(p_0 + p_1) <= e^epsilon / (e^epsilon + 1) ==> Pr[tilde(x)_1 != x_1] >= 1- e^epsilon / (e^epsilon + 1) = 1/(e^epsilon + 1)$.
    5. Sum over $i = 1..n$: $EE[\#"err"] >= n / (e^epsilon + 1)$.
  - *HW9.2b (Gaussian DN Tightness)*: $k = n$ queries, $sigma = o(sqrt(k)/(n log n)) =o(sqrt(n)/(n log n)) = o(1/(sqrt(n) log n))$.
    1. Union bound + Gauss tail: $Pr[markhl(max)_(i in [n]) abs(Z_i) > t sigma] <= markhl(sum_(i=1)^n) Pr[abs(Z_i) > t sigma] <= 2 markhl(n) e^(-t^2/2)$.
    2. Pick *concrete* $t = 2 sqrt(ln n)$ *(NEVER divide $o/o$!)*: fail prob $Pr[F_1] <= 2 n e^(-2 ln n) = 2/n = o(1)$, and noise bound $E := t sigma = 2 sqrt(ln n) dot o(1/(sqrt(n) log n)) = o(1/sqrt(n))$.
    3. Invoke DN-II as black box (fail prob $Pr[F_2] = o(1)$). Union bound $Pr[F_1 union F_2] = o(1) ==>$ *blatantly non-privat*!
  - *HW9.3 (Proving Adv. Comp. via Leaky RR $M_"LRR"$)*: $x in {0,1} -> y in {0, 1, bot, top}$. Smoking guns: $Pr[bot|0] = Pr[top|1] = delta$ ($0$ for opposite); else RR: $Pr[y=x|x] = (1-delta) e^epsilon/(e^epsilon+1)$, $Pr[y=1-x|x] = (1-delta)/(e^epsilon+1)$.
    - *(a)* $B_1 =$"any $y_i$ smoking gun": union bound $Pr[B_1] <= k delta$. #v(0.2em)
    - *(b)* Given $not B_1$ ($y in {0,1}$): $L(y) = ln((e^(epsilon(1-y))/(e^epsilon+1)) \/ (e^(epsilon y)/(e^epsilon+1))) = epsilon(1 - 2y) in [-epsilon, epsilon]$. #v(0.2em)
    - *(c)* Conditional mean: $EE[L(y) | y in {0,1}] = epsilon (1 dot e^epsilon/(e^epsilon+1) + (-1) dot 1/(e^epsilon+1)) = epsilon (e^epsilon - 1)/(e^epsilon + 1) = O(epsilon^2)$. #v(0.2em)
    - *(d)* $k$-fold composition (indep. coords): $mu := EE[L(arrow(y)) | not B_1] = sum_(j=1)^k EE[L(y_j) | y_j in {0,1}] = k epsilon (e^epsilon - 1)/(e^epsilon + 1)$.
    - *(e)* $B_2 = {L(arrow(y)) >= mu + t}$, $t = epsilon sqrt(2 k ln(1/delta'))$. *One-sided* Hoeffding on $k$ iid RVs in $[-epsilon, epsilon]$ (drops factor 2!):
      $
        Pr[B_2 | not B_1] <= exp(-(2 t^2) / (k (epsilon - (-epsilon))^2)) = exp(-(4 k epsilon^2 ln(1/delta')) / (4 k epsilon^2)) = delta'
      $
    - *(f)* Total bad prob: $Pr[B_1 union B_2] <= Pr[B_1] + Pr[B_2 | not B_1] <= k delta + delta' = tilde(delta)$. On $not(B_1 union B_2)$, $L(arrow(y)) <= mu + t = tilde(epsilon) ==> (tilde(epsilon), tilde(delta))$-DP!
]


#sec-hdr[5. Differentially Private Learning & DP-SGD (Lec 29–30, HW10)]

#box-def[ERM & Private Learning in the Convex Setting:][
  Model $f_theta : cal(X) -> cal(Y)$ ($theta in RR^d$), loss $ell(theta, x, y)$. #markhl("Population") risk $cal(L)(theta) = EE_((x,y) tilde markhl(cal(P)))[ell(theta, x, y)]$; #markhl("Empirical", color: rgb(0, 255, 0)) training set risk $hat(cal(L))_markhl(D, color: #rgb(0, 255, 0)) (theta) = 1/n sum_(i=1)^n ell(theta, x_i, y_i)$; *ERM*: $theta^* = arg min_theta hat(cal(L))_markhl(D, color: #rgb(0, 255, 0)) (theta)$; *Generalization Gap*: $abs(markhl(cal(L)(theta^*)) - markhl(hat(cal(L))_D (theta^*), color: #rgb(0, 255, 0)))$.
  - *3 Convex Approaches*: (1) *Output Pert.*: noise $theta^*$ (hard to bound ERM sensitivity); (2) *Objective Pert.*: add $b^top theta$ ($b tilde cal(N)$) to regularized objective; (3) *Gradient Pert.* (Alg 1): emp. risk grows by $approx sqrt(d)/epsilon$ (worse train fit, not always worse gen.).
]

#box-dia[Private Projected GD (Alg 1) & Deep Learning DP-SGD (Alg 2):][
  #image("img/private-projected-gradient-descent.png", width: 96%, height: 2cm, fit: "stretch")
  #image("img/DP-SGD.png", width: 96%, height: 2.5cm, fit: "stretch")
  - *Clipping $C$*: Bounds batch avg grad sensitivity ($Delta_2 <= (2 C) / m$ (remember $diameter$), or $C/m$ add/rem). Large $C ->$ overestimates $Delta_2$, too much noise; small $C ->$ biased/worse opt. *(Releases all intermediate $theta_t$ for free by post-proc!)*
  - *Amplification by Subsampling*: If $M$ is $(epsilon, delta)$-DP, applying $M$ to a random $rho$-fraction ($rho = m/n$) is $(epsilon', delta')$-DP with $markhl(epsilon' = ln(1 + rho(e^epsilon - 1)) approx rho epsilon)$ and $delta' = rho delta$.
  - *DP-SGD Privacy ($T$ steps)*: Adv. Comp $==> (epsilon sqrt(T ln(1/delta)), delta T)$; + Subsampling $==> (epsilon rho sqrt(T ln(1/delta)), delta rho T)$; + *Rényi DP / Gaussian-specific comp.* $==> markhl(O(epsilon rho sqrt(T), delta))$! *(Central DP; practice uses non-priv. pretraining for utility)*
]

#box-hw[HW10: Subsampling vs. DP, Grad Compression & Private PAC:][
  - *HW10.2a (Subsampling Defeats Reconstruction, NOT DP)*: $M(D)$ samples $D_"sub" subset.eq D$ of size $m = n/2$ u.a.r., outputs mean $1/m sum_(x in D_"sub") phi(x)$.
    1. *Not blatant non-priv*: $n/2$ pts untouched $==>$ adversary guesses at best half of them ($approx n/4 = Omega(n)$ errors, $!=o(n)$
    2. *Useful*: $D_"sub"$ is $m = n/2$ iid draws from $cal(P)$. Let $X_i = phi(x_i) in {0,1}$. Hoeffding: $Pr[abs(M(D) - mu) >= t] <= 2 e^(-2 m t^2) = 2 e^(-n t^2) = beta ==> t = sqrt(ln(2/beta) / n) = tilde(O)(1/sqrt(n))$ w.h.p.
    3. *NOT $(epsilon, delta)$-DP for $delta < 1/2$*: $D = 0^n$, $D' = 0^(n-1) 1$, smoking gun $S = {2/n}$ when $D'$. $Pr[M(D') in S] = 1/2$ vs $Pr[M(D) in S] = 0 arrow.zigzag quad ==> 1/2 <= e^epsilon dot 0 + delta ==> delta >= 1/2$!
  - *HW10.3 (DP-SGD Grad Compression — $P in RR^(p times d)$, orthonormal rows: $P P^top = I_p, norm(P^top x)=norm(x), norm(P x)<=norm(x)$)*:
    Define $r(x) = P^top P x - x$, $overline(g)_"noisy"^"proj" = P^top (1/m sum P g_i + Z^((p)))$ w/ $Z^((p)) tilde cal(N)(0, sigma^2 I_p)$.
    - *(a) Error when $markhl(r(g)=0)$*: $EE[norm(overline(g)_"noisy"^"proj" - g)^2] = EE[norm(P^top P g + P^top Z^((p)) - g)^2] = EE[norm(r(g) + P^top Z^((p)))^2] = EE[norm(Z^((p)))^2] = p sigma^2$ (drops from $d sigma^2$!).
    - *(b) Privacy (same $(epsilon, delta)$-DP)*: *Way 1*: $norm(P g_i) <= norm(g_i) <= C ==> Delta_2 <= (2 C) / m$ unchanged; Gaussian variance $sigma^2$ is dim-independent $==> 1/m sum P g_i + Z^((p))$ is $(epsilon, delta)$-DP; multiplying by public data-indep. $P^top$ is *post-processing*. *Way 2*: $P^top P g_"noisy"$ has $P Z^((d)) tilde cal(N)(0, sigma^2 P P^top) = cal(N)(0, sigma^2 I_p) equiv Z^((p)) ==>$ direct post-proc of $g_"noisy"$!
    - *(c) Biased when $r(g) != 0$*: $EE[overline(g)_"noisy"^"proj"] = P^top P g + P^top EE[Z^((p))] = P^top P g = g + r(g) != g$.
    - *(d) Unbiased Fix ($p = d/100$, $norm(r(g_i)) <= norm(g_i)/10 <= C/10$)*: Use identity $g = P^top P g + (-r(g))$. Split budget $epsilon_1 = epsilon_2 = epsilon/2$; output $G = T_1 + T_2$: #v(-1em)
      $
        G := underbrace(P^top (P g + Z^((1))), "T_1:" sigma_1^2 = 4 sigma^2) + underbrace((-r(g) + Z^((2))), "T_2:" sigma_2^2 = sigma_1^2 / 100)
      $
      - *Why $4$ & $100$*: Halving $epsilon -> epsilon/2$ scales $1/epsilon^2$ by $4$ ($sigma_1^2 = 4 sigma^2$). For $r(g) = 1/m sum r(g_i)$, $norm(r(g_i)) <= C/10 ==> Delta_2 <= (2 C) / (10 m) ==> C^2$ shrinks by $100$ ($sigma_2^2 = sigma_1^2 / 100$).
      - *Unbiased*: $EE[G] = P^top P g - r(g) + 0 + 0 = g$.
      - *Privacy*: $T_1$ is $(epsilon/2, delta)$-DP by (b); $T_2$ is $(epsilon/2, delta)$-DP by Gaussian mech. Basic Comp + Post-Proc ($T_1+T_2$) $==> (epsilon, 2 delta)$-DP.
      - *Error*: $G - g = P^top Z^((1)) + Z^((2))$. Since $Z^((1)), Z^((2))$ are *indep. zero-mean*, cross-term vanishes:
        $EE[norm(G - g)^2] = EE[norm(P^top Z^((1)))^2] + EE[norm(Z^((2)))^2] = p sigma_1^2 + d sigma_2^2 = p sigma_1^2 + (100 p)(sigma_1^2 / 100) = 2 p sigma_1^2 = 8 p sigma^2$
  - *HW10.4 (Private PAC Learning — finite class $cal(C)$, target $f in cal(C)$, goal $L(h) <= alpha$ w.p. $>= 1 - beta$)*: #v(0.2em)
    - *(a) Non-Private Gen. Bound*: Train err $hat(L)(h) = 1/n sum bb(1)[h(x_i) != f(x_i)]$, $EE[hat(L)(h)] = L(h)$. Hoeffding + union bound over $abs(cal(C))$: #v(-1.3em)
      $
        quad quad quad quad quad quad Pr[exists h in cal(C) : abs(hat(L)(h) - L(h)) >= alpha] <= 2 abs(cal(C)) e^(-2 n alpha^2) <= beta <==> n >= (ln((2 abs(cal(C))) / beta)) / (2 alpha^2) = O((log(abs(cal(C)) / beta)) / alpha^2)
      $#v(-0.8em)
    - *(b) ERM*: Since true function $f in cal(C)$, ERM obv picks $f$ and gets $hat(L)(h) = 0 ==> L(h) <= alpha$ w.p. $>= 1 - beta$ (using ex. a) #v(0.3em)
    - *(c) Private ($epsilon$-DP)*: Run *Exp. Mech.* on $cal(C)$ w/ score function $q(h; D) = -hat(L)(h)$ ($Delta = 1/n$, $"OPT"(D) = 0$).
      - *Train err $<= alpha/2$ w.p. $1 - beta/2$*: Exp. Mech. utility gives $hat(L)(h) <= (2 (ln abs(cal(C)) + ln(2/beta))) / (n epsilon) <= alpha/2 <==> n = O((log(abs(cal(C))/beta)) / (alpha epsilon))$. #v(-0.6em)
      - *Generalization err $<= alpha/2$ w.p. $1 - beta/2$*: From (a) w/ $(alpha/2, beta/2)$, need $n = O((log(abs(cal(C))/beta)) / alpha^2)$.#v(-0.6em)
      - *Union-bound* of both fails ($<= beta/2 + beta/2 = beta$) $==> L(h) <= hat(L)(h) + abs(L(h)-hat(L)(h)) <= alpha, n = O((log(abs(cal(C))/beta)) / alpha^2 + (log(abs(cal(C))/beta)) / (alpha epsilon))$
]


#sec-hdr[6. Membership Inference, Auditing & Lower Bounds (Lec 31–34, HW11 & Final 2025)]

#box-dia[Membership Inference (MI) Game, DP Equivalence & Gaussian LB:][
  #grid(
    columns: (1.02fr, 1.33fr),
    gutter: 3pt,
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd, width: 100%)[
      *MI Game* (`Adv` $cal(A)$ $arrow.l.r$ `Challenger` $cal(C)$) \
      1. $cal(A) -> cal(C)$: DB $D$, target $x$ \
      2. $cal(C)$: $D_0 = D$, $D_1 = D union {x}$, $b <-^("$") {0,1}$ \
      3. $cal(C) -> cal(A)$: Output $M(D_b)$ \
      4. $cal(A)$ outputs guess $b' in {0,1}$ (wins if $b'=b$) \
        $"TPR" = Pr[b'=1|b=1]$,\ $"FPR" = Pr[b'=1|b=0]$ \
        $"TNR" = Pr[b'=0|b=0]$,\ $"FNR" = Pr[b'=0|b=1]$
    ],
    rect(inset: 2pt, stroke: 0.4pt + c-dia-bd)[
      *Thm 1 [KOV15] ($(epsilon, delta)$-DP $<==>$ MI Bounds)*: \
      $M$ is $(epsilon, delta)$-DP iff $forall cal(A)$ in MI game: \
      $e^epsilon dot "FNR" >= "TNR" - delta$ *and* $e^epsilon dot "FPR" >= "TPR" - delta$ \
      *Cor. (Audit LB)*: $e^epsilon >= markhl(max(("TNR" - delta)/"FNR", ("TPR" - delta)/"FPR"))$ \
      *(Ex: $"TPR"=90\%, "FPR"=1\%, delta=0 ==> epsilon >= ln 90 approx 4.5$)* \
      *Thm 2 (Gaussian MIA LB)*: $D = 0^n, arrow(x) = arrow(1)$, $z = chevron.l arrow(y), arrow(x) chevron.r >= k/n$: $b=0 -> cal(N)(0, k sigma^2)$, $b=1 -> cal(N)(k/n, k sigma^2) ==> "TPR"=1/2, "FPR" <= e^(-(k/n)^2/(2 k sigma^2)) = o(1)$ if $sigma = o(sqrt(k)/n) ==> epsilon = omega(1)$!
    ],
  )
]

#box-def[Attacks on Deep NNs & Auditing DP-SGD (Lec 32–34):][
  - *Global Loss Thresholding*: Output $1$ if $ell(theta, x, y) <= tau$. *Weak at low FPR* ($<1\%$) because easy non-members also have low loss ($"TPR" approx "FPR"$ on low-loss left tail; distinguishable only on high-loss right tail!).
  - *Likelihood Ratio Test (Neyman–Pearson Optimal)*: $H_0$: $x$ NOT member; $H_1$: $x$ IS member. Reject $H_0$ (predict member) if $Lambda("View") = (Pr["View"|H_0]) / (Pr["View"|H_1]) <= tau$.
  - *LiRA [CCN+22]*: Train $N$ shadow models $"IN"$ on $D_"atk" union {x}$ & $N$ $"OUT"$ on $D_"atk"$. Fit Gaussians $cal(N)(mu_"IN", sigma_"IN"^2)$ & $cal(N)(mu_"OUT", sigma_"OUT"^2)$ to target's losses; run LRT. Succeeds strongly on *outliers* (privacy is worst-case!).
  - *Auditing DP-SGD*: Empirically lower-bound $epsilon$ to catch bugs (e.g., dividing noise by batch $m$). DP-SGD analysis is *tight* in worst case: (1) all other $g_i = arrow(0)$ (or orthogonal to $g(x)$) & $g(x) = [C, 0..0]$; (2) attacker sees *all* intermediate $theta_0, dots, theta_T$.
]

#box-hw[HW11 & Final 2025: Homer, Packing LB, Canaries & Histograms:][
  - *HW11.2 (Homer's Genomic Attack)*: $m$ indep. SNPs, true freq $p_i$, emp. freq $hat(p)_i = c_i/n$ ($c = n hat(p)$).
    - *(a) Single SNP*: $H_0$ ($x in.not D$): $Pr[hat(p)|H_0, x] = binom(n, c) p^c (1-p)^(n-c) = Pr["Bin"(n, p) = c]$. $H_1$ ($x in D$): remaining $n-1$ people have $c - x$ ones $==> Pr[hat(p)|H_1, x] = binom(n-1, c-x) p^(c-x) (1-p)^(n-1-c+x) = Pr["Bin"(n-1, p) = c-x]$.
    - *(b) LRT Derivation*: Use identity $binom(n-1, c-x) = (c/n)^x ((n-c)/n)^(1-x) binom(n, c)$. Binomial coeffs cancel:
      $
        (Pr[hat(p)|H_0, x]) / (Pr[hat(p)|H_1, x]) = (binom(n, c) p^c (1-p)^(n-c)) / (binom(n-1, c-x) p^(c-x) (1-p)^(n-1-c+x)) =(p^x (1-p)^(1-x)) / ((c/n)^x ((n-c)/n)^(1-x)) = (p / hat(p))^x ((1-p) / (1-hat(p)))^(1-x)
      $
    - *(c) $m$ indep. SNPs*: $log Lambda = log (product_(i=1)^m [(p_i / hat(p)_i)^(x_i) ((1-p_i) / (1-hat(p)_i))^(1-x_i)]) = sum_(i=1)^m [x_i log(p_i / hat(p)_i) + (1-x_i) log((1-p_i) / (1-hat(p)_i))]$
  - *HW11.3 (Packing Lower Bound for Pure $epsilon$-DP)*:
    - *(a) Generic Bound*: $D_1..D_m$ at dist $<= t$ from $D$; *disjoint* $Y_1..Y_m$ w/ $Pr[M(D_i) in Y_i] >= alpha$:
      $
        1 >= Pr[M(D) in union.big_(i=1)^m Y_i] = sum_(i=1)^m Pr[M(D) in Y_i] >= sum_(i=1)^m e^(-t epsilon) Pr[M(D_i) in Y_i] >= m e^(-t epsilon) alpha ==> markhl(e^(t epsilon) >= alpha m)
      $
      *(step 1: disjointness; step 2: Group Privacy over dist $t$!)*.
    - *(b) $d$ Means ($cal(X)={0,1}^d$, err $< 1/2$, prob $>= 1\%$)*: Set $D = 0^n$, $m = 2^d$ DBs $D_w = (w, dots, w)$ for $w in {0,1}^d$ ($t = n$). Define disjoint $ell_oo$-balls $Y_w = {z in [0,1]^d : norm(z - w)_oo < 0.5}$. Plug in: $e^(n epsilon) >= 0.01 dot 2^d ==> n >= (d ln 2 + ln 0.01)/epsilon = Omega(d/epsilon)$. *(c) Tight* via Laplace ($tilde(O)(d/(epsilon n)) < 1/2$ for $n = tilde(O)(d/epsilon)$).
  - *HW11.4 (Canary Auditing)*: Random $c <-^("$") U$ ($|U|=10^6$). Without $c$ in $D$, $sum_(c in U) Pr[A(f, U)=c | D] <= 1 ==>$ by *pigeonhole* $exists c^* in U$ s.t. $Pr[A(f, U)=c^* | D] <= 1/abs(U) = 10^(-6)$. Given $Pr[A(f, U)=c^* | D + {c^*}] = 1\% = 10^(-2)$, pure DP gives $e^epsilon >= 10^(-2) / 10^(-6) = 10^4 ==> epsilon >= ln(10^4) approx 9.21$.
  - *Final 2025 (Private Histograms — $h(D)_i = |{j : x_j = i}|$)*:
    - *(a) $M_"Lap"$*: Histogram $Delta_1 = 2 ==>$ noise $"Lap"(0, 2/epsilon)$ per bin is $epsilon$-DP.
    - *(b) `StableHistogram`* (poly-time $O(n)$ even if $|cal(X)| = 2^n$!): Store sparse `(idx, c_i)` ($<= n$ non-zero bins). Noise ONLY $c_i > 0$ w/ $"Lap"(2/epsilon)$; zero out $tilde(c)_i < tau := 1 + (2 ln(2/delta))/epsilon$.
      - *Privacy*: $D tilde D'$ differ at $i, j$ (other bins identical). For bin $i$: (1) if $h(D')_i > 0$, both non-zero & differ by $1$, noise $"Lap"(2/epsilon) ==> (epsilon/2)$-DP (+ post-proc threshold); (2) if $h(D')_i = 0$, $"SH"(D')_i = 0$ always while $h(D)_i = 1$, so $Pr["SH"(D)_i != 0] = Pr[1 + "Lap"(2/epsilon) >= tau] = Pr["Lap"(2/epsilon) >= (2 ln(2/delta))/epsilon] <= e^(-ln(2/delta)) = delta/2 ==> (0, delta/2)$-DP. Each of 2 changed bins is at worst $(epsilon/2, delta/2)$-DP $==>$ Basic Comp gives *$(epsilon, delta)$-DP*!
      - *Max Error* ($delta <= 1/n, epsilon <= ln(2/delta)$): Union bound over $<= n$ bins w/ $t = 2 ln n$: noise $<= (4 ln n)/epsilon <= (4 ln(2/delta))/epsilon$ w.p. $>= 1 - 1/n$; threshold adds $<= tau <= (3 ln(2/delta))/epsilon ==>$ total $<= (7 ln(2/delta))/epsilon$ w.h.p.
    - *(c) `HistogramCount` ($k$ counting queries from 1 histogram)*:
      - *Algo & DP*: Run $M_"Lap"(D; epsilon)$ *once* ($b = 2/epsilon$) $==>$ $[tilde(c)_1, dots, tilde(c)_d]$. Answer each query by $y = 1/n sum_(i=1)^d phi(i) tilde(c)_i$. *Still $epsilon$-DP for all $k$ queries* by post-processing (no $k$-composition!).
      - *Split & Unbiased*: $y = f_phi (D) + S/n$, where $S = sum_(i=1)^d phi(i) Z_i$ sums $<= d = |cal(X)|$ iid $"Lap"(b)$. $EE[Z_i] = 0 ==> EE[y] = f_phi (D)$ (linearity).
      - *Std dev of $S$*: Indep. $==>$ $"Var"(S) <= d dot 2 b^2 = (2 C^2 d)/epsilon^2 ==> sigma_S <= (sqrt(2) C sqrt(d))/epsilon$.
      - *Error (1 query)*: Given tail $Pr[|S| >= t] <= exp(-C_t t / sigma_S) = exp(-C'_t t epsilon / sqrt(d))$. Set $t = ln(n) sqrt(d)/epsilon ==>$ fail $<= n^(-C'_t) -> 0$ (since $C'_t -> c > 0$). *Divide by $n$*: err $abs(S)/n = tilde(O)(sqrt(|cal(X)|)/(epsilon n))$.
      - *Error ($k$ queries)*: Union bound $Pr[max_j |S_j| >= t] <= k exp(-C'_t t epsilon / sqrt(d))$. Set $t = ln(n k) sqrt(d)/epsilon$, *divide by $n$* $==>$ max err $tilde(O)((sqrt(|cal(X)|) log k)/(epsilon n))$.
      - *vs. Std Laplace*: Compare $sqrt(|cal(X)|)/(epsilon n)$ vs. $k/(epsilon n)$ (drop logs) $==>$ Histogram wins iff $sqrt(|cal(X)|) = o(k) <==> |cal(X)| = o(k^2)$.
    - *(d) `HistogramLearner` (private super-stable learning; $D = S_1 || dots || S_t$, $n = t dot m$)*:
    - *Setup*: Super-stable $cal(A)$ outputs $h^* in cal(H)$ w.p. $p >= 3/4$ on fresh $S tilde.op cal(P)^m$. Map each $h in cal(H)$ to an integer ID in $[1, |cal(H)|]$. Run $h_i <- cal(A)(S_i)$ on $t$ disjoint position-blocks, run `StableHistogram`($\{h_1, dots, h_t\}; epsilon, delta$) *once*, return `argmax` noisy count.
    - *(d.1) Privacy ($(epsilon, delta)$-DP)*: Blocks are *disjoint* $==>$ changing 1 sample in $D$ changes $<= 1$ block $S_k$ $==>$ changes $<= 1$ hypothesis $h_k$ (neighboring inputs to `SH`). `SH` is $(epsilon, delta)$-DP; returning `argmax` is *post-processing* (no $t$-composition, no subsampling!).
    - *(d.2) Accuracy (outputs $h^*$ w.h.p. for $t = tilde(O)(log(1/delta)/epsilon)$, given $delta <= 1/n, epsilon <= log(2/delta)$)*:
      - *Expected votes*: Disjoint blocks $==>$ iid $S_i tilde.op cal(P)^m$. Let $Z_i = bb(1)[cal(A)(S_i) = h^*] tilde.op "Bern"(p)$ with $p >= 3/4$ (worst case $p = 3/4$) $==>$ $EE[c_(h^*)] = p t >= 0.75 t$.
      - *Chernoff on $h^*$*: Pick any threshold $q in (50%, 75%)$, say $70%$ ($alpha = 1/15$) $==>$ $Pr[c_(h^*) <= 0.70 t] <= e^(-C_1 t)$.
      - *Rivals auto-bounded*: Total votes $= t ==>$ if $c_(h^*) >= 0.70 t$, every rival $h != h^*$ has $c_h <= 0.30 t$ (gap $= 0.40 t$).
      - *`SH` noise bound*: By (b.5) ($delta <= 1/n <= 1/t$), max bin error $<= eta = C log(2/delta)/epsilon$ w.h.p. ($1 - o(1)$).
      - *Set $t = 10 log(n) dot eta = tilde(O)(log(1/delta)/epsilon)$*:
        - Noise $<= 0.10 t$ (for $log n >= 1$) $==>$ $tilde(c)_(h^*) >= 0.60 t > 0.40 t >= tilde(c)_h$, so $h^*$ strictly wins!
        - Why $log(n)$? Since $epsilon <= log(2/delta) ==> eta >= C$, we get $t = Omega(log n)$, forcing $e^(-C_1 t) -> 0$ even if $eta$ is constant.
      - *Total fail prob*: Union bound (Chernoff fail + `SH` fail) $<= e^(-C_1 t) + o(1) = o(1) ==>$ outputs $h^*$ w.h.p.
]

#sec-hdr[7. Math Toolkit (Tail Bounds / Landau) & True/False]

#box-def[Inequalities, Tail Bounds, Norms & Landau Notation:][
  - *Laplace Tail* ($Z tilde "Lap"(0, b)$): $Pr[abs(Z) >= t b] <= e^(-t)$ ($forall t > 0$).
  - *Gaussian Tail* ($Z tilde cal(N)(0, sigma^2)$): $Pr[abs(Z) > t sigma] <= 2 e^(-t^2/2)$; one-sided $Pr[Z >= t] <= e^(-t^2/(2 sigma^2))$. *(Bound $abs(Z) <= B$ w.p. $1-beta$: solve $2 e^(-B^2/(2 sigma^2)) = beta$.)*
  - *Hoeffding* (indep. $X_i in [a_i, b_i]$, $S_n = sum X_i$): $Pr[abs(S_n - EE[S_n]) >= t] <= 2 exp(-(2 t^2)/(sum (b_i - a_i)^2))$. *One-sided*: drop factor 2! *Bernoulli mean*: $Pr[abs(S_n/n - mu) >= t] <= 2 e^(-2 n t^2)$.
  - *Chernoff* (indep. Bern($p$), $S = sum Z_i$): $Pr[abs(S - p k) >= alpha p k] <= e^(-C_alpha k)$.
  - *Markov* ($X >= 0$): $Pr[X >= t] <= (EE[X])/t$. *Chebyshev*: $Pr[abs(X - EE[X]) >= t] <= ("Var"[X])/t^2$.
  - *Union Bound*: $Pr[union.big_i A_i] <= sum_i Pr[A_i]$. *Rev. Triangle*: $abs(abs(a)-abs(b)) <= abs(a-b)$.
  - *Norms*: $norm(v)_2 <= norm(v)_1 <= sqrt(d) norm(v)_2$.
  - *Landau*: $f = O(g) <==> abs(f) <= C abs(g)$; $f = o(g) <==> f/g -> 0$; $f = Theta(g) <==> O and Omega$; $f = Omega(g) <==> f >= c g$; $f = omega(g) <==> f/g -> oo$.
]

#box-tf[True/False (HW6–HW11 + Final 2025):][
  #set list(spacing: 0.32em)
  - *If $P = "NP"$*: Additive SS & semi-honest MPC for $x_1+x_2$ still exist: *TRUE* (they be IT-secure).
  - *Two Party Computat. reveals if inputs equal*: *FALSE* (violates ideal functionality unless $f$ leaks it; e.g. $f equiv 0$).
  - *$d+1$ points in $ZZ_p^2$ fix unique deg-$d$ poly*: *FALSE* ($x_i$ must be *distinct*!).
  - *MPC hides lowest-salary info*: *FALSE* (part of ideal functionality $f = arg min x_i$).
  - *$k$-anon & DP are both algo properties*: *FALSE* (DP = algo, $k$-anon = database).
  - *Outputting $x_1$ is blatantly non-private*: *FALSE* (blatant = reconstruct almost *all* $n$ rows).
  - *Counting query + $plus.minus 2$ w.p. $1/2$*: *TRUE* reconstructable in $n$ queries ($>0 => -2$, $<0 => +2$, query $S_i = [i]$).
  - *Deterministic $M$ is never $epsilon$-DP*: *FALSE* (constant $M$ is $0$-DP, which is automatically $epsilon>0$ DP too).
  - *One-Time Pad of $D$ is $1$-DP*: *TRUE* (uniform, indep. of $D$, even $0$-DP).
  - *Sem.-secure $"Enc"(D)$ is $1$-DP*: *FALSE* (decryption set has prob $1$ vs $0$; DP is info-theoretic!).
  - *Denoise $z' = (z + z_"true")/2$ is $1$-DP*: *FALSE* ($z_"true"$ touches raw $D$, NOT post-proc!).
  - *Sum of 2 disjoint halves each $+ "Lap"(1)$ is $1$-DP*: *TRUE* (disjoint subsets $==>$ parallel comp. + post-proc).
  - *Mean $+ U[-1,1]$ or $f(D) + abs("Lap")$ is $epsilon$-DP*: *FALSE* (support shift gives $Pr=0$ vs $>0$).
  - *DP stops "Florian is smoking $->$ higher insurance"*: *FALSE* (population correlation, not individual).
  - *Gaussian PLRV bounded by $plus.minus T$ w.p. $1$*: *FALSE* (PLRV is Gaussian $==>$ unbounded).
  - *Exp. Mech. runs in poly($n$)*: *FALSE* (linear in $|cal(Y)|$, which can be exponential in $n$).
  - *$k$ Laplace mechs each $(1/sqrt(k))$-DP $==> (tilde(Theta)(epsilon sqrt(k log(1/delta))), delta)$-DP*: *TRUE* (Adv. Comp. w/ $delta_i = 0$).
  - *For $k = n$ queries, Randomized Response $approx$ Gaussian*: *TRUE* (both error $tilde(O)(1/(epsilon sqrt(n)))$).
  - *DP-SGD w/ $ell_1$-clip + Laplace gets same $O(epsilon rho sqrt(T), delta)$*: *FALSE* (final step needs Rényi (Gaussian) composition!).
  - *DP-SGD stays private if all $theta_0..theta_(T-1)$ released*: *TRUE* (post-proc of noisy grads).
  - *MPC stops MI; or $epsilon = ln 6$ ensures $<5\%$ TPR at $1\%$ FPR*: *BOTH FALSE* (MPC $!=$ DP; need $epsilon <= ln 5$!).
  - *DP-SGD prevents Model Inversion*: *FALSE* (DP protects training data, not $f(x)$ invertibility; $M(D)$ = id is $0$-DP!
  - *Global Loss Plot (HW11.1b)*: low FPR ($<1\%$) $==> "TPR" approx "FPR"$ (*TRUE*, left tail); low FNR $==> "TNR" approx "FNR"$ (*FALSE*, right tail distinguishable); can't rule out $epsilon << 1$ (*FALSE*, large TNR/FNR gap lower-bounds $epsilon$).
  - *MI $"TPR"/"FPR" = 10 ==>$ not $ln(9)$-DP*: *TRUE* ($epsilon >= ln 10$; it's a *lower bound*, NOT $=$!).
  - *Blatantly non-private $==>$ not private*, but *not blatantly non-private $arrow.r.double.not$ private* (e.g. only leak $x_1$ still not prv)
]
