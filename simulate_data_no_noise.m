%general settings
n_channels = 8
n_voxels = 100

% Step 1; define the basis tuning functions
s = linspace(0, pi, 180)'; %the ' makes it a column vector
phi = linspace(0, pi, n_channels+1); %8 channels
phi(end) = [];   % remove duplicate at 2π
C = max(0, cos(2*(s - phi))).^5; % 2 is needed for the direction, s-phi = a 180 * 8 matrix
%plot(s, C, 'LineWidth', 2)

% Step 2: generate weights for each voxel (indicating how much a voxel gets
% from the tuning functions)
W = randn(n_voxels,n_channels) * 0.3;%0.3 is essentially a standardeviation modifyer
%the std gets smaller, so the weights get more centered around 0!

% Step 3: create voxels affected by the tuning function. remember voxel
% response is for now simply tuning function * weight
Voxel_response = C  * W'

% Step 4; plot them to ensure it works, also while presenting stimuli?
%figure
%plot(s, Voxel_response(:, 50), 'LineWidth', 2)

% Step 5; create some stimuli trials and present them to the voxels
nTrials = 5000;               % number of trials
stim_trials = rand(nTrials,1) * pi   % random stimulus orientations between 0 and pi

C_trials = max(0, cos(2*(stim_trials - phi))).^5; % before we calculated each tuning
%curve response to the entire grid of possible values, now we just
%calculate each response to the stim vals

Voxel_response = C_trials * W'

% plotting
voxel_idx = 20 % voxel to be plotted
scatter(stim_trials, Voxel_response(:,voxel_idx), 50, 'filled')
xlabel('Stimulus orientation (rad)')
ylabel('Voxel response')
title(sprintf('Voxel %d responses across trials', voxel_idx))

