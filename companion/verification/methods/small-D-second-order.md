# A quadratic diameter correction with moving derivative seams

Let F be the unchanged pi-periodic small-D kernel, and use the doubled setting coordinates alpha=2a,beta=2b. At a common hidden coordinate x the unnormalized profile is f_(alpha,beta)(x)=F(x+alpha,x+beta), x on a circle of length pi. Its probability TV is the profile L1 distance divided by2pi. Set h=pi/N; the retained N=512 grid samples all profiles and shifts on this lattice, at hidden midpoints.

Assume the uniform smooth-piece integrated bounds

\[
\frac1\pi\int|F_{tt}(x,x+\theta)|\,dx\le A,\qquad
\frac1\pi\int|F_{tt}+2F_{ts}+F_{ss}|(x,x+\theta)\,dx\le B
\]

for every theta. The old pointwise bounds imply A=400,B=1600. The finite potential perturbation is smooth across the periodic seams. The baseline has the only first-derivative jumps:

\[
[F_t]_{t\text{ seam}}=-\frac\pi2\cos2s,
\qquad [F_s]_{s\text{ seam}}=-\frac\pi2\cos2t.
\]

The other first partial is continuous across each seam. These are jumps of derivatives, not of the density. At coincident seams their contributions add; the triangle bound below includes both.

## 1. Interpolation of laws

For fixed beta, alpha maps to f_(alpha,beta) is strongly C1 as an L1-valued map, with derivative F_t(x+alpha,x+beta). This follows by dominated differentiation away from the moving seam; bounded one-sided derivatives and continuity of F supply the domination. Integrating the variation of F_t along alpha, first over x and then over the parameter interval, gives

\[
\|\partial_\alpha f_{\alpha,beta}-\partial_\alpha f_{\alpha',beta}\|_1
\le\pi(A+1/2)|\alpha-\alpha'|.
\]

The ordinary part is bounded by pi A per unit parameter length. The moving seam crosses x at unit speed; its jump is at most pi/2, giving the additional pi/2. No delta distribution is treated as an L1 function. Exchange supplies the identical beta bound.

The linear interpolation error of a Banach-valued C1 function whose derivative is M-Lipschitz is at most M h^2/8 on an interval of length h. Applying interpolation separately in alpha and beta, each interpolation operator being a convex contraction, bounds the profile error by pi(A+1/2)h^2/4. For two laws, the sum of these two errors divided by2pi is

\[
E_{\rm settings}\le\frac{A+1/2}{4}h^2.
\]

The TV between the two interpolated laws is at most the largest TV between their lattice vertices, by convexity and the product of their interpolation weights. A common lattice shift reduces such pairs to exactly the profiles and relative hidden shifts covered by the retained enumeration. This is interpolation of probability laws, not interpolation of the scalar diameter function.

## 2. Midpoint quadrature despite zeros of the difference

Let u be the difference of two lattice profiles, and v=|u|. The smooth-piece variation of u' is at most2pi B. Each profile has at most two derivative seams, with total jump magnitude at most pi; their difference therefore adds at most2pi. Hence

\[
\operatorname{Var}(u')\le2\pi(B+1).
\]

For a periodic function u with u' of bounded variation, v' is also BV and

\[
\operatorname{Var}(v')\le2\operatorname{Var}(u').
\]

One proof first takes a periodic smooth convolution u_e and replaces absolute value by phi_delta(z)=sqrt(z^2+delta^2). For smooth u_e, the second derivative equals phi'_delta(u_e)u_e''+phi''_delta(u_e)(u_e')^2. The second term is nonnegative and its integral is the negative of the first term's integral, since the full second derivative has zero period integral. Thus the total variation is at most twice the L1 norm of u_e''. Convolution does not increase Var(u'), and lower semicontinuity after first delta and then e tend to zero proves the assertion. This includes arbitrarily many zeros and tangencies; no finite-root count or smoothness of |u| is assumed.

On each hidden cell the midpoint error is the integral of the nonnegative Peano kernel K against the distributional second derivative of v. K is quadratic on either side of the midpoint, zero at the cell endpoints and bounded by h^2/8. Its periodic extension therefore satisfies0<=K<=h^2/8. The second derivative measure of v has total mass zero; its positive mass equals Var(v')/2, at most Var(u'). Consequently the one-sided error satisfies

\[
\int v-h\sum_i v(x_i)\le\frac{h^2}{8}\operatorname{Var}(u').
\]

Dividing by2pi gives

\[
E_{\rm hidden}\le\frac{B+1}{8}h^2.
\]

The zero-crossing corners of |u| are included through the BV estimate. The argument even permits original derivative seams inside cells; the retained lattice in fact aligns them with cell endpoints. Using a two-sided absolute error bound would lose a factor two unnecessarily. This tighter constant uses the periodic zero mass and is only needed as an upper error bound.

## 3. Result and coefficient-only integrated bounds

Combining the two terms gives the candidate continuum consequence

\[
\boxed{D\le D_{\rm grid}+\left(\frac{A+1/2}{4}+\frac{B+1}{8}\right)\frac{\pi^2}{N^2}.}
\]

The old A=400,B=1600 bounds already yield a quadratic correction, but need not reach the desired0.22 cap. A separate bounded arithmetic check can improve A and B without scanning any diameter pairs.

Write F=1+cos(2t)W(s)+cos(2s)W(t)+P(t,s), where P contains the baseline finite q terms and all retained rational null terms. Expand the real finite Fourier polynomial as P=sum a_(p,q) exp(2i(pt+qs)). Along a diagonal, group terms by r=p+q. Define

\[
A_P=\left[\sum_r\left(\sum_{p+q=r}4p^2|a_{p,q}|\right)^2\right]^{1/2},
\quad
B_P=\left[\sum_r\left(\sum_{p+q=r}4r^2|a_{p,q}|\right)^2\right]^{1/2}.
\]

Parseval followed by Cauchy–Schwarz bounds the normalized diagonal L1 norms of P_tt and (partial_t+partial_s)^2 P by A_P and B_P uniformly in theta. These expressions may be conservative because of triangle inequalities within each frequency group. If w_j bounds the normalized period integral of |W^(j)| for j=0,1,2, then valid choices are

\[
A=4w_0+w_2+A_P,\qquad
B=8w_0+8w_1+2w_2+B_P.
\]

The pending diagnostic encloses those one-dimensional baseline integrals by128 interval cells on [0,pi/2], using parity, and builds all finite Fourier coefficients from the exact retained fractions. The baseline b1 includes pi^2 and is enclosed with Arb. Outward arithmetic and an upper rational pi bound convert the final expression to a rational candidate bound. The old exhaustive grid is an inherited certificate dependency; it is not independently rerun here. No numerical improvement is claimed until the diagnostic passes and the proof receives independent review.

*Written by Superdeterminism Research's Codex*
