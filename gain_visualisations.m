%general settings
n_channels = 8;
n_voxels   = 200;
n_trials   = 400;

tau_sim_std  = 0.035;
tau_sim_mean = 0.7;
rho_sim      = 0.05;
sig_sim      = 0.3;
gain_mean = 1
% gain values
gain_vector = rand(1,80) * 10;
total_points = length(gain_vector);

% fill arrays with zeros
RMSE_all = zeros(total_points,1);
gain_all = zeros(total_points,1);


for g_idx = 1:length(gain_vector);
    gain_std = gain_vector(g_idx);
    
    % simulate
    [stim_trials, Voxel_response, stim_space, W_o] = simulate_data2( ...
        n_channels, n_voxels, n_trials, ...
        tau_sim_std, tau_sim_mean, sig_sim, rho_sim, gain_mean, gain_std);

    % train model
    [W, tau_hat, sigma_hat, rho_hat, n_test, test_samples, test_stim] = ...
        train_model(Voxel_response, stim_trials, ...
        n_trials, n_channels, n_voxels);

    % predict
    [posterior, est_stim, unc_stim] = predict( ...
        test_samples, W, rho_hat, tau_hat, sigma_hat, n_channels, stim_space);

    % compute error
    ang_err = angle(exp(1i * 2 * (est_stim - test_stim))) / 2;
    RMSE = sqrt(mean(ang_err.^2));

    % store results
    RMSE_all(g_idx) = RMSE;
    gain_all(g_idx) = gain_std;
end

% Scatter plot
figure
scatter(gain_all, RMSE_all, 80, 'filled', 'MarkerFaceAlpha',0.6)
xlabel('Gain standard deviation')
ylabel('Decoding RMSE (radians)')
title('Decoder performance vs gain variability')
grid on

%% plots of different unc values's average
gain_vector = [0,1,2,3,4,5,6,7,8]

unc_all = zeros(floor(n_trials/10), size(gain_vector,2));


for g_idx = 1:length(gain_vector);
 % simulate
    [stim_trials, Voxel_response, stim_space, W_o] = simulate_data2( ...
        n_channels, n_voxels, n_trials, ...
        tau_sim_std, tau_sim_mean, sig_sim, rho_sim, gain);

    % train model
    [W, tau_hat, sigma_hat, rho_hat, n_test, test_samples, test_stim] = ...
        train_model(Voxel_response, stim_trials, ...
        n_trials, n_channels, n_voxels);

     % predict
    [posterior, est_stim, unc_stim] = predict( ...
        test_samples, W, rho_hat, tau_hat, sigma_hat, n_channels, stim_space);
    
    unc_all (:,g_idx) = unc_stim';
end

%%calculate average unc and plot it 

unc_mean = mean(unc_all, 1);

x = linspace(-pi, pi, 500);   % range over 1π radians each side
figure;

for i = 1:10
    sigma = unc_mean(i);      % width from unc
    y = exp(-(x.^2) ./ (2*sigma^2));   % Gaussian
    
    subplot(2,5,i)
    plot(x,y,'LineWidth',2)
    title(['unc = ' num2str(sigma)])
    xlabel('radians')
    ylabel('amplitude')
    xlim([-pi pi])
end