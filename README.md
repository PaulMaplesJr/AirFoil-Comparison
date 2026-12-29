# Aerodynamic Performance Analysis of NACA 0012 and NACA 2412 Airfoils

**MATLAB | Computational Aerodynamics | Numerical Methods | Engineering Simulation**

Louisiana State University · Mechanical Engineering · ME 2543 · Fall 2026

---

[Project Overview](#project-overview) •
[Technical Skills](#technical-skills) •
[Simulation Parameters](#simulation-parameters) •
[Numerical Methods](#numerical-methods) •
[Results](#results-and-engineering-analysis) •
[Run Simulation](#how-to-run-the-simulation)

---

## Project Overview

This project investigates the aerodynamic performance of symmetric and cambered airfoils under specified flight conditions using MATLAB. Aerodynamic datasets for the NACA 0012 and NACA 2412 are modeled through piecewise cubic interpolation and polynomial regression to evaluate lift characteristics, stall behavior, and required angles of attack.

A custom bisection algorithm and MATLAB's `fzero` function are implemented to solve the nonlinear lift equation, compare numerical solutions, and distinguish between pre-stall and post-stall operating conditions.

The simulation accepts user-defined atmospheric conditions, wing geometry, airspeed, and lift requirements to evaluate the feasibility of each airfoil under varying operating conditions.

## Technical Skills

| Discipline | Tools & Methods |
|---|---|
| Programming | MATLAB, Custom Functions, Conditional Logic |
| Numerical Methods | Bisection Method, fzero, PCHIP Interpolation |
| Mathematical Modeling | Cubic Regression, Nonlinear Equations |
| Aerodynamics | Lift Analysis, Stall Prediction, Reynolds Number |
| Data Processing | CSV Import, Data Filtering, Data Validation |
| Data Visualization | Comparative Plots, Performance Curves |
| Verification | Numerical Cross-Verification, Regression Analysis |

---

## Simulation Preview

![Lift vs Angle of Attack](results/lift.png)

*Figure 1 — Aerodynamic lift comparison between the NACA 0012 and NACA 2412 airfoils at an airspeed of 30 m/s.*

The horizontal dashed line represents the required lift of 1,150 N. The green marker identifies the valid pre-stall operating solution for the NACA 2412.

### Performance Summary

| Performance Metric | NACA 0012 | NACA 2412 |
|---|---:|---:|
| Maximum Lift | 1,148.7 N | 1,308.1 N |
| Stall Angle | 15.5° | 16.5° |
| Required Angle of Attack | Unattainable | 11.699° |
| Target Lift Achieved | ❌ No | ✅ Yes |

> **Key Finding:** Under the specified flight conditions, the NACA 2412 produced approximately 13.9% greater maximum lift than the NACA 0012 and successfully achieved the required lift before stall.

---

## Engineering Objectives

- Develop a computational model to evaluate airfoil lift performance.
- Determine the required angle of attack for specified lift conditions.
- Estimate maximum lift and stall angles for both airfoils.
- Implement and compare numerical root-finding algorithms.
- Identify and distinguish pre-stall and post-stall solutions.
- Determine minimum airspeed when lift requirements exceed modeled capabilities.
- Evaluate the influence of airfoil camber on lift performance.

---

## Airfoil Geometry

The selected airfoils provide a comparison between symmetric and cambered geometries while maintaining the same maximum thickness-to-chord ratio.

| Geometric Property | NACA 0012 | NACA 2412 |
|---|---|---|
| Airfoil Type | Symmetric | Cambered |
| Maximum Camber | 0% | 2% |
| Maximum Camber Location | N/A | 40% of chord |
| Maximum Thickness | 12% | 12% |
| Lift at Zero Angle of Attack | Approximately Zero | Positive |
| Aerodynamic Dataset | [View CSV](NACA_0012.csv) | [View CSV](NACA_2412.csv) |

The cambered geometry of the NACA 2412 allows it to generate positive lift at zero angle of attack. The symmetric geometry of the NACA 0012 generally requires a positive angle of attack to generate positive lift.

### Aerodynamic Data

Both datasets contain aerodynamic coefficients generated using XFOIL and obtained through Airfoil Tools.

| Dataset Parameter | Value |
|---|---:|
| Reynolds Number | 1,000,000 |
| Critical Amplification Factor (Ncrit) | 9 |
| Independent Variable | Angle of Attack |
| Dependent Variable | Lift Coefficient |
| File Format | CSV |

---

## Simulation Parameters

The following parameters define the primary simulation test case.

| Parameter | Symbol | MATLAB Variable | Value | Units |
|---|---|---|---:|---|
| Air Density | $\rho$ | `rho` | 1.225 | kg/m³ |
| Airspeed | $V$ | `V` | 30 | m/s |
| Chord Length | $c$ | `c` | 0.50 | m |
| Wingspan | $b$ | `b` | 3.0 | m |
| Reference Area | $S$ | `S` | 1.50 | m² |
| Required Lift | $L_{req}$ | `Lreq` | 1,150 | N |
| Required Lift Coefficient | $C_{L,req}$ | Calculated | 1.3908 | Dimensionless |
| Reynolds Number | $Re$ | Calculated | ≈ 1.02 × 10⁶ | Dimensionless |

The simulation allows users to modify input parameters and evaluate alternative operating conditions within the applicable range of the aerodynamic datasets.

---

## Governing Equations

### 1. Wing Reference Area

The reference area is calculated under the assumption of a rectangular wing.

$$
S = bc
$$

Where:

- $S$ = Wing reference area (m²)
- $b$ = Wingspan (m)
- $c$ = Chord length (m)

### 2. Aerodynamic Lift Equation

The aerodynamic lift generated by each airfoil is calculated using the following equation.

$$
L(\alpha) = \frac{1}{2}\rho V^2 S C_L(\alpha)
$$

Where:

- $L$ = Aerodynamic lift force (N)
- $\rho$ = Air density (kg/m³)
- $V$ = Airspeed (m/s)
- $S$ = Wing reference area (m²)
- $C_L$ = Lift coefficient
- $\alpha$ = Angle of attack (degrees)

### 3. Required Lift Coefficient

Rearranging the aerodynamic lift equation provides the lift coefficient necessary to satisfy the specified lift requirement.

$$
C_{L,req} = \frac{2L_{req}}{\rho V^2 S}
$$

For the selected simulation parameters:

$$
C_{L,req} = \frac{2(1150)}{(1.225)(30)^2(1.50)}
$$

$$
C_{L,req} \approx 1.3908
$$

### 4. Nonlinear Root-Finding Equation

The lift equation is expressed as a residual function to determine the required angle of attack.

$$
f(\alpha) = C_L(\alpha)-C_{L,req}
$$

The required operating angle satisfies:

$$
f(\alpha)=0
$$

This equation is solved using the bisection method and MATLAB's `fzero` function.

### 5. Reynolds Number

The Reynolds number is calculated to evaluate the applicability of the aerodynamic datasets.

$$
Re = \frac{\rho Vc}{\mu}
$$

Where:

- $Re$ = Reynolds number
- $\mu$ = Dynamic viscosity of air (Pa·s)

### 6. Maximum Lift

Maximum aerodynamic lift is calculated using the estimated maximum lift coefficient.

$$
L_{max} = \frac{1}{2}\rho V^2 S C_{L,max}
$$

### 7. Minimum Required Airspeed

When the required lift exceeds the maximum available lift, the minimum required airspeed is estimated by holding the maximum lift coefficient constant.

$$
V_{min} = \sqrt{\frac{2L_{req}}{\rho S C_{L,max}}}
$$

---

## Numerical Methods

### PCHIP Interpolation

Piecewise Cubic Hermite Interpolating Polynomial (PCHIP) interpolation is used to construct a continuous aerodynamic model from discrete lift coefficient data.

PCHIP was selected for its ability to preserve the local shape of the aerodynamic dataset while reducing artificial oscillations between data points.

**Applications**

- Estimation of lift coefficients between sampled angles.
- Construction of continuous lift curves.
- Identification of aerodynamic stall characteristics.
- Evaluation of nonlinear root-finding functions.

**MATLAB Function**

```matlab
interp1(alpha, CL, alpha_query, 'pchip')
```

### Cubic Polynomial Regression

A third-order polynomial regression model is developed to approximate the aerodynamic behavior of each airfoil within the pre-stall region.

$$
C_L(\alpha) = a_3\alpha^3+a_2\alpha^2+a_1\alpha+a_0
$$

The regression model provides an additional method of evaluating the relationship between angle of attack and lift coefficient.

PCHIP interpolation is retained as the primary model for numerical root-finding.

**MATLAB Functions**

```matlab
p = polyfit(alpha_pre, CL_pre, 3);
CL_fit = polyval(p, alpha_query);
```

### Stall Detection

The simulation identifies the maximum lift coefficient within each aerodynamic dataset.

MATLAB's `fminbnd` function is applied to the negative interpolated lift coefficient near the sampled peak to estimate the stall angle.

$$
\alpha_{stall} = \underset{\alpha}{\operatorname{argmax}}\ C_L(\alpha)
$$

The estimated stall angle separates the pre-stall and post-stall operating regions and establishes the maximum modeled lift capability.

### Bisection Method

A custom bisection algorithm is implemented to determine the angle of attack that satisfies the required lift condition.

The method begins with a lower and upper bound that bracket a root.

$$
\alpha_m = \frac{\alpha_l+\alpha_u}{2}
$$

At each iteration, the residual function is evaluated at the midpoint. The interval is reduced according to the sign of the residual until the convergence criterion is satisfied.

**Advantages**

- Predictable convergence for a valid continuous bracket.
- Straightforward implementation.
- Direct control over numerical tolerances.
- No derivative calculations required.

### MATLAB fzero

MATLAB's built-in `fzero` function provides a second numerical solution to the nonlinear lift equation.

The results are compared with the custom bisection algorithm to evaluate numerical consistency.

**Representative MATLAB Implementation**

```matlab
f = @(alpha) CL_model(alpha) - CLreq;

alpha_solution = fzero(f, [alpha_lower, alpha_upper]);
```

### Numerical Method Comparison

| Method | Primary Application |
|---|---|
| PCHIP | Continuous aerodynamic modeling |
| Cubic Regression | Pre-stall trend approximation |
| Bisection | Custom numerical root-finding |
| fzero | Independent solver comparison |
| fminbnd | Stall angle estimation |

*The MATLAB snippets above illustrate the numerical methods. The complete implementation is contained in the MATLAB source file.*

---

## Computational Workflow

```mermaid
flowchart TD
    A[User Inputs] --> B[Import Aerodynamic CSV Data]
    B --> C[Calculate Reynolds Number]
    C --> D[PCHIP Interpolation]
    D --> E[Calculate Maximum Lift and Stall Angle]
    E --> F{Required Lift Achievable?}
    F -->|No| G[Estimate Minimum Airspeed]
    F -->|Yes| H[Bisection Method]
    F -->|Yes| I[MATLAB fzero]
    H --> J[Compare Numerical Solutions]
    I --> J
    J --> K[Evaluate Post-Stall Solutions]
    K --> L[Select Pre-Stall Solution]
    G --> M[Generate Results and Graphs]
    L --> M
```

---

## Pre-Stall and Post-Stall Analysis

Depending on the required lift and available aerodynamic data, the simulation may identify multiple angles of attack that satisfy the same lift requirement.

| Condition | Interpretation | Simulation Response |
|---|---|---|
| One Pre-Stall Solution | Target achieved before stall | Accept solution |
| Two Solutions | Target achieved before and after stall | Select pre-stall solution |
| Required Lift Exceeds Maximum Lift | Target unattainable at current airspeed | Estimate minimum airspeed |
| Required Lift Equals Maximum Lift | Operating at modeled stall angle | Identify limiting condition |

The simulation prioritizes pre-stall solutions to maintain operation within the modeled pre-stall region.

Post-stall solutions are reported separately when detected within the available aerodynamic data.

---

## Results and Engineering Analysis

### Lift Coefficient vs. Angle of Attack

![Lift Coefficient Comparison](results/coefficients.png)

*Figure 2 — Comparison of XFOIL aerodynamic data, PCHIP interpolation, cubic regression, and estimated stall locations.*

The interpolated curves demonstrate the nonlinear relationship between angle of attack and lift coefficient.

The NACA 2412 exhibits a higher lift coefficient near zero angle of attack due to its cambered geometry. Both airfoils exhibit nonlinear behavior as they approach their respective stall angles.

The cubic regression models produced the following coefficients of determination within the selected pre-stall fitting regions.

| Airfoil | Regression R² |
|---|---:|
| NACA 0012 | 0.9995 |
| NACA 2412 | 0.9995 |

### Numerical Results

| Performance Metric | NACA 0012 | NACA 2412 |
|---|---:|---:|
| Required Lift | 1,150 N | 1,150 N |
| Maximum Lift | 1,148.7 N | 1,308.1 N |
| Maximum Lift Coefficient | 1.3892 | 1.5820 |
| Lift Margin | −1.3 N | +158.1 N |
| Estimated Stall Angle | 15.5° | 16.5° |
| Bisection Solution | N/A | 11.699° |
| fzero Solution | N/A | 11.699° |
| Post-Stall Solution | None | None |
| Minimum Airspeed Estimate | 30.02 m/s | Not Required |
| Target Achieved | ❌ No | ✅ Yes |

### Key Findings

- **13.9% greater maximum lift** was predicted for the NACA 2412 compared with the NACA 0012.
- **1° higher estimated stall angle** was identified for the NACA 2412.
- **11.699° required angle of attack** was calculated for the NACA 2412.
- **4.801° angular margin** remained between the required operating angle and the estimated stall angle.
- **158.1 N of additional lift capacity** was available for the NACA 2412 under the modeled conditions.
- **Three-decimal-place agreement** was achieved between the bisection method and MATLAB's `fzero`.

### Numerical Verification

The numerical solutions obtained for the NACA 2412 were compared to evaluate consistency between the two root-finding methods.

| Numerical Method | Calculated Angle of Attack |
|---|---:|
| Bisection Method | 11.699° |
| MATLAB fzero | 11.699° |
| Absolute Difference at Reported Precision | 0.000° |

The agreement between both methods supports the numerical consistency of the root-finding implementation.

Both methods utilize the same interpolated aerodynamic model. Further experimental validation would be required to establish physical prediction accuracy.

---

## Engineering Conclusions

Under the specified simulation conditions, the NACA 2412 demonstrated greater lift capability and achieved the required lift before reaching its estimated stall angle.

The NACA 0012 produced a maximum lift of 1,148.7 N, falling approximately 0.11% below the specified requirement. The simulation estimated that an increase in airspeed to approximately 30.02 m/s would satisfy the lift requirement if the maximum lift coefficient remained constant.

The NACA 2412 achieved the required lift at an angle of attack of 11.699°, providing an estimated angular margin of approximately 4.8° before stall.

The results demonstrate the influence of airfoil geometry on lift generation and the effectiveness of numerical methods in solving nonlinear aerodynamic engineering problems.

The analysis also demonstrates the importance of evaluating aerodynamic limitations before accepting numerical operating solutions.

---

## Limitations

- Aerodynamic predictions are based on two-dimensional XFOIL polar data.
- The model assumes a rectangular wing with constant chord.
- Finite-wing effects and induced drag are not explicitly modeled.
- Atmospheric conditions are assumed constant during each simulation.
- Predictions are limited by the available aerodynamic datasets.
- Post-stall aerodynamic predictions contain increased uncertainty.
- Airfoil performance is evaluated near a specified Reynolds number.
- Drag, pitching moment, and overall aerodynamic efficiency are not evaluated.

The reported results represent computational estimates for educational and engineering analysis purposes.

---

## Future Improvements

- [ ] Incorporate drag coefficient analysis.
- [ ] Calculate lift-to-drag ratios.
- [ ] Support multiple Reynolds number datasets.
- [ ] Implement finite-wing aerodynamic corrections.
- [ ] Expand the simulation to additional NACA airfoil geometries.
- [ ] Develop an interactive MATLAB App Designer interface.
- [ ] Compare numerical predictions against wind tunnel data.
- [ ] Implement sensitivity analysis for atmospheric and flight conditions.
- [ ] Evaluate computational efficiency and solver convergence rates.

---

## Repository Structure

| File or Directory | Description |
|---|---|
| `README.md` | Project documentation and engineering analysis |
| MATLAB `.m` File | Complete aerodynamic simulation source code |
| `NACA_0012.csv` | NACA 0012 aerodynamic input dataset |
| `NACA_2412.csv` | NACA 2412 aerodynamic input dataset |
| `results/` | Simulation figures and graphical outputs |
| `results/coefficients.png` | Lift coefficient comparison |
| `results/lift.png` | Aerodynamic lift comparison |

---

## How to Run the Simulation

### Software Requirements

- MATLAB
- NACA 0012 aerodynamic CSV dataset
- NACA 2412 aerodynamic CSV dataset

### Installation

1. Select **Code → Download ZIP** from the GitHub repository.
2. Extract the downloaded repository.
3. Open MATLAB.
4. Navigate to the directory containing the MATLAB source file.
5. Ensure both CSV datasets are located in the same directory as the MATLAB script.
6. Open the `.m` file and select **Run**.

### Example Inputs

Enter the following values individually when prompted in the MATLAB Command Window.

| Input | Value |
|---|---:|
| Air Density | 1.225 |
| Airspeed | 30 |
| Chord Length | 0.50 |
| Wingspan | 3.0 |
| Required Lift | 1150 |

### Expected Outputs

- Reynolds number calculation
- Required lift coefficient
- Maximum available lift
- Estimated stall angles
- Bisection method solutions
- MATLAB fzero solutions
- Post-stall solution detection
- Minimum airspeed estimate when required
- Comparative aerodynamic plots

### Additional Test Cases

The following lift requirements can be investigated while maintaining the remaining simulation parameters.

| Test Case | Required Lift | Purpose |
|---|---:|---|
| 1 | 650 N | Evaluate lower lift requirements |
| 2 | 1,000 N | Compare achievable operating angles |
| 3 | 1,150 N | Evaluate near-limit performance |
| 4 | 1,300 N | Investigate operation near maximum lift |
| 5 | 1,500 N | Evaluate conditions exceeding both modeled lift limits |

---

## Author and Contributions

### Paul Maples Jr.

**Mechanical Engineering Student**

Louisiana State University  
Expected Graduation: May 2029

[GitHub Profile](https://github.com/PaulMaplesJr)

### Project Information

| Category | Details |
|---|---|
| Institution | Louisiana State University |
| Department | Mechanical Engineering |
| Course | ME 2543 – Simulation Methods for Mechanical Engineers |
| Semester | Fall 2026 |
| Team | Group 7 |
| Programming Language | MATLAB |
| Engineering Discipline | Mechanical and Aerospace Engineering |

### Team Contributions

This project was developed collaboratively as part of a mechanical engineering simulation methods course.

The project involved:

- Development of MATLAB-based aerodynamic simulation logic.
- Implementation of numerical root-finding algorithms.
- Processing and organization of aerodynamic datasets.
- Development of comparative aerodynamic visualizations.
- Evaluation of numerical accuracy and solution consistency.
- Technical documentation and interpretation of engineering results.

---

## References

1. Louisiana State University. *ME 2543 — Airfoil Comparison Course Project*. Group 7, Fall 2026.

2. Airfoil Tools. *NACA 0012 XFOIL Polar Data*. Reynolds Number = 1,000,000, Ncrit = 9.
   [Aerodynamic Dataset](NACA_0012.csv)

3. Airfoil Tools. *NACA 2412 XFOIL Polar Data*. Reynolds Number = 1,000,000, Ncrit = 9.
   [Aerodynamic Dataset](NACA_2412.csv)

4. Ladson, C. L. (1988). *Effects of Independent Variation of Mach and Reynolds Numbers on the Low-Speed Aerodynamic Characteristics of the NACA 0012 Airfoil Section*. NASA Technical Memorandum 4074.

5. Seetharam, H. C., Rodgers, E. J., & Wentz, W. H. Jr. (1977). *Experimental Studies of Flow Separation of the NACA 2412 Airfoil at Low Speeds*. Wichita State University and NASA Langley Research Center.

6. MathWorks. *MATLAB Documentation*.
   - [interp1](https://www.mathworks.com/help/matlab/ref/interp1.html)
   - [polyfit](https://www.mathworks.com/help/matlab/ref/polyfit.html)
   - [polyval](https://www.mathworks.com/help/matlab/ref/polyval.html)
   - [fzero](https://www.mathworks.com/help/matlab/ref/fzero.html)
   - [fminbnd](https://www.mathworks.com/help/matlab/ref/fminbnd.html)

## Acknowledgments

OpenAI's ChatGPT was utilized as a supplementary resource for code generation, code simplification, conceptual clarification, and technical documentation.

---

**Paul Maples Jr. | Mechanical Engineering | Louisiana State University**

[Back to Top](#aerodynamic-performance-analysis-of-naca-0012-and-naca-2412-airfoils)
