%general settings
n_channels = 8;
n_voxels   = 200;
n_trials   = 400;

tau_sim_std  = 0.35;
tau_sim_mean = 0.7;
rho_sim      = 0.05;
eta_std      = 0.3;
gain_std = 0.01; 
gain_mean_dis = abs(randn(200,1) *2 +2)

% lists to save data
gain_unc = zeros(size(gain_mean_dis))
gain_est = zeros(size(gain_mean_dis))


%for loop
for i = 1:length(gain_mean_dis)
    gain_mean = gain_mean_dis(i);

    %simulate
    [stim_trials, Voxel_response, stim_space, W_o, C] = simulate_data2( ...
        n_channels, n_voxels, n_trials, ...
        tau_sim_std, tau_sim_mean, eta_std, rho_sim, gain_mean, gain_std);
    
    %generate p struct to make it tafkap compatible
    n_train = round(0.9* n_trials);    % 90% for training
    n_test  = n_trials - n_train;       % remaining 10% for testing
    shuffled_idx = randperm(n_trials); % rrandomly shuffle trial indices
    p.stimval = stim_trials * (180/pi) /2 ;  % convert from radians to degrees
    p.train_trials = false(n_trials,1);
    p.test_trials  = false(n_trials,1);
    
    p.train_trials(shuffled_idx(1:n_train)) = true;  % training trials
    p.test_trials(shuffled_idx(n_train+1:end)) = true; % testing trials

    p.runNs = repelem(1:10, ceil(n_trials/10))';
    p.runNs = p.runNs(1:n_trials);
    p.stim_type = 'circular';
    p.dec_type = 'tafkap';

    %tafkap
    [est, unc, liks, hypers, p] = TAFKAP_Decode(Voxel_response, p);

    %calculate our evualutions para
    gain_unc(i) = mean(unc);

    stimval_test  = p.stimval(p.test_trials);
    raw_diff = abs(mod(stimval_test - est + 90, 180) - 90);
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
