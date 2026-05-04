%general settings
n_channels = 8;
n_voxels   = 200;
n_trials   = 200;

tau_sim_std  = 0%0.035;
tau_sim_mean =0%0.7;
rho_sim      = 0%0.05;
eta_std      = 0%0.3;
gain_std = 0.3; 
gain_mean = 1;




%simulate
[stim_trials, Voxel_response, stim_space, W_o, sigma, gain_true] = simulate_data2( ...
 n_channels, n_voxels, n_trials, ...
 tau_sim_std, tau_sim_mean, eta_std, rho_sim, gain_mean, gain_std);
%%
% train model
[W,tau_hat, sigma_hat, rho_hat, n_test, test_samples, test_stim, test_idx ] = train_model( ...
    Voxel_response, stim_trials, n_trials, n_channels, n_voxels);

%%
true_gain_test = gain_true(test_idx);
%%
%predict
[posterior, est, unc, gain_estimate, r, C_test_space] = predict(test_samples, W, rho_hat, tau_hat, sigma_hat, n_channels, stim_space, test_stim);

%%
figure
scatter(test_stim, est)
title('True stimulus vs estimated stimulus')

%%
figure
scatter(true_gain_test, gain_estimate)
title('True gain vs estimated gain')


%%
figure
scatter(true_gain_test, unc)
title('True gain vs estimated uncertainty')



%%
corr(true_gain_test', unc)



%generate p struct
%p.stimval = stim_trials

n_train = round(0.8* n_trials);    % 90% for training
n_test  = n_trials - n_train;       % remaining 10% for testing
shuffled_idx = randperm(n_trials); % rrandomly shuffle trial indices
p.stimval = stim_trials * (180/pi) /2 ;  % convert from radians to degrees
p.train_trials = false(n_trials,1);
p.test_trials  = false(n_trials,1);

p.train_trials(shuffled_idx(1:n_train)) = true;  % training trials
p.test_trials(shuffled_idx(n_train+1:end)) = true; % testing trials


%%

p.runNs = repelem(1:10, ceil(n_trials/10))';
p.runNs = p.runNs(1:n_trials);
p.stim_type = 'circular';
p.dec_type = 'tafkap';

%%

%train and test model
[est, unc, liks, hypers, p] = TAFKAP_Decode(Voxel_response, p);
%%
stimval_test  = p.stimval(p.test_trials);

scatter (stimval_test, est)