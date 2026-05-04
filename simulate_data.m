function [stim_trials, Voxel_response, stim_space, W_o] = simulate_data( ...
    n_channels, n_voxels, n_trials, tau_sim_std, tau_sim_mean, sig_sim, rho_sim, gain_std)

    

    %general settings
    
    stim_trials = rand(n_trials,1) * pi ;

    % Step 1; define the basis tuning functions
    stim_space = linspace(0, pi, 180)'; %the ' makes it a column vector, this is basically the x axis
    phi = linspace(0, pi, n_channels+1); %8 channels
    phi(end) = [];   % remove duplicate at 2π
    C = max(0, cos(2*(stim_space - phi))).^5; % 2 is needed for the direction, s-phi = a 180 * 8 matrix
    %plot(s, C, 'LineWidth', 2), weirdly when you subtract two vertices of
    %difference shape (transposed), matlab first expands them to matrices and
    %then subtracts them, thus s- phi is a column, so C ends up being 8
    %functions plotted across the s-space

  


    % Step 2: generate weights for each voxel (indicating how much a voxel gets
    % from the tuning functions)
    W_o= randn(n_voxels,n_channels) * 0.3;%0.3 is essentially a standardeviation modifyer
    %the std gets smaller, so the weights get more centered around 0!

    %Step 3: create structured noise with the the whole covariance matrix bit
    % create voxel independent noise vector,
    tau_sim = randn(n_voxels,1)*tau_sim_std+tau_sim_mean; %we make the std error smaller and increase the mean  
    sig_sim = sig_sim; %the is the standard error for the channel correlated noise 
    rho_sim = rho_sim;  % Fraction of voxel noise that is shared across all voxels (baseline/global correlations). 
    % 1-rho_sim fraction remains independent (diagonal of covariance matrix), 
    % rho_sim fraction goes into off-diagonal shared variance.

    %we create an additional source of structured noise. This is not modelled
    %in the equation, but it shows correlations between voxels that are
    %independent on their tuning 
    order = randperm(n_voxels);  % random permutation of voxel indices
    W_shuffled = W_o(order, :);  

    %run the formula
    cov_shared = rho_sim * (tau_sim * tau_sim');%represents the variance shared by all voxels. 
    %our t's are randomly generated in this case. But make an assumption in the
    %model, namely that voxels with a higher noise (std) covary more together.
    %Thats why we can get a cov matrix out of single stds
    cov_unique = (1-rho_sim) *diag(tau_sim.^2);%represents the unique variance, essentialy
    %we simply square the std (tau_sim) and put it on the diagnal. im
    cov_channel = sig_sim^2 * W_o*W_o';%represents the channels covariance matrix, essentialy we say our population
    %estimate is weight times the error. now we wanna know the cov of our
    %population estimate that boils down to multiplying the covariance of our
    %channels times WWT (some mathetimal trick)
    %matrix based upon the weights, and then multiply those with the variance
    %of the channels noise (i think they call this signal alligned noise)
    cov_additional = sig_sim^2*(W_shuffled*W_shuffled'); %structure noise unrelated to tuning
    %an extra addition to the noise, creating some structure between voxels
    %unrelated of their tuning

    %add these matrices to get the final cov
    cov_sim = cov_shared + cov_unique + cov_channel + cov_additional;

    %Step 4: Simulate data 
    %4.1 create random noise of the same size as trials and voxels
    random_noise = randn(n_trials,n_voxels)'; %transpose to get voxels x trials

    %4.2 use the cholesky(?) factor to ensure the random noise has the same
    %structure as the cov matrix
    Q = chol(cov_sim, 'lower');
    noise_correlated = Q * random_noise;
    noise_correlated= noise_correlated'; %transpose back

    %4.3 now we start generating the data!!! exciting
    %Response = tuning curve response + noise (noise is already weighter by W,
    %tuning curve not yet)

    C_trials = max(0, cos(2*(stim_trials - phi))).^5; % before we calculated each tuning
    %curve response to the entire grid of possible values, now we just
    %calculate each response to the stim vals

    %each trial is dot multiplicated by the gain we generated
    C_trials_gain = C_trials 

    Voxel_pure_response = C_trials_gain * W_o';
    Voxel_response = Voxel_pure_response + noise_correlated;


end



