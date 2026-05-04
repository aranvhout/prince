%% fixed paras
n_channels = 8;
n_voxels = 100;
n_trials = 400;

% default
tau_sim_std = 0.035;
tau_sim_mean = 0.7;
sig_sim = 0.3;
rho = 0.5;


param_range = linspace(0.05, 0.95, 10);

%% rho
rho_list = param_range;
rho_hat_list = zeros(size(rho_list));

for i = 1:length(rho_list)
    rho_value = rho_list(i);

    [stim_trials, Voxel_response, stim_space, W_o] = simulate_data( ...
        n_channels, n_voxels, n_trials, tau_sim_std, tau_sim_mean, sig_sim, rho_value);

    [~, ~, ~, rho_hat, ~, ~, ~] = train_model( ...
        Voxel_response, stim_trials, n_trials, n_channels, n_voxels);

    rho_hat_list(i) = rho_hat;
end

figure;
plot(rho_list, rho_hat_list, '-o','LineWidth',2);
xlabel('rho true');
ylabel('rho estimated}');
title('Estimated vs True \rho');
grid on;


%% sigma

sig_list = param_range;
sig_hat_list = zeros(size(sig_list));

for i = 1:length(sig_list)
    sig_value = sig_list(i);

    [stim_trials, Voxel_response, stim_space, W_o] = simulate_data( ...
        n_channels, n_voxels, n_trials, tau_sim_std, tau_sim_mean, sig_value, rho);

    [~, ~, sigma_hat, ~, ~, ~, ~] = train_model( ...
        Voxel_response, stim_trials, n_trials, n_channels, n_voxels);

    sig_hat_list(i) = sigma_hat;
end

figure;
plot(sig_list, sig_hat_list, '-o','LineWidth',2);
xlabel('sigma true');
ylabel('sigma estimate');
title('Estimated vs True sigma');
grid on;

%% tau-
tau_list = param_range;
tau_hat_list = zeros(size(tau_list));

for i = 1:length(tau_list)
    tau_value = tau_list(i);

    [stim_trials, Voxel_response, stim_space, W_o] = simulate_data( ...
        n_channels, n_voxels, n_trials, tau_value, tau_sim_mean, sig_sim, rho);

    [~, tau_hat, ~, ~, ~, ~, ~] = train_model( ...
        Voxel_response, stim_trials, n_trials, n_channels, n_voxels);

    tau_hat_list(i) = mean(tau_hat);

end

figure;
plot(tau_list, tau_hat_list, '-o','LineWidth',2);
xlabel('tau_true');
ylabel('tau estimated');
title('Estimated vs True ');
grid on;
