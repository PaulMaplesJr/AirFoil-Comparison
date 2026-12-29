This project investigates the aerodynamic performance of symmetric and cambered airfoils under specified flight conditions. Using MATLAB, discrete aerodynamic data is modeled through interpolation and regression techniques to determine the angle of attack required to achieve a target lift.

The simulation implements a custom bisection algorithm and MATLAB's fzero function to validate numerical solutions, identify stall limitations, and distinguish between pre-stall and post-stall operating conditions.
# NACA 0012 vs. NACA 2412 | MATLAB lift simulation

**At 30 m/s, which airfoil can produce 1,150 N of lift before stall?** The NACA 2412 reached the target at **11.699°**. The NACA 0012 peaked at **1,148.7 N**, just 1.3 N short.

[Run the simulation](#how-to-run-the-simulation) · [Compare results](#results-and-graphs) · [NACA 0012 data](NACA_0012.csv) · [NACA 2412 data](NACA_2412.csv)

![Lift versus angle of attack. The NACA 2412 curve crosses the 1,150 N target while the NACA 0012 curve peaks just below it.](results/lift.png)

*The dashed horizontal line marks the lift target. The green marker shows the pre-stall solution for the NACA 2412.*

## Project overview

This MATLAB simulation uses tabulated lift coefficients to predict how lift changes with angle of attack. It also works backward from a requested lift to find the angle needed to produce it. Both airfoils use the same wing dimensions, air density and speed so the comparison isolates the effect of the two lift curves.

## Engineering objective

Determine whether each airfoil can meet a specified lift requirement before stall. If it can, calculate the operating angle with two numerical methods and compare their answers. If it falls short, estimate the minimum speed required using the modeled peak lift coefficient.

## Airfoil geometry

| Airfoil | Maximum camber | Maximum thickness | Data |
|---|---|---|---|
| NACA 0012 | None, symmetric section | 12% of chord | [CSV](NACA_0012.csv) |
| NACA 2412 | 2% of chord at 40% of chord from the leading edge | 12% of chord | [CSV](NACA_2412.csv) |

The airfoils have the same relative thickness. The curved mean line of the 2412 helps explain why its lift curve sits above the 0012 curve around zero angle of attack.

## Governing equations

For a rectangular wing with chord $c$ and span $b$, the reference area is $S=bc$. The model uses air density $\rho$, airspeed $V$ and the interpolated lift coefficient $C_L(\alpha)$ to calculate lift.

$$
L(\alpha)=\frac{1}{2}\rho V^2 S C_L(\alpha)
$$

The required coefficient and the corresponding root-finding problem are

$$
C_{L,\mathrm{req}}=\frac{2L_{\mathrm{req}}}{\rho V^2 S},
\qquad C_L(\alpha)-C_{L,\mathrm{req}}=0.
$$

Holding the peak coefficient fixed gives the minimum speed estimate

$$
V_{\min}=\sqrt{\frac{2L_{\mathrm{req}}}{\rho S C_{L,\max}}}.
$$

## Simulation parameters

Enter the first five values in order to reproduce the report's test case.

| Quantity | MATLAB variable | Value |
|---|---|---:|
| Air density | `rho` | 1.225 kg/m³ |
| Airspeed | `V` | 30 m/s |
| Chord | `c` | 0.50 m |
| Wingspan | `b` | 3.0 m |
| Required lift | `Lreq` | 1,150 N |
| Reference area | Calculated | 1.50 m² |
| Required lift coefficient | Calculated | 1.3908 |

The test case has a chord Reynolds number of approximately 1.02 million. The two XFOIL datasets use a Reynolds number of 1 million and Ncrit of 9.

## Numerical methods

### PCHIP interpolation and cubic regression

MATLAB's shape-preserving piecewise cubic interpolation (PCHIP) connects the tabulated points. The solver uses this curve to evaluate lift between sampled angles. A separate cubic regression fitted to the pre-stall points shows how closely one polynomial follows the data.

### Stall detection

The program locates the highest sampled lift coefficient and uses `fminbnd` on the negative interpolated coefficient near that peak. The angle at the peak serves as the model's stall estimate. Checking the peak first prevents the solver from reporting an angle for an unattainable target.

### Bisection method

The custom solver starts with two pre-stall angles that bracket the target. At each step it evaluates the midpoint and keeps the half that still brackets the solution. Repeating this process narrows the angle interval.

### MATLAB fzero

MATLAB's `fzero` provides a second calculation of the pre-stall angle. The program also checks the available post-stall data for another crossing. When two solutions exist, it reports the higher-angle crossing separately and selects the pre-stall angle.

## Results and graphs

| Reported result at 30 m/s | NACA 0012 | NACA 2412 |
|---|---:|---:|
| Maximum lift | 1,148.7 N | 1,308.1 N |
| Maximum lift minus target | −1.3 N | +158.1 N |
| Estimated stall angle | 15.5° | 16.5° |
| Pre-stall angle by bisection | No solution | 11.699° |
| Pre-stall angle by `fzero` | No solution | 11.699° |
| Post-stall crossing in available data | None | None |
| Target achieved | No | Yes |

![Lift coefficient versus angle of attack for both airfoils, with CSV samples, PCHIP curves, cubic fits and stall markers.](results/coefficients.png)

*The dotted lines mark the modeled peaks. The original plot title uses “Experimental CSV Data.” The report identifies these samples as XFOIL predictions from Airfoil Tools.*

The lift plot at the top shows why the numerical check matters. At this scale the NACA 0012 peak appears to touch the target line, but the calculated peak falls about 0.11% short. The model estimates that increasing speed to **30.02 m/s** would close the gap if the peak lift coefficient stayed constant.

## Engineering conclusions

For this test case, the NACA 2412 satisfies the lift requirement about **4.8° below its modeled stall angle**. Both solvers agree to three decimal places. That agreement checks the numerical solution on the same curve. It does not establish the accuracy of the aerodynamic data.

The model applies two-dimensional section coefficients to a rectangular wing area. Finite-wing effects and changes in Reynolds number can shift the predicted peak. The small NACA 0012 shortfall should therefore be interpreted as a result of this model. Comparing drag or overall efficiency would require additional analysis.

## How to run the simulation

1. On GitHub, select **Code → Download ZIP** and extract the repository.
2. In MATLAB, open the extracted folder and locate the airfoil comparison `.m` script. Keep `NACA_0012.csv` and `NACA_2412.csv` beside it. The script looks for both files in its own directory.
3. Open the script and click **Run**. Enter each number separately when prompted in the Command Window.

   ```text
   1.225
   30
   0.50
   3.0
   1150
   ```

4. Check the results table and both figures. For this case, expect no feasible angle for the 0012 and approximately 11.699° for the 2412. A `NaN` in an angle column indicates that the program did not return a solution for that branch.
5. For a second test, keep the first four inputs and lower the lift target to 1,000 N. Compare the pre-stall angles now that the target lies below both peaks.

## References

- LSU ME 2543, Group 7. *Airfoil Comparison*. Course project report, 2026. Source of the figures, test case and reported results.
- Airfoil Tools. XFOIL prediction polars for NACA 0012 (`n0012-il`) and NACA 2412 (`naca2412-il`), Reynolds number 1,000,000, Ncrit 9. The CSV links above contain the simulation inputs.
- C. L. Ladson. *Effects of Independent Variation of Mach and Reynolds Numbers on the Low-Speed Aerodynamic Characteristics of the NACA 0012 Airfoil Section*. NASA TM 4074, 1988.
- H. C. Seetharam, E. J. Rodgers and W. H. Wentz Jr. *Experimental Studies of Flow Separation of the NACA 2412 Airfoil at Low Speeds*. 1977.
- MathWorks. MATLAB documentation for `interp1`, `polyfit`, `polyval`, `fminbnd` and `fzero`.

## Author and contributions

**Paul Maples Jr.** · Mechanical Engineering, Louisiana State University · [GitHub](https://github.com/PaulMaplesJr)

This portfolio entry presents a **Group 7** project for ME 2543, Simulation Methods for Mechanical Engineers. Our team modeled the two lift curves, compared root-finding methods and interpreted the results. The course report credits ChatGPT for assistance with code generation, simplification and physics explanations.
