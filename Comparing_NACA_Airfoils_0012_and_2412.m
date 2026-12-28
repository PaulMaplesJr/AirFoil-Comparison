clear; clc; close all;



%|||||//////////////    Section 1: Variable Inputs    \\\\\\\\\\\\\\|||||%



mu = 1.81e-5;   % Dynamic viscosity of standard air at 15 C [Pa*s]

% Display normal values in the Command Window before prompting the user
fprintf('--- Normal Reference Values (Targets Re ~ 1.0e6) ---\n');
fprintf('rho = 1.225 kg/m^3 | V = 30 m/s | c = 0.50 m | b = 3.0 m | Lreq = 650-1500 N\n\n');

% Prompt user for manipulable flight and wing parameters
rho  = input('Enter air density rho in kg/m^3 (0.2 to 1.5): ');
V    = input('Enter airspeed V in m/s (5 to 100): ');
c    = input('Enter chord length c in m (0.1 to 3.0): ');
b    = input('Enter wingspan b in m (0.5 to 15.0): ');
Lreq = input('Enter required lift force Lreq in N (0 to 50000): ');

% Calculate rectangular wing area and Reynolds number
S  = b * c;
Re = (rho * V * c) / mu;

% Validate every input and confirm Reynolds number stays near Re = 1.0e6
if (rho < 0.2 || rho > 1.5) || ...
        (V < 5 || V > 100) || ...
        (c < 0.1 || c > 3.0) || ...
        (b < 0.5 || b > 15.0) || ...
        (Lreq < 0 || Lreq > 50000) || ...
        (Re < 5e5 || Re > 2e6)
    error('Error Variable(s) Out Of Range');
end

% Confirm accepted inputs to the user
fprintf('\nInputs accepted!\n');
fprintf('Wing Area (S = b*c) = %.2f m^2 | Calculated Re = %.3e\n\n', S, Re);



%|||||//////////// Section 2: Portable File Referencing \\\\\\\\\\\\|||||%



% Find the folder where this script is saved (works on Windows & Mac)
scriptDir = fileparts(mfilename('fullpath'));

% Build portable file paths (filenames must match the CSVs in your folder)
file0012 = fullfile(scriptDir, 'NACA_0012.csv');
file2412 = fullfile(scriptDir, 'NACA_2412.csv');

% Load cleaned angle of attack (alpha) and lift coefficient (CL) vectors
[alpha0012, CL0012] = readAirfoilCSV(file0012);
[alpha2412, CL2412] = readAirfoilCSV(file2412);

% Quick verification printout to confirm both CSVs loaded cleanly
fprintf('NACA 0012 loaded: %d points | Alpha: [%.2f, %.2f] deg | Max CL: %.4f\n', ...
    length(alpha0012), min(alpha0012), max(alpha0012), max(CL0012));
fprintf('NACA 2412 loaded: %d points | Alpha: [%.2f, %.2f] deg | Max CL: %.4f\n\n', ...
    length(alpha2412), min(alpha2412), max(alpha2412), max(CL2412));



%|||||/////////// Section 3: Interpolation and Regression \\\\\\\\\\\||||%



% Build both continuous models and package each airfoil into a struct
model0012 = buildAirfoilModel(alpha0012, CL0012, rho, V, S);
model2412 = buildAirfoilModel(alpha2412, CL2412, rho, V, S);

% Verify stall peaks, max lift, and regression accuracy
fprintf('--- Section 3: Model & Stall Peak Summary ---\n');
fprintf('NACA 0012 | Stall: %.2f deg | CL_max: %.4f | L_max: %.1f N | Reg R^2: %.4f (RMSE: %.4f)\n', ...
    model0012.aStall, model0012.CLmax, model0012.Lmax, model0012.R2, model0012.RMSE);
fprintf('NACA 2412 | Stall: %.2f deg | CL_max: %.4f | L_max: %.1f N | Reg R^2: %.4f (RMSE: %.4f)\n\n', ...
    model2412.aStall, model2412.CLmax, model2412.Lmax, model2412.R2, model2412.RMSE);



%|||||///////////      Section 4: AOA + Stall Solver      \\\\\\\\\\\||||%



% Solve each airfoil independently so a stall on one never stops the other
res0012 = solveAngleOfAttack("NACA 0012", model0012, rho, S, Lreq);
res2412 = solveAngleOfAttack("NACA 2412", model2412, rho, S, Lreq);

% Display side-by-side comparison table in the Command Window
fprintf('--- Section 4: Angle of Attack Results (Target Lreq = %.1f N) ---\n', Lreq);
Results = table( ...
    [res0012.name; res2412.name], ...
    round([model0012.Lmax; model2412.Lmax], 1), ...
    round([model0012.aStall; model2412.aStall], 2), ...
    round([res0012.alphaBisect; res2412.alphaBisect], 4), ...
    round([res0012.alphaFzero; res2412.alphaFzero], 4), ...
    round([res0012.alphaPost; res2412.alphaPost], 4), ...
    round([res0012.Vmin; res2412.Vmin], 2), ...
    [res0012.status; res2412.status], ...
    'VariableNames', {'Airfoil', 'Lmax_N', 'Stall_Deg', 'Bisect_Deg', ...
    'fzero_Deg', 'PostStall_Deg', 'Vmin_ms', 'Status'});
