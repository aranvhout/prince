%general settings
n_channels = 8;
n_voxels   = 200;
n_trials   = 1000;

tau_sim_std  = 0.35;
tau_sim_mean = 0.7;
rho_sim      = 0.05;
eta_std      = 0.3;
gain_std = 0.0001; 
gain_mean_dis = 1;



    n_test = size(test_samples, 1);
    % first we use our W model to estimate how a voxels response would look like 
    % for each voxel in response to different all possible stimuli
    phi = linspace(0, 2*pi, n_channels+1); %8 channels
    phi(end) = [];   % remove duplicate at 2π
    C_test_space = max(0, cos((stim_space'- phi))).^5; % 8 basisfunctions in response to all the stim
    %values
    mu_pred = C_test_space * W'; %each voxels has weights, we multiply this with the basis functions,
    %this essentially tells us how a voxelresponse would like for each
    %potential stimulus value
    
    % Now we first calculate our covariance matrix, this shows how all voxels
    % covary together
    Sigma= (1-rho_hat)*diag(tau_hat.^2) + rho_hat*(tau_hat*tau_hat') + sigma_hat^2 * (W*W');
    
    %likelihoods; voxels * potential stimuli
    likelihoods = zeros(n_test, length(stim_space));
    
    for t = 1:n_test %for a single trial
        y = test_samples(t,:)';        % extract the observed BOLD for trial t
        % calculates how likely each potential stimulus_value (s) is for that
        % trial
        for s = 1:length(stim_space);
            likelihoods(t,s) = mvnpdf(y', mu_pred(s,:), Sigma ); % some complicated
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
    
    pop_vec = posterior * exp(1i * stim_space');
    ; %vector that points into the direciton of where the post
    %posterior is strongest
    est_stim = mod(angle(pop_vec)/pi*90, 180); %to what angle this vector corresponds
    unc_stim = sqrt(-2*log(abs(pop_vec)))/pi*90; %length of the vector which equates to uncertainty

       % the gain bit
    %right so now we now W and we know Sigma (the entire covariance
    %matrix). The main step is that we want to separate the noise and the
    %neural response from our total bold respons 

    %step 1; calculate r (or C). r is the latent neural response in channel space
    %before its being mixed into voxels with W and before more noise is
    %added. We can simply get r by using b, W and Sigma. IMPORTANT BIT; r
    %is the same concept as the C we used in the creating the data
    %(r~≈gf(s)+η )

     %calculate r
    r = test_samples / Sigma * W / (W' / Sigma * W);
    
    %step 2; right we now have calculated our r (or C if you will), however
    % r is still confounded by neural noise eta and gain. We will estimate
    % gain on a trial by trial basis by 1) computing the expecter pure
    % channel response F(s) and basically comparing to our observed channel
    % response r

    gain = zeros(1,n_test);

    for trial = 1:n_test
            % Compute expected channel response f(s) for this stimulus
            f_s = max(0, cos(est_stim(trial) - phi)).^5;  % n_channels x 1

            %for now we use the estimated stim instead of the true stim as
            %input to f(s)
            size(r)
            % Project decoded r onto tuning vector
            gain(trial) = (f_s' * r(trial, :)) / (f_s' * f_s);

            %this weird formula can eb explained like this; first calculate
            %what the pure brain response should look like (f(s), then
            %multiply it with the actual neural response r. This shows how
            %much decoded activity points in the direction of the tuning
            %curve F(s). We divide this product by the length of the tuning
            %curve so that our gain estimate is not biased by how big f(s)
            %is
    end
    