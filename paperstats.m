%Correlation between decoded and actual stimulus
x = est;                                   % decoded stimulus
y = p.stimval(p.test_trials);              % true stimulus

R = corr(x, y);

% Uncert and variability
%calculate abs dif between decoded and actual val
y = p.stimval(p.test_trials)
abs_diff_deg = mod(abs(est - y), 180);          %  raw difference modulo 180
abs_diff_deg = min(abs_diff_deg, 180 - abs_diff_deg);  % sweird pick shortest distance

%correlation between unc and variability without binning
X = [ones(size(unc)) unc];   % design matrix 
b = X \ abs_diff_deg;        % matlabs way of doing LR
y_hat = X * b;               
R = corr(y_hat, abs_diff_deg);

%correlation between unc and variability with binning
nbins = 4; 
edges = quantile(unc, linspace(0,1,nbins+1));  %divide into groups
bin_idx = discretize(unc, edges); %assign index based upon unc value

mean_unc = nan(nbins,1); %nanfilled unv bin
mean_abs_err = nan(nbins,1); %nanfilled error bin

for i = 1:nbins
    sel = bin_idx == i; %fill the bin
    mean_unc(i) = mean(unc(sel)); %calculate mean unc
    mean_abs_err(i) = mean(abs_diff_deg(sel)); %calculate abs error
end

valid = ~isnan(mean_unc) & ~isnan(mean_abs_err);%ignore bins with nans
R = corr(mean_unc(valid), mean_abs_err(valid)); %calculate r