disp(Results);



%|||||///////////    Section 5: Data & Model Plotting     \\\\\\\\\\\||||%



models  = [model0012, model2412];
results = [res0012, res2412];
names   = ["NACA 0012", "NACA 2412"];

% --- FIGURE 1: Raw CSV Data vs. PCHIP Interpolation & Cubic Regression ---
figure('Name', 'Model Validation', 'Position', [100, 100, 1050, 440]);

for i = 1:2
    m = models(i);
    subplot(1, 2, i); hold on; grid on;

    aFull = linspace(min(m.alpha), max(m.alpha), 400);
    aPreG = linspace(min(m.aPre), max(m.aPre), 300);

    plot(m.alpha, m.CL, 'ko', 'MarkerSize', 3.5, 'DisplayName', 'XFOIL CSV Data');
    plot(aFull, m.CL_pchip(aFull), 'b-', 'LineWidth', 1.8, 'DisplayName', 'PCHIP Interpolation');
    plot(aPreG, m.CL_reg(aPreG), 'r--', 'LineWidth', 1.8, ...
        'DisplayName', sprintf('Cubic Regression (R^2 = %.4f)', m.R2));
    xline(m.aStall, 'k:', 'LineWidth', 1.2, ...
        'DisplayName', sprintf('Stall (%.2f^\\circ)', m.aStall));

    xlabel('Angle of Attack, \alpha (deg)');
    ylabel('Lift Coefficient, C_L');
    title(names(i));
    legend('Location', 'southeast');
    hold off;
end
sgtitle('Experimental CSV Data vs. PCHIP Interpolation & Pre-Stall Regression');

% --- FIGURE 2: Lift Force Comparison, Stall Peaks & Solved Roots ---
figure('Name', 'Lift & Stall Comparison', 'Position', [150, 150, 920, 500]);
hold on; grid on;

colors = ['b', 'r'];

for i = 1:2
    m     = models(i);
    r     = results(i);
    aGrid = linspace(min(m.alpha), max(m.alpha), 500);

    % Plot continuous lift curve L(alpha)
    plot(aGrid, m.L_func(aGrid), [colors(i) '-'], 'LineWidth', 2, ...
        'DisplayName', sprintf('%s Lift Curve', names(i)));

    % Mark continuous stall peak
    plot(m.aStall, m.Lmax, [colors(i) 'v'], 'MarkerFaceColor', colors(i), 'MarkerSize', 8, ...
        'DisplayName', sprintf('%s Stall (%.2f^\\circ, %.1f N)', names(i), m.aStall, m.Lmax));

    % Mark valid pre-stall root (only if it exists)
    if ~isnan(r.alphaFzero)
        plot(r.alphaFzero, Lreq, [colors(i) 'o'], 'MarkerFaceColor', 'g', 'MarkerSize', 8, ...
            'DisplayName', sprintf('%s Valid Root (%.2f^\\circ)', names(i), r.alphaFzero));
    end

    % Mark rejected post-stall root (only if a 2nd root exists)
    if ~isnan(r.alphaPost)
        plot(r.alphaPost, Lreq, [colors(i) 'x'], 'LineWidth', 2.5, 'MarkerSize', 10, ...
            'DisplayName', sprintf('%s Post-Stall [Rejected] (%.2f^\\circ)', names(i), r.alphaPost));
    end
end

% Horizontal dashed line showing the user's target lift force
yline(Lreq, 'k--', 'LineWidth', 1.5, 'DisplayName', sprintf('Target Lift (%.1f N)', Lreq));

xlabel('Angle of Attack, \alpha (deg)');
ylabel('Aerodynamic Lift Force, L (N)');
title(sprintf('NACA 0012 vs. NACA 2412 Lift Analysis (V = %.1f m/s, S = %.2f m^2)', V, S));
legend('Location', 'northwest');
hold off;

%% ==================== HELPER FUNCTIONS ====================
% (Keep all local functions at the very bottom of the .m script)

function [alpha, CL] = readAirfoilCSV(filename)
% 1. Open the CSV file for reading ('r')
fid = fopen(filename, 'r');
if fid == -1
    error('Cannot open %s. Make sure the CSV is in the same folder as this script.', filename);
end

% 2. Count text header lines until we reach the 'Alpha,Cl,...' row
headerLines = 0;
while ~feof(fid)
    line = fgetl(fid);
    if ~ischar(line)
        break;
    end
    headerLines = headerLines + 1;
    if startsWith(lower(strtrim(line)), 'alpha,')
        break;
    end
end
fclose(fid);

% 3. Read only the numeric table below the header row
raw = readmatrix(filename, 'NumHeaderLines', headerLines);

% 4. Remove any blank/NaN rows and keep Column 1 (Alpha) & Column 2 (Cl)
valid    = ~isnan(raw(:, 1)) & ~isnan(raw(:, 2));
alphaRaw = raw(valid, 1);
CLRaw    = raw(valid, 2);

