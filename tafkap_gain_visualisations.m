%general settings
n_channels =8;
n_voxels   = 400 ;
n_trials = 440;
n_runs = 100; 
tau_sim_std  = 0.035;
tau_sim_mean = 0.7;



rho_sim  = 0.05 ;   
eta_sim_dis = linspace(0,0.7,100);

gain_std = 0.1;
gain_mean = 1;
rng_dis = 0:(n_runs-1);
%%
          % number of iterations
values = zeros(1, n_runs);  % preallocate array to store correlations
gain_sigma_values =  zeros(44, n_runs)
stim_est_values =  zeros(44, n_runs)


for run = 1:n_runs
   rng(rng_dis(run));
   eta_sim = eta_sim_dis(run);
    
    % simulate data
    [stim_trials, Voxel_response, stim_space, W_true,Sigma_true, gain_true] = simulate_data2( ...
        n_channels, n_voxels, n_trials, ...
        tau_sim_std, tau_sim_mean, eta_sim, rho_sim, gain_std, gain_mean);


    %% compute p
    n_train = round(0.9* n_trials);    % 90% for training
    n_test  = n_trials - n_train;       % remaining 10% for testing
    shuffled_idx = randperm(n_trials); % rrandomly shuffle trial indices
    p.stimval = stim_trials * (180/pi) /2 ;  % convert from radians to degrees
    p.train_trials = false(n_trials,1);
    p.test_trials  = false(n_trials,1);
    p.nchan = n_channels
    p.train_trials(shuffled_idx(1:n_train)) = true;  % training trials
    p.test_trials(shuffled_idx(n_train+1:end)) = true; % testing trials
    test_idx =p.test_trials;

    stimval_test  = p.stimval(p.test_trials);
    
    p.runNs = repelem(1:10, ceil(n_trials/10))';
    p.runNs = p.runNs(1:n_trials);
    p.stim_type = 'circular';
    p.dec_type = 'PRINCE';

    %%
    %train and test model
    [est, unc, liks, hypers, p, gain_estimate, params, sigma_gain] = TAFKAP_Decode(Voxel_response, p, W_true, Sigma_true, stimval_test);

    % true gain for test set
    stimval_test  = p.stimval(p.test_trials);
    true_gain_test = gain_true(p.test_trials);

    % calculate correlation between true gain and estimated gain
    values(run) = corr(true_gain_test', gain_estimate');
    %gain_sigma_values(:,run) = sigma_gain;
    %values(run) = mean(sigma_gain)
    
    %est = deg2rad(est);
    %stim = deg2rad(stimval_test);

    % compute minimal angular difference (axial: 180° periodic)
    %diff = angle(exp(1i * 2 * (est - stim))) / 2;

    %stim_est_values(:,run) = diff;

    % RMSE
    %diff = true_gain_test - gain_estimate
    %rmse = sqrt(mean(diff.^2));
    
    
    
    %values(run) = mean(unc);
    
end
%%
% compute mean correlation across all runs
%corr (values', tau_sim_mean_dis )

%mean(values)
%histogram(values,10)
figure
%scatter (true_gain_test',gain_estimate')




scatter(eta_sim_dis, values)
title( 'Decoded gain accuracy as a function of eta std')
xlabel ('Eta std')
ylabel ('Correlation between true and estimated gain')