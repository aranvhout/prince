%general settings
n_channels = 8;
n_voxels = 200;
n_trials = 1000;
tau_sim_std = 0.035;
tau_sim_mean = 0.7;
rho_sim =0.05;
sig_sim = 0.3;
gain_std =0.1;
gain_mean =1;
seed = rng(5);

[stim_trials, Voxel_response, stim_space, W_o] = simulate_data2( ...
    n_channels, n_voxels, n_trials, tau_sim_std, tau_sim_mean, sig_sim, rho_sim, gain_mean, gain_std);

[W,tau_hat, sigma_hat, rho_hat, n_test, test_samples, test_stim] = train_model( ...
    Voxel_response, stim_trials, n_trials, n_channels, n_voxels);

 [posterior, est_stim, unc_stim] = predict( ...
    test_samples, W, rho_hat, tau_hat, sigma_hat, n_channels, stim_space);



%% plotting
%trial
phi = linspace(0, pi, n_channels+1); %8 channels
phi(end) = [];   % remove duplicate at 2π
C_test_space = max(0, cos(2*(stim_space- phi)));
figure
TOI = 1;%trial of interest;
plot(stim_space,posterior(TOI,:))
hold on
xline(test_stim(TOI), 'r--', 'LineWidth', 2); 

%overall
clf
scatter (test_stim, est_stim)

% voxel true tuning vs decoded tuning
figure
voxel_idx = 50; % voxel to be plotted

scatter(stim_trials, Voxel_response(:,voxel_idx), 50, 'filled', 'yellow')
hold on

Voxel_pure_response      = C_test_space * W_o';
Voxel_predicted_response = C_test_space * W';

plot(stim_space, Voxel_pure_response(:,voxel_idx), ...
     'r', 'LineWidth', 4)

plot(stim_space, Voxel_predicted_response(:,voxel_idx), ...
     'b', 'LineWidth', 4)

xlabel('Stimulus orientation (rad)')
ylabel('Voxel response')
title(sprintf('Voxel %d responses across trials gain std =1.8', voxel_idx))



% voxel true tuning vs decoded tuning
figure
voxel_idx = 50; % voxel to be plotted


hold on

Voxel_pure_response      = C_test_space * W_o';
Voxel_predicted_response = C_test_space * W';

plot(stim_space, Voxel_pure_response(:,voxel_idx), ...
     'r', 'LineWidth', 4)

plot(stim_space, Voxel_predicted_response(:,voxel_idx), ...
     'b', 'LineWidth', 4)

xlabel('Stimulus orientation (rad)')
ylabel('Voxel response')
title(sprintf('Voxel %d responses across trials (gain std =1.8)', voxel_idx))