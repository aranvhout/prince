% we have created the data, now we need to 1) define a model, 2) fit the
% model

%Step 1, do a 90 - 10 percent split into training and testing trials
n_train = round(0.9 * n_trials);    % 90% for training
n_test  = n_trials - n_train;       % remaining 10% for testing

shuffled_idx = randperm(n_trials); % rrandomly shuffle trial indices

train_idx = shuffled_idx(1:n_train); % assign training and testing indices
test_idx  = shuffled_idx(n_train+1:end);

train_samples = Voxel_response(train_idx, :); % % Split data
test_samples  = Voxel_response(test_idx, :);  % 

train_stim = stim_trials(train_idx); 
test_stim  = stim_trials(test_idx);  

% Step 2, the model
C = max(0, cos(2*(train_stim - phi))).^5; %this just says, this is how we expect 
%each tuning curve to respond to our training trials

% Step 3; fit the weights
% for now we forget about eta and vi, we just say our voxel response is a
%linear combination of the channels times the weight; V = W * C. C
%functions as the design matrix, trainsamples is the data we want to
%predict and in a way you can think of W as the betaweights. Btw this is
%essentialy exactly the same notation as we did in the course, but matlab
%kinda shortens it for visual purposes (W^′=(CTC)−1CTtrain_samples)
W = (C \ train_samples)'; 

% Step 4, estimate the entire covariance matrix!
residuals = train_samples - C*W'; % n_trials × n_voxels
%we want to fit this structure Cov = (1−ρ)diag(τ2)+ρττ⊤+σ2WW⊤, we know W, and we
%know Cov, so we need to estimate T, rho and sigma

% initialize parameters; im not 100 percent certain why and how we picked these
% values 
tau = 0.5*ones(n_voxels,1); %starting assumpution that each voxel std = 0.5
sigma = 0.3;
rho = 0.05;

%make the function that we will use to fit the cov to the residuals
function negLL = cov_model_negLL(params, residuals, W) % params = [tau; sigma; rho]
    Nvox = size(W,1); %just the same as n_voxels but defined in the function
    tau = params(1:Nvox);      % take the first n voxels number parameters (same as the 
    %number of voxels, params is a row of many tau's, one sigma and one rho
    sigma = params(Nvox+1);    % channel-aligned noise
    rho = params(Nvox+2);      % shared voxel correlation

    Cov_vox = (1-rho)*diag(tau.^2) + rho*(tau*tau');
    Cov_channels = sigma^2 * W * W';
    Cov_total = Cov_vox + Cov_channels;

    Cov_total = (Cov_total + Cov_total')/2; %this ensures symmetry of our
    %cov matrix
    
   
    n_trials = size(residuals,1);
    negLL = 0.5 * n_trials * log(det(Cov_total)) + 0.5 * sum(residuals / Cov_total .* residuals, 'all');
end

% initial guesses
tau0 = 0.5*ones(n_voxels,1);
sigma0 = 0.3;
rho0 = 0.05;
params0 = [tau0; sigma0; rho0];

% bounds
lb = [0.001*ones(n_voxels,1); 0.001; 0];
ub = [10*ones(n_voxels,1); 10; 0.999];

% optimize
opts = optimoptions('fmincon','Display','off','Algorithm','interior-point');

%fmnicon can only minimizse single variable functions, but our function needs multiple
%arguments; p, residuals, and w, so the first line  @(p) cov_model_negLL(p,
%residuals, W)) say something like, define a function that only accepts p,
%and then under the hood or inside the function is our actual function
params_hat = fmincon(@(p) cov_model_negLL(p, residuals, W), params0, [], [], [], [], lb, ub, [], opts);

% extract
tau_hat = params_hat(1:n_voxels);
sigma_hat = params_hat(n_voxels+1);
rho_hat = params_hat(end);


% test this model
% 1) predicted voxel responses for all possible stimuli
C_test_space = max(0, cos(2*(stim_space- phi))).^5;
mu_pred = C_test_space * W';  % n_stimuli x n_voxels

% 2) compute likelihoods under fitted covariance
Sigma_hat = (1-rho_hat)*diag(tau_hat.^2) + rho_hat*(tau_hat*tau_hat') + sigma_hat^2 * (W*W');
likelihoods = zeros(n_test, length(stim_space));
for t = 1:n_test
    y = test_samples(t,:)';
    for s = 1:length(stim_space)
        likelihoods(t,s) = mvnpdf(y', mu_pred(s,:), Sigma_hat);
    end
end

% 3) normalize to get posterior
posterior = likelihoods ./ sum(likelihoods,2);

% 4) circular mean & uncertainty
pop_vec = posterior * exp(1i*2*stim_space*pi/180);
est_stim = mod(angle(pop_vec)/2*180/pi, 180);
unc_stim = sqrt(-2*log(abs(pop_vec)))/2*180/pi;
