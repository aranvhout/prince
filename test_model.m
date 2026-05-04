% test this model

% first we use our W model to estimate how a voxels response would look like 
% for each voxel in response to different all possible stimuli
phi = linspace(0, 2*pi, n_channels+1); %8 channels
phi(end) = [];   % remove duplicate at 2π
C_test_space = max(0, cos((stim_space- phi))).^5; % 8 basisfunctions in response to all the stim
%values
mu_pred = C_test_space * W'; %each voxels has estimated weights, we multiply this with the basis functions,
%this essentially tells us how a voxelresponse would like for each
%potential stimulus value

% Now we first calculate our covariance matrix, this shows how all voxels
% covary together
Cov_total = (1-rho_hat)*diag(tau_hat.^2) + rho_hat*(tau_hat*tau_hat') + sigma_hat^2 * (W*W');

%likelihoods; voxels * potential stimuli
likelihoods = zeros(n_test, length(stim_space));

for t = 1:n_test %for a single trial
    y = test_samples(t,:)';        % extract the observed BOLD for trial t
    % calculates how likely each potential stimulus_value (s) is for that
    % trial
    for s = 1:length(stim_space)
        likelihoods(t,s) = mvnpdf(y', mu_pred(s,:), Cov_total ); % some complicated
        %multivariate in which  mu_pred(s,:) means how we expect all the
        %voxesl respond to a single stimulus (0-180), y' is what the actual response
        %was, cov_total is like our sigma. So essentially its like this; 
        % How likely is it that the observed voxel pattern came from 
        % the predicted pattern for stimulus given the covary matrix

    end
end

%  normalising
posterior = likelihoods ./ sum(likelihoods,2);

% copied from tafkap
pop_vec = posterior * exp(1i * 2 * stim_space);
; %vector that points into the direciton of where the post
%posterior is strongest
est_stim = mod(angle(pop_vec)/2, 2* pi); %to what angle this vector corresponds
unc_stim = sqrt(-2*log(abs(pop_vec)))/2; %length of the vector which equates to uncertainty

%plotting
[posterior, est_stim, unc_stim] = predict( ...
    test_samples, W, rho_hat, tau_hat, sigma_hat, n_channels, stim_space)


%trial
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




