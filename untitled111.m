    phi = linspace(0, 2*pi, n_channels+1); %8 channels
    stim_space  = linspace(0, 2*pi, 180);     
    phi(end) = [];   % remove duplicate at 2π
    
    
    % Step 2: generate the trials
    stim_trials = rand(n_trials,1) * 2*pi;


    stim_contrast_value = rand(n_trials, 1)  %contrast for each stimulus
    Rmax = 2                  % max response
    C50 = 0.5;                 % semi-saturation constant
    n = 6;                     % exponent

    crf = Rmax * (stim_contrast_value.^n ./ (stim_contrast_value.^n + C50^n));
    mean(crf)