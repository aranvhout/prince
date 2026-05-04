function [stim_trials, Voxel_response, stim_space, W_o, Sigma, gain_true] = simulate_data2( ...
  n_channels, n_voxels, n_trials, tau_sim_std, tau_sim_mean, eta_std, rho_sim, gain_std, gain_mean)

    % Step old; at first i defined everything in 0-180 space, but this gave
    % issues with tafakp    
    %stim_space = linspace(0, pi, 180)'; %the ' makes it a column vector, this is basically the x axis  
    %phi = linspace(0, pi, n_channels+1); %8 channels
    %stim_trials = rand(n_trials,1) * pi ; %generate stimuli


    %Step 1; define the stimspace
    phi = linspace(0, 2*pi, n_channels+1); %8 channels
    stim_space  = linspace(0, 2*pi, 180);     
    phi(end) = [];   % remove duplicate at 2π
    
    
    % Step 2: generate the trials
    stim_trials = rand(n_trials,1) * 2*pi;

    % Step 3; simulate how the basis functions responds to the stimuli,
    % this give you the neural response
    C = max(0, cos(stim_trials - phi)).^5;  % 2 is needed for the direction, s-phi = a trial * 8 matrix
    %plot(s, C, 'LineWidth', 2), weirdly when you subtract two vertices of
    %difference shape (transposed), matlab first expands them to matrices and
    %then subtracts them, thus s- phi is a column, so C ends up being 8
    %functions plotted across the trials.
    
   
    
    % Step 4: generate gain for each trial
    stim_contrast_value = rand(n_trials, 1)  %random contrast for each stimulus
    
    % Step 4.5: create the crf function
    Rmax = 2                  % max response
    C50 = 0.5;                % semi-saturation constant
    n = 2;                    % exponent; selected since it produces a realistic CRF imo

    crf = Rmax * (stim_contrast_value.^n ./ (stim_contrast_value.^n + C50^n));
    gain = crf;
    
    % Step 4.5 potential overwrite for gain if needed
    gain = randn(n_trials,1) *gain_std + gain_mean;

    % Step 5: multiply gain with the channel response
    C_gain = C .* gain;   
    
    % Step 5.5; normalise  
    %norm_factor = sqrt(sum(C_gain.^2, 2));   
    %C_gain = C_gain ./ norm_factor;

    % Step 6: add some noise to each basis function on each trials
    %also rn eta can be both negative and positive
    eta = randn(n_trials,n_channels) *eta_std 
    C = C_gain  + eta ;        
    
    % Step 7: generate the voxel weights
    W_o= randn(n_voxels,n_channels) * 0.3; %generate weights

    % Step 8; this is a bit of a weird random step which is not necesarry for
    % simulating the data, but in a later step we estimate gain in certain
    % structure, we now will create gain in a similar structure to be able
    % to make a comparison between the estimated and true gain

    % Step 8.1; estimate the neural activity in basis space, we already
    % know this, this is our C_gain
    

    % Step 8.1; estimate the neural activity in basis space, we already
    % know this, this is our C_gain, but we need to transpose it to make it
    % work wit james equations
    C_gain = C_gain'
    
    %C_gain  = (W' * (Sigma \ W)) \ (W' * (Sigma \ test_samples'))
    % Step 8.2:
    gain_true = zeros(1,n_trials)
    for trial = 1:n_trials

            % Compute expected channel response f(s) for this stimulus
            f_s = max(0, cos(stim_trials(trial) - phi)).^5;  % n_channels x 1
    
            
            % Project decoded C_gain onto tuning vector
            gain_true(trial) = (f_s * C_gain(:, trial)) / (f_s * f_s');

            %this weird formula can eb explained like this; first calculate
            %what the pure brain response should look like (f(s), then
            %multiply it with the actual neural response r. This shows how
            %much decoded activity points in the direction of the tuning
            %curve F(s). We divide this product by the length of the tuning
            %curve so that our gain estimate is not biased by how big f(s)
            %is
    end
    

    
    % Step 9: generate the voxel response
    voxel_response_simple = C * W_o'; %resulting matrix is trials X voxels)


    
      % Step 10; implement rho and tau
    % we want to implement this N(0, Sigma). With sigma being: rho * tt' +
    % 1- rho *diag(tt')

    %10.1; generate tau; the individual noise std of each voxel (abs just
    %to make sure its positive)
    tau = abs(randn(n_voxels,1)*tau_sim_std + tau_sim_mean);

    %10.2; generate sigma (the cov_matrix structure)
    Sigma= rho_sim * (tau * tau') + (1 - rho_sim) * (eye(n_voxels) .* (tau.^2));%second part is just idenity matrix

 
    %10.3; introduced random structured noise
    order = randperm(n_voxels);  % random permutation of voxel indices
    W_shuffled = W_o(order, :);
    cov_additional = eta_std^2*(W_shuffled*W_shuffled'); %structure noise unrelated to tuning
                                                            %an extra addition to the noise, creating some structure between voxel
    
    %10.4; add everything
    Sigma = cov_additional + Sigma;


    %11; now when generating noise we just sample from this
    v = mvnrnd(zeros(n_voxels,1), Sigma, n_trials);
    
    %12: we now have all the ingredients to make our final calculation
    Voxel_response = voxel_response_simple + v;

   
end 



