%general settings
n_channels = 8;
n_voxels   = 20;
n_trials   = 2200;

tau_sim_std  = 0.35;
tau_sim_mean = 0.7;
rho_sim      = 0.05;
eta_std      = 0.3;
gain_std = 0.1;
gain_mean = 1
rng("shuffle")
%%
% simulate
[stim_trials, Voxel_response, stim_space, W_o, Sigma, gain_true,c] = simulate_data2( ...
        n_channels, n_voxels, n_trials, ...
        tau_sim_std, tau_sim_mean, eta_std, rho_sim, gain_mean, gain_std);

%generate p struct
%p.stimval = stim_trials

n_train = round(0.9* n_trials);    % 90% for training
n_test  = n_trials - n_train;       % remaining 10% for testing
shuffled_idx = randperm(n_trials); % rrandomly shuffle trial indices
p.stimval = stim_trials * (180/pi) /2 ;  % convert from radians to degrees
p.train_trials = false(n_trials,1);
p.test_trials  = false(n_trials,1);

p.train_trials(shuffled_idx(1:n_train)) = true;  % training trials
p.test_trials(shuffled_idx(n_train+1:end)) = true; % testing trials
test_idx =p.test_trials

%%

p.runNs = repelem(1:10, ceil(n_trials/10))';
p.runNs = p.runNs(1:n_trials);
p.stim_type = 'circular';
p.dec_type = 'PRINCE';

%%

%train and test model
[est, unc, liks, hypers, p, gain_estimated, params] = TAFKAP_Decode(Voxel_response, p);
%%
stimval_test  = p.stimval(p.test_trials);

scatter (stimval_test, est)

%%
true_gain_test = gain_true(test_idx == 1)
scatter (true_gain_test, gain_estimated)
corr(true_gain_test', gain_estimated')