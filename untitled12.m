%general settings
n_channels = 8;
n_voxels   = 200;
n_trials   = 200;

tau_sim_std  = 0.35;
tau_sim_mean = 0.7;
rho_sim      = 0.05;
eta_std      = 0.3;
gain_std     = 0.1; 
gain_mean    = 1;

n_runs = 40;           % number of iterations
corr_values = zeros(1, n_runs);  % preallocate array to store correlations

for run = 1:n_runs
    % simulate data
    [stim_trials, Voxel_response, stim_space, W_o, sigma, gain_true] = simulate_data2( ...
        n_channels, n_voxels, n_trials, ...
        tau_sim_std, tau_sim_mean, eta_std, rho_sim, gain_mean, gain_std);

    % train model
    [W, tau_hat, sigma_hat, rho_hat, n_test, test_samples, test_stim, test_idx] = train_model( ...
        Voxel_response, stim_trials, n_trials, n_channels, n_voxels);

    % true gain for test set
    true_gain_test = gain_true(test_idx);

    % predict
    [posterior, est, unc, gain_estimate] = predict(test_samples, W, rho_hat, tau_hat, sigma_hat, n_channels, stim_space, test_stim);

    % calculate correlation between true gain and estimated gain
    corr_values(run) = corr(true_gain_test', gain_estimate');
end

% compute mean correlation across all runs
mean_corr = mean(corr_values);

fprintf('Mean correlation across %d runs: %.4f\n', n_runs, mean_corr);