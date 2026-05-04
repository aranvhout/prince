stim_contrast_value = rand(n_trials, 1) ;  % random contrast

% CRF parameters
Rmax = 2;
C50 = 0.5;
n = 6;

% Compute CRF
crf = Rmax * (stim_contrast_value.^n ./ (stim_contrast_value.^n + C50^n));

% Sort contrast values and reorder CRF
[stim_sorted, idx] = sort(stim_contrast_value);
crf_sorted = crf(idx);

% Plot
figure;
plot(stim_sorted, crf_sorted, '-o');
xlabel('Stimulus Contrast');
ylabel('Response');
title('Contrast Response Function');
grid on;