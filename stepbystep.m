%general settings
n_channels = 8;
n_voxels = 200;
n_trials = 1000;
tau_sim_std = 0.035;
tau_sim_mean = 0.7;
rho_sim =0.05;
sig_sim = 0.3;
gain_std =0.1;
gain_mean =1.1;
seed = rng(5);

stim_space = linspace(0, pi, 180)'; %the ' makes it a column vector, this is basically the x axis
phi = linspace(0, pi, n_channels+1); %8 channels
phi(end) = [];   % remove duplicate at 2π
stim_trials = rand(n_trials,1) * pi ; %generate stimuli

C = max(0, cos(2*(stim_trials  - phi))).^5;
gain = lognrnd(gain_mean, gain_std, n_trials, n_channels);



C1 = C .* gain