% 5. Sort angles strictly ascending with no duplicates (required for interp1)
[alpha, idx] = unique(alphaRaw, 'sorted');
CL = CLRaw(idx);
end

function m = buildAirfoilModel(alpha, CL, rho, V, S)
% Save raw CSV vectors inside the output struct 'm'
m.alpha = alpha;
m.CL    = CL;

% 1. Full-range PCHIP interpolation & Lift Force equation
m.CL_pchip = @(a) interp1(alpha, CL, a, 'pchip');
m.L_func   = @(a) 0.5 * rho * V^2 * S * m.CL_pchip(a);

% 2. Find exact continuous stall peak (minimize -CL around highest CSV dot)
[~, iPeak] = max(CL);
aLow       = alpha(max(1, iPeak - 2));
aHigh      = alpha(min(length(alpha), iPeak + 2));
m.aStall   = fminbnd(@(a) -m.CL_pchip(a), aLow, aHigh);
m.CLmax    = m.CL_pchip(m.aStall);
m.Lmax     = m.L_func(m.aStall);

% 3. Isolate strictly rising pre-stall region (cuts off negative-stall hook)
preMask   = (alpha <= m.aStall);
aPreAll   = alpha(preMask);
CLPreAll  = CL(preMask);
[~, iMin] = min(CLPreAll);
m.aPre    = aPreAll(iMin:end);
m.CLPre   = CLPreAll(iMin:end);

% 4. Fit degree-3 polynomial regression on pre-stall region + error metrics
m.p      = polyfit(m.aPre, m.CLPre, 3);
m.CL_reg = @(a) polyval(m.p, a);

CL_pred = m.CL_reg(m.aPre);
SS_res  = sum((m.CLPre - CL_pred).^2);
SS_tot  = sum((m.CLPre - mean(m.CLPre)).^2);
m.R2    = 1 - (SS_res / SS_tot);
m.RMSE  = sqrt(mean((m.CLPre - CL_pred).^2));
end

function res = solveAngleOfAttack(name, m, rho, S, Lreq)
% Initialize output struct with blank (NaN) defaults
res.name        = name;
res.alphaBisect = NaN;
res.alphaFzero  = NaN;
res.iters       = NaN;
res.alphaPost   = NaN;
res.Vmin        = NaN;

% Residual function: root (zero) occurs where L(alpha) == Lreq
f = @(a) m.L_func(a) - Lreq;

% Solver settings for custom Bisection Method
es    = 1e-6;   % Stopping tolerance (% relative error)
maxit = 100;    % Maximum iterations

if Lreq > m.Lmax
    % CASE 1: 0 Solutions (Target lift exceeds stall ceiling)
    res.status = "STALL ERROR: Exceeds Max Lift (0 Solutions)";
    res.Vmin   = sqrt((2 * Lreq) / (rho * S * m.CLmax));

elseif Lreq < m.L_func(m.aPre(1))
    % CASE 2: 0 Solutions (Target lift is below CSV dataset floor)
    res.status = "RANGE ERROR: Below Dataset Lift (0 Solutions)";

else
    % CASE 3: Feasible Lift -> Bracket strictly on safe pre-stall slope
    xl = m.aPre(1);
    xu = m.aStall;

    [res.alphaBisect, res.iters] = bisectionMethod(f, xl, xu, es, maxit);
    res.alphaFzero               = fzero(f, [xl, xu]);

    % Check post-stall drop-off for a 2nd (unstable) mathematical root
    postMask      = (m.alpha >= m.aStall);
    aPostAll      = m.alpha(postMask);
    CLPostAll     = m.CL(postMask);
    [~, iPostMin] = min(CLPostAll);
    aPostEnd      = aPostAll(iPostMin);

    if (aPostEnd > m.aStall) && (f(m.aStall) * f(aPostEnd) <= 0)
        [res.alphaPost, ~] = bisectionMethod(f, m.aStall, aPostEnd, es, maxit);
        res.status         = "2 Solutions (Pre-Stall Selected, Post-Stall Rejected)";
    else
        res.status         = "1 Solution (Pre-Stall)";
    end
end
end

function [root, iter] = bisectionMethod(func, xl, xu, es, maxit)
% Check if an endpoint already hits the root or if no sign change exists
if func(xl) == 0
    root = xl; iter = 0; return;
elseif func(xu) == 0
    root = xu; iter = 0; return;
elseif func(xl) * func(xu) > 0
    error('No sign change in bracket [%.2f, %.2f].', xl, xu);
end

iter = 0;
xr   = xl;
ea   = 100;
while (ea > es) && (iter < maxit)
    xrold = xr;
    xr    = (xl + xu) / 2;
    iter  = iter + 1;

    % Approximate relative percent error (fallback to absolute error at 0)
    if xr ~= 0
        ea = abs((xr - xrold) / xr) * 100;
    else
        ea = abs(xr - xrold);
    end

    % Keep whichever half of the bracket still traps the sign change
    test = func(xl) * func(xr);
    if test < 0
        xu = xr;
    elseif test > 0
        xl = xr;
    else
        ea = 0;
    end
end
root = xr;
end