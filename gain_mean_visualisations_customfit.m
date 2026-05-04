%general settings
n_channels = 8;
n_voxels   = 200;
n_trials   = 1000;

tau_sim_std  = 0.35;
tau_sim_mean = 0.7;
rho_sim      = 0.05;
eta_std      = 0.3;
gain_std = 0.1; 
gain_mean_dis = randn(200,1) * 0.2 + 1

% lists to save data
gain_unc = zeros(size(gain_mean_dis))
gain_est = zeros(size(gain_mean_dis))


%for loop
for i = 1:length(gain_mean_dis)
    gain_mean = gain_mean_dis(i);
    
    %simulate
    [stim_trials, Voxel_response, stim_space, W_o, C, gain] = simulate_data2( ...
        n_channels, n_voxels, n_trials, ...
        tau_sim_std, tau_sim_mean, eta_std, rho_sim, gain_mean, gain_std);
    
    %train model
    [W,tau_hat, sigma_hat, rho_hat, n_test, test_samples, test_stim] = train_model( ...
    Voxel_response, stim_trials, n_trials, n_channels, n_voxels);

    %predict
    [posterior, est, unc] = predict( ...
    test_samples, W, rho_hat, tau_hat, sigma_hat, n_channels, stim_space);


    %calculate our evualutions para
    gain_unc(i) = mean(unc);

    raw_diff = abs(mod(test_stim- est + 90, 180) - 90);
    RMSE = sqrt(mean(raw_diff.^2));
    gain_est(i) = RMSE

end

%% Plotting
figure
scatter (gain_mean_dis, gain_est)
xlabel('mean gain')
ylabel('RMSE')
title('RMSE as a function of gain')

figure
scatter (gain_mean_dis, gain_unc)
xlabel('mean gain')
ylabel('mean uncertainty')
title('Uncertainty as a function of gain')

figure
scatter (est, test_stim)