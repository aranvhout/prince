%general settings
n_channels =8;
n_voxels   = 200;
n_trials   = 220;
n_runs = 10; 
tau_sim_std  = 0.035;
tau_sim_dis = linspace(0.05, 1, n_runs) + 10;



rho_sim  = 0.05    
eta_std    = 0.3% 0.3;
gain_std = 0.1;
gain_mean = 1
rng_dis = 0:(n_runs-1);


tau = abs(randn(n_voxels,1)*tau_sim_std + tau_sim_mean